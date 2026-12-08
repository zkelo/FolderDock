using FolderDock.BuiltInPlugins;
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

    [Fact]
    public async Task MissingFileIsReportedBeforeContactingQuickLook()
    {
        var preview = LoadIntegration();
        preview.Configure("QuickLook");

        var error = await Assert.ThrowsAsync<PreviewException>(() =>
            preview.ShowAsync(Path.Combine(_directory, "removed.txt")));

        Assert.Equal(PreviewFailure.FileMissing, error.Reason);
        Assert.Equal(new PreviewSettings("QuickLook"), LoadIntegration().Settings);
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
        preview.Configure(PreviewSettings.DisabledId);
        Assert.False(LoadIntegration().IsConfigured);
        Assert.True(File.Exists(viewer));
    }

    [Theory]
    [InlineData("viewer.json")]
    [InlineData("preview.cmd")]
    public void SelectingANonExecutableFileLeavesTheCurrentSelectionUnchanged(string file)
    {
        var preview = LoadIntegration();
        preview.Configure("QuickLook");

        Assert.Throws<ArgumentException>(() => preview.Configure(PreviewSettings.ExecutableId, CreateFile(file)));

        Assert.Equal(new PreviewSettings("QuickLook"), preview.Settings);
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

        var startInfo = InstalledApplicationPreview.CreateStartInfo(viewer, target);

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

    [LinuxFact]
    public async Task ExitedViewerProcessIsNoLongerRecognized()
    {
        if (!OperatingSystem.IsLinux()) return;
        var viewer = CreateFile("Short-lived viewer.exe", """
            #!/bin/sh
            echo $$ > pid.tmp
            mv pid.tmp pid.txt
            """);
        File.SetUnixFileMode(viewer, UnixFileMode.UserRead | UnixFileMode.UserWrite | UnixFileMode.UserExecute);
        var target = CreateFile("sample.txt");
        var preview = LoadIntegration();
        preview.Configure(PreviewSettings.ExecutableId, viewer);

        await preview.ShowAsync(target);

        using var timeout = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        var receipt = Path.Combine(_directory, "pid.txt");
        while (!File.Exists(receipt)) await Task.Delay(20, timeout.Token);
        var pid = int.Parse(File.ReadAllText(receipt));
        while (Directory.Exists($"/proc/{pid}")) await Task.Delay(20, timeout.Token);
        Assert.Null(preview.IsViewerProcess(preview.Settings, pid));
    }

    [Fact]
    public void RecognizesAnAlreadyRunningViewerByItsExecutable()
    {
        var viewer = new InstalledApplicationPreview();
        var settings = new PreviewSettings(PreviewSettings.ExecutableId, Environment.ProcessPath);

        Assert.True(viewer.IsViewerProcess(settings, Environment.ProcessId));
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
    }

    private PreviewIntegration LoadIntegration()
    {
        var launcher = new BuiltInPreviewCatalog();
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
