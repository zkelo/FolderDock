using System.Security.Cryptography;
using FolderDock.Core;

namespace FolderDock.Infrastructure;

public sealed class DownloadedUpdateInstaller : IUpdateInstaller
{
    private readonly HttpClient _http;
    private readonly IInstallerLauncher _launcher;
    private readonly string _downloadRoot;

    public DownloadedUpdateInstaller(HttpClient http, IInstallerLauncher launcher, string downloadRoot)
    {
        ArgumentNullException.ThrowIfNull(http);
        ArgumentNullException.ThrowIfNull(launcher);
        ArgumentException.ThrowIfNullOrWhiteSpace(downloadRoot);
        _http = http;
        _launcher = launcher;
        _downloadRoot = Path.GetFullPath(downloadRoot);
    }

    public async Task InstallAsync(ReleaseAsset installer, CancellationToken cancellationToken = default)
    {
        ArgumentNullException.ThrowIfNull(installer);
        if (!InstallerAssetValidation.IsValid(installer))
            throw new ArgumentException("Expected a FolderDock release installer with a SHA-256 digest.",
                nameof(installer));
        cancellationToken.ThrowIfCancellationRequested();

        // Each attempt owns its directory, so a failed download cannot overwrite
        // another updater's installer or leave a partial executable for reuse.
        var directory = Path.Combine(_downloadRoot, $"FolderDock-update-{Guid.NewGuid():N}");
        Directory.CreateDirectory(directory);
        var path = Path.Combine(directory, installer.Name);
        var launched = false;
        try
        {
            await DownloadAndVerifyAsync(installer, path, cancellationToken).ConfigureAwait(false);
            cancellationToken.ThrowIfCancellationRequested();
            await _launcher.LaunchAsync(path).ConfigureAwait(false);
            launched = true;
        }
        finally
        {
            // A launched installer still needs its file after this method returns.
            if (!launched) TryRemoveDownload(directory);
        }
    }

    private async Task DownloadAndVerifyAsync(ReleaseAsset installer, string path,
        CancellationToken cancellationToken)
    {
        const int bufferSize = 81920;
        await using var source = await _http.GetStreamAsync(installer.DownloadUrl, cancellationToken)
            .ConfigureAwait(false);
        await using var target = new FileStream(path, FileMode.CreateNew, FileAccess.Write,
            FileShare.None, bufferSize, useAsync: true);
        using var hash = IncrementalHash.CreateHash(HashAlgorithmName.SHA256);
        var buffer = new byte[bufferSize];
        // HttpClient's timeout ends at the response headers for streamed downloads.
        using var idle = CancellationTokenSource.CreateLinkedTokenSource(cancellationToken);
        while (true)
        {
            idle.CancelAfter(_http.Timeout);
            var count = await source.ReadAsync(buffer.AsMemory(), idle.Token).ConfigureAwait(false);
            if (count == 0) break;
            hash.AppendData(buffer, 0, count);
            await target.WriteAsync(buffer.AsMemory(0, count), cancellationToken).ConfigureAwait(false);
        }

        var actual = $"sha256:{Convert.ToHexString(hash.GetHashAndReset())}";
        if (!actual.Equals(installer.Digest, StringComparison.OrdinalIgnoreCase))
            throw new InvalidDataException("The installer does not match the SHA-256 digest published by GitHub.");
    }

    private static void TryRemoveDownload(string directory)
    {
        try
        {
            Directory.Delete(directory, recursive: true);
        }
        catch (Exception exception) when (exception is IOException or UnauthorizedAccessException)
        {
            // Cleanup must not hide the download or launch failure.
            System.Diagnostics.Debug.WriteLine($"FolderDock: update cleanup failed: {exception}");
        }
    }
}
