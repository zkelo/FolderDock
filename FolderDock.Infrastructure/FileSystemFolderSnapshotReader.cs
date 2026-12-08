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
        cancellationToken.ThrowIfCancellationRequested();
        try
        {
            var entries = new List<FolderSnapshotEntry>();
            // FileSystemInfo carries the metadata returned by directory enumeration.
            // One pass avoids reopening the directory and querying every path again.
            foreach (var entry in FileSystemFolderEntry.Enumerate(folder))
            {
                cancellationToken.ThrowIfCancellationRequested();
                // Keep an unreadable item visible using the type returned by enumeration.
                var attributes = FileSystemFolderEntry.ReadAttributes(entry)
                    ?? (entry is DirectoryInfo ? FileAttributes.Directory : 0);

                if ((attributes & FileAttributes.Hidden) != 0)
                    continue;

                entries.Add(FileSystemFolderEntry.Read(entry,
                    (attributes & FileAttributes.Directory) != 0, sortOrder));
            }

            cancellationToken.ThrowIfCancellationRequested();
            entries.Sort((left, right) => FolderSnapshotEntry.Compare(left, right, sortOrder, foldersFirst));
            cancellationToken.ThrowIfCancellationRequested();
            return new FolderSnapshot(entries.ToArray(), Failed: false);
        }
        catch (Exception exception) when (FileSystemFolderEntry.IsFileSystemError(exception))
        {
            cancellationToken.ThrowIfCancellationRequested();
            return FolderSnapshot.Unavailable;
        }
    }
}
