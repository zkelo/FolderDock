using System;
using System.IO;
using System.IO.Pipes;
using System.Runtime.InteropServices;
using System.Security.Principal;
using System.Text;
using System.Threading;
using System.Threading.Tasks;
using FolderDock.Core;
using FolderDock.Infrastructure;
using Microsoft.Win32.SafeHandles;

namespace FolderDock.BuiltInPlugins;

internal sealed class QuickLookPlugin : IBuiltInPreviewPlugin
{
    private const string QuickLookToggle = "QuickLook.App.PipeMessages.Toggle";
    private volatile ProcessIdentity? _server;

    public string Id => "QuickLook";
    public bool TogglesOnRepeat => true;
    public string Name => "QuickLook";
    public bool? IsViewerProcess(PreviewSettings settings, int processId) => _server?.Matches(processId) == true;

    public Task ShowAsync(PreviewSettings settings, string file)
    {
        if (!OperatingSystem.IsWindows()) throw new PlatformNotSupportedException();
        using var identity = WindowsIdentity.GetCurrent();
        var sid = identity.User?.Value ?? throw new InvalidOperationException("The current Windows user has no SID.");
        return SendToggleAsync("QuickLook.App.Pipe." + sid, file);
    }

    internal async Task SendToggleAsync(string pipeName, string path)
    {
        try
        {
            using var pipe = new NamedPipeClientStream(".", pipeName, PipeDirection.Out,
                PipeOptions.Asynchronous | PipeOptions.CurrentUserOnly, TokenImpersonationLevel.Anonymous);
            await pipe.ConnectAsync(1000).ConfigureAwait(false);
            _server = GetNamedPipeServerProcessId(pipe.SafePipeHandle, out var processId)
                ? ProcessIdentity.Capture((int)processId) : null;
            await WriteToggleAsync(pipe, path).ConfigureAwait(false);
        }
        catch (Exception ex) when (ex is IOException or TimeoutException or UnauthorizedAccessException)
        {
            throw new ViewerUnavailableException(Name, ex);
        }
    }

    private static async Task WriteToggleAsync(Stream pipe, string path)
    {
        var message = Encoding.UTF8.GetBytes($"{QuickLookToggle}|{path}\n");
        using var writeDeadline = new CancellationTokenSource(TimeSpan.FromSeconds(3));
        try
        {
            await pipe.WriteAsync(message, writeDeadline.Token).ConfigureAwait(false);
        }
        catch (OperationCanceledException ex) when (writeDeadline.IsCancellationRequested)
        {
            throw new TimeoutException("QuickLook connected but did not read the preview request in time.", ex);
        }
    }

    [DllImport("kernel32.dll")]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static extern bool GetNamedPipeServerProcessId(SafePipeHandle pipe, out uint processId);
}
