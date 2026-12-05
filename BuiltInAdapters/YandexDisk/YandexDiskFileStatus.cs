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
        if (file.PlaceholderState == uint.MaxValue) return null;
        var isPlaceholder = (file.PlaceholderState & Placeholder) != 0;
        if (!isPlaceholder && (file.Attributes & ReparsePoint) != 0) return null;

        return TransferActivity(file.TransferStatus.GetValueOrDefault())
            ?? (isPlaceholder ? Availability(file) : null);
    }

    private static FileSyncStatus? TransferActivity(uint transfer)
    {
        if ((transfer & HasError) != 0) return FileSyncStatus.Error;
        if ((transfer & Paused) != 0) return FileSyncStatus.Paused;
        if ((transfer & Transferring) != 0) return FileSyncStatus.Syncing;
        if ((transfer & (NeedsUpload | NeedsDownload)) != 0) return FileSyncStatus.Pending;
        return null;
    }

    private static FileSyncStatus? Availability(CloudFileMetadata file)
    {
        var pin = file.Attributes & (Pinned | Unpinned);
        if (pin == (Pinned | Unpinned)) return null;
        var needsData = (file.Attributes & (Offline | RecallOnOpen | RecallOnDataAccess)) != 0 ||
            (file.PlaceholderState & PartiallyOnDisk) != 0;
        var partial = (file.PlaceholderState & Partial) != 0;
        var cached = ShellAvailability(file.OfflineAvailability);

        // Shell properties are cached. Give directly observed recall and pin flags precedence.
        return (file.Attributes & Directory) != 0
            ? DirectoryAvailability(needsData || partial, pin, cached)
            : FileAvailability(needsData, partial, pin, cached);
    }

    private static FileSyncStatus? ShellAvailability(uint? availability) => availability switch
    {
        0 => FileSyncStatus.OnlineOnly,
        1 => FileSyncStatus.AvailableLocally,
        2 => FileSyncStatus.AlwaysAvailable,
        _ => null
    };

    private static FileSyncStatus? DirectoryAvailability(bool incomplete, uint pin, FileSyncStatus? cached)
    {
        // The folder entry's availability does not describe every descendant.
        if (incomplete)
            return pin == Unpinned || cached == FileSyncStatus.OnlineOnly ? FileSyncStatus.OnlineOnly : null;
        return pin == Pinned ? FileSyncStatus.AlwaysAvailable : cached;
    }

    private static FileSyncStatus? FileAvailability(bool needsData, bool partial, uint pin, FileSyncStatus? cached)
    {
        if (needsData) return FileSyncStatus.OnlineOnly;
        if (partial) return cached;
        if (pin == Pinned) return FileSyncStatus.AlwaysAvailable;
        if (pin == Unpinned) return FileSyncStatus.AvailableLocally;
        return cached == FileSyncStatus.AlwaysAvailable ? FileSyncStatus.AlwaysAvailable : FileSyncStatus.AvailableLocally;
    }
}
