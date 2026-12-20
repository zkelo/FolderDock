using System.Diagnostics;
using System.Runtime.Versioning;
using Microsoft.Win32;

namespace FolderDock.Infrastructure;

[SupportedOSPlatform("windows")]
public sealed class ProcessUpdateInstallerLauncher : IInstallerLauncher
{
    private const string UninstallKey =
        @"SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\{7B7C2A4E-6F1D-4A0B-9E64-3C55D1A9F0DC}_is1";

    public async Task LaunchAsync(string installerPath)
    {
        var start = CreateStartInfo(installerPath, AppContext.BaseDirectory,
            ReadUninstaller(Registry.CurrentUser), ReadUninstaller(Registry.LocalMachine));
        using var process = Process.Start(start)
            ?? throw new InvalidOperationException("Windows could not start the FolderDock installer.");

        // A successful upgrade normally stops this process. Observe any early Setup failure.
        await process.WaitForExitAsync().ConfigureAwait(false);
        if (process.ExitCode != 0)
            throw new InvalidOperationException($"FolderDock Setup exited with code {process.ExitCode}.");
    }

    private static string? ReadUninstaller(RegistryKey hive)
    {
        using var registration = hive.OpenSubKey(UninstallKey);
        return registration?.GetValue("UninstallString") as string;
    }

    internal static ProcessStartInfo CreateStartInfo(string installerPath, string applicationDirectory,
        string? userUninstaller, string? machineUninstaller)
    {
        var directory = Path.TrimEndingDirectorySeparator(applicationDirectory);
        // Never let an unattended setup choose a different installation on this PC.
        var scope = IsInstalledHere(userUninstaller) ? "/CURRENTUSER"
            : IsInstalledHere(machineUninstaller) ? "/ALLUSERS"
            : throw new InvalidOperationException("Cannot locate this FolderDock installation.");

        return new ProcessStartInfo
        {
            FileName = installerPath,
            UseShellExecute = true,
            ArgumentList = { "/VERYSILENT", "/SUPPRESSMSGBOXES", "/SP-", "/NORESTART", scope, $"/DIR={directory}" }
        };

        bool IsInstalledHere(string? uninstaller) =>
            !string.IsNullOrWhiteSpace(uninstaller) &&
            string.Equals(Path.GetDirectoryName(uninstaller.Trim('"')), directory, StringComparison.OrdinalIgnoreCase);
    }
}
