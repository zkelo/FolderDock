using System.Security;
using FolderDock.Core;

namespace FolderDock.Infrastructure;

internal readonly struct FileSystemFolderEntry(FileSystemInfo item, FileAttributes? attributes)
{
    private static readonly EnumerationOptions Enumeration = new()
    {
        AttributesToSkip = 0,
        IgnoreInaccessible = false,
        RecurseSubdirectories = false,
        ReturnSpecialDirectories = false
    };

    public string Name => item.Name;
    public string FullPath => item.FullName;
    public bool HasAttributes => attributes.HasValue;
    public bool CanDescend => attributes is { } flags && IsDirectory && (flags & FileAttributes.ReparsePoint) == 0;

    // A direct listing can still show the enumerated type when attributes are unavailable.
    private bool IsDirectory => attributes is { } flags
        ? (flags & FileAttributes.Directory) != 0
        : item is DirectoryInfo;

    public FolderSnapshotEntry Read(FolderSortOrder order) =>
        new(Name, FullPath, IsDirectory, ReadSortTimestamp(item, order));

    public static IEnumerable<FileSystemFolderEntry> EnumerateVisible(string folder, CancellationToken token)
    {
        token.ThrowIfCancellationRequested();
        foreach (var entry in new DirectoryInfo(folder).EnumerateFileSystemInfos("*", Enumeration))
        {
            token.ThrowIfCancellationRequested();
            var flags = ReadAttributes(entry);
            if ((flags.GetValueOrDefault() & FileAttributes.Hidden) == 0)
                yield return new FileSystemFolderEntry(entry, flags);
        }
    }

    private static FileAttributes? ReadAttributes(FileSystemInfo entry)
    {
        try
        {
            return entry.Attributes;
        }
        catch (Exception exception) when (IsFileSystemError(exception))
        {
            return null;
        }
    }

    private static DateTime? ReadSortTimestamp(FileSystemInfo entry, FolderSortOrder order)
    {
        try
        {
            return order switch
            {
                FolderSortOrder.DateAdded => entry.CreationTimeUtc,
                FolderSortOrder.DateModified => entry.LastWriteTimeUtc,
                _ => null
            };
        }
        catch (Exception exception) when (IsFileSystemError(exception))
        {
            // A missing timestamp sorts after the known dates without hiding the entry.
            return null;
        }
    }

    public static bool IsFileSystemError(Exception exception) =>
        exception is IOException or UnauthorizedAccessException or ArgumentException
            or NotSupportedException or SecurityException;
}
