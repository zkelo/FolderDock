using System;
using System.Diagnostics;
using System.IO;
using System.Runtime.InteropServices;
using System.Runtime.InteropServices.ComTypes;
using System.Security;
using System.Text;
using FolderDock.Infrastructure;

namespace FolderDock;

internal static class ShellFolderLink
{
    // Windows accepts up to 32767 characters in a Unicode process command line, including its terminator.
    private const int ArgumentBufferSize = 32768;
    private const int FolderIconIndex = 3;
    private const int MaxDescriptionLength = 1023; // INFOTIPSIZE, excluding the terminator.

    internal static string Create(string folderPath, string outputDirectory, string executable,
        Func<string, string> formatDriveName)
    {
        Directory.CreateDirectory(outputDirectory);
        var folder = Path.GetFullPath(folderPath).TrimEnd(Path.DirectorySeparatorChar);
        var leaf = folder[(folder.LastIndexOf(Path.DirectorySeparatorChar) + 1)..];
        var isDriveRoot = leaf.Length == 2 && leaf[1] == ':';
        var name = isDriveRoot ? formatDriveName(leaf[..1]) : leaf;
        // An unquoted drive root reaches both Windows argv and redirected activation as an absolute path.
        var arguments = isDriveRoot ? $"--folder {folder}\\" : $"--folder \"{folder}\"";
        var aumid = FolderAumid.For(folderPath);
        // An unpublished link lives below the store so readers only enumerate complete .lnk files.
        var stagingDirectory = Directory.CreateDirectory(Path.Combine(outputDirectory, Guid.NewGuid().ToString("N")));
        var staging = Path.Combine(stagingDirectory.FullName, "pin.lnk");
        try
        {
            Write(staging, executable, arguments, folderPath, aumid);
            return Publish(staging, outputDirectory, name, aumid[^6..]);
        }
        finally
        {
            try
            {
                File.Delete(staging);
                stagingDirectory.Delete();
            }
            catch (Exception exception) when (exception is IOException or UnauthorizedAccessException)
            {
                Trace.WriteLine($"FolderDock: could not clean up temporary shortcut: {exception}");
            }
        }
    }

    private static void Write(string path, string executable, string arguments, string folder, string aumid)
    {
        var link = (IShellLinkW)new CShellLink();
        try
        {
            link.SetPath(executable);
            link.SetArguments(arguments);
            link.SetWorkingDirectory(Path.GetDirectoryName(executable)!);
            link.SetDescription(Truncate($"FolderDock: {folder}", MaxDescriptionLength));
            link.SetIconLocation(Path.Combine(Environment.SystemDirectory, "imageres.dll"), FolderIconIndex);
            WriteAumid(link, aumid);
            ((IPersistFile)link).Save(path, false);
        }
        finally { Marshal.FinalReleaseComObject(link); }
    }

    private static string Publish(string staging, string directory, string name, string hash)
    {
        for (var index = 0; ; index++)
        {
            var suffix = index switch { 0 => "", 1 => $" ({hash})", _ => $" ({hash}-{index})" };
            // Reserve room for the suffix and extension within a Windows filename component.
            var stem = Truncate(name, 255 - suffix.Length - ".lnk".Length);
            var path = Path.Combine(directory, stem + suffix + ".lnk");
            try
            {
                File.Move(staging, path, overwrite: false);
                return path;
            }
            catch (IOException exception) when ((exception.HResult & 0xFFFF) is 80 or 183)
            {
                // A previous pin or another creator owns this name. Keep the existing link intact.
            }
        }
    }

    private static string Truncate(string text, int limit)
    {
        if (text.Length <= limit) return text;
        if (char.IsHighSurrogate(text[limit - 1])) limit--;
        return text[..limit];
    }

    internal static string? ReadFolder(string path)
    {
        IShellLinkW? link = null;
        try
        {
            link = (IShellLinkW)new CShellLink();
            ((IPersistFile)link).Load(path, 0 /* STGM_READ */);
            var arguments = new StringBuilder(ArgumentBufferSize);
            link.GetArguments(arguments, arguments.Capacity);
            return CommandLine.FolderFrom(arguments.ToString());
        }
        catch (Exception exception) when (exception is COMException or IOException or
            UnauthorizedAccessException or ArgumentException or SecurityException)
        {
            Trace.WriteLine($"FolderDock: shortcut could not be read: {exception}");
            return null;
        }
        finally
        {
            if (link is not null) Marshal.FinalReleaseComObject(link);
        }
    }

    private static void WriteAumid(IShellLinkW link, string aumid)
    {
        var store = (IPropertyStore)link;
        var key = PropertyKey.AppUserModelId;
        using var value = PropVariant.FromString(aumid);
        store.SetValue(ref key, value);
        store.Commit();
    }

    [ComImport, Guid("00021401-0000-0000-C000-000000000046")]
    private class CShellLink { }

    [ComImport, InterfaceType(ComInterfaceType.InterfaceIsIUnknown),
     Guid("000214F9-0000-0000-C000-000000000046")]
    private interface IShellLinkW
    {
        void GetPath([Out, MarshalAs(UnmanagedType.LPWStr)] StringBuilder pszFile,
            int cch, IntPtr pfd, uint fFlags);
        void GetIDList(out IntPtr ppidl);
        void SetIDList(IntPtr pidl);
        void GetDescription([Out, MarshalAs(UnmanagedType.LPWStr)] StringBuilder pszName, int cch);
        void SetDescription([MarshalAs(UnmanagedType.LPWStr)] string pszName);
        void GetWorkingDirectory([Out, MarshalAs(UnmanagedType.LPWStr)] StringBuilder pszDir, int cch);
        void SetWorkingDirectory([MarshalAs(UnmanagedType.LPWStr)] string pszDir);
        void GetArguments([Out, MarshalAs(UnmanagedType.LPWStr)] StringBuilder pszArgs, int cch);
        void SetArguments([MarshalAs(UnmanagedType.LPWStr)] string pszArgs);
        void GetHotkey(out ushort pwHotkey);
        void SetHotkey(ushort wHotkey);
        void GetShowCmd(out int piShowCmd);
        void SetShowCmd(int iShowCmd);
        void GetIconLocation([Out, MarshalAs(UnmanagedType.LPWStr)] StringBuilder pszIconPath,
            int cch, out int piIcon);
        void SetIconLocation([MarshalAs(UnmanagedType.LPWStr)] string pszIconPath, int iIcon);
        void SetRelativePath([MarshalAs(UnmanagedType.LPWStr)] string pszPathRel, uint dwReserved);
        void Resolve(IntPtr hwnd, uint fFlags);
        void SetPath([MarshalAs(UnmanagedType.LPWStr)] string pszFile);
    }
}
