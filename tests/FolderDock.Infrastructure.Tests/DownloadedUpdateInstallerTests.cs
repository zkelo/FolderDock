using System.Net;
using System.Security.Cryptography;
using System.Text;
using FolderDock.Core;
using FolderDock.Infrastructure;
using Xunit;

namespace FolderDock.Infrastructure.Tests;

public sealed class DownloadedUpdateInstallerTests : IDisposable
{
    private readonly string _directory = Path.Combine(Path.GetTempPath(),
        "FolderDock-installer-tests-" + Guid.NewGuid().ToString("N"));
    private const string Name = "FolderDock-Setup-2.0.0-x64.exe";
    private const string Download = "https://github.com/zkelo/FolderDock/releases/download/v2.0.0/" + Name;
    private static readonly string Payload = new string('a', 100000) + "complete installer";
    private static readonly ReleaseAsset Installer = new(Name, Download,
        "sha256:" + Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(Payload))).ToLowerInvariant());

    [Fact]
    public async Task LaunchesOnlyAfterCompleteDownloadAndClosesFile()
    {
        using var http = new HttpClient(new StubHandler((_, _) => Response(Payload)));
        var launcher = new RecordingLauncher(path =>
        {
            using var file = File.Open(path, FileMode.Open, FileAccess.ReadWrite, FileShare.None);
            using var reader = new StreamReader(file);
            Assert.Equal(Payload, reader.ReadToEnd());
        });

        await new DownloadedUpdateInstaller(http, launcher, _directory).InstallAsync(Installer);

        Assert.NotNull(launcher.Path);
        Assert.Equal(Installer.Name, Path.GetFileName(launcher.Path));
        Assert.True(File.Exists(launcher.Path));
    }

    [Fact]
    public async Task SeparateAttemptsUseDifferentFiles()
    {
        using var http = new HttpClient(new StubHandler((_, _) => Response(Payload)));
        var launcher = new RecordingLauncher();
        var updater = new DownloadedUpdateInstaller(http, launcher, _directory);

        await updater.InstallAsync(Installer);
        var first = launcher.Path;
        await updater.InstallAsync(Installer);

        Assert.NotEqual(first, launcher.Path);
        Assert.True(File.Exists(first));
    }

    [Fact]
    public async Task FailedDownloadNeverLaunchesAndRemovesAttempt()
    {
        using var http = new HttpClient(new StubHandler((_, _) =>
            new HttpResponseMessage(HttpStatusCode.NotFound)));
        var launcher = new RecordingLauncher();

        await Assert.ThrowsAsync<HttpRequestException>(() =>
            new DownloadedUpdateInstaller(http, launcher, _directory).InstallAsync(Installer));

        Assert.Null(launcher.Path);
        Assert.Empty(Directory.EnumerateFileSystemEntries(_directory));
    }

    [Fact]
    public async Task MismatchedDigestRemovesTheDownloadWithoutLaunching()
    {
        using var http = new HttpClient(new StubHandler((_, _) => Response(Payload + "!")));
        var launcher = new RecordingLauncher();

        await Assert.ThrowsAsync<InvalidDataException>(() =>
            new DownloadedUpdateInstaller(http, launcher, _directory).InstallAsync(Installer));

        Assert.Null(launcher.Path);
        Assert.Empty(Directory.EnumerateFileSystemEntries(_directory));
    }

    [Fact]
    public async Task StalledResponseBodyTimesOutAndReleasesTheDownloadDirectory()
    {
        using var body = new StalledStream();
        using var http = new HttpClient(new StubHandler((_, _) =>
            new HttpResponseMessage(HttpStatusCode.OK) { Content = new StreamContent(body) }))
        {
            Timeout = TimeSpan.FromSeconds(1)
        };
        var launcher = new RecordingLauncher();

        var download = new DownloadedUpdateInstaller(http, launcher, _directory).InstallAsync(Installer);
        await Assert.ThrowsAnyAsync<OperationCanceledException>(() => download.WaitAsync(TimeSpan.FromSeconds(10)));

        Assert.True(body.ReadStarted);
        Assert.Null(launcher.Path);
        Assert.Empty(Directory.EnumerateFileSystemEntries(_directory));
    }

    [Fact]
    public async Task FailedLaunchRemovesDownloadedFile()
    {
        using var http = new HttpClient(new StubHandler((_, _) => Response(Payload)));
        var launcher = new RecordingLauncher(_ => throw new InvalidOperationException("Launch rejected"));

        await Assert.ThrowsAsync<InvalidOperationException>(() =>
            new DownloadedUpdateInstaller(http, launcher, _directory).InstallAsync(Installer));

        Assert.Empty(Directory.EnumerateFileSystemEntries(_directory));
    }

    [Fact]
    public async Task CancellationDuringDownloadNeverLaunches()
    {
        using var cancellation = new CancellationTokenSource();
        using var http = new HttpClient(new StubHandler((_, token) =>
        {
            cancellation.Cancel();
            token.ThrowIfCancellationRequested();
            return Response(Payload);
        }));
        var launcher = new RecordingLauncher();

        await Assert.ThrowsAnyAsync<OperationCanceledException>(() =>
            new DownloadedUpdateInstaller(http, launcher, _directory)
                .InstallAsync(Installer, cancellation.Token));

        Assert.Null(launcher.Path);
        Assert.Empty(Directory.EnumerateFileSystemEntries(_directory));
    }

    [Theory]
    [InlineData("../setup.exe", "https://example.test/setup.exe")]
    [InlineData("folder\\setup.exe", "https://example.test/setup.exe")]
    [InlineData("C:setup.exe", "https://example.test/setup.exe")]
    [InlineData("setup.exe", "file:///tmp/setup.exe")]
    [InlineData("setup.exe", "http://example.test/setup.exe")]
    [InlineData(Name, "https://example.test/" + Name)]
    [InlineData(Name, "https://github.com/another/FolderDock/releases/download/v2.0.0/" + Name)]
    [InlineData(Name, "https://github.com/zkelo/FolderDock/releases/download/v1.0.0/" + Name)]
    [InlineData(Name, Download + ".exe")]
    [InlineData(Name, Download + "?redirect=yes")]
    public Task RejectsInvalidAssetBeforeFilesystemOrNetworkWork(string name, string url) =>
        AssertRejectedBeforeDownload(new ReleaseAsset(name, url, Installer.Digest));

    [Theory]
    [InlineData("vv2.0.0", Name)]
    [InlineData("v2.0.0/private", Name)]
    [InlineData("v2.0.0", "FolderDock-Setup-2.0.0-x86.exe")]
    [InlineData("v2.0.0", "FolderDock-Setup-2.0.0-x64.exe.bak")]
    [InlineData("v2.0.0", "../" + Name)]
    [InlineData("v02.0.0", "FolderDock-Setup-02.0.0-x64.exe")]
    public Task MatchingUrlAloneCannotAuthorizeAnInvalidInstaller(string tag, string name)
    {
        var url = $"https://github.com/zkelo/FolderDock/releases/download/{tag}/{name}";
        return AssertRejectedBeforeDownload(new ReleaseAsset(name, url, Installer.Digest));
    }

    [Theory]
    [InlineData(null)]
    [InlineData("")]
    [InlineData("sha256:0123")]
    [InlineData("sha256:zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz")]
    [InlineData("sha512:ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad")]
    public Task RejectsInvalidDigestBeforeFilesystemOrNetworkWork(string? digest) =>
        AssertRejectedBeforeDownload(Installer with { Digest = digest });

    private async Task AssertRejectedBeforeDownload(ReleaseAsset asset)
    {
        using var http = new HttpClient(new StubHandler((_, _) => throw new Exception("Unexpected request")));
        var launcher = new RecordingLauncher();

        await Assert.ThrowsAsync<ArgumentException>(() =>
            new DownloadedUpdateInstaller(http, launcher, _directory)
                .InstallAsync(asset));

        Assert.False(Directory.Exists(_directory));
        Assert.Null(launcher.Path);
    }

    private static HttpResponseMessage Response(string content) => new(HttpStatusCode.OK)
    {
        Content = new StringContent(content)
    };

    public void Dispose()
    {
        if (Directory.Exists(_directory)) Directory.Delete(_directory, recursive: true);
    }

    private sealed class StalledStream : MemoryStream
    {
        public bool ReadStarted { get; private set; }

        public override async ValueTask<int> ReadAsync(Memory<byte> buffer,
            CancellationToken cancellationToken = default)
        {
            ReadStarted = true;
            await Task.Delay(Timeout.Infinite, cancellationToken);
            return 0;
        }
    }

    private sealed class RecordingLauncher(Action<string>? launch = null) : IInstallerLauncher
    {
        public string? Path { get; private set; }

        public Task LaunchAsync(string installerPath)
        {
            Path = installerPath;
            launch?.Invoke(installerPath);
            return Task.CompletedTask;
        }
    }

    private sealed class StubHandler(Func<HttpRequestMessage, CancellationToken, HttpResponseMessage> respond)
        : HttpMessageHandler
    {
        protected override Task<HttpResponseMessage> SendAsync(HttpRequestMessage request,
            CancellationToken cancellationToken) => Task.FromResult(respond(request, cancellationToken));
    }
}
