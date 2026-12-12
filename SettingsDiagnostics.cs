using System.Diagnostics;

namespace FolderDock;

internal static class SettingsDiagnostics
{
    internal static void Report(string? error)
    {
        if (error is not null)
            Trace.WriteLine($"FolderDock: settings persistence failed: {error}");
    }
}
