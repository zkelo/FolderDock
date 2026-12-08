using System.Diagnostics;
using FolderDock.Core;

namespace FolderDock.Infrastructure;

public static class StartupMigrationCommand
{
    private const string Option = "--migrate-startup-from";

    // A null exit code leaves ordinary activations to the application.
    public static int? TryRun(string[] arguments, Action<string> migrate)
    {
        if (arguments.Length == 0 || !string.Equals(arguments[0], Option, StringComparison.OrdinalIgnoreCase))
            return null;
        if (arguments.Length != 2 || !IsInstalledExecutable(arguments[1]))
            return 2;

        try
        {
            migrate(arguments[1]);
            return 0;
        }
        catch (LoginStartupException exception)
        {
            Trace.WriteLine($"FolderDock: startup migration failed: {exception.Message}");
            return 1;
        }
    }

    private static bool IsInstalledExecutable(string path) =>
        !path.Contains('\0') && !path.Contains('"') && Path.IsPathFullyQualified(path) &&
        string.Equals(Path.GetFileName(path), "FolderDock.exe", StringComparison.OrdinalIgnoreCase);
}
