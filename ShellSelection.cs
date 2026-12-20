using System;
using System.Collections.Generic;
using System.IO;
using System.Runtime.InteropServices;
using System.Runtime.InteropServices.ComTypes;

namespace FolderDock;

/// <summary>Obtains the native Shell object for a group of filesystem items.</summary>
internal static class ShellSelection
{
    internal static void RevealInExplorer(string path)
    {
        var parent = Path.GetDirectoryName(path) ?? throw new ArgumentException("The selected item needs a parent folder.", nameof(path));
        nint folderId = 0, itemId = 0;
        try
        {
            Marshal.ThrowExceptionForHR(SHParseDisplayName(parent, 0, out folderId, 0, out _));
            Marshal.ThrowExceptionForHR(SHParseDisplayName(path, 0, out itemId, 0, out _));
            var child = ILFindLastID(itemId);
            Marshal.ThrowExceptionForHR(SHOpenFolderAndSelectItems(folderId, 1, ref child, 0));
        }
        finally
        {
            Marshal.FreeCoTaskMem(itemId);
            Marshal.FreeCoTaskMem(folderId);
        }
    }

    internal static IDataObject CreateDataObject(IReadOnlyList<string> paths) =>
        GetForPaths(paths, 0, CreateDesktopDataObject);

    internal static T CreateContextMenu<T>(IReadOnlyList<string> paths, nint owner) where T : class =>
        GetForPaths(paths, owner, ids => CreateMixedMenu<T>(ids, owner));

    // The caller owns the returned COM reference. Resolve every path before
    // requesting the UI object so a missing item cannot cause a partial action.
    private static T GetForPaths<T>(IReadOnlyList<string> paths, nint owner, Func<nint[], T> forMixedParents)
        where T : class
    {
        ArgumentNullException.ThrowIfNull(paths);
        if (paths.Count == 0) throw new ArgumentException("Select at least one item.", nameof(paths));

        var ownedIds = new nint[paths.Count];
        try
        {
            ParseAbsolute(paths[0], out ownedIds[0]);
            if (HaveSameParent(paths))
                return GetSiblingObject<T>(ownedIds, owner, paths);

            for (var i = 1; i < paths.Count; i++)
                ParseAbsolute(paths[i], out ownedIds[i]);
            return forMixedParents(ownedIds);
        }
        finally
        {
            foreach (var id in ownedIds) Marshal.FreeCoTaskMem(id);
        }
    }

    private static bool HaveSameParent(IReadOnlyList<string> paths)
    {
        var parent = Path.GetDirectoryName(paths[0].AsSpan());
        for (var i = 1; i < paths.Count; i++)
            if (!Path.GetDirectoryName(paths[i].AsSpan()).SequenceEqual(parent)) return false;
        return true;
    }

    private static void ParseAbsolute(string path, out nint id) =>
        Marshal.ThrowExceptionForHR(SHParseDisplayName(path, 0, out id, 0, out _));

    private static void ParseSibling(IShellFolder folder, string path, out nint id)
    {
        // Avoid resolving the entire parent path again for each selected item.
        var name = Path.GetFileName(path);
        if (folder.ParseDisplayName(0, 0, name, 0, out id, 0) >= 0 && id != 0) return;

        // Shell namespace providers may only accept a fully qualified name.
        Marshal.FreeCoTaskMem(id);
        id = 0;
        ParseAbsolute(path, out id);
    }

    private static T GetSiblingObject<T>(nint[] ids, nint owner, IReadOnlyList<string>? paths = null) where T : class
    {
        var folderId = typeof(IShellFolder).GUID;
        Marshal.ThrowExceptionForHR(SHBindToParent(ids[0], ref folderId, out var folder, out _));
        try
        {
            if (paths is not null)
                for (var i = 1; i < paths.Count; i++)
                    ParseSibling(folder, paths[i], out ids[i]);

            // These borrowed child pointers may refer to either absolute or relative PIDLs.
            var children = Array.ConvertAll(ids, ILFindLastID);
            var iid = typeof(T).GUID;
            folder.GetUIObjectOf(owner, (uint)children.Length, children, ref iid, 0, out var value);
            return (T)value;
        }
        finally { Marshal.ReleaseComObject(folder); }
    }

    private static IDataObject CreateDesktopDataObject(nint[] ids)
    {
        // An empty desktop PIDL makes each fully qualified PIDL relative to the namespace root.
        ushort desktop = 0;
        Marshal.ThrowExceptionForHR(CIDLData_CreateFromIDArray(ref desktop, (uint)ids.Length, ids, out var data));
        return data;
    }

    private static T CreateMixedMenu<T>(nint[] ids, nint owner) where T : class
    {
        Marshal.ThrowExceptionForHR(SHCreateShellItemArrayFromIDLists((uint)ids.Length, ids, out var selection));
        try
        {
            // GetUIObjectOf accepts siblings. Initialize the menu with one
            // filesystem item, then give it the entire cross-folder selection.
            var menu = GetSiblingObject<T>([ids[0]], owner);
            try
            {
                ((IObjectWithSelection)menu).SetSelection(selection);
                return menu;
            }
            catch
            {
                Marshal.ReleaseComObject(menu);
                throw;
            }
        }
        finally { Marshal.ReleaseComObject(selection); }
    }

    [ComImport, Guid("1C9CD5BB-98E9-4491-A60F-31AACC72B83C"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    private interface IObjectWithSelection
    {
        void SetSelection(IShellItemArray selection);
    }

    [ComImport, Guid("B63EA76D-1F85-456F-A19C-48159EFA858B"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    private interface IShellItemArray { }

    [ComImport, Guid("000214E6-0000-0000-C000-000000000046"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    private interface IShellFolder
    {
        [PreserveSig]
        int ParseDisplayName(nint owner, nint context, [MarshalAs(UnmanagedType.LPWStr)] string name,
            nint eaten, out nint id, nint attributes);
        // Reserve the intervening vtable slots.
        void EnumObjects();
        void BindToObject();
        void BindToStorage();
        void CompareIDs();
        void CreateViewObject();
        void GetAttributesOf();
        void GetUIObjectOf(nint owner, uint count,
            [MarshalAs(UnmanagedType.LPArray, SizeParamIndex = 1)] nint[] children,
            ref Guid iid, nint reserved, [MarshalAs(UnmanagedType.Interface)] out object value);
    }

    [DllImport("shell32.dll", CharSet = CharSet.Unicode, ExactSpelling = true)]
    private static extern int SHParseDisplayName(string path, nint bindContext, out nint id,
        uint attributes, out uint resultAttributes);

    [DllImport("shell32.dll", ExactSpelling = true)]
    private static extern int SHBindToParent(nint id, ref Guid iid, out IShellFolder folder, out nint child);

    [DllImport("shell32.dll", ExactSpelling = true)]
    private static extern int SHOpenFolderAndSelectItems(nint folder, uint count, ref nint child, uint flags);

    [DllImport("shell32.dll", ExactSpelling = true)]
    private static extern int CIDLData_CreateFromIDArray(ref ushort desktop, uint count,
        [MarshalAs(UnmanagedType.LPArray, SizeParamIndex = 1)] nint[] ids, out IDataObject data);

    [DllImport("shell32.dll", ExactSpelling = true)]
    private static extern int SHCreateShellItemArrayFromIDLists(uint count,
        [MarshalAs(UnmanagedType.LPArray, SizeParamIndex = 0)] nint[] ids, out IShellItemArray selection);

    [DllImport("shell32.dll", ExactSpelling = true)]
    private static extern nint ILFindLastID(nint id);
}
