using System;
using System.Diagnostics;
using System.IO;
using System.Runtime.InteropServices;
using System.Threading;
using System.Threading.Tasks;

namespace FolderDock;

/// <summary>Completes a Shell reveal when Explorer has finished creating the destination view.</summary>
internal static class ExplorerSelection
{
    private static readonly Guid ShellWindowsClass = new("9BA05972-F6A8-11CF-A442-00A0C90A8F39");
    private static readonly Guid TopLevelBrowser = new("4C96BE40-915C-11CF-99D3-00AA004AE837");

    internal static async Task RevealAsync(string path, CancellationToken cancellation)
    {
        var input = LastInput();
        ShellSelection.RevealInExplorer(path);
        if (input == 0) return;

        var folder = Path.GetDirectoryName(path)!;
        var deadline = Stopwatch.StartNew();
        var windows = Activator.CreateInstance(Type.GetTypeFromCLSID(ShellWindowsClass, true)!)!;
        try
        {
            while (deadline.Elapsed < TimeSpan.FromSeconds(4) && LastInput() == input)
            {
                cancellation.ThrowIfCancellationRequested();
                if (TrySelect(windows, folder, path, input)) return;
                await Task.Delay(100, cancellation);
            }
        }
        finally { Marshal.ReleaseComObject(windows); }
    }

    private static bool TrySelect(dynamic windows, string folder, string path, uint input)
    {
        var foreground = Native.GetForegroundWindow();
        for (int i = 0; i < (int)windows.Count; i++)
        {
            try
            {
                dynamic window = windows.Item(i);
                if (window is null || new IntPtr((long)window.HWND) != foreground) continue;
                if (!HasVisibleShellView((object)window)) continue;
                dynamic view = window.Document;
                dynamic directory = view.Folder;
                if (!SamePath((string)directory.Self.Path, folder)) continue;
                return SelectInView(view, directory, path, foreground, input);
            }
            catch (COMException)
            {
                // A tab can close or replace its view while ShellWindows is being enumerated.
            }
        }
        return false;
    }

    private static bool SelectInView(dynamic view, dynamic directory, string path, nint foreground, uint input)
    {
        dynamic selected = view.SelectedItems();
        if ((int)selected.Count == 1 && SamePath((string)selected.Item(0).Path, path)) return true;
        dynamic item = directory.ParseName(Path.GetFileName(path));
        if (item is null || !SamePath((string)item.Path, path)) return false;
        if (LastInput() != input || Native.GetForegroundWindow() != foreground) return true;

        // Apply to the live folder view and verify on the next pass, after it has enumerated its items.
        const int select = 1, deselectOthers = 4, ensureVisible = 8, focus = 16;
        view.SelectItem(item, select | deselectOthers | ensureVisible | focus);
        return false;
    }

    private static bool SamePath(string first, string second) =>
        string.Equals(first, second, StringComparison.OrdinalIgnoreCase);

    private static bool HasVisibleShellView(object window)
    {
        // Explorer tabs share a top-level HWND. A background tab must keep its own selection.
        if (window is not IComServiceProvider service) return false;
        var browserService = TopLevelBrowser;
        var browserInterface = typeof(IShellBrowser).GUID;
        if (service.QueryService(ref browserService, ref browserInterface, out var browser) < 0) return false;
        try
        {
            if (browser.QueryActiveShellView(out var view) < 0) return false;
            try { return view.GetWindow(out var handle) == 0 && Native.IsWindowVisible(handle); }
            finally { Marshal.ReleaseComObject(view); }
        }
        finally { Marshal.ReleaseComObject(browser); }
    }

    private static uint LastInput()
    {
        var input = new LastInputInfo { Size = (uint)Marshal.SizeOf<LastInputInfo>() };
        return GetLastInputInfo(ref input) ? input.Tick : 0;
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct LastInputInfo { internal uint Size, Tick; }

    [DllImport("user32.dll")]
    private static extern bool GetLastInputInfo(ref LastInputInfo info);

    [ComImport, Guid("6D5140C1-7436-11CE-8034-00AA006009FA"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    private interface IComServiceProvider
    {
        [PreserveSig] int QueryService(ref Guid service, ref Guid iid, out IShellBrowser browser);
    }
    [ComImport, Guid("000214E2-0000-0000-C000-000000000046"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    private interface IShellBrowser
    {
        // IOleWindow and the first ten IShellBrowser entries precede QueryActiveShellView.
        void GetWindow();
        void ContextSensitiveHelp();
        void InsertMenusSB();
        void SetMenuSB();
        void RemoveMenusSB();
        void SetStatusTextSB();
        void EnableModelessSB();
        void TranslateAcceleratorSB();
        void BrowseObject();
        void GetViewStateStream();
        void GetControlWindow();
        void SendControlMsg();
        [PreserveSig] int QueryActiveShellView(out IShellView view);
    }
    [ComImport, Guid("000214E3-0000-0000-C000-000000000046"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    private interface IShellView
    {
        [PreserveSig] int GetWindow(out nint view);
    }
}
