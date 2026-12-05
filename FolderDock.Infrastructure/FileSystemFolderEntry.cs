using System.Security;
using FolderDock.Core;

namespace FolderDock.Infrastructure;

internal static class FileSystemFolderEntry
{
    public static FolderSnapshotEntry Read(FileSystemInfo entry, FileAttributes attributes, FolderSortOrder order)
        => new(entry.Name, entry.FullName, (attributes & FileAttributes.Directory) != 0,
            ReadSortTimestamp(entry, order), UseFileTypeIcon: MayRecallContent(attributes));

    public static bool MayRecallContent(FileAttributes attributes)
    {
        const FileAttributes recallOnOpen = (FileAttributes)0x40000;
        const FileAttributes recallOnDataAccess = (FileAttributes)0x400000;
        return (attributes & (FileAttributes.Offline | recallOnOpen | recallOnDataAccess)) != 0;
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
