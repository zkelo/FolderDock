namespace FolderDock.Core;

public enum UpdateError
{
    InvalidReleaseVersion,
    InvalidCurrentVersion,
    InstallerUnavailable,
    ReleaseUnavailable,
    HttpFailure,
    InstallationFailed
}
