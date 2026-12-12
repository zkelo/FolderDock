using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;

namespace FolderDock;

/// Shows the File Explorer context menu for files and folders via IContextMenu.
/// TrackPopupMenuEx with TPM_RETURNCMD waits for a selection or dismissal.
/// InvokeCommand passes the selected command to the Shell.
/// Extensions populate submenus such as Open with and Send to on demand.
/// While the menu is open, a temporary window subclass forwards menu messages
/// to IContextMenu2 or IContextMenu3.
/// Shell extensions require this call to run on the STA UI thread.
internal static class ShellContextMenu
{
    private const uint CmdFirst = 1;
    private const uint CmdLast = 0x7FFF;

    private const uint CMF_NORMAL = 0x00000000;
    private const uint CMF_EXTENDEDVERBS = 0x00000100; // Holding Shift shows extended commands.

    private const uint TPM_LEFTALIGN = 0x0000;
    private const uint TPM_RIGHTBUTTON = 0x0002;
    private const uint TPM_RETURNCMD = 0x0100;

    private const uint CMIC_MASK_UNICODE = 0x00004000;
    private const int SW_SHOWNORMAL = 1;
    private const int VK_SHIFT = 0x10;

    private const uint WM_INITMENUPOPUP = 0x0117;
    private const uint WM_DRAWITEM = 0x002B;
    private const uint WM_MEASUREITEM = 0x002C;
    private const uint WM_MENUCHAR = 0x0120;
    private const int GWLP_WNDPROC = -4;

    /// Returns true if the Shell received the selected command, or false if
    /// no command was selected. Callers must handle exceptions so a faulty
    /// Shell extension cannot crash the popup.
    public static bool Show(IntPtr ownerHwnd, string path) => Show(ownerHwnd, [path]);

    public static bool Show(IntPtr ownerHwnd, IReadOnlyList<string> paths)
    {
        var contextMenu = ShellSelection.CreateContextMenu<IContextMenu>(paths, ownerHwnd);
        var menu = IntPtr.Zero;
        try
        {
            menu = CreatePopupMenu();
            if (menu == IntPtr.Zero) return false;
            var shiftHeld = (Native.GetKeyState(VK_SHIFT) & 0x8000) != 0;
            var queryHr = contextMenu.QueryContextMenu(menu, 0, CmdFirst, CmdLast,
                shiftHeld ? CMF_NORMAL | CMF_EXTENDEDVERBS : CMF_NORMAL);
            if (queryHr < 0) return false;

            Native.GetCursorPos(out var pt);
            // The owner must be in the foreground for an outside click to dismiss the menu.
            Native.SetForegroundWindow(ownerHwnd);

            int selected;
            using (new MenuMessageForwarder(ownerHwnd, contextMenu))
            {
                selected = TrackPopupMenuEx(menu,
                    TPM_RETURNCMD | TPM_RIGHTBUTTON | TPM_LEFTALIGN,
                    pt.X, pt.Y, ownerHwnd, IntPtr.Zero);
            }
            if (selected < CmdFirst) return false;

            var verb = (IntPtr)(selected - CmdFirst); // MAKEINTRESOURCE
            var info = new CMINVOKECOMMANDINFOEX
            {
                cbSize = Marshal.SizeOf<CMINVOKECOMMANDINFOEX>(),
                fMask = CMIC_MASK_UNICODE,
                hwnd = ownerHwnd,
                lpVerb = verb,
                lpVerbW = verb,
                nShow = SW_SHOWNORMAL
            };
            Marshal.ThrowExceptionForHR(contextMenu.InvokeCommand(ref info));
            return true;
        }
        finally
        {
            if (menu != IntPtr.Zero) DestroyMenu(menu);
            Marshal.ReleaseComObject(contextMenu);
        }
    }

    /// Subclasses the owner window during TrackPopupMenuEx. Shell extensions
    /// need WM_INITMENUPOPUP to populate submenus and WM_MEASUREITEM and
    /// WM_DRAWITEM to render owner-drawn items such as Send to icons.
    /// Without forwarding these messages to IContextMenu2 or IContextMenu3, submenus can appear empty.
    private sealed class MenuMessageForwarder : IDisposable
    {
        private readonly IntPtr _hwnd;
        private readonly IntPtr _previousProc;
        private readonly WndProcDelegate _hook; // Keep the delegate alive while Windows can call it.
        private readonly IContextMenu2? _cm2;
        private readonly IContextMenu3? _cm3;

        public MenuMessageForwarder(IntPtr hwnd, object contextMenu)
        {
            _hwnd = hwnd;
            _cm2 = contextMenu as IContextMenu2;
            _cm3 = contextMenu as IContextMenu3;
            _hook = Hook;
            _previousProc = SetWindowLongPtr(hwnd, GWLP_WNDPROC,
                Marshal.GetFunctionPointerForDelegate(_hook));
        }

