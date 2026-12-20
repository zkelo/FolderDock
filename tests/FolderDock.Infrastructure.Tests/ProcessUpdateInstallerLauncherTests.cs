using FolderDock.Infrastructure;
using Xunit;

namespace FolderDock.Infrastructure.Tests;

public sealed class ProcessUpdateInstallerLauncherTests
{
    private const string UserCopy = @"C:\Users\Alice\My FolderDock";
    private const string MachineCopy = @"C:\Program Files\FolderDock";

    [Theory]
    [InlineData(UserCopy, "/CURRENTUSER")]
    [InlineData(MachineCopy, "/ALLUSERS")]
    public void SilentSetupTargetsOnlyTheRunningInstallation(string directory, string scope)
    {
        var start = ProcessUpdateInstallerLauncher.CreateStartInfo("setup.exe", directory + "\\",
            $"\"{UserCopy}\\unins000.exe\"", MachineCopy + @"\unins000.exe");

        Assert.Equal("setup.exe", start.FileName);
        Assert.Equal(new[] { "/VERYSILENT", "/SUPPRESSMSGBOXES", "/SP-", "/NORESTART", scope, $"/DIR={directory}" },
            start.ArgumentList);
    }

    [Fact]
    public void UnregisteredCopyCannotSilentlyReplaceAnotherInstallation()
    {
        Assert.Throws<InvalidOperationException>(() =>
            ProcessUpdateInstallerLauncher.CreateStartInfo("setup.exe", @"C:\Unregistered", null,
                MachineCopy + @"\unins000.exe"));
    }
}
