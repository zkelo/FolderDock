using System;
using System.IO;
using System.Runtime.InteropServices;

namespace FolderDock;

internal static class FileTypeIcon
{
    internal static ShellIcon Read(string name, bool directory)
    {
        const uint icon = 0x100, useFileAttributes = 0x10;
        var attributes = directory ? FileAttributes.Directory : FileAttributes.Normal;
        var example = directory ? "folder" : "file" + Path.GetExtension(name);
        if (SHGetFileInfoW(example, attributes, out var item, (uint)Marshal.SizeOf<ShellFileInfo>(),
                icon | useFileAttributes) == 0 || item.Icon == IntPtr.Zero)
            throw new IOException("Windows could not supply a file-type icon.");
        try { return ShellIcon.CopyIcon(item.Icon); }
        finally { DestroyIcon(item.Icon); }
    }

    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    private struct ShellFileInfo
    {
        public IntPtr Icon;
        public int IconIndex;
        public uint Attributes;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 260)] public string DisplayName;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 80)] public string TypeName;
    }

    [DllImport("shell32.dll", CharSet = CharSet.Unicode, ExactSpelling = true)]
    private static extern nuint SHGetFileInfoW(string path, FileAttributes attributes,
        out ShellFileInfo info, uint size, uint flags);

    [DllImport("user32.dll")]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static extern bool DestroyIcon(IntPtr icon);
}
