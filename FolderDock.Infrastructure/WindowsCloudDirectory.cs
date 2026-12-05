using System.Runtime.InteropServices;
using System.Text;
using FolderDock.Core;
using Microsoft.Win32.SafeHandles;

namespace FolderDock.Infrastructure;

internal static class WindowsCloudDirectory
{
    internal readonly record struct Entry(string Name, string FullPath, FileAttributes Attributes,
        long CreationTime, long LastWriteTime)
    {
        public FolderSnapshotEntry Snapshot(FolderSortOrder sort) => new(Name, FullPath,
            (Attributes & FileAttributes.Directory) != 0, sort switch
            {
                FolderSortOrder.DateAdded => DateTime.FromFileTimeUtc(CreationTime),
                FolderSortOrder.DateModified => DateTime.FromFileTimeUtc(LastWriteTime),
                _ => null
            }, FileSystemFolderEntry.MayRecallContent(Attributes));
    }

    public static IEnumerable<Entry> ReadLocalEntries(string path, CancellationToken token)
    {
        const uint listAndReadAttributes = 0x81, shareReadWriteDelete = 7, openExisting = 3;
        const uint backupSemantics = 0x02000000, openReparsePoint = 0x00200000, openNoRecall = 0x00100000;
        // Inspect and enumerate the same directory object, without resolving a junction.
        using var directory = CreateFileW(path, listAndReadAttributes, shareReadWriteDelete, 0,
            openExisting, backupSemantics | openReparsePoint | openNoRecall, 0);
        if (directory.IsInvalid || !CanEnumerate(directory)) yield break;

        const int fileDirectoryInformation = 1, onDiskEntriesOnly = 8;
        const int noMoreFiles = unchecked((int)0x80000006), noSuchFile = unchecked((int)0xc000000f);
        var buffer = new byte[16384];
        while (true)
        {
            token.ThrowIfCancellationRequested();
            // Ask the virtualization filter to return physical directory entries, even if a
            // provider changes the directory's population state after the metadata check.
            var status = NtQueryDirectoryFileEx(directory, 0, 0, 0, out var io, buffer, buffer.Length,
                fileDirectoryInformation, onDiskEntriesOnly, 0);
            if (status is noMoreFiles or noSuchFile) yield break;
            if (status != 0 || io.Information > (nuint)buffer.Length)
                throw new IOException($"Could not enumerate local directory entries (NTSTATUS 0x{status:X8}).");
            if (io.Information == 0) yield break;
            foreach (var entry in ParseEntries(path, buffer, (int)io.Information)) yield return entry;
        }
    }

    private static bool CanEnumerate(SafeFileHandle directory)
    {
        const int fileAttributeTagInfo = 9;
        if (!GetFileInformationByHandleEx(directory, fileAttributeTagInfo, out var tag, 2 * sizeof(uint)) ||
            (tag.Attributes & FileAttributes.Directory) == 0 || FileSystemFolderEntry.MayRecallContent(tag.Attributes))
            return false;
        if ((tag.Attributes & FileAttributes.ReparsePoint) == 0) return true;
        const uint nameSurrogate = 0x20000000;
        if ((tag.ReparseTag & nameSurrogate) != 0) return false;
        const uint placeholder = 1, partial = 0x10, partiallyOnDisk = 0x20;
        try
        {
            var state = CfGetPlaceholderStateFromAttributeTag(tag.Attributes, tag.ReparseTag);
            return (state & (placeholder | partial | partiallyOnDisk)) == placeholder;
        }
        catch (Exception error) when (error is DllNotFoundException or EntryPointNotFoundException)
        {
            return false; // Without Cloud Files the reparse directory cannot be classified.
        }
    }

    private static IEnumerable<Entry> ParseEntries(string directory, byte[] buffer, int length)
    {
        // FILE_DIRECTORY_INFORMATION has a 64-byte header followed by a counted UTF-16 name.
        const int header = 64;
        for (var offset = 0; ; )
        {
            if (length - offset < header) throw new IOException("Incomplete directory record.");
            var next = BitConverter.ToInt32(buffer, offset);
            var nameBytes = BitConverter.ToInt32(buffer, offset + 60);
            var extent = next == 0 ? length - offset : next;
            if (extent < header || extent > length - offset || nameBytes <= 0 ||
                nameBytes > extent - header || (nameBytes & 1) != 0)
                throw new IOException("Invalid directory record length.");
            var name = Encoding.Unicode.GetString(buffer, offset + header, nameBytes);
            if (name is not "." and not ".." && Path.GetFileName(name) == name && !Path.IsPathRooted(name))
                yield return new Entry(name, Path.Combine(directory, name),
                    (FileAttributes)BitConverter.ToUInt32(buffer, offset + 56),
                    BitConverter.ToInt64(buffer, offset + 8), BitConverter.ToInt64(buffer, offset + 24));
            if (next == 0) yield break;
            offset += next;
        }
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct AttributeTag { public FileAttributes Attributes; public uint ReparseTag; }

    [StructLayout(LayoutKind.Sequential)]
    private struct IoStatusBlock { public nint Status; public nuint Information; }

    [DllImport("kernel32.dll", CharSet = CharSet.Unicode, ExactSpelling = true)]
    private static extern SafeFileHandle CreateFileW(string path, uint access, uint share, nint security,
        uint disposition, uint flags, nint template);

    [DllImport("kernel32.dll", ExactSpelling = true)]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static extern bool GetFileInformationByHandleEx(SafeFileHandle file, int infoClass,
        out AttributeTag info, uint size);

    [DllImport("cldapi.dll", ExactSpelling = true)]
    private static extern uint CfGetPlaceholderStateFromAttributeTag(FileAttributes attributes, uint tag);

    [DllImport("ntdll.dll", ExactSpelling = true)]
    private static extern int NtQueryDirectoryFileEx(SafeFileHandle file, nint completionEvent,
        nint apcRoutine, nint apcContext, out IoStatusBlock io, [Out] byte[] buffer, int length,
        int infoClass, int queryFlags, nint filter);
}
