using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Diagnostics;
using System.Linq;
using System.Threading.Tasks;
using FolderDock.Core;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Input;
using Windows.Storage.Pickers;
using WinRT.Interop;

namespace FolderDock;

public sealed partial class ManagerWindow
{
    private ObservableCollection<PinInfo> _pins = new();
    private bool _readingShortcuts;
    private bool _readShortcutsAgain;

    private async Task RefreshShortcutsAsync()
    {
        if (_isClosed) return;
        _readShortcutsAgain = true;
        if (_readingShortcuts) return;
        _readingShortcuts = true;
        try
        {
            do
            {
                _readShortcutsAgain = false;
                var shortcuts = await Task.Run(ReadShortcuts, _lifetimeToken);
                if (!_isClosed && !_readShortcutsAgain && shortcuts is not null && !HasSamePins(shortcuts))
                {
                    _pins = new ObservableCollection<PinInfo>(shortcuts.Select(PinInfo.FromShortcut));
                    PinsList.ItemsSource = _pins;
                }
            } while (_readShortcutsAgain && !_isClosed);
        }
        catch (OperationCanceledException) when (_lifetimeToken.IsCancellationRequested)
        {
            // Closing the window abandons its pending read.
        }
        finally { _readingShortcuts = false; }
    }

    private bool HasSamePins(IReadOnlyList<FolderShortcut> shortcuts)
    {
        if (_pins.Count != shortcuts.Count) return false;
        for (var index = 0; index < shortcuts.Count; index++)
        {
            var pin = _pins[index];
            var shortcut = shortcuts[index];
            if (pin.Name != shortcut.Name || pin.Folder != shortcut.FolderPath || pin.Lnk != shortcut.ShortcutPath)
                return false;
        }
        return true;
    }

    private IReadOnlyList<FolderShortcut>? ReadShortcuts()
    {
        try
        {
            // Only data crosses back to the UI, including for unavailable network folders.
            return _pinnedFolders.GetAvailable(_lifetimeToken);
        }
        catch (FolderShortcutException exception)
        {
            Trace.WriteLine($"FolderDock: shortcuts could not be loaded: {exception}");
            return null;
        }
    }

    private async void OnAddFolder(object sender, RoutedEventArgs e)
    {
        if (_isClosed) return;
        try
        {
            var folder = await PickFolderAsync();
            if (_isClosed || folder is null) return;

            _pins.Add(PinInfo.FromShortcut(_pinnedFolders.Create(folder)));
            // The picker can reactivate the manager before the link is created.
            // Invalidate any listing that was already reading the old directory.
            if (_readingShortcuts) _readShortcutsAgain = true;
            await ShowDialogAsync(Loc.Get("Dialog_ShortcutCreatedTitle"),
                Loc.Get("Dialog_ShortcutCreatedBody"));
        }
        catch (Exception ex)
        {
            await ShowDialogAsync(Loc.Get("Dialog_ErrorTitle"), ex.Message);
        }
    }

    private async Task<string?> PickFolderAsync()
    {
        var picker = new FolderPicker();
        picker.FileTypeFilter.Add("*");
        InitializeWithWindow.Initialize(picker, WindowNative.GetWindowHandle(this));

        var folder = await picker.PickSingleFolderAsync();
        return folder?.Path;
    }

    private async void OnRevealShortcut(object sender, RoutedEventArgs e)
    {
        if ((sender as FrameworkElement)?.Tag is string lnk)
            await Shell.RevealInExplorerAsync(lnk, _lifetimeToken);
    }

    private void OnPinRightTapped(object sender, RightTappedRoutedEventArgs e)
    {
        e.Handled = true;
        if ((sender as FrameworkElement)?.DataContext is not PinInfo pin) return;

        try
        {
            if (ShellContextMenu.Show(WindowNative.GetWindowHandle(this), pin.Lnk))
                _ = RefreshShortcutsAsync();
        }
        catch (Exception exception)
        {
            Trace.WriteLine($"FolderDock: shortcut context menu failed: {exception}");
        }
    }
}
