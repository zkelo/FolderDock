using System.IO.Enumeration;
using System.Security;
using FolderDock.Core;

namespace FolderDock.Infrastructure;

internal static class FileSystemFolderEntry
{
    private static readonly EnumerationOptions Enumeration = new()
    {
        AttributesToSkip = 0,
        IgnoreInaccessible = false,
        BufferSize = 16 * 1024
    };

    // Filter before allocating names, paths or snapshots. Check cancellation
    // even in runs of hidden entries or files that do not match a search.
    public static IEnumerable<T> EnumerateVisible<T>(string folder, CancellationToken token,
        FileSystemEnumerable<T>.FindTransform transform)
    {
        token.ThrowIfCancellationRequested();
        var records = new FileSystemEnumerable<T>(folder, transform, Enumeration)
        {
            ShouldIncludePredicate = (ref FileSystemEntry entry) =>
            {
                token.ThrowIfCancellationRequested();
                return (entry.Attributes & FileAttributes.Hidden) == 0;
            }
        };

        // FileSystemEnumerable opens the directory in its constructor.
        // Defer that until the caller starts consuming the sequence.
        foreach (var record in records) yield return record;
    }

    // Windows supplies both timestamps in the same directory record.
    public static FolderSnapshotEntry Read(ref FileSystemEntry entry) =>
        new(entry.FileName.ToString(), entry.ToFullPath(), entry.IsDirectory,
            ReadTimestamp(ref entry, creation: false), ReadTimestamp(ref entry, creation: true));

    private static DateTime? ReadTimestamp(ref FileSystemEntry entry, bool creation)
    {
        try
        {
            return (creation ? entry.CreationTimeUtc : entry.LastWriteTimeUtc).UtcDateTime;
        }
        catch (Exception exception) when (IsFileSystemError(exception))
        {
            // An unrepresentable timestamp sorts last without hiding the entry.
            return null;
        }
    }

    public static bool IsFileSystemError(Exception exception) =>
        exception is IOException or UnauthorizedAccessException or ArgumentException
            or NotSupportedException or SecurityException;
}
