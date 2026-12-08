using System.IO.Pipes;
using System.Text;
using FolderDock.BuiltInPlugins;
using FolderDock.Core;
using Xunit;

namespace FolderDock.Infrastructure.Tests;

public sealed class BuiltInPreviewPluginsTests
{
    [Fact]
    public void OffersQuickLookAsTheOnlyBuiltInViewer()
    {
        var viewer = Assert.Single(new BuiltInPreviewCatalog().AvailableViewers);
        Assert.Equal(new PreviewViewer("QuickLook", "QuickLook"), viewer);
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
        var plugin = new QuickLookPlugin();
        var sent = plugin.SendToggleAsync(pipeName, path);
        await Task.WhenAll(sent, received).WaitAsync(deadline.Token);

        Assert.True(plugin.IsViewerProcess(new PreviewSettings(plugin.Id), Environment.ProcessId));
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
        var plugin = new QuickLookPlugin();
        var error = await Assert.ThrowsAsync<ViewerUnavailableException>(() =>
            plugin.SendToggleAsync(pipeName, "picture.png").WaitAsync(deadline.Token));
        Assert.Equal(plugin.Name, error.ViewerName);
        Assert.IsType<TimeoutException>(error.InnerException);
    }

    private sealed class WindowsPipeFactAttribute : FactAttribute
    {
        public WindowsPipeFactAttribute()
        {
            if (!OperatingSystem.IsWindows()) Skip = "QuickLook uses a Windows named pipe.";
        }
    }
}
