using System.IO.Pipes;
using System.Runtime.InteropServices;
using System.Runtime.Versioning;
using System.Security.Principal;
using System.Text;
using Microsoft.Win32.SafeHandles;

namespace FolderDock.BuiltInAdapters;

public static class QuickLookAdapter
{
    private const string QuickLookToggle = "QuickLook.App.PipeMessages.Toggle";

    [SupportedOSPlatform("windows")]
    public static async Task ShowAsync(string path, Action<uint> connected)
    {
        using var identity = WindowsIdentity.GetCurrent();
        var sid = identity.User?.Value ?? throw new InvalidOperationException("The current Windows user has no SID.");
        await SendToggleAsync("QuickLook.App.Pipe." + sid, path, connected).ConfigureAwait(false);
    }

    internal static async Task SendToggleAsync(string pipeName, string path, Action<uint>? connected = null)
    {
        using var pipe = new NamedPipeClientStream(".", pipeName, PipeDirection.Out,
            PipeOptions.Asynchronous | PipeOptions.CurrentUserOnly, TokenImpersonationLevel.Anonymous);
        await pipe.ConnectAsync(1000).ConfigureAwait(false);
        if (connected is not null && OperatingSystem.IsWindows() &&
            GetNamedPipeServerProcessId(pipe.SafePipeHandle, out var processId))
            connected(processId);

        var message = Encoding.UTF8.GetBytes($"{QuickLookToggle}|{path}\n");
        using var writeDeadline = new CancellationTokenSource(TimeSpan.FromSeconds(3));
        try
        {
            await pipe.WriteAsync(message, writeDeadline.Token).ConfigureAwait(false);
        }
        catch (OperationCanceledException) when (writeDeadline.IsCancellationRequested)
        {
            throw new TimeoutException("QuickLook connected but did not read the preview request in time.");
        }
    }

    [DllImport("kernel32.dll")]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static extern bool GetNamedPipeServerProcessId(SafePipeHandle pipe, out uint processId);
}
