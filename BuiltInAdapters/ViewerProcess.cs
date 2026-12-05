using System;
using System.ComponentModel;
using System.Diagnostics;

namespace FolderDock.BuiltInAdapters;

internal static class ViewerProcess
{
    public static bool MatchesExecutable(int processId, string? executable)
    {
        if (processId <= 0 || executable is null) return false;
        try
        {
            using var process = Process.GetProcessById(processId);
            return string.Equals(executable, process.MainModule?.FileName, StringComparison.OrdinalIgnoreCase);
        }
        catch (Exception ex) when (ex is Win32Exception or InvalidOperationException or ArgumentException or
                                       UnauthorizedAccessException or NotSupportedException)
        {
            return false;
        }
    }
}
