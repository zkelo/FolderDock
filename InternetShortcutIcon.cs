using System;
using System.Diagnostics;
using System.IO;
using System.Runtime.InteropServices;
using System.Runtime.InteropServices.ComTypes;
using System.Text;

namespace FolderDock;

internal static class InternetShortcutIcon
{
    internal static ShellIcon? TryRead(string shortcutPath, int size)
    {
        if (!Path.GetExtension(shortcutPath).Equals(".url", StringComparison.OrdinalIgnoreCase))
            return null;

        try
        {
            var shortcut = (IPersistFile)new InternetShortcut();
            try
            {
                shortcut.Load(shortcutPath, 0); // STGM_READ
                var location = new StringBuilder(32768);
                var extractor = (IExtractIconW)shortcut;
                const uint notFileName = 0x8;
                if (extractor.GetIconLocation(0, location, (uint)location.Capacity, out int index,
                        out uint flags) != 0 || (flags & notFileName) != 0)
                    return null;

                string? resource = GetLocalResource(location.ToString());
                if (resource is null) return null;

                // S_FALSE asks the Shell to extract the resource from this file and index.
                int result = extractor.Extract(resource, (uint)index, out var icon, IntPtr.Zero, (uint)size);
                try
                {
                    if (result == 1)
                        return ReadResource(resource, index, size, flags);
                    return result == 0 && icon != IntPtr.Zero ? ShellIcon.CopyIcon(icon) : null;
                }
                finally { if (icon != IntPtr.Zero) DestroyIcon(icon); }
            }
            finally { Marshal.ReleaseComObject(shortcut); }
        }
        catch (Exception exception) when (exception is COMException or InvalidCastException or
            IOException or UnauthorizedAccessException or ArgumentException)
        {
            Debug.WriteLine($"FolderDock: Internet shortcut icon unavailable: {exception.Message}");
            return null;
        }
    }

    private static string? GetLocalResource(string location)
    {
        var path = Environment.ExpandEnvironmentVariables(location);
        if (!Path.IsPathFullyQualified(path) || path.Length < 3 || !char.IsAsciiLetter(path[0]) ||
            path[1] != ':') return null;

        path = Path.GetFullPath(path);
        string root = Path.GetPathRoot(path)!;
        if (new DriveInfo(root).DriveType is not (DriveType.Fixed or DriveType.Removable or
            DriveType.CDRom or DriveType.Ram)) return null;

        // A path on a local drive can cross into a network share through a reparse point.
        string current = root;
        foreach (var component in path[root.Length..].Split(Path.DirectorySeparatorChar))
        {
            current = Path.Combine(current, component);
            if ((File.GetAttributes(current) & FileAttributes.ReparsePoint) != 0) return null;
        }
        return path;
    }

    private static ShellIcon? ReadResource(string resource, int index, int size, uint flags)
    {
        const uint simulateDocument = 0x1;
        int result = SHDefExtractIconW(resource, index, flags & simulateDocument,
            out var icon, IntPtr.Zero, (uint)size);
        try { return result == 0 && icon != IntPtr.Zero ? ShellIcon.CopyIcon(icon) : null; }
        finally { if (icon != IntPtr.Zero) DestroyIcon(icon); }
    }

    [ComImport, Guid("FBF23B40-E3F0-101B-8488-00AA003E56F8")]
    private class InternetShortcut { }

    [ComImport, Guid("000214FA-0000-0000-C000-000000000046"),
        InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    private interface IExtractIconW
    {
        [PreserveSig] int GetIconLocation(uint flags, [Out, MarshalAs(UnmanagedType.LPWStr)] StringBuilder file,
            uint capacity, out int index, out uint outputFlags);
        [PreserveSig] int Extract([MarshalAs(UnmanagedType.LPWStr)] string file, uint index,
            out IntPtr largeIcon, IntPtr smallIcon, uint size);
    }

    [DllImport("shell32.dll", ExactSpelling = true, CharSet = CharSet.Unicode)]
    private static extern int SHDefExtractIconW(string file, int index, uint flags,
        out IntPtr largeIcon, IntPtr smallIcon, uint size);

    [DllImport("user32.dll")]
    private static extern bool DestroyIcon(IntPtr icon);
}
