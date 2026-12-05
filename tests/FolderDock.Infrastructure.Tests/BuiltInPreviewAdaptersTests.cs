using System.IO.Pipes;
using System.Text;
using FolderDock.Infrastructure;
using Xunit;

namespace FolderDock.Infrastructure.Tests;

public sealed class BuiltInPreviewAdaptersTests
{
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
        var sent = BuiltInPreviewAdapters.SendQuickLookToggleAsync(pipeName, path, pid => serverProcessId = pid);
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
            BuiltInPreviewAdapters.SendQuickLookToggleAsync(pipeName, "picture.png")
                .WaitAsync(deadline.Token));
    }

    [Fact]
    public void ReadsCustomPowerToysInstallFolderFromTheRegisteredExecutable()
    {
        var folder = Path.Combine(Path.GetTempPath(), "Custom PowerToys");
        var executable = Path.Combine(folder, "PowerToys.exe");
        var command = $"\"{executable}\" \"%1\"";
        Assert.Equal(folder, BuiltInPreviewAdapters.GetRegisteredPowerToysFolder(command));
    }

    [Theory]
    [InlineData(null)]
    [InlineData("PowerToys.exe \"%1\"")]
    [InlineData("\"PowerToys.exe\" \"%1\"")]
    [InlineData("\"/unrelated/app.exe\" \"%1\"")]
    public void IgnoresUnrelatedAndRelativeCommandPaths(string? command)
    {
        Assert.Null(BuiltInPreviewAdapters.GetRegisteredPowerToysFolder(command));
    }

    private sealed class WindowsPipeFactAttribute : FactAttribute
    {
        public WindowsPipeFactAttribute()
        {
            if (!OperatingSystem.IsWindows()) Skip = "QuickLook uses a Windows named pipe.";
        }
    }
}
