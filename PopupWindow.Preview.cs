using System;
using System.Diagnostics;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using FolderDock.Core;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Automation;
using Microsoft.UI.Xaml.Controls;
using Microsoft.UI.Xaml.Controls.Primitives;
using Microsoft.UI.Xaml.Input;
using Microsoft.UI.Xaml.Media;
using Windows.Foundation;
using Windows.System;

namespace FolderDock;

public sealed partial class PopupWindow
{
    private readonly PreviewIntegration _preview;
    private readonly PopupPreviewFocus _previewFocus;
    private readonly SemaphoreSlim _previewErrorGate = new(1, 1);
    private ContentDialog? _previewErrorDialog;
    private Native.POINT? _searchCursor;
    private string? _previewKeyPath;
    private string? _lastPreviewPath;
    private bool _previewPending;

    private void OnSearchFocus(object sender, RoutedEventArgs args)
    {
        if (SearchBox.FocusState == FocusState.Keyboard) RememberSearchCursor();
    }

    private void RememberSearchCursor()
    {
        if (Native.GetCursorPos(out var cursor)) _searchCursor = cursor;
    }

    private string? HoveredPreviewPath()
    {
        if (!Native.GetCursorPos(out var cursor)) return null;

        var scale = Root.XamlRoot.RasterizationScale;
        if (SearchOwnsSpace(cursor, scale)) return null;

        var window = Native.GetAncestor(Native.WindowFromPoint(cursor), Native.GA_ROOT);
        if (window == _chrome.Hwnd) return FilePathAtCursor(cursor, scale);
        return _previewFocus.CanToggleRequestedViewer(window) ? _lastPreviewPath : null;
    }

    private bool SearchOwnsSpace(Native.POINT cursor, double scale)
    {
        if (SearchBox.FocusState == FocusState.Unfocused || _searchCursor is not { } search) return false;

        // Keep spaces in the query until the pointer deliberately moves to a file.
        var threshold = MouseDragThreshold.ForWindow(_chrome.Hwnd);
        return Math.Abs(cursor.X - search.X) <= threshold.Horizontal * scale &&
            Math.Abs(cursor.Y - search.Y) <= threshold.Vertical * scale;
    }

    private string? FilePathAtCursor(Native.POINT cursor, double scale)
    {
        if (!Native.ScreenToClient(_chrome.Hwnd, ref cursor)) return null;
        var point = new Point(cursor.X / scale, cursor.Y / scale);
        ListViewBase view = IsGridView ? ItemsGrid : ItemsList;
        var hit = VisualTreeHelper.FindElementsInHostCoordinates(point, view).FirstOrDefault();
        var item = FolderItemContainer.FromChild(view, hit);
        return item is not null && view.ItemFromContainer(item) is FolderEntry { IsDirectory: false } entry
            ? entry.FullPath : null;
    }

    private static bool IsKeyDown(VirtualKey key) => Native.GetKeyState((int)key) < 0;

    private static bool IsModifierDown() =>
        IsKeyDown(VirtualKey.Control) || IsKeyDown(VirtualKey.Menu) || IsKeyDown(VirtualKey.Shift) ||
        IsKeyDown(VirtualKey.LeftWindows) || IsKeyDown(VirtualKey.RightWindows);

    private bool CanStartPreview() =>
        _isActive && _preview.IsConfigured &&
        !_dragInProgress && !_marquee.IsTracking && !_shellMenuOpen && !SortButton.Flyout.IsOpen;

    private void OnPreviewSpaceDown(object sender, KeyRoutedEventArgs args)
    {
        if (args.Key != VirtualKey.Space) return;
        if (_previewKeyPath is not null)
        {
            args.Handled = true;
            return;
        }
        if (args.KeyStatus.WasKeyDown || !CanStartPreview() || IsModifierDown()) return;

        if (FocusManager.GetFocusedElement(Root.XamlRoot) is ButtonBase { FocusState: FocusState.Keyboard })
            return;

        _previewKeyPath = HoveredPreviewPath();
        args.Handled = _previewKeyPath is not null;
    }

    private async void OnPreviewSpaceUp(object sender, KeyRoutedEventArgs args)
    {
        if (args.Key != VirtualKey.Space || _previewKeyPath is not { } path) return;
        _previewKeyPath = null;
        args.Handled = true;
        if (_previewPending || !string.Equals(path, HoveredPreviewPath(), StringComparison.Ordinal)) return;

        var generation = _popupGeneration;
        _previewPending = true;
        try
        {
            _previewFocus.BeginHandoff(_preview.Settings);
            await _preview.ShowAsync(path);
            if (generation == _popupGeneration) _lastPreviewPath = path;
        }
        catch (Exception ex)
        {
            if (generation == _popupGeneration && _chrome.IsVisible)
            {
                _previewFocus.Reset();
                await ShowPreviewErrorAsync(ex, generation);
            }
        }
        finally
        {
            if (generation == _popupGeneration) _previewPending = false;
        }
    }

    private async Task ShowPreviewErrorAsync(Exception error, int generation)
    {
        // WinUI allows one dialog at a time, including its closing animation.
        await _previewErrorGate.WaitAsync();
        try
        {
            if (generation != _popupGeneration) return;
            var dialog = new ContentDialog
            {
                XamlRoot = Root.XamlRoot,
                Title = Loc.Get("Preview_ErrorTitle"),
                Content = PreviewErrors.Format(error),
                CloseButtonText = "OK"
            };
            AutomationProperties.SetAutomationId(dialog, "PreviewErrorDialog");
            _previewErrorDialog = dialog;
            await dialog.ShowAsync();
        }
        catch (Exception exception)
        {
            Trace.WriteLine($"FolderDock: displaying preview error failed: {exception}");
        }
        finally
        {
            _previewErrorDialog = null;
            _previewErrorGate.Release();
        }
    }

    private void DismissPreviewError()
    {
        try
        {
            _previewErrorDialog?.Hide();
        }
        catch (Exception exception)
        {
            Trace.WriteLine($"FolderDock: closing preview error failed: {exception}");
        }
    }

    private void ResetPreview()
    {
        DismissPreviewError();
        _previewFocus.Reset();
        _lastPreviewPath = null;
        _previewKeyPath = null;
        _previewPending = false;
        _searchCursor = null;
    }
}
