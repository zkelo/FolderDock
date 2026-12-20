namespace FolderDock.Core;

public sealed record FolderSnapshotEntry(
    string Name, string FullPath, bool IsDirectory, DateTime? SortTimestampUtc = null)
{
    public static FolderSnapshotEntry[] InDisplayOrder(IEnumerable<FolderSnapshotEntry> entries,
        FolderSortOrder order, bool foldersFirst, CancellationToken cancellationToken = default)
    {
        cancellationToken.ThrowIfCancellationRequested();
        var ordered = entries.ToArray();
        cancellationToken.ThrowIfCancellationRequested();
        Array.Sort(ordered, (left, right) => Compare(left, right, order, foldersFirst));
        cancellationToken.ThrowIfCancellationRequested();
        return ordered;
    }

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
    public IEnumerable<FolderSnapshotEntry> DisplayEntries(IReadOnlySet<string>? retainedPaths = null)
    {
        const int limit = FolderSearch.MaxResults;
        if (Entries.Count <= limit || retainedPaths is null || retainedPaths.Count == 0) return Entries.Take(limit);

        bool IsRetained(FolderSnapshotEntry entry) => retainedPaths.Contains(entry.FullPath);

        var first = Entries.Take(limit).ToArray();
        var missingCount = Math.Min(retainedPaths.Count, limit) - first.Count(IsRetained);
        if (missingCount <= 0) return first;

        // Only displace items for paths that still exist after the refresh.
        var moved = Entries.Skip(limit).Where(IsRetained).Take(missingCount).ToArray();
        if (moved.Length == 0) return first;

        var displaced = first.Where(entry => !IsRetained(entry)).TakeLast(moved.Length).ToHashSet();
        return first.Where(entry => !displaced.Contains(entry)).Concat(moved);
    }

    public static FolderSnapshot Empty { get; } = new(Array.Empty<FolderSnapshotEntry>(), Failed: false);
    public static FolderSnapshot Unavailable { get; } = new(Array.Empty<FolderSnapshotEntry>(), Failed: true);
}
