using System;
using System.Collections.Generic;
using System.Linq;
using FolderDock.Core;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;
using Microsoft.UI.Xaml.Automation;
using Microsoft.UI.Xaml.Data;
using Microsoft.UI.Xaml.Input;
using Microsoft.UI.Xaml.Media;
using Windows.System;

namespace FolderDock;

public sealed partial class PopupWindow
{
    private readonly PopupHeaderNavigation _headerNavigation;
    private readonly KeyboardSelection<FolderEntry> _keyboardSelection = new();
    private Native.POINT? _keyboardSelectionCursor;
    private FolderEntry? _keyboardFocusEntry;
    private bool _changingPresentation;
    private bool _selectOnTabFocus;
    private bool _selectAfterNavigation;
    private bool _extendKeyboardSelection;
    private bool _preserveKeyboardSelection;
    private long _presentationVersion;
    private bool _returnFocusAfterSort;
    private EventHandler<object>? _presentationRestore;

    private ListViewBase ActiveItemView => IsGridView ? ItemsGrid : ItemsList;

    private void OnFolderNavigationKeyDown(object sender, KeyRoutedEventArgs args)
    {
        _presentationVersion++;
        _selectOnTabFocus = args.Key == VirtualKey.Tab;
        _selectAfterNavigation = false;
        _extendKeyboardSelection = IsKeyDown(VirtualKey.Shift);
        _preserveKeyboardSelection = IsKeyDown(VirtualKey.Control);
        if (ArrowFromKey(args.Key) is not { } arrow || IsArrowInputBlocked()) return;

        if (PopupDiagnostics.IsEnabled)
            PopupDiagnostics.Write(_chrome.Hwnd, "Keyboard navigation", $"key={args.Key} source={args.OriginalSource?.GetType().Name} " +
                $"focus={FocusedFolderEntry()?.FullPath} selected={_selection.Items.Count}");

        args.Handled = HandleArrow(ActiveItemView, arrow);
    }

    private bool HandleArrow(ListViewBase view, PopupArrow arrow)
    {
        var focused = FocusManager.GetFocusedElement(Root.XamlRoot) as DependencyObject;
        if (GetFocusArea(view, focused, arrow) is not { } origin) return false;

        var action = ResolveArrow(origin, arrow);
        return action switch
        {
            PopupArrowAction.PassThrough => HandleDefaultArrow(view, origin),
            PopupArrowAction.KeepFocus => true,
            PopupArrowAction.FocusSearch => SearchBox.Focus(FocusState.Keyboard),
            PopupArrowAction.SelectFirstItem => FocusAndSelectItem(view, _displayedEntries[0]),
            PopupArrowAction.PreviousHeaderControl => _headerNavigation.FocusPrevious(focused),
            PopupArrowAction.NextHeaderControl => _headerNavigation.FocusNext(focused),
            _ => throw new ArgumentOutOfRangeException(nameof(action))
        };
    }

    private bool IsArrowInputBlocked() =>
        _dragInProgress || _marquee.IsTracking || _shellMenuOpen || SortButton.Flyout.IsOpen ||
        _previewErrorDialog is not null || IsKeyDown(VirtualKey.Menu);

    private static PopupArrow? ArrowFromKey(VirtualKey key) => key switch
    {
        VirtualKey.Up => PopupArrow.Up,
        VirtualKey.Down => PopupArrow.Down,
        VirtualKey.Left => PopupArrow.Left,
        VirtualKey.Right => PopupArrow.Right,
        _ => null
    };

    private PopupFocusArea? GetFocusArea(ListViewBase view, DependencyObject? focused, PopupArrow arrow)
    {
        if (focused is null || focused == Root || focused == view) return PopupFocusArea.Folder;
        if (focused == SearchBox) return PopupFocusArea.Search;
        if (_headerNavigation.Contains(focused)) return PopupFocusArea.HeaderButton;
        if (FolderItemContainer.FromChild(view, focused) is not { } item) return null;
        return arrow == PopupArrow.Up && FolderItemContainer.IsInFirstRow(view, item)
            ? PopupFocusArea.FirstRow : PopupFocusArea.Item;
    }

    private PopupArrowAction ResolveArrow(PopupFocusArea origin, PopupArrow arrow)
    {
        if (IsModifierDown()) return PopupArrowAction.PassThrough;
        var navigation = new PopupArrowNavigation(
            HasItems: _displayedEntries.Count > 0,
            SearchOnSeparateRow: Grid.GetRow(SearchBox) != 0);
        return navigation.Resolve(origin, arrow,
            canMoveCaret: origin == PopupFocusArea.Search && _headerNavigation.CanMoveCaret(arrow));
    }

