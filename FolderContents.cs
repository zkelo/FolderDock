using System;
using System.Collections.Generic;
using System.Linq;
using FolderDock.Core;

namespace FolderDock;

/// The entries read from a folder and a flag indicating an access failure.
/// The UI can distinguish an empty folder from denied access or a disconnected drive.
public sealed record FolderContents(IReadOnlyList<FolderEntry> Entries, bool Failed)
{
    public static FolderContents FromSnapshot(FolderSnapshot snapshot, IReadOnlySet<string>? retainedPaths = null) => new(
        // Reuse the display limit before allocating view entries on the UI thread.
        // Directory enumeration/sorting remains complete in the reader.
        snapshot.DisplayEntries(retainedPaths).Select(entry => FolderEntry.FromSnapshot(entry)).ToArray(),
        snapshot.Failed);

    internal static IReadOnlyList<FolderEntry> ReuseEntries(
        IReadOnlyList<FolderEntry> displayed, IReadOnlyList<FolderEntry> matches)
    {
        if (displayed.Count == 0 || matches.Count == 0) return matches;

        var previousByPath = displayed.ToDictionary(entry => entry.FullPath, StringComparer.Ordinal);
        var entries = new FolderEntry[matches.Count];
        var unchanged = matches.Count == displayed.Count;
        for (var index = 0; index < matches.Count; index++)
        {
            var entry = matches[index];
            if (previousByPath.TryGetValue(entry.FullPath, out var previous) && previous.Matches(entry))
                entry = previous;
            entries[index] = entry;
            unchanged &= index < displayed.Count && ReferenceEquals(entry, displayed[index]);
        }

        // The listing has no content timestamps. Retain the bindings and current
        // icons, but a refresh still requests fresh thumbnails asynchronously.
        return unchanged ? displayed : entries;
    }
}
