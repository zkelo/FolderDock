using System.IO.Pipes;
using System.Text;
using FolderDock.BuiltInAdapters;
using FolderDock.Core;
using Xunit;

namespace FolderDock.Infrastructure.Tests;

public sealed class BuiltInPreviewAdaptersTests
{
    [Fact]
    public void OffersOnlyCompiledNamedViewersAndLeavesTheProgramPickerSeparate()
    {
        var catalog = new BuiltInAdapterCatalog();
        var viewers = catalog.Previews.AvailableViewers;
        Assert.Contains(new PreviewViewer(PreviewMode.QuickLook, "QuickLook"), viewers);
        Assert.Contains(new PreviewViewer(PreviewMode.Peek, "PowerToys Peek"), viewers);
        Assert.DoesNotContain(viewers, viewer => viewer.Mode is PreviewMode.Disabled or PreviewMode.Executable);
        Assert.Equal(viewers.Count, viewers.Select(viewer => viewer.Mode).Distinct().Count());
        Assert.Contains(catalog.FileStatusAdapters, adapter => adapter is YandexDiskStatusAdapter);
        Assert.DoesNotContain(viewers, viewer => viewer.Name == "Yandex Disk");
    }

    [WindowsPipeFact]
    public async Task QuickLookReceivesOneToggleWithTheOriginalPath()
    {
        var pipeName = "FolderDock-QuickLook-Test-" + Guid.NewGuid().ToString("N");
        using var server = new NamedPipeServerStream(pipeName, PipeDirection.In, 1, PipeTransmissionMode.Byte,
            PipeOptions.Asynchronous);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(15));
        const string path = @"C:\Моя папка\Фото & планы.pdf";

        // QuickLook reads as soon as the connection is accepted. A Windows pipe
        // with no input buffer can keep the client's write pending until that read.
        var received = ReadMessageAsync(server, deadline.Token);
        uint serverProcessId = 0;
        var sent = QuickLookAdapter.SendToggleAsync(pipeName, path, pid => serverProcessId = pid);
        await Task.WhenAll(sent, received).WaitAsync(deadline.Token);

        Assert.Equal((uint)Environment.ProcessId, serverProcessId);
        Assert.Equal($"QuickLook.App.PipeMessages.Toggle|{path}", await received);
    }

    private static async Task<string?> ReadMessageAsync(NamedPipeServerStream server, CancellationToken token)
    {
        await server.WaitForConnectionAsync(token);
        using var reader = new StreamReader(server, Encoding.UTF8, detectEncodingFromByteOrderMarks: false);
        var message = await reader.ReadLineAsync(token);
        Assert.Null(await reader.ReadLineAsync(token));
        return message;
    }

    [WindowsPipeFact]
    public async Task ReportsWhenQuickLookIsNotListening()
    {
        var pipeName = "FolderDock-QuickLook-Test-" + Guid.NewGuid().ToString("N");
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(5));
        await Assert.ThrowsAsync<TimeoutException>(() =>
            QuickLookAdapter.SendToggleAsync(pipeName, "picture.png")
                .WaitAsync(deadline.Token));
    }

    [Fact]
    public void ReadsCustomPowerToysInstallFolderFromTheRegisteredExecutable()
    {
        var folder = Path.Combine(Path.GetTempPath(), "Custom PowerToys");
        var executable = Path.Combine(folder, "PowerToys.exe");
        var command = $"\"{executable}\" \"%1\"";
        Assert.Equal(folder, PeekAdapter.GetRegisteredPowerToysFolder(command));
    }

    [Theory]
    [InlineData(null)]
    [InlineData("PowerToys.exe \"%1\"")]
    [InlineData("\"PowerToys.exe\" \"%1\"")]
    [InlineData("\"/unrelated/app.exe\" \"%1\"")]
    public void IgnoresUnrelatedAndRelativeCommandPaths(string? command)
    {
        Assert.Null(PeekAdapter.GetRegisteredPowerToysFolder(command));
    }

    private sealed class WindowsPipeFactAttribute : FactAttribute
    {
        public WindowsPipeFactAttribute()
        {
            if (!OperatingSystem.IsWindows()) Skip = "QuickLook uses a Windows named pipe.";
        }
    }
}
