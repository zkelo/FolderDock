using System.Diagnostics;
using System.IO.Pipes;
using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;
using System.Runtime.Versioning;
using System.Security;
using System.Security.Principal;
using System.Text;
using Microsoft.Win32;
using Microsoft.Win32.SafeHandles;

[assembly: InternalsVisibleTo("FolderDock.Infrastructure.Tests")]

namespace FolderDock.Infrastructure;

public static class BuiltInPreviewAdapters
{
    private const string PeekFileName = "PowerToys.Peek.UI.exe";
    private const string QuickLookToggle = "QuickLook.App.PipeMessages.Toggle";

    [SupportedOSPlatform("windows")]
    public static async Task PreviewQuickLookAsync(string path, Action<uint> connected)
    {
        using var identity = WindowsIdentity.GetCurrent();
        var sid = identity.User?.Value ?? throw new InvalidOperationException("The current Windows user has no SID.");
        await SendQuickLookToggleAsync("QuickLook.App.Pipe." + sid, path, connected).ConfigureAwait(false);
    }

    internal static async Task SendQuickLookToggleAsync(string pipeName, string path, Action<uint>? connected = null)
    {
        using var pipe = new NamedPipeClientStream(".", pipeName, PipeDirection.Out,
            PipeOptions.Asynchronous | PipeOptions.CurrentUserOnly, TokenImpersonationLevel.Anonymous);
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(1));
        try
        {
            await pipe.ConnectAsync(deadline.Token).ConfigureAwait(false);
            if (connected is not null && OperatingSystem.IsWindows() &&
                GetNamedPipeServerProcessId(pipe.SafePipeHandle, out var processId))
                connected(processId);
            var message = Encoding.UTF8.GetBytes($"{QuickLookToggle}|{path}\n");
            await pipe.WriteAsync(message, deadline.Token).ConfigureAwait(false);
        }
        catch (OperationCanceledException) when (deadline.IsCancellationRequested)
        {
            throw new TimeoutException("QuickLook did not respond. Make sure QuickLook is running.");
        }
    }

    [DllImport("kernel32.dll")]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static extern bool GetNamedPipeServerProcessId(SafePipeHandle pipe, out uint processId);

    [SupportedOSPlatform("windows")]
    public static void PreviewWithPeek(string path, Action<string> located)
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
