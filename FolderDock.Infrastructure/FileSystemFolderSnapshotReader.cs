using FolderDock.Core;

namespace FolderDock.Infrastructure;

public sealed class FileSystemFolderSnapshotReader : IFolderSnapshotReader
{
    public Task<FolderSnapshot> ReadAsync(string folder, FolderSortOrder sortOrder = FolderSortOrder.Name,
        bool foldersFirst = true, CancellationToken cancellationToken = default) =>
        Task.Run(() => Read(folder, sortOrder, foldersFirst, cancellationToken), cancellationToken);

    private static FolderSnapshot Read(string folder, FolderSortOrder sortOrder, bool foldersFirst,
        CancellationToken cancellationToken)
    {
        try
        {
            var entries = FileSystemFolderEntry.EnumerateVisible(folder, cancellationToken)
                .Select(entry => entry.Read(sortOrder));
            var ordered = FolderSnapshotEntry.InDisplayOrder(entries, sortOrder, foldersFirst, cancellationToken);
            return new FolderSnapshot(ordered, Failed: false);
        }
        catch (Exception exception) when (FileSystemFolderEntry.IsFileSystemError(exception))
        {
            cancellationToken.ThrowIfCancellationRequested();
            return FolderSnapshot.Unavailable;
        }
    }
}