        private IntPtr Hook(IntPtr hwnd, uint msg, IntPtr wParam, IntPtr lParam)
        {
            if (msg is WM_INITMENUPOPUP or WM_MEASUREITEM or WM_DRAWITEM or WM_MENUCHAR)
            {
                if (_cm3 is not null &&
                    _cm3.HandleMenuMsg2(msg, wParam, lParam, out var result) == 0)
                    return msg == WM_MENUCHAR ? result : IntPtr.Zero;
                if (_cm2 is not null && _cm2.HandleMenuMsg(msg, wParam, lParam) == 0)
                    return IntPtr.Zero;
            }
            return CallWindowProc(_previousProc, hwnd, msg, wParam, lParam);
        }

        public void Dispose()
        {
            if (_previousProc == IntPtr.Zero) return;
            SetWindowLongPtr(_hwnd, GWLP_WNDPROC, _previousProc);
            // The native window procedure points at this delegate until restored.
            GC.KeepAlive(_hook);
        }
    }

    private delegate IntPtr WndProcDelegate(IntPtr hwnd, uint msg, IntPtr wParam, IntPtr lParam);

    // ComImport requires derived COM interfaces to redeclare the base methods.

    [ComImport, Guid("000214E4-0000-0000-C000-000000000046"),
     InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    private interface IContextMenu
    {
        [PreserveSig]
        int QueryContextMenu(IntPtr hMenu, uint indexMenu,
            uint idCmdFirst, uint idCmdLast, uint uFlags);
        [PreserveSig]
        int InvokeCommand(ref CMINVOKECOMMANDINFOEX pici);
        [PreserveSig]
        int GetCommandString(UIntPtr idCmd, uint uType,
            IntPtr pReserved, IntPtr pszName, uint cchMax);
    }

    [ComImport, Guid("000214F4-0000-0000-C000-000000000046"),
     InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    private interface IContextMenu2
    {
        [PreserveSig]
        int QueryContextMenu(IntPtr hMenu, uint indexMenu,
            uint idCmdFirst, uint idCmdLast, uint uFlags);
        [PreserveSig]
        int InvokeCommand(ref CMINVOKECOMMANDINFOEX pici);
        [PreserveSig]
        int GetCommandString(UIntPtr idCmd, uint uType,
            IntPtr pReserved, IntPtr pszName, uint cchMax);
        [PreserveSig]
        int HandleMenuMsg(uint uMsg, IntPtr wParam, IntPtr lParam);
    }

    [ComImport, Guid("BCFCE0A0-EC17-11D0-8D10-00A0C90F2719"),
     InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    private interface IContextMenu3
    {
        [PreserveSig]
        int QueryContextMenu(IntPtr hMenu, uint indexMenu,
            uint idCmdFirst, uint idCmdLast, uint uFlags);
        [PreserveSig]
        int InvokeCommand(ref CMINVOKECOMMANDINFOEX pici);
        [PreserveSig]
        int GetCommandString(UIntPtr idCmd, uint uType,
            IntPtr pReserved, IntPtr pszName, uint cchMax);
        [PreserveSig]
        int HandleMenuMsg(uint uMsg, IntPtr wParam, IntPtr lParam);
        [PreserveSig]
        int HandleMenuMsg2(uint uMsg, IntPtr wParam, IntPtr lParam, out IntPtr plResult);
    }

    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    internal struct CMINVOKECOMMANDINFOEX
    {
        public int cbSize;
        public uint fMask;
        public IntPtr hwnd;
        public IntPtr lpVerb;
        [MarshalAs(UnmanagedType.LPStr)] public string? lpParameters;
        [MarshalAs(UnmanagedType.LPStr)] public string? lpDirectory;
        public int nShow;
        public uint dwHotKey;
        public IntPtr hIcon;
        [MarshalAs(UnmanagedType.LPStr)] public string? lpTitle;
        public IntPtr lpVerbW;
        [MarshalAs(UnmanagedType.LPWStr)] public string? lpParametersW;
        [MarshalAs(UnmanagedType.LPWStr)] public string? lpDirectoryW;
        [MarshalAs(UnmanagedType.LPWStr)] public string? lpTitleW;
        public Native.POINT ptInvoke;
    }

    // --- P/Invoke ---

    [DllImport("user32.dll")]
    private static extern IntPtr CreatePopupMenu();

    [DllImport("user32.dll")]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static extern bool DestroyMenu(IntPtr hMenu);

    [DllImport("user32.dll")]
    private static extern int TrackPopupMenuEx(IntPtr hMenu, uint uFlags,
        int x, int y, IntPtr hwnd, IntPtr lptpm);

    [DllImport("user32.dll", EntryPoint = "SetWindowLongPtrW")]
    private static extern IntPtr SetWindowLongPtr(IntPtr hwnd, int index, IntPtr value);

    [DllImport("user32.dll", EntryPoint = "CallWindowProcW")]
    private static extern IntPtr CallWindowProc(IntPtr prevProc, IntPtr hwnd,
        uint msg, IntPtr wParam, IntPtr lParam);
}
