namespace FolderDock.Core;

public interface IFileStatusAdapter : IBuiltInAdapter
{
    // The pinned folder is the original popup root, including during navigation and search.
    bool SupportsFolder(string pinnedFolder, CancellationToken cancellationToken);

    // Read metadata only. Omit unavailable states and return paths exactly as requested.
    // Calls run serially off the UI thread and cancellation may arrive between items.
    IReadOnlyDictionary<string, FileSyncStatus> ReadStatuses(string pinnedFolder, IReadOnlyList<string> paths,
        CancellationToken cancellationToken);
}
