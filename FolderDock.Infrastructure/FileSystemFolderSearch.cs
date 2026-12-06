using FolderDock.Core;

namespace FolderDock.Infrastructure;

public sealed class FileSystemFolderSearch : IFolderSearch
{
    private static readonly EnumerationOptions SearchOptions = new()
    {
        AttributesToSkip = 0,
        IgnoreInaccessible = false,
        RecurseSubdirectories = false,
        ReturnSpecialDirectories = false
    };

    public Task<RecursiveSearchResult> SearchAsync(
        string folder, string? query, FolderSortOrder sortOrder = FolderSortOrder.Name,
        bool foldersFirst = true, CancellationToken cancellationToken = default) =>
        Task.Run(() => Search(folder, query, sortOrder, foldersFirst, cancellationToken), cancellationToken);

    private static RecursiveSearchResult Search(
        string folder, string? query, FolderSortOrder sortOrder, bool foldersFirst, CancellationToken cancellationToken)
    {
        cancellationToken.ThrowIfCancellationRequested();
        var search = query?.Trim() ?? "";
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

            _matches.Sort((left, right) => FolderSnapshotEntry.Compare(left, right, sortOrder, foldersFirst));
            return new RecursiveSearchResult(_matches.ToArray(), _failed, _incomplete, LimitReached);
        }

        private void ScanDirectory(string folder, bool isRoot)
        {
            cancellationToken.ThrowIfCancellationRequested();
            try
            {
                // Enumerate lazily so cancellation and the limit also bound work in a single directory.
                foreach (var entry in new DirectoryInfo(folder).EnumerateFileSystemInfos("*", SearchOptions))
                {
                    cancellationToken.ThrowIfCancellationRequested();
                    VisitEntry(entry);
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

        private void VisitEntry(FileSystemInfo entry)
        {
            FileAttributes attributes;
            try
            {
                attributes = entry.Attributes;
            }
            catch (Exception exception) when (FileSystemFolderEntry.IsFileSystemError(exception))
            {
                _incomplete = true;
                return;
            }

            if ((attributes & FileAttributes.Hidden) != 0) return;

            var isDirectory = (attributes & FileAttributes.Directory) != 0;
            if (entry.Name.Contains(query, StringComparison.CurrentCultureIgnoreCase))
                _matches.Add(FileSystemFolderEntry.Read(entry, isDirectory, sortOrder));

            // Matching directories are searched too, but links and junctions are never followed.
            if (isDirectory && !LimitReached && (attributes & FileAttributes.ReparsePoint) == 0)
                _pending.Push(entry.FullName);
        }
    }
}
