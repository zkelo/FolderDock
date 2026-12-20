using System;
using System.Diagnostics;
using System.Threading.Tasks;
using FolderDock.Core;
using Microsoft.UI.Xaml.Input;

namespace FolderDock;

public sealed partial class PopupWindow
{
    private int _shellMenuVersion;

    private void OnItemRightTapped(object sender, RightTappedRoutedEventArgs e)
    {
        e.Handled = true;
        if (EntryFrom(sender) is not { } entry) return;

        var generation = _popupGeneration;
        var menuVersion = ++_shellMenuVersion;
        // The native menu and its command can deactivate the popup while
        // dismissal is suspended. Reconcile that activation after they return.
        _shellMenuOpen = true;
        var invoked = false;
        try
        {
            invoked = ShellContextMenu.Show(_chrome.Hwnd, _selection.PathsFor(entry.FullPath, _displayed));
        }
        catch (Exception exception)
        {
            Trace.WriteLine($"FolderDock: item context menu failed: {exception}");
        }
        finally
        {
            _ = CompleteShellMenuAsync(generation, menuVersion);
        }

        // Shell commands can change the folder asynchronously.
        if (invoked && generation == _popupGeneration) RefreshContents();
    }

    private async Task CompleteShellMenuAsync(int generation, int menuVersion)
    {
        await Task.Yield();
        try
        {
            while (IsCurrentShellMenu(generation, menuVersion) && _chrome.IsVisible)
            {
                var foreground = Native.GetForegroundWindow();
                if (foreground == 0 || IsOwnedShellWindow(foreground))
                {
                    // Windows can briefly have no foreground window. Also keep
                    // an owned Properties dialog visible until focus leaves it.
                    await Task.Delay(120);
                    continue;
                }

                _isActive = foreground == _chrome.Hwnd;
                _shellMenuOpen = false;
                RequestDismiss(PopupDismissalReason.ShellMenuCompleted);
                return;
            }
        }
        finally
        {
            if (IsCurrentShellMenu(generation, menuVersion)) _shellMenuOpen = false;
        }
    }

    private bool IsOwnedShellWindow(nint window) =>
        window != _chrome.Hwnd && Native.GetAncestor(window, Native.GA_ROOTOWNER) == _chrome.Hwnd;

    private bool IsCurrentShellMenu(int generation, int menuVersion) =>
        generation == _popupGeneration && menuVersion == _shellMenuVersion;

    private void ResetShellMenu()
    {
        _shellMenuVersion++;
        _shellMenuOpen = false;
    }
}
