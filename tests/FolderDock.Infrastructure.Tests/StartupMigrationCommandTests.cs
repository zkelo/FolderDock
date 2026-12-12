using FolderDock.Core;
using FolderDock.Infrastructure;
using Xunit;

namespace FolderDock.Infrastructure.Tests;

public sealed class StartupMigrationCommandTests
{
    private const string Option = "--migrate-startup-from";

    [Fact]
    public void NormalLaunchesDoNotEnterMigrationMode()
    {
        Assert.Null(StartupMigrationCommand.TryRun([], UnexpectedMigration));
        Assert.Null(StartupMigrationCommand.TryRun(["--background"], UnexpectedMigration));
        Assert.Null(StartupMigrationCommand.TryRun(["--folder", Option], UnexpectedMigration));
    }

    [Fact]
    public void InvalidInstallerArgumentsExitWithoutChangingStartup()
    {
        var executable = Path.Combine(Path.GetTempPath(), "Old directory", "FolderDock.exe");
        Assert.Equal(2, StartupMigrationCommand.TryRun([Option], UnexpectedMigration));
        Assert.Equal(2, StartupMigrationCommand.TryRun([Option, "FolderDock.exe"], UnexpectedMigration));
        Assert.Equal(2, StartupMigrationCommand.TryRun([Option, executable + ".bak"], UnexpectedMigration));
        Assert.Equal(2, StartupMigrationCommand.TryRun([Option, executable, "--background"], UnexpectedMigration));
    }

    [Fact]
    public void OneShotExitCodeReportsTheRegistryOperationResult()
    {
        var path = Path.Combine(Path.GetTempPath(), "Old install", "FolderDock.exe");
        string? migrated = null;
        Assert.Equal(0, StartupMigrationCommand.TryRun([Option, path], previous => migrated = previous));
        Assert.Equal(path, migrated);
        Assert.Equal(1, StartupMigrationCommand.TryRun([Option, path], _ =>
            throw new LoginStartupException(LoginStartupError.AccessDenied, "denied")));
    }

    private static void UnexpectedMigration(string _) =>
        throw new InvalidOperationException("The startup registration should not be touched.");
}
