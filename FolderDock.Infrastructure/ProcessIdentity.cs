using System.ComponentModel;
using System.Diagnostics;

namespace FolderDock.Infrastructure;

/// Identifies one process lifetime even after the operating system recycles its ID.
public sealed class ProcessIdentity
{
    private readonly int _processId;
    private readonly DateTime _startedUtc;

    internal ProcessIdentity(int processId, DateTime startedUtc)
    {
        _processId = processId;
        _startedUtc = startedUtc;
    }

    public bool Matches(int processId) =>
        processId == _processId && Capture(processId)?._startedUtc == _startedUtc;

    public static ProcessIdentity? Capture(int processId)
    {
        if (processId <= 0) return null;
        try
        {
            using var process = Process.GetProcessById(processId);
            return Capture(process);
        }
        catch (Exception exception) when (IsLookupFailure(exception))
        {
            return null;
        }
    }

    internal static ProcessIdentity? Capture(Process process)
    {
        try
        {
            return process.HasExited ? null : new ProcessIdentity(process.Id, process.StartTime.ToUniversalTime());
        }
        catch (Exception exception) when (IsLookupFailure(exception))
        {
            return null;
        }
    }

    // Both opening the process and reading its metadata can race process exit or be denied.
    private static bool IsLookupFailure(Exception exception) =>
        exception is ArgumentException or Win32Exception or InvalidOperationException
            or UnauthorizedAccessException or NotSupportedException;
}
