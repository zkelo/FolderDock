namespace FolderDock.Core;

public enum FileSyncStatus
{
    OnlineOnly,
    AvailableLocally,
    AlwaysAvailable,
    Syncing,
    Paused,
    Error,
    Pending
}
