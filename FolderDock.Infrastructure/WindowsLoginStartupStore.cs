using System.Runtime.Versioning;
using System.Security;
using FolderDock.Core;
using Microsoft.Win32;

namespace FolderDock.Infrastructure;

/// Current-user registry adapter. Windows owns Startup Apps approval separately;
/// this adapter never reads or changes the StartupApproved keys.
[SupportedOSPlatform("windows")]
public sealed class WindowsLoginStartupStore : ILoginStartupStore
{
    private const string RunKey = @"Software\Microsoft\Windows\CurrentVersion\Run";
    private const string PreferencesKey = @"Software\FolderDock";
    private const string ValueName = "FolderDock";
    private const string ConfiguredValue = "StartupConfigured";
    private const int MaximumCommandLength = 260;
    private readonly string _executablePath;
    private readonly RegistryKey _userHive;

    public WindowsLoginStartupStore(string executablePath) : this(executablePath, Registry.CurrentUser) { }

    internal WindowsLoginStartupStore(string executablePath, RegistryKey userHive)
    {
        ArgumentNullException.ThrowIfNull(executablePath);
        _executablePath = executablePath;
        _userHive = userHive;
    }

    public LoginStartupRegistration ReadRegistration() => AccessRegistry(() =>
    {
        using var preferences = _userHive.OpenSubKey(PreferencesKey);
        using var run = _userHive.OpenSubKey(RunKey);
        var hasPreference = preferences?.GetValue(ConfiguredValue) is int value && value == 1;
        var command = run?.GetValue(ValueName) as string;
        var isRegistered = !string.IsNullOrEmpty(command);
        var isCurrent = isRegistered &&
            string.Equals(command, CreateStartupCommand(_executablePath), StringComparison.OrdinalIgnoreCase);
        return new LoginStartupRegistration(hasPreference, isRegistered, isCurrent);
    });

    public void Enable() => AccessRegistry(() =>
    {
        var command = CreateStartupCommand(_executablePath);
        using var preferences = _userHive.CreateSubKey(PreferencesKey);
        using var run = _userHive.CreateSubKey(RunKey);
        run.SetValue(ValueName, command, RegistryValueKind.String);
        // A failed first registration must remain eligible for a later retry.
        preferences.SetValue(ConfiguredValue, 1, RegistryValueKind.DWord);
    });

    public void Disable() => AccessRegistry(() =>
    {
        using var preferences = _userHive.CreateSubKey(PreferencesKey);
        using var run = _userHive.CreateSubKey(RunKey);
        // Record the choice first so a later launch cannot recreate a removed
        // entry if recording the preference itself failed.
        preferences.SetValue(ConfiguredValue, 1, RegistryValueKind.DWord);
        run.DeleteValue(ValueName, throwOnMissingValue: false);
    });

    public void MigrateFrom(string previousExecutablePath) => AccessRegistry(() =>
    {
        var previous = CreateStartupCommand(previousExecutablePath);
        using (var run = _userHive.OpenSubKey(RunKey))
        {
            if (!HasCommand(run, previous)) return;
        }
        var current = CreateStartupCommand(_executablePath);
        if (string.Equals(current, previous, StringComparison.OrdinalIgnoreCase)) return;

        // Recheck ownership after opening for write in case the user disabled or replaced the entry.
        using var writable = _userHive.OpenSubKey(RunKey, writable: true);
        if (writable is not null && HasCommand(writable, previous))
            writable.SetValue(ValueName, current, RegistryValueKind.String);
    });

    private static bool HasCommand(RegistryKey? run, string expected) =>
        run?.GetValue(ValueName, null, RegistryValueOptions.DoNotExpandEnvironmentNames) is string command &&
        string.Equals(command, expected, StringComparison.OrdinalIgnoreCase) &&
        run.GetValueKind(ValueName) == RegistryValueKind.String;

    private static string CreateStartupCommand(string executablePath)
    {
        if (string.IsNullOrWhiteSpace(executablePath) ||
            !Path.IsPathFullyQualified(executablePath) ||
            executablePath.Contains('"') ||
            !string.Equals(Path.GetExtension(executablePath), ".exe", StringComparison.OrdinalIgnoreCase))
            throw new LoginStartupException(LoginStartupError.InvalidExecutable,
                "FolderDock executable path is unavailable or invalid.");

        var command = $"\"{executablePath}\" --background";
        if (command.Length > MaximumCommandLength)
            throw new LoginStartupException(LoginStartupError.CommandTooLong,
                "The FolderDock installation path is too long for login startup.");
        return command;
    }

    private static void AccessRegistry(Action operation) => AccessRegistry(() =>
    {
        operation();
        return true;
    });

    private static T AccessRegistry<T>(Func<T> operation)
    {
        try
        {
            return operation();
        }
        catch (Exception exception) when (exception is UnauthorizedAccessException or SecurityException)
        {
            throw new LoginStartupException(LoginStartupError.AccessDenied, exception.Message, exception);
        }
        catch (IOException exception)
        {
            throw new LoginStartupException(LoginStartupError.StorageUnavailable, exception.Message, exception);
        }
    }
}
