using System;
using System.Collections.Generic;
using FolderDock.Core;

namespace FolderDock;

/// Immutable row order and path index. Only WinUI changes the selection, focus and images of individual rows.
internal sealed class FolderContents
{
    private readonly Dictionary<string, int> _positions;

    private FolderContents(FolderSnapshot snapshot, FolderEntry[] entries, Dictionary<string, int> positions)
    {
        Snapshot = snapshot;
        Entries = entries;
        _positions = positions;
    }

    public static FolderContents Empty { get; } = new(FolderSnapshot.Empty, [], new(StringComparer.Ordinal));
    public FolderSnapshot Snapshot { get; }
    public FolderEntry[] Entries { get; }

    public FolderEntry? Find(string? path) =>
        path is not null && _positions.TryGetValue(path, out var index) ? Entries[index] : null;

    public int IndexOf(FolderEntry entry) =>
        _positions.TryGetValue(entry.FullPath, out var index) && ReferenceEquals(entry, Entries[index]) ? index : -1;

    public static FolderContents FromSnapshot(FolderSnapshot snapshot, FolderContents previous, string? searchRoot = null)
    {
        // Metadata can change without altering a single binding. Keep the new timestamps for later sorts.
        if (previous.HasSameRows(snapshot, searchRoot))
            return new(snapshot, previous.Entries, previous._positions);

        var rows = new FolderEntry[snapshot.Entries.Count];
        var positions = new Dictionary<string, int>(rows.Length, StringComparer.Ordinal);
        for (var index = 0; index < rows.Length; index++)
        {
            var entry = snapshot.Entries[index];
            var existing = previous.Find(entry.FullPath);
            rows[index] = existing is not null && existing.Matches(entry, searchRoot)
                ? existing : FolderEntry.FromSnapshot(entry, searchRoot);
            positions[entry.FullPath] = index;
        }
        return new(snapshot, rows, positions);
    }

    private bool HasSameRows(FolderSnapshot snapshot, string? searchRoot)
    {
        if (snapshot.Entries.Count != Entries.Length) return false;
        for (var index = 0; index < Entries.Length; index++)
            if (!Entries[index].Matches(snapshot.Entries[index], searchRoot)) return false;
        return true;
    }
}