    private bool HandleDefaultArrow(ListViewBase view, PopupFocusArea origin)
    {
        if (_displayedEntries.Count == 0 || origin is PopupFocusArea.Search or PopupFocusArea.HeaderButton)
            return false;

        // WinUI may focus a newly realized item before the first keyboard selection.
        if (origin == PopupFocusArea.Folder || (_selection.Items.Count == 0 && _keyboardSelectionCursor is null))
            return FocusAndSelectItem(view, RetainedItem() ?? _displayedEntries[0]);

        _selectAfterNavigation = true;
        return false;
    }

    private bool FocusAndSelectItem(ListViewBase view, FolderEntry entry)
    {
        if (!FocusItem(view, entry)) return false;

        // The first item may already hold logical focus, in which case WinUI
        // does not raise GotFocus again for this explicit navigation request.
        SelectKeyboardItem(view, entry);
        return true;
    }

    private void OnFolderNavigationKeyProcessed(object sender, KeyRoutedEventArgs args)
    {
        if (!_selectAfterNavigation) return;
        _selectAfterNavigation = false;
        // ListView/GridView has already processed the arrow, including virtualization.
        // Consume its actual target before KeyUp; GotFocus may be delivered later.
        var view = ActiveItemView;
        if (_changingPresentation || FocusedFolderEntry() is not { } entry) return;
        SelectKeyboardItem(view, entry);
    }

    private static bool FocusItem(ListViewBase view, FolderEntry entry)
    {
        // WinUI handles row geometry, scrolling and virtualization on subsequent arrows.
        var container = view.ContainerFromItem(entry) as UIElement;
        if (container is null)
        {
            view.ScrollIntoView(entry);
            view.UpdateLayout();
            container = view.ContainerFromItem(entry) as UIElement;
        }
        return container?.Focus(FocusState.Keyboard) == true;
    }

    private void OnFolderItemGotFocus(object sender, RoutedEventArgs args)
    {
        var view = (ListViewBase)sender;
        var entry = FocusedFolderEntry();
        if (PopupDiagnostics.IsEnabled)
            PopupDiagnostics.Write(_chrome.Hwnd, "Item focus", $"path={entry?.FullPath} follows={_selectOnTabFocus} " +
                $"changing={_changingPresentation} active={view == ActiveItemView}");
        // Keep the focus indicator in sync even when layout or a header action
        // restores focus without changing the user's selection.
        SetItemFocus(entry);
        if (!_selectOnTabFocus || _changingPresentation || entry is null || view != ActiveItemView) return;
        _selectOnTabFocus = false;
        SelectKeyboardItem(view, entry);
    }

    private void SelectKeyboardItem(ListViewBase view, FolderEntry entry)
    {
        var index = view.Items.IndexOf(entry);
        if ((uint)index >= (uint)_displayedEntries.Count) return;
        SetItemFocus(_displayedEntries[index]);
        _selection.Replace(_keyboardSelection.Move(_displayedEntries, index, _selection.Items,
            extend: _extendKeyboardSelection, preserve: _preserveKeyboardSelection));
        _keyboardSelectionCursor = Native.GetCursorPos(out var cursor) ? cursor : null;
    }

    private void OnFolderItemLostFocus(object sender, RoutedEventArgs args) => SetItemFocus(FocusedFolderEntry());

    private void SetItemFocus(FolderEntry? entry)
    {
        if (ReferenceEquals(_keyboardFocusEntry, entry)) return;
        _keyboardFocusEntry?.SetKeyboardFocus(false);
        _keyboardFocusEntry = entry;
        entry?.SetKeyboardFocus(true);
    }

    private FolderEntry? FocusedFolderEntry()
    {
        if (Root.XamlRoot is not { } root) return null;
        var view = ActiveItemView;
        var focused = FocusManager.GetFocusedElement(root) as DependencyObject;
        var container = FolderItemContainer.FromChild(view, focused);
        return container is null ? null : view.ItemFromContainer(container) as FolderEntry;
    }

    private bool HandleSelectionSpace()
    {
        if (FocusedFolderEntry() is not { } entry) return false;
        if (!IsModifierDown()) return true; // Space never opens an item through the shell.
        if (!IsKeyDown(VirtualKey.Control) || IsKeyDown(VirtualKey.Shift) || IsKeyDown(VirtualKey.Menu)
            || IsKeyDown(VirtualKey.LeftWindows) || IsKeyDown(VirtualKey.RightWindows)) return false;
        _selection.Toggle(entry);
        return true;
    }

