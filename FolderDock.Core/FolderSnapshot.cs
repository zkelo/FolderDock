namespace FolderDock.Core;

public sealed record FolderSnapshotEntry(
    string Name, string FullPath, bool IsDirectory, DateTime? LastWriteTimeUtc = null, DateTime? CreationTimeUtc = null)
{
    public static FolderSnapshotEntry[] InDisplayOrder(IEnumerable<FolderSnapshotEntry> entries,
        FolderSortOrder order, bool foldersFirst, CancellationToken cancellationToken = default)
    {
        cancellationToken.ThrowIfCancellationRequested();
        var ordered = entries.ToArray();
        cancellationToken.ThrowIfCancellationRequested();

        var names = StringComparer.CurrentCultureIgnoreCase;
        SortIfNeeded(ordered, Compare, cancellationToken);
        cancellationToken.ThrowIfCancellationRequested();
        return ordered;

        int Compare(FolderSnapshotEntry left, FolderSnapshotEntry right)
        {
            cancellationToken.ThrowIfCancellationRequested();
            if (foldersFirst && left.IsDirectory != right.IsDirectory)
                return left.IsDirectory ? -1 : 1;

            var byDate = order switch
            {
                FolderSortOrder.DateAdded => Nullable.Compare(right.CreationTimeUtc, left.CreationTimeUtc),
                FolderSortOrder.DateModified => Nullable.Compare(right.LastWriteTimeUtc, left.LastWriteTimeUtc),
                _ => 0
            };
            if (byDate != 0) return byDate;

            var byName = names.Compare(left.Name, right.Name);
            return byName != 0 ? byName : StringComparer.Ordinal.Compare(left.FullPath, right.FullPath);
        }
    }

    private static void SortIfNeeded(FolderSnapshotEntry[] ordered, Comparison<FolderSnapshotEntry> compare,
        CancellationToken cancellationToken)
    {
        // A directory can already be in display order. Verify that in one pass
        // without relying on the file system to guarantee any particular order.
        for (var index = 1; index < ordered.Length; index++)
        {
            if (compare(ordered[index - 1], ordered[index]) <= 0) continue;
            try
            {
                Array.Sort(ordered, compare);
            }
            catch (InvalidOperationException exception) when (exception.InnerException is OperationCanceledException)
            {
                // Array.Sort wraps exceptions thrown by its comparer.
                cancellationToken.ThrowIfCancellationRequested();
                throw;
            }
            return;
        }
    }
}

public sealed record FolderSnapshot(IReadOnlyList<FolderSnapshotEntry> Entries, bool Failed)
{
    public static FolderSnapshot Empty { get; } = new(Array.Empty<FolderSnapshotEntry>(), Failed: false);
    public static FolderSnapshot Unavailable { get; } = new(Array.Empty<FolderSnapshotEntry>(), Failed: true);
}
