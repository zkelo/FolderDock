using System;
using System.IO;
using System.Security;
using System.Threading.Channels;
using System.Threading.Tasks;

namespace FolderDock;

internal static class PopupDiagnostics
{
    private static readonly ChannelWriter<string>? Pending = StartWriter();

    internal static bool IsEnabled => Pending is not null;

    internal static void Write(nint hwnd, string stage, string details)
    {
        Pending?.TryWrite($"{DateTime.UtcNow:O} pid={Environment.ProcessId} " +
            $"hwnd=0x{hwnd:X} {stage} {details}{Environment.NewLine}");
    }

    private static ChannelWriter<string>? StartWriter()
    {
        var path = Environment.GetEnvironmentVariable("FOLDERDOCK_POPUP_LOG");
        if (string.IsNullOrEmpty(path) || !Path.IsPathFullyQualified(path))
            return null;

        // Keep a stalled path from creating an unbounded backlog or running I/O inline.
        var lines = Channel.CreateBounded<string>(new BoundedChannelOptions(256)
        {
            SingleReader = true,
            FullMode = BoundedChannelFullMode.DropOldest,
            AllowSynchronousContinuations = false
        });
        _ = Task.Run(() => WriteLinesAsync(path, lines.Reader));
        return lines.Writer;
    }

    private static async Task WriteLinesAsync(string path, ChannelReader<string> lines)
    {
        await foreach (var line in lines.ReadAllAsync().ConfigureAwait(false))
        {
            try
            {
                await File.AppendAllTextAsync(path, line).ConfigureAwait(false);
            }
            catch (Exception exception) when (exception is IOException or UnauthorizedAccessException
                                               or ArgumentException or NotSupportedException or SecurityException)
            {
                // A diagnostic file must not interfere with popup behavior.
            }
        }
    }
}
