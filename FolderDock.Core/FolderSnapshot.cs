namespace FolderDock.Core;

public sealed record FolderSnapshotEntry(
    string Name, string FullPath, bool IsDirectory, DateTime? SortTimestampUtc = null, bool UseFileTypeIcon = false)
{
    public static int Compare(FolderSnapshotEntry left, FolderSnapshotEntry right, FolderSortOrder order,
        bool foldersFirst = true)
    {
        if (foldersFirst && left.IsDirectory != right.IsDirectory)
            return left.IsDirectory ? -1 : 1;

        if (order is FolderSortOrder.DateAdded or FolderSortOrder.DateModified)
        {
            var byDate = Nullable.Compare(right.SortTimestampUtc, left.SortTimestampUtc);
            if (byDate != 0) return byDate;
        }

        var byName = StringComparer.CurrentCultureIgnoreCase.Compare(left.Name, right.Name);
        return byName != 0 ? byName : StringComparer.Ordinal.Compare(left.FullPath, right.FullPath);
    }
}

public sealed record FolderSnapshot(IReadOnlyList<FolderSnapshotEntry> Entries, bool Failed)
{
    public static FolderSnapshot Empty { get; } = new(Array.Empty<FolderSnapshotEntry>(), Failed: false);
    public static FolderSnapshot Unavailable { get; } = new(Array.Empty<FolderSnapshotEntry>(), Failed: true);
}
