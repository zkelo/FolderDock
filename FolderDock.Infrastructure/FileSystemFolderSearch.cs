using System.IO.Enumeration;
using FolderDock.Core;

namespace FolderDock.Infrastructure;

public sealed class FileSystemFolderSearch : IFolderSearch
{
    public Task<RecursiveSearchResult> SearchAsync(
        string folder, string? query, FolderSortOrder sortOrder = FolderSortOrder.Name,
        bool foldersFirst = true, CancellationToken cancellationToken = default) =>
        Task.Run(() => Search(folder, query, sortOrder, foldersFirst, cancellationToken), cancellationToken);

    private static RecursiveSearchResult Search(
        string folder, string? query, FolderSortOrder sortOrder, bool foldersFirst, CancellationToken cancellationToken)
    {
        cancellationToken.ThrowIfCancellationRequested();
        var search = FolderSearch.NormalizeQuery(query);
        if (search.Length == 0)
            return new RecursiveSearchResult([], false, false, false);

        return new Traversal(search, sortOrder, cancellationToken).Run(folder, foldersFirst);
    }

    private sealed class Traversal(string query, FolderSortOrder sortOrder, CancellationToken cancellationToken)
    {
        private readonly Stack<string> _pending = new();
        private readonly List<FolderSnapshotEntry> _matches = new();
        private bool _failed;
        private bool _incomplete;

        private bool LimitReached => _matches.Count == FolderSearch.MaxResults;

        public RecursiveSearchResult Run(string root, bool foldersFirst)
        {
            ScanDirectory(root, isRoot: true);
            while (!LimitReached && _pending.TryPop(out var folder))
                ScanDirectory(folder, isRoot: false);

            var ordered = FolderSnapshotEntry.InDisplayOrder(_matches, sortOrder, foldersFirst, cancellationToken);
            return new RecursiveSearchResult(ordered, _failed, _incomplete, LimitReached);
        }

        private void ScanDirectory(string folder, bool isRoot)
        {
            try
            {
                // Enumerate lazily so cancellation and the limit also bound work in a single directory.
                foreach (var match in FileSystemFolderEntry.EnumerateVisible(folder, cancellationToken, ReadMatch))
                {
                    if (match is null) continue;
                    _matches.Add(match);
                    if (LimitReached) return;
                }
            }
            catch (Exception exception) when (FileSystemFolderEntry.IsFileSystemError(exception))
            {
                if (isRoot)
                    _failed = true;
                else
                    _incomplete = true;
            }
        }

        private FolderSnapshotEntry? ReadMatch(ref FileSystemEntry entry)
        {
            var match = FolderSearch.MatchesName(entry.FileName, query)
                ? FileSystemFolderEntry.Read(ref entry)
                : null;

            if (entry.IsDirectory && (entry.Attributes & FileAttributes.ReparsePoint) == 0)
                _pending.Push(match?.FullPath ?? entry.ToFullPath());

            return match;
        }
    }
}
