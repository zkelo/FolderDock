using FolderDock.Core;

namespace FolderDock.BuiltInAdapters;

internal static class YandexDiskFileStatus
{
    // SYNC_TRANSFER_STATUS, CF_PLACEHOLDER_STATE and WinNT file attributes are
    // separate flag sets. Pending work and an unset IN_SYNC flag do not prove
    // that a transfer is running.
    private const uint NeedsUpload = 0x1, NeedsDownload = 0x2;
    private const uint Transferring = 0x4, Paused = 0x8, HasError = 0x10;
    private const uint Placeholder = 0x1, Partial = 0x10, PartiallyOnDisk = 0x20;
    private const uint Directory = 0x10, ReparsePoint = 0x400, Offline = 0x1000;
    private const uint RecallOnOpen = 0x40000, Pinned = 0x80000, Unpinned = 0x100000, RecallOnDataAccess = 0x400000;

    public static FileSyncStatus? From(CloudFileMetadata file)
    {
        var state = file.PlaceholderState;
        if (state == uint.MaxValue || ((file.Attributes & ReparsePoint) != 0 && (state & Placeholder) == 0))
            return null;
        var transfer = file.TransferStatus.GetValueOrDefault();
        if ((transfer & HasError) != 0) return FileSyncStatus.Error;
        if ((transfer & Paused) != 0) return FileSyncStatus.Paused;
        if ((transfer & Transferring) != 0) return FileSyncStatus.Syncing;
        if ((transfer & (NeedsUpload | NeedsDownload)) != 0) return FileSyncStatus.Pending;
        if ((state & Placeholder) == 0) return null;

        var needsData = (file.Attributes & (Offline | RecallOnOpen | RecallOnDataAccess)) != 0 ||
            (state & PartiallyOnDisk) != 0;
        var pin = file.Attributes & (Pinned | Unpinned);
        if (pin == (Pinned | Unpinned)) return null;
        var partial = (state & Partial) != 0;
        var shellAvailability = file.OfflineAvailability switch
        {
            0 => FileSyncStatus.OnlineOnly,
            1 => FileSyncStatus.AvailableLocally,
            2 => FileSyncStatus.AlwaysAvailable,
            _ => (FileSyncStatus?)null
        };
        // Shell properties are cached. A directly observed cloud placeholder
        // requiring recall must not be reported as resident because of a stale value.
        if ((file.Attributes & Directory) != 0)
        {
            // The folder entry's availability does not describe every descendant.
            if (needsData || partial)
                return pin == Unpinned || shellAvailability == FileSyncStatus.OnlineOnly ? FileSyncStatus.OnlineOnly : null;
            if (pin == Pinned) return FileSyncStatus.AlwaysAvailable;
            return shellAvailability;
        }
        if (needsData) return FileSyncStatus.OnlineOnly;
        if (partial) return shellAvailability;
        if (pin == Pinned) return FileSyncStatus.AlwaysAvailable;
        if (pin == Unpinned) return FileSyncStatus.AvailableLocally;
        return shellAvailability == FileSyncStatus.AlwaysAvailable ? FileSyncStatus.AlwaysAvailable : FileSyncStatus.AvailableLocally;
    }
}
