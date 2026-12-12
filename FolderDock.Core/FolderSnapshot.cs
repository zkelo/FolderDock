namespace FolderDock.Core;

public sealed record FolderSnapshotEntry(
    string Name, string FullPath, bool IsDirectory, DateTime? SortTimestampUtc = null)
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
    public IEnumerable<FolderSnapshotEntry> DisplayEntries(IReadOnlySet<string>? retainedPaths = null)
    {
        const int limit = FolderSearch.MaxResults;
        if (Entries.Count <= limit || retainedPaths is null || retainedPaths.Count == 0) return Entries.Take(limit);

        var first = Entries.Take(limit).ToArray();
        var keep = first.Select(entry => entry.FullPath).Where(retainedPaths.Contains).ToHashSet(StringComparer.Ordinal);
        var missing = retainedPaths.Except(keep, StringComparer.Ordinal).ToHashSet(StringComparer.Ordinal);
        if (missing.Count == 0) return first;

        // Reserve slots for selected or visible paths that moved past the display limit.
        var moved = Entries.Skip(limit).Where(entry => missing.Contains(entry.FullPath))
            .Take(Math.Min(missing.Count, limit - keep.Count)).ToArray();
        if (moved.Length == 0) return first;

        var remaining = limit - moved.Length;
        foreach (var entry in first)
        {
            if (keep.Count == remaining) break;
            keep.Add(entry.FullPath);
        }
        return first.Where(entry => keep.Contains(entry.FullPath)).Concat(moved);
    }

    public static FolderSnapshot Empty { get; } = new(Array.Empty<FolderSnapshotEntry>(), Failed: false);
    public static FolderSnapshot Unavailable { get; } = new(Array.Empty<FolderSnapshotEntry>(), Failed: true);
}
