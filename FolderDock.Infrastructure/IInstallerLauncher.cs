namespace FolderDock.Infrastructure;

public interface IInstallerLauncher
{
    Task LaunchAsync(string installerPath);
}
