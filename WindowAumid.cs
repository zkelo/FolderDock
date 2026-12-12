using System;
using System.Runtime.InteropServices;

namespace FolderDock;

// The taskbar matches each window to its shortcut using the AppUserModelID
// stored in the property store for that HWND.
internal static class WindowAumid
{
    // The manager and the Start menu shortcut share the application ID.
    public const string AppId = "FolderDock.App";

    public static void Apply(IntPtr hwnd, string aumid)
    {
        try
        {
            var iid = new Guid("886D8EEB-8CF2-4446-8D02-CDBA1DBDCF99"); // IPropertyStore
            SHGetPropertyStoreForWindow(hwnd, ref iid, out var store);
            try
            {
                var key = PropertyKey.AppUserModelId;
                using var value = PropVariant.FromString(aumid);
                store.SetValue(ref key, value);
                store.Commit();
            }
            finally
            {
                Marshal.ReleaseComObject(store);
            }
        }
        catch
        {
            // The window keeps the process-wide AppUserModelID if this fails.
        }
    }

    [DllImport("shell32.dll", PreserveSig = false)]
    private static extern void SHGetPropertyStoreForWindow(
        IntPtr hwnd, ref Guid riid,
        [MarshalAs(UnmanagedType.Interface)] out IPropertyStore store);
}