    private void OnFolderContainerContentChanging(ListViewBase sender, ContainerContentChangingEventArgs args)
    {
        if (args.InRecycleQueue || args.Phase != 0) return;
        args.ItemContainer.SetBinding(AutomationProperties.ItemStatusProperty, new Binding
        {
            Source = args.Item,
            Path = new PropertyPath(nameof(FolderEntry.SelectionStatus)),
            Mode = BindingMode.OneWay
        });
    }

    private IReadOnlySet<string> RetainedDisplayPaths()
    {
        var paths = _selection.Items.Select(entry => entry.FullPath).ToHashSet(StringComparer.Ordinal);
        if (_keyboardSelection.Current is { } focused) paths.Add(focused.FullPath);
        if (FolderViewport.Capture(ActiveItemView, _keyboardSelection.Current).Anchor is { } anchor)
            paths.Add(anchor.Path);
        return paths;
    }

    private FolderEntry? RetainedItem()
    {
        var path = _keyboardSelection.Current?.FullPath;
        return _displayedEntries.FirstOrDefault(entry => entry.FullPath == path)
            ?? _displayedEntries.FirstOrDefault(entry => entry.IsSelected);
    }

    private void ChangePresentation(Action update, bool returnFocus)
    {
        CancelPresentationRestore();
        var viewport = FolderViewport.Capture(ActiveItemView, _keyboardSelection.Current);
        var restoreFocus = returnFocus || FocusedFolderEntry() is not null;
        var version = ++_presentationVersion;
        if (PopupDiagnostics.IsEnabled)
            PopupDiagnostics.Write(_chrome.Hwnd, "Capture viewport", $"panel={ActiveItemView.ItemsPanelRoot?.GetType().Name} " +
                $"path={viewport.Anchor?.Path} top={viewport.Anchor?.Top} offset={viewport.Offset} selected={_selection.Items.Count}");
        _selectOnTabFocus = false;
        _selectAfterNavigation = false;
        _changingPresentation = true;
        try { update(); }
        finally { _changingPresentation = false; }

        RestorePresentationAfterLayout(ActiveItemView, viewport, restoreFocus, version);
    }

    private void RestorePresentationAfterLayout(ListViewBase view, FolderViewport viewport, bool restoreFocus, long version)
    {
        var attempts = 0;
        _presentationRestore = (_, _) =>
        {
            if (version != _presentationVersion || !_chrome.IsVisible || view != ActiveItemView)
            {
                CancelPresentationRestore();
                return;
            }

            // AppWindow resizing and virtualized container layout complete after the click.
            // A rendering frame observes the new column count before measuring the anchor.
            _changingPresentation = true;
            try
            {
                if (viewport.TryRestore(view, _displayedEntries, _chrome.Hwnd))
                {
                    if (restoreFocus) RestoreVisibleItemFocus(view, viewport);
                    CancelPresentationRestore();
                }
                else if (++attempts >= 3)
                {
                    CancelPresentationRestore();
                }
                else
                {
                    view.InvalidateMeasure();
                }
            }
            finally { _changingPresentation = false; }
        };
        CompositionTarget.Rendering += _presentationRestore;
    }

    private void CancelPresentationRestore()
    {
        if (_presentationRestore is null) return;
        CompositionTarget.Rendering -= _presentationRestore;
        _presentationRestore = null;
    }

    private void RestoreVisibleItemFocus(ListViewBase view, FolderViewport viewport)
    {
        if (RetainedItem() is not { } entry) return;
        _keyboardSelection.RestoreFocus(entry);
        // Focusing a virtualized item would scroll back to an offscreen selection.
        if (entry.FullPath != viewport.Anchor?.Path)
        {
            Root.Focus(FocusState.Programmatic);
            return;
        }
        if (view.ContainerFromItem(entry) is UIElement container && container.Focus(FocusState.Programmatic))
        {
            SetItemFocus(entry);
            _keyboardSelectionCursor = Native.GetCursorPos(out var cursor) ? cursor : null;
        }
    }

    private void OnSortMenuClosed(object sender, object args)
    {
        if (!_returnFocusAfterSort) return;
        _returnFocusAfterSort = false;
        var view = ActiveItemView;
        var viewport = FolderViewport.Capture(view, _keyboardSelection.Current);
        _changingPresentation = true;
        try { RestoreVisibleItemFocus(view, viewport); }
        finally { _changingPresentation = false; }
    }

    private void ResetKeyboardSelection()
    {
        CancelPresentationRestore();
        _selectAfterNavigation = false;
        _presentationVersion++;
        SetItemFocus(null);
        _returnFocusAfterSort = false;
        _keyboardSelection.Reset();
        _keyboardSelectionCursor = null;
    }
}
