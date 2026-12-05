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

        using var visibility = WindowsPlaceholderVisibility.Expose();
        var matches = new List<FolderSnapshotEntry>();
        var folders = new Stack<(string Path, bool IsRoot, bool OnDiskOnly)>();
        folders.Push((folder, true, false));
        var failed = false;
        var incomplete = false;

        while (folders.TryPop(out var current))
        {
            cancellationToken.ThrowIfCancellationRequested();
            try
            {
                if (current.OnDiskOnly)
                {
                    foreach (var entry in WindowsCloudDirectory.ReadLocalEntries(current.Path, cancellationToken))
                    {
                        cancellationToken.ThrowIfCancellationRequested();
                        if (!Visit(entry.Name, entry.FullPath, entry.Attributes, onDiskOnly: true)) continue;
                        matches.Add(entry.Snapshot(sortOrder));
                        if (matches.Count == FolderSearch.MaxResults) return Result(limitReached: true);
                    }
                    continue;
                }
                // Enumerate lazily so cancellation and the result limit also bound work
                // in very large individual directories.
                foreach (var entry in new DirectoryInfo(current.Path)
                             .EnumerateFileSystemInfos("*", SearchOptions))
                {
                    cancellationToken.ThrowIfCancellationRequested();
                    FileAttributes attributes;
                    try
                    {
                        attributes = entry.Attributes;
                    }
                    catch (Exception exception) when (FileSystemFolderEntry.IsFileSystemError(exception))
                    {
                        incomplete = true;
                        continue;
                    }

                    if (!Visit(entry.Name, entry.FullName, attributes, onDiskOnly: false)) continue;
                    matches.Add(FileSystemFolderEntry.Read(entry, attributes, sortOrder));
                    if (matches.Count == FolderSearch.MaxResults) return Result(limitReached: true);
                }
            }
            catch (Exception exception) when (FileSystemFolderEntry.IsFileSystemError(exception))
            {
                if (current.IsRoot)
                    failed = true;
                else
                    incomplete = true;
            }
        }

        return Result(limitReached: false);

        bool Visit(string name, string path, FileAttributes attributes, bool onDiskOnly)
        {
            if ((attributes & FileAttributes.Hidden) != 0) return false;
            if ((attributes & FileAttributes.Directory) != 0 && !FileSystemFolderEntry.MayRecallContent(attributes))
            {
                var reparse = (attributes & FileAttributes.ReparsePoint) != 0;
                if (!reparse || OperatingSystem.IsWindowsVersionAtLeast(10, 0, 16299))
                    folders.Push((path, false, onDiskOnly || reparse));
            }
            return name.Contains(search, StringComparison.CurrentCultureIgnoreCase);
        }

        RecursiveSearchResult Result(bool limitReached)
        {
            matches.Sort((left, right) => FolderSnapshotEntry.Compare(left, right, sortOrder, foldersFirst));
            return new RecursiveSearchResult(matches.ToArray(), failed, incomplete, limitReached);
        }
    }
}
