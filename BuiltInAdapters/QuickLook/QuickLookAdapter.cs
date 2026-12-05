using System.IO.Pipes;
using System.IO;
using System.Runtime.InteropServices;
using System.Runtime.Versioning;
using System.Security.Principal;
using System.Text;
using System.Threading.Tasks;
using System.Threading;
using System;
using FolderDock.Core;
using Microsoft.Win32.SafeHandles;

namespace FolderDock.BuiltInAdapters;

internal sealed class QuickLookAdapter : IBuiltInPreviewAdapter
{
    private const string QuickLookToggle = "QuickLook.App.PipeMessages.Toggle";

    private volatile uint _serverProcessId;

    public string Id => "QuickLook";
    public bool TogglesOnRepeat => true;
    public string Name => "QuickLook";
    public bool? IsViewerProcess(PreviewSettings settings, int processId) =>
        processId > 0 && (uint)processId == _serverProcessId;

    public async Task ShowAsync(PreviewSettings settings, string file)
    {
        if (!OperatingSystem.IsWindows()) throw new PlatformNotSupportedException();
        try
        {
            await SendToCurrentUserAsync(file, pid => _serverProcessId = pid).ConfigureAwait(false);
        }
        catch (Exception ex) when (ex is IOException or TimeoutException or UnauthorizedAccessException)
        {
            throw new PreviewException(PreviewFailure.QuickLookUnavailable, ex);
        }
    }

    [SupportedOSPlatform("windows")]
    private static async Task SendToCurrentUserAsync(string path, Action<uint> connected)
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
