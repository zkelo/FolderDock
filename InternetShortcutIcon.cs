using System;
using System.Diagnostics;
using System.Globalization;
using System.IO;
using System.Runtime.InteropServices;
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
            string? shortcut = GetLocalFile(shortcutPath);
            if (shortcut is null || !IsLocalZone(shortcut)) return null;

            return ReadConfiguredIcon(shortcut, size);
        }
        catch (Exception exception) when (exception is COMException or IOException or
            UnauthorizedAccessException or ArgumentException)
        {
            Debug.WriteLine($"FolderDock: Internet shortcut icon unavailable: {exception.Message}");
            return null;
        }
    }

    private static ShellIcon? ReadConfiguredIcon(string shortcut, int size)
    {
        string? location = ReadSetting(shortcut, "IconFile", 32768);
        if (string.IsNullOrEmpty(location)) return null;

        string? resource = GetLocalFile(Environment.ExpandEnvironmentVariables(location));
        if (resource is null) return null;

        string? indexText = ReadSetting(shortcut, "IconIndex", 32);
        if (indexText is null) return null;
        int index = 0;
        if (indexText.Length > 0 &&
            !int.TryParse(indexText, NumberStyles.Integer, CultureInfo.InvariantCulture, out index))
            return null;

        return ExtractIcon(resource, index, size);
    }

    private static ShellIcon? ExtractIcon(string resource, int index, int size)
    {
        // Extract the selected icon resource without launching the shortcut or its target.
        int result = SHDefExtractIconW(resource, index, 0, out var icon, IntPtr.Zero, (uint)size);
        try { return result == 0 && icon != IntPtr.Zero ? ShellIcon.CopyIcon(icon) : null; }
        finally { if (icon != IntPtr.Zero) DestroyIcon(icon); }
    }

    private static string? ReadSetting(string path, string key, int capacity)
    {
        var buffer = new StringBuilder(capacity);
        uint length = GetPrivateProfileStringW("InternetShortcut", key, "", buffer, (uint)capacity, path);
        return length < capacity - 1 ? buffer.ToString() : null;
    }

    private static bool IsLocalZone(string path)
    {
        const uint requireSavedFileCheck = 0x400;
        CoInternetCreateSecurityManager(IntPtr.Zero, out var manager, 0);
        try
        {
            manager.MapUrlToZone(new Uri(path).AbsoluteUri, out uint zone, requireSavedFileCheck);
            return zone == 0; // URLZONE_LOCAL_MACHINE
        }
        finally { Marshal.ReleaseComObject(manager); }
    }

    private static string? GetLocalFile(string path)
    {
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

    [DllImport("kernel32.dll", ExactSpelling = true, CharSet = CharSet.Unicode)]
    private static extern uint GetPrivateProfileStringW(string section, string key, string defaultValue,
        [Out] StringBuilder value, uint capacity, string file);

    [DllImport("urlmon.dll", ExactSpelling = true, PreserveSig = false)]
    private static extern void CoInternetCreateSecurityManager(IntPtr services,
        out IInternetSecurityManager manager, uint reserved);

    [ComImport, Guid("79EAC9EE-BAF9-11CE-8C82-00AA004BA90B"),
        InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    private interface IInternetSecurityManager
    {
        void SetSecuritySite(IntPtr site);
        void GetSecuritySite(out IntPtr site);
        void MapUrlToZone([MarshalAs(UnmanagedType.LPWStr)] string url, out uint zone, uint flags);
    }

    [DllImport("shell32.dll", ExactSpelling = true, CharSet = CharSet.Unicode)]
    private static extern int SHDefExtractIconW(string file, int index, uint flags,
        out IntPtr largeIcon, IntPtr smallIcon, uint size);

    [DllImport("user32.dll")]
    private static extern bool DestroyIcon(IntPtr icon);
}
