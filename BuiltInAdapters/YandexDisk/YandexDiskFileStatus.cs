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
        if (file.OfflineAvailability is { } availability)
        {
            if (needsData && availability is 1 or 2) return null;
            return availability switch
            {
                0 => FileSyncStatus.OnlineOnly,
                1 => FileSyncStatus.AvailableLocally,
                2 => FileSyncStatus.AlwaysAvailable,
                _ => null
            };
        }

        var pin = file.Attributes & (Pinned | Unpinned);
        if (pin == (Pinned | Unpinned)) return null;
        if ((file.Attributes & Directory) != 0)
        {
            // Report the directory entry's explicit storage policy. A populated
            // directory alone makes no promise about the files below it.
            if (pin == Pinned && !needsData && (state & Partial) == 0) return FileSyncStatus.AlwaysAvailable;
            if (pin == Unpinned && (needsData || (state & Partial) != 0)) return FileSyncStatus.OnlineOnly;
            return null;
        }
        if (needsData) return FileSyncStatus.OnlineOnly;
        if ((state & Partial) != 0) return null;
        return (file.Attributes & Pinned) != 0 ? FileSyncStatus.AlwaysAvailable : FileSyncStatus.AvailableLocally;
    }
}
