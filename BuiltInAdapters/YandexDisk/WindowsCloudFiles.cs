using System;
using System.Buffers;
using System.Buffers.Binary;
using System.Runtime.InteropServices;
using Microsoft.Win32.SafeHandles;

namespace FolderDock.BuiltInAdapters;

internal static class WindowsCloudFiles
{
    // CF_SYNC_ROOT_STANDARD_INFO starts with a file ID, two four-byte policy
    // structs and three four-byte enum values, then the two WCHAR[256] fields.
    private const int NameOffset = sizeof(long) + 5 * sizeof(uint);
    private const int NameBytes = 256 * sizeof(char);
    private const int RootBufferSize = NameOffset + 2 * NameBytes + sizeof(uint) + 65536 + 8;
    private const int StandardRootInfo = 1;

    public static CloudRootRegistration? ReadRegistration(string path)
    {
        if (!OperatingSystem.IsWindows()) return null;

        var buffer = ArrayPool<byte>.Shared.Rent(RootBufferSize);
        try
        {
            if (CfGetSyncRootInfoByPath(path, StandardRootInfo, buffer, RootBufferSize, out var length) < 0 ||
                length < NameOffset + NameBytes || length > RootBufferSize) return null;
            var name = MemoryMarshal.Cast<byte, char>(buffer.AsSpan(NameOffset, NameBytes));
            var end = name.IndexOf('\0');
            return end >= 0 ? new CloudRootRegistration(BinaryPrimitives.ReadInt64LittleEndian(buffer),
                new string(name[..end])) : null;
        }
        finally
        {
            // The trailing provider-defined root identity is never interpreted.
            ArrayPool<byte>.Shared.Return(buffer);
        }
    }

    public static string? ReadProviderId(string path) =>
        OperatingSystem.IsWindows() ? CloudShellProperties.ReadProviderId(path) : null;

    public static CloudFileMetadata? ReadMetadata(string path)
    {
        if (!OperatingSystem.IsWindows()) return null;
        const uint readAttributes = 0x80, shareReadWriteDelete = 0x7, openExisting = 3;
        const uint backupSemantics = 0x02000000, openReparsePoint = 0x00200000, openNoRecall = 0x00100000;
        using var handle = CreateFileW(path, readAttributes, shareReadWriteDelete, 0, openExisting,
            backupSemantics | openReparsePoint | openNoRecall, 0);
        const int fileAttributeTagInfo = 9;
        if (handle.IsInvalid || !GetFileInformationByHandleEx(handle, fileAttributeTagInfo, out var tag,
            (uint)Marshal.SizeOf<FileAttributeTagInfo>())) return null;
        var state = CfGetPlaceholderStateFromAttributeTag(tag.Attributes, tag.ReparseTag);
        const uint reparsePoint = 0x400, placeholder = 1;
        if (state == uint.MaxValue || ((tag.Attributes & reparsePoint) != 0 && (state & placeholder) == 0)) return null;

        var properties = CloudShellProperties.Read(path);
        return new CloudFileMetadata(tag.Attributes, state, properties.Transfer, properties.Availability);
    }

    [DllImport("cldapi.dll", CharSet = CharSet.Unicode, ExactSpelling = true)]
    private static extern int CfGetSyncRootInfoByPath(string path, int infoClass,
        [Out] byte[] buffer, int bufferLength, out uint returnedLength);

    [DllImport("cldapi.dll", ExactSpelling = true)]
    private static extern uint CfGetPlaceholderStateFromAttributeTag(uint attributes, uint reparseTag);

    [DllImport("kernel32.dll", CharSet = CharSet.Unicode, ExactSpelling = true)]
    private static extern SafeFileHandle CreateFileW(string path, uint access, uint sharing,
        nint security, uint disposition, uint flags, nint template);

    [StructLayout(LayoutKind.Sequential)]
    private struct FileAttributeTagInfo
    {
        public uint Attributes;
        public uint ReparseTag;
    }

    [DllImport("kernel32.dll", ExactSpelling = true)]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static extern bool GetFileInformationByHandleEx(SafeFileHandle file, int infoClass,
        out FileAttributeTagInfo info, uint bufferSize);
}
