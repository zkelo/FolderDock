using System;
using System.Collections.Generic;
using System.Linq;

namespace FolderDock;

internal sealed class FolderItemSelection
{
    private HashSet<FolderEntry> _selected = new();

    public IReadOnlyCollection<FolderEntry> Items => _selected;

    public void Replace(IEnumerable<FolderEntry> entries)
    {
        if (ReferenceEquals(entries, _selected)) return;
        ReplaceWithSet(entries.ToHashSet());
    }

    public void ReplaceWithSet(HashSet<FolderEntry> next)
    {
        foreach (var entry in _selected)
            if (!next.Contains(entry)) entry.IsSelected = false;
        foreach (var entry in next)
            entry.IsSelected = true;
        _selected = next;
    }

    public void Toggle(FolderEntry entry)
    {
        if (_selected.Remove(entry)) entry.IsSelected = false;
        else
        {
            _selected.Add(entry);
            entry.IsSelected = true;
        }
    }

    public void KeepDisplayed(FolderContents contents)
    {
        if (_selected.Count == 0) return;
        Replace(_selected.Select(entry => contents.Find(entry.FullPath)).OfType<FolderEntry>());
    }

    public IReadOnlyList<string> PathsFor(string origin, FolderContents displayed)
    {
        if (displayed.Find(origin) is not { IsSelected: true })
        {
            Replace(Array.Empty<FolderEntry>());
            return [origin];
        }
        if (_selected.Count == 1) return [origin];

        // Preserve display order without scanning the entire folder for a small group.
        var ordered = _selected.Count * Math.Log2(_selected.Count) < displayed.Entries.Length
            ? _selected.OrderBy(displayed.IndexOf)
            : displayed.Entries.Where(_selected.Contains);
        return ordered.Select(entry => entry.FullPath).ToArray();
    }
}
