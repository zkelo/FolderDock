using System.Runtime.Versioning;
using FolderDock.Infrastructure;
using Microsoft.Win32;
using Xunit;

namespace FolderDock.Infrastructure.Tests;

[SupportedOSPlatform("windows")]
public sealed class WindowsStartupMigrationTests : IDisposable
{
    private const string Previous = @"C:\Previous FolderDock\FolderDock.exe";
    private const string Current = @"C:\New FolderDock\FolderDock.exe";
    private const string RunKey = @"Software\Microsoft\Windows\CurrentVersion\Run";
    private readonly string _testPath = @"Software\FolderDock-tests-" + Guid.NewGuid().ToString("N");
    private readonly RegistryKey _hive;
    private readonly WindowsLoginStartupStore _store;

    public WindowsStartupMigrationTests()
    {
        _hive = Registry.CurrentUser.CreateSubKey(_testPath);
        _store = new WindowsLoginStartupStore(Current, _hive);
    }

    [WindowsFact]
    public void MovesOnlyTheOwnedCommandAndPreservesPreferenceAndWindowsApproval()
    {
        using var run = _hive.CreateSubKey(RunKey);
        using var preferences = _hive.CreateSubKey(@"Software\FolderDock");
        using var approval = _hive.CreateSubKey(@"Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run");
        var approvalBytes = new byte[] { 3, 0, 0, 0 };
        preferences.SetValue("StartupConfigured", 7);
        approval.SetValue("FolderDock", approvalBytes);
        run.SetValue("Other", "independent command");
        run.SetValue("FolderDock", $"\"{Previous.ToUpperInvariant()}\" --background");

        _store.MigrateFrom(Previous);
        _store.MigrateFrom(Previous);

        Assert.Equal($"\"{Current}\" --background", run.GetValue("FolderDock"));
        Assert.Equal("independent command", run.GetValue("Other"));
        Assert.Equal(7, preferences.GetValue("StartupConfigured"));
        Assert.Equal(approvalBytes, Assert.IsType<byte[]>(approval.GetValue("FolderDock")));
    }

    [WindowsFact]
    public void MissingRegistrationsStayMissingWithOrWithoutASavedPreference()
    {
        _store.MigrateFrom(Previous);
        Assert.Empty(_hive.GetSubKeyNames());

        using var run = _hive.CreateSubKey(RunKey);
        using var preferences = _hive.CreateSubKey(@"Software\FolderDock");
        preferences.SetValue("StartupConfigured", 1);
        _store.MigrateFrom(Previous);
        Assert.Empty(run.GetValueNames());
        Assert.Equal(1, preferences.GetValue("StartupConfigured"));
    }

    [WindowsFact]
    public void ForeignCommandsExtraArgumentsAndExpandableValuesArePreserved()
    {
        using var run = _hive.CreateSubKey(RunKey);
        var previousCommand = $"\"{Previous}\" --background";
        foreach (var (value, kind) in new[]
        {
            ($"\"{Current}\" --background", RegistryValueKind.String),
            ($"\"C:\\Other\\FolderDock.exe\" --background", RegistryValueKind.String),
            (previousCommand + " --other", RegistryValueKind.String),
            (previousCommand, RegistryValueKind.ExpandString)
        })
        {
            run.SetValue("FolderDock", value, kind);
            _store.MigrateFrom(Previous);
            Assert.Equal(value, run.GetValue("FolderDock", null, RegistryValueOptions.DoNotExpandEnvironmentNames));
            Assert.Equal(kind, run.GetValueKind("FolderDock"));
        }
    }

    private sealed class WindowsFactAttribute : FactAttribute
    {
        public WindowsFactAttribute()
        {
            if (!OperatingSystem.IsWindows()) Skip = "The startup migration uses the Windows registry.";
        }
    }

    public void Dispose()
    {
        _hive.Dispose();
        Registry.CurrentUser.DeleteSubKeyTree(_testPath);
    }
}
