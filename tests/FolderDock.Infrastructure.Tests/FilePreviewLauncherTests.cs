using FolderDock.BuiltInAdapters;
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
    [InlineData("Peek")]
    [InlineData("QuickLook")]
    public async Task MissingFileIsReportedBeforeContactingTheSelectedViewer(string mode)
    {
        var preview = LoadIntegration();
        preview.Configure(mode);

        var error = await Assert.ThrowsAsync<PreviewException>(() =>
            preview.ShowAsync(Path.Combine(_directory, "removed.txt")));

        Assert.Equal(PreviewFailure.FileMissing, error.Reason);
        Assert.Equal(new PreviewSettings(mode), LoadIntegration().Settings);
    }

    [Fact]
    public void SelectingAndSwitchingViewersUpdatesThePersistedChoice()
    {
        var viewer = CreateFile("Test Viewer.exe");
        var preview = LoadIntegration();

        preview.Configure(PreviewSettings.ExecutableId, viewer);
        Assert.Equal(new PreviewSettings(PreviewSettings.ExecutableId, viewer, "Test Viewer"), LoadIntegration().Settings);
        preview.Configure("QuickLook");
        Assert.Equal(new PreviewSettings("QuickLook"), LoadIntegration().Settings);
        preview.Configure("Peek");
        Assert.Equal(new PreviewSettings("Peek"), LoadIntegration().Settings);
        preview.Configure(PreviewSettings.DisabledId);
        Assert.False(LoadIntegration().IsConfigured);
        Assert.True(File.Exists(viewer));
    }

    [Theory]
    [InlineData("adapter.json")]
    [InlineData("preview.cmd")]
    public void SelectingANonExecutableFileLeavesTheCurrentSelectionUnchanged(string file)
    {
        var preview = LoadIntegration();
        preview.Configure("Peek");

        Assert.Throws<ArgumentException>(() => preview.Configure(PreviewSettings.ExecutableId, CreateFile(file)));

        Assert.Equal(new PreviewSettings("Peek"), preview.Settings);
        Assert.Equal(preview.Settings, LoadIntegration().Settings);
    }

    [Fact]
    public void UnknownModeCannotReplaceTheExistingChoice()
    {
        var preview = LoadIntegration();
        preview.Configure("QuickLook");

        Assert.Throws<ArgumentOutOfRangeException>(() => preview.Configure("UnregisteredViewer"));

        Assert.Equal(new PreviewSettings("QuickLook"), preview.Settings);
        Assert.Equal(preview.Settings, LoadIntegration().Settings);
    }

    [Fact]
    public async Task RemovingTheChosenExecutableAfterSetupReportsTheMissingViewer()
    {
        var viewer = CreateFile("Sample Viewer.exe");
        var target = CreateFile("sample.png");
        var preview = LoadIntegration();
        preview.Configure(PreviewSettings.ExecutableId, viewer);
        File.Delete(viewer);

        var error = await Assert.ThrowsAsync<FileNotFoundException>(() => LoadIntegration().ShowAsync(target));
        Assert.Equal(viewer, error.FileName);
    }

    [Fact]
    public void DirectViewerReceivesTheFullPathAsOneArgumentWithoutAShell()
    {
        var viewer = CreateFile("Sample Viewer.exe");
        var target = CreateFile("годовой отчёт & (copy) 100%.pdf");

        var startInfo = ExecutableAdapter.CreateStartInfo(viewer, target);

        Assert.Equal(viewer, startInfo.FileName);
        Assert.Equal(_directory, startInfo.WorkingDirectory);
        Assert.False(startInfo.UseShellExecute);
        Assert.Equal(new[] { target }, startInfo.ArgumentList);
    }

    [LinuxFact]
    public async Task ConfiguredViewerProcessReceivesExactlyOneUnmodifiedFilePath()
    {
        if (!OperatingSystem.IsLinux()) return;
        var viewer = CreateFile("Sample Viewer.exe", """
            #!/bin/sh
            printf '%s\n%s\n' "$#" "$1" > received.tmp
            mv received.tmp received.txt
            """);
        File.SetUnixFileMode(viewer, UnixFileMode.UserRead | UnixFileMode.UserWrite | UnixFileMode.UserExecute);
        var target = CreateFile("годовой отчёт & (copy) 100%.pdf");
        var preview = LoadIntegration();
        preview.Configure(PreviewSettings.ExecutableId, viewer);

        await LoadIntegration().ShowAsync(target);

        var receipt = Path.Combine(_directory, "received.txt");
        using var timeout = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        while (!File.Exists(receipt)) await Task.Delay(20, timeout.Token);
        Assert.Equal(new[] { "1", target }, File.ReadAllLines(receipt));
    }

    private sealed class LinuxFactAttribute : FactAttribute
    {
        public LinuxFactAttribute()
        {
            if (!OperatingSystem.IsLinux()) Skip = "The argv recorder uses a Linux shebang executable.";
        }
    }

    [Fact]
    public void UnidentifiedViewerHasNoKnownForegroundProcessBeforeFirstLaunch()
    {
        var preview = LoadIntegration();
        Assert.Null(preview.IsViewerProcess(new(PreviewSettings.ExecutableId, Path.Combine(_directory, "Viewer.exe")), Environment.ProcessId));
        Assert.False(preview.IsViewerProcess(new("QuickLook"), Environment.ProcessId));
        Assert.False(preview.IsViewerProcess(new("Peek"), Environment.ProcessId));
    }

    private PreviewIntegration LoadIntegration()
    {
        var launcher = new BuiltInAdapterCatalog().Previews;
        var settings = new SettingsService(new JsonSettingsStore(Path.Combine(_directory, "settings.json"), launcher.AvailableViewers));
        Assert.Null(settings.Load().Error);
        return new PreviewIntegration(settings, launcher);
    }

    private string CreateFile(string name, string content = "")
    {
        var path = Path.Combine(_directory, name);
        File.WriteAllText(path, content);
        return path;
    }

    public void Dispose() => Directory.Delete(_directory, recursive: true);
}
