using System.Diagnostics;
using System.IO.Pipes;
using System.Text.Json;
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

    [Fact]
    public async Task ConfiguredViewerProcessReceivesExactlyOneUnmodifiedFilePath()
    {
        var target = CreateFile("годовой отчёт & (copy) 100%.pdf");
        var preview = ConfigureViewer();

        var receipt = await RunViewerAsync(preview, target);

        Assert.Equal(new[] { target }, receipt.Arguments);
    }

    [Fact]
    public async Task ExitedViewerProcessIsNoLongerRecognized()
    {
        var preview = ConfigureViewer();

        var receipt = await RunViewerAsync(preview, CreateFile("sample.txt"));

        Assert.Null(preview.IsViewerProcess(preview.Settings, receipt.ProcessId));
    }

    [Fact]
    public void RecognizesAnAlreadyRunningViewerByItsExecutable()
    {
        var viewer = new InstalledApplicationPreview();
        var settings = new PreviewSettings(PreviewSettings.ExecutableId, Environment.ProcessPath);

        Assert.True(viewer.IsViewerProcess(settings, Environment.ProcessId));
    }

    [Fact]
    public void UnidentifiedViewerHasNoKnownForegroundProcessBeforeFirstLaunch()
    {
        var preview = LoadIntegration();
        Assert.Null(preview.IsViewerProcess(new(PreviewSettings.ExecutableId, Path.Combine(_directory, "Viewer.exe")), Environment.ProcessId));
        Assert.False(preview.IsViewerProcess(new("QuickLook"), Environment.ProcessId));
    }

    private sealed record ViewerReceipt(int ProcessId, string[] Arguments);

    private PreviewIntegration ConfigureViewer()
    {
        var viewer = Path.Combine(AppContext.BaseDirectory, "Sample Viewer.exe");
        LoadIntegration().Configure(PreviewSettings.ExecutableId, viewer);
        return LoadIntegration();
    }

    private async Task<ViewerReceipt> RunViewerAsync(PreviewIntegration preview, string target)
    {
        // Each test has a unique target directory. Its name identifies the pipe
        // without adding a test-only argument to the viewer's command line.
        using var pipe = new NamedPipeServerStream(Path.GetFileName(_directory), PipeDirection.InOut,
            1, PipeTransmissionMode.Byte, PipeOptions.Asynchronous | PipeOptions.CurrentUserOnly);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(15));
        await preview.ShowAsync(target).WaitAsync(deadline.Token);
        await pipe.WaitForConnectionAsync(deadline.Token);

        using var reader = new StreamReader(pipe);
        var message = await reader.ReadLineAsync(deadline.Token);
        Assert.NotNull(message);
        var receipt = JsonSerializer.Deserialize<ViewerReceipt>(message);
        Assert.NotNull(receipt);

        // Open the process handle before the acknowledgement lets the viewer exit.
        // Looking it up by ID alone cannot guarantee that ExitCode will be available.
        using var process = Process.GetProcessById(receipt.ProcessId);
        _ = process.SafeHandle;
        Assert.True(preview.IsViewerProcess(preview.Settings, receipt.ProcessId));
        await pipe.WriteAsync(new byte[] { 1 }, deadline.Token);
        await process.WaitForExitAsync(deadline.Token);
        Assert.Equal(0, process.ExitCode);
        return receipt;
    }

    private PreviewIntegration LoadIntegration()
    {
        var launcher = new BuiltInPreviewCatalog();
        var settings = new SettingsService(new JsonSettingsStore(Path.Combine(_directory, "settings.json"), launcher.AvailableViewers));
        Assert.Null(settings.Load().Error);
        return new PreviewIntegration(settings, launcher);
    }

    private string CreateFile(string name)
    {
        var path = Path.Combine(_directory, name);
        File.WriteAllText(path, string.Empty);
        return path;
    }

    public void Dispose() => Directory.Delete(_directory, recursive: true);
}
