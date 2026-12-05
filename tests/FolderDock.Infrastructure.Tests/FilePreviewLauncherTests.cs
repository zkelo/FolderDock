using FolderDock.Core;
using FolderDock.Infrastructure;
using Xunit;

namespace FolderDock.Infrastructure.Tests;

public sealed class FilePreviewLauncherTests : IDisposable
{
    private readonly string _directory = Directory.CreateTempSubdirectory("FolderDock-launcher-").FullName;

    [Fact]
    public async Task DisabledPreviewIsReportedBeforeLookingForTheFile()
    {
        var preview = LoadIntegration();

        Assert.False(preview.IsConfigured);
        var error = await Assert.ThrowsAsync<PreviewException>(() => preview.ShowAsync("missing file.pdf"));
        Assert.Equal(PreviewFailure.NotConfigured, error.Reason);
    }

    [Theory]
    [InlineData(PreviewMode.Peek)]
    [InlineData(PreviewMode.QuickLook)]
    public async Task MissingFileIsReportedBeforeContactingTheSelectedViewer(PreviewMode mode)
    {
        var preview = LoadIntegration();
        preview.Configure(mode);

        var error = await Assert.ThrowsAsync<PreviewException>(() =>
            preview.ShowAsync(Path.Combine(_directory, "removed.txt")));

        Assert.Equal(PreviewFailure.FileMissing, error.Reason);
        Assert.Equal(new PreviewSettings(mode), LoadIntegration().Settings);
    }

    [Fact]
    public void InvalidManifestLeavesTheActiveAndSavedViewerUnchanged()
    {
        var preview = LoadIntegration();
        preview.Configure(PreviewMode.Peek);
        var manifest = CreateFile("plugin.json", "{}");

        Assert.Throws<FormatException>(() => preview.Configure(PreviewMode.Manifest, manifest));
        Assert.Equal(new PreviewSettings(PreviewMode.Peek), preview.Settings);
        Assert.Equal(preview.Settings, LoadIntegration().Settings);
    }

    [Theory]
    [InlineData(PreviewMode.Executable, "Sample Viewer")]
    [InlineData(PreviewMode.Manifest, "Photo inspector")]
    public async Task RestoredCustomViewerUsesItsConfiguredPathOnEveryPreview(PreviewMode mode, string name)
    {
        var executable = CreateFile("Sample Viewer.exe");
        var configuration = mode == PreviewMode.Executable ? executable : CreateFile("plugin.json",
            """{"version":1,"name":"Photo inspector","program":"Sample Viewer.exe"}""");
        var target = CreateFile("снимок & copy.jpg");
        var preview = LoadIntegration();
        preview.Configure(mode, configuration);

        var restarted = LoadIntegration();
        Assert.True(restarted.IsConfigured);
        Assert.Equal(new PreviewSettings(mode, configuration, name), restarted.Settings);

        File.Delete(configuration);
        var error = await Assert.ThrowsAsync<FileNotFoundException>(() => restarted.ShowAsync(target));
        Assert.Equal(configuration, error.FileName);
    }

    [Fact]
    public void RecognizesTheConfiguredExecutableAndLeavesForwardingAdaptersUnidentified()
    {
        var preview = LoadIntegration();
        var selected = new PreviewSettings(PreviewMode.Executable, Environment.ProcessPath!);
        Assert.True(preview.IsViewerProcess(selected, Environment.ProcessId));
        Assert.Null(preview.IsViewerProcess(selected with { Path = Path.Combine(_directory, "other.exe") }, Environment.ProcessId));
        Assert.Null(preview.IsViewerProcess(new(PreviewMode.Manifest), Environment.ProcessId));
        Assert.False(preview.IsViewerProcess(new(PreviewMode.QuickLook), Environment.ProcessId));
        Assert.False(preview.IsViewerProcess(new(PreviewMode.Peek), Environment.ProcessId));
    }

    private PreviewIntegration LoadIntegration()
    {
        var settings = new SettingsService(new JsonSettingsStore(Path.Combine(_directory, "settings.json")));
        Assert.Null(settings.Load().Error);
        return new PreviewIntegration(settings, new FilePreviewLauncher());
    }

    private string CreateFile(string name, string content = "")
    {
        var path = Path.Combine(_directory, name);
        File.WriteAllText(path, content);
        return path;
    }

    public void Dispose() => Directory.Delete(_directory, recursive: true);
}
