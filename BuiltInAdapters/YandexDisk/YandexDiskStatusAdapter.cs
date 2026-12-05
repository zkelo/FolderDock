using System;
using System.Collections.Generic;
using System.IO;
using System.Security;
using System.Threading;
using FolderDock.Core;

namespace FolderDock.BuiltInAdapters;

internal readonly record struct CloudRootRegistration(long FileId, string ProviderName);
internal readonly record struct CloudFileMetadata(uint Attributes, uint PlaceholderState, uint? TransferStatus, uint? OfflineAvailability);

internal sealed class YandexDiskStatusAdapter : IFileStatusAdapter
{
    private static readonly TimeSpan RegistrationLifetime = TimeSpan.FromSeconds(10);
    private readonly Func<string, CloudRootRegistration?> _readRegistration;
    private readonly Func<string, CloudFileMetadata?> _readMetadata;
    private readonly TimeProvider _clock;
    private readonly Func<string, string?>? _readProviderId;
    private readonly object _gate = new();
    private string? _cachedFolder;
    private CloudRootRegistration? _cachedRoot;
    private long _checkedAt;

    public YandexDiskStatusAdapter() : this(WindowsCloudFiles.ReadRegistration, WindowsCloudFiles.ReadMetadata,
        readProviderId: WindowsCloudFiles.ReadProviderId) { }

    internal YandexDiskStatusAdapter(Func<string, CloudRootRegistration?> readRegistration,
        Func<string, CloudFileMetadata?> readMetadata, TimeProvider? clock = null,
        Func<string, string?>? readProviderId = null)
    {
        _readRegistration = readRegistration;
        _readMetadata = readMetadata;
        _clock = clock ?? TimeProvider.System;
        _readProviderId = readProviderId;
    }

    public string Name => "Yandex Disk";

    public bool SupportsFolder(string pinnedFolder, CancellationToken cancellationToken)
    {
        cancellationToken.ThrowIfCancellationRequested();
        return Normalize(pinnedFolder) is { } folder && FindRoot(folder, cancellationToken) is not null;
    }

    public IReadOnlyDictionary<string, FileSyncStatus> ReadStatuses(string pinnedFolder,
        IReadOnlyList<string> paths, CancellationToken cancellationToken)
    {
        var statuses = new Dictionary<string, FileSyncStatus>(StringComparer.OrdinalIgnoreCase);
        cancellationToken.ThrowIfCancellationRequested();
        if (Normalize(pinnedFolder) is not { } folder || FindRoot(folder, cancellationToken) is not { } root)
            return statuses;

        foreach (var original in paths)
        {
            cancellationToken.ThrowIfCancellationRequested();
            if (Normalize(original) is not { } path || !IsDescendant(folder, path) || statuses.ContainsKey(original))
                continue;
            try
            {
                // A junction can lead from a visible search result into another
                // provider's root. Verify ownership before requesting its properties.
                if (_readRegistration(path) is not { } owner || owner.FileId != root.FileId ||
                    !string.Equals(owner.ProviderName, root.ProviderName, StringComparison.OrdinalIgnoreCase))
                    continue;
                cancellationToken.ThrowIfCancellationRequested();
                if (_readMetadata(path) is { } metadata && YandexDiskFileStatus.From(metadata) is { } status)
                    statuses[original] = status;
            }
            catch (Exception ex) when (IsReadFailure(ex))
            {
                // A file can disappear or deny metadata access while the folder is open.
            }
        }
        cancellationToken.ThrowIfCancellationRequested();
        return statuses;
    }

    private CloudRootRegistration? FindRoot(string folder, CancellationToken cancellationToken)
    {
        lock (_gate)
        {
            var now = _clock.GetTimestamp();
            if (string.Equals(folder, _cachedFolder, StringComparison.OrdinalIgnoreCase) &&
                _clock.GetElapsedTime(_checkedAt, now) < RegistrationLifetime)
                return _cachedRoot;
            CloudRootRegistration? result = null;
            try
            {
                if (_readRegistration(folder) is { } root &&
                    (IsYandexDisk(root.ProviderName) || IsYandexDisk(_readProviderId?.Invoke(folder))))
                    result = root;
            }
            catch (Exception ex) when (IsReadFailure(ex)) { }
            cancellationToken.ThrowIfCancellationRequested();
            _cachedFolder = folder;
            _cachedRoot = result;
            _checkedAt = now;
            return result;
        }
    }

    private static bool IsReadFailure(Exception error) => error is IOException or UnauthorizedAccessException or
        SecurityException or EntryPointNotFoundException or DllNotFoundException;

    private static bool IsYandexDisk(string? name)
    {
        if (string.IsNullOrWhiteSpace(name)) return false;
        name = name.Replace('\u00a0', ' ').Trim();
        return string.Equals(name, "Yandex Disk", StringComparison.OrdinalIgnoreCase) ||
        string.Equals(name, "Yandex.Disk", StringComparison.OrdinalIgnoreCase) ||
        string.Equals(name, "YandexDisk", StringComparison.OrdinalIgnoreCase) ||
        string.Equals(name, "Яндекс Диск", StringComparison.OrdinalIgnoreCase) ||
        string.Equals(name, "Яндекс.Диск", StringComparison.OrdinalIgnoreCase) ||
        string.Equals(name, "ЯндексДиск", StringComparison.OrdinalIgnoreCase);
    }

    private static string? Normalize(string value)
    {
        try
        {
            return !string.IsNullOrWhiteSpace(value) && Path.IsPathFullyQualified(value)
                ? Path.TrimEndingDirectorySeparator(Path.GetFullPath(value)) : null;
        }
        catch (Exception ex) when (ex is ArgumentException or IOException or NotSupportedException)
        {
            return null;
        }
    }

    private static bool IsDescendant(string folder, string path)
    {
        var relative = Path.GetRelativePath(folder, path);
        return relative != "." && relative != ".." && !Path.IsPathRooted(relative) &&
            !relative.StartsWith(".." + Path.DirectorySeparatorChar, StringComparison.Ordinal);
    }
}
