using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Threading.Tasks;
using FolderDock.Core;
using System.Runtime.Versioning;
using System.Security;
using Microsoft.Win32;

namespace FolderDock.BuiltInAdapters;

internal sealed class PeekAdapter : IBuiltInPreviewAdapter
{
    private const string PeekFileName = "PowerToys.Peek.UI.exe";

    private volatile string? _executable;
    public PreviewMode Mode => PreviewMode.Peek;
    public string Name => "PowerToys Peek";

    public bool? IsViewerProcess(PreviewSettings settings, int processId) =>
        ViewerProcess.MatchesExecutable(processId, _executable);

    public Task ShowAsync(PreviewSettings settings, string file)
    {
        if (!OperatingSystem.IsWindows()) throw new PlatformNotSupportedException();
        try
        {
            Show(file, program => _executable = program);
        }
        catch (FileNotFoundException ex)
        {
            throw new PreviewException(PreviewFailure.PeekUnavailable, ex);
        }
        return Task.CompletedTask;
    }

    [SupportedOSPlatform("windows")]
    private static void Show(string path, Action<string> located)
    {
        var executable = FindPeekExecutable() ??
            throw new FileNotFoundException("PowerToys Peek could not be found. Install PowerToys with Peek.");
        located(executable);
        var startInfo = new ProcessStartInfo(executable)
        {
            UseShellExecute = false,
            WorkingDirectory = Path.GetDirectoryName(executable)!
        };
        startInfo.ArgumentList.Add(path);
        using var process = Process.Start(startInfo);
    }

    [SupportedOSPlatform("windows")]
    private static string? FindPeekExecutable()
    {
        foreach (var installFolder in PowerToysInstallFolders())
        {
            if (string.IsNullOrEmpty(installFolder)) continue;
            var executable = Path.Combine(installFolder, "WinUI3Apps", PeekFileName);
            if (File.Exists(executable)) return executable;
        }
        return null;
    }

    [SupportedOSPlatform("windows")]
    private static IEnumerable<string?> PowerToysInstallFolders()
    {
        // The PowerToys installer registers its URI handler even for a custom installation folder.
        foreach (var hive in new[] { Registry.CurrentUser, Registry.LocalMachine })
        {
            string? command = null;
            try
            {
                using var key = hive.OpenSubKey(@"Software\Classes\powertoys\shell\open\command");
                command = key?.GetValue(null) as string;
            }
            catch (Exception exception) when (exception is IOException or SecurityException or UnauthorizedAccessException)
            {
                // Continue with the remaining installation locations.
            }
            yield return GetRegisteredPowerToysFolder(command);
        }

        foreach (var folder in new[] { Environment.SpecialFolder.LocalApplicationData, Environment.SpecialFolder.ProgramFiles })
        {
            var root = Environment.GetFolderPath(folder);
            if (!string.IsNullOrEmpty(root)) yield return Path.Combine(root, "PowerToys");
        }
    }

    internal static string? GetRegisteredPowerToysFolder(string? command)
    {
        // Read only the quoted executable path from the registered command. Its arguments are never executed.
        if (string.IsNullOrEmpty(command) || command[0] != '"') return null;
        var end = command.IndexOf('"', 1);
        if (end < 0) return null;
        var executable = command[1..end];
        if (!Path.IsPathFullyQualified(executable) ||
            !string.Equals(Path.GetFileName(executable), "PowerToys.exe", StringComparison.OrdinalIgnoreCase))
            return null;

        return Path.GetDirectoryName(executable);
    }
}
