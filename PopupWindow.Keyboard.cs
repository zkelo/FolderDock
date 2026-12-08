using FolderDock.Core;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;
using Microsoft.UI.Xaml.Automation;
using Microsoft.UI.Xaml.Data;
using Microsoft.UI.Xaml.Input;
using Windows.System;

namespace FolderDock;

public sealed partial class PopupWindow
{
    private readonly KeyboardSelection<FolderEntry> _keyboardSelection = new();
    private Native.POINT? _keyboardSelectionCursor;

    private ListViewBase ActiveItemView => IsGridView ? ItemsGrid : ItemsList;

    private void OnFolderNavigationKeyDown(object sender, KeyRoutedEventArgs args)
    {
        if (args.Key is not (VirtualKey.Left or VirtualKey.Right or VirtualKey.Up or VirtualKey.Down)) return;
        if (_dragInProgress || _marquee.IsTracking || _shellMenuOpen || IsKeyDown(VirtualKey.Menu)) return;

        var view = ActiveItemView;
        var focused = FocusManager.GetFocusedElement(Root.XamlRoot);
        if (focused is DependencyObject element && focused != Root && focused != view)
        {
            // Search and header controls own their arrows. A newly realized item
            // can already be focused before the user has selected anything.
            var container = FolderItemContainer.FromChild(view, element);
            if (container is null || _selection.Items.Count > 0) return;
        }
        if (_displayedEntries.Count == 0) return;

        // Enter the item view on the first arrow. WinUI then handles row geometry,
        // scrolling and virtualization for subsequent movements in either view.
        var first = view.ContainerFromIndex(0) as UIElement;
        if (first is null)
        {
            view.ScrollIntoView(_displayedEntries[0]);
            view.UpdateLayout();
            first = view.ContainerFromIndex(0) as UIElement;
        }
        if (first?.Focus(FocusState.Keyboard) != true) return;
        // The first item may already hold logical focus, in which case WinUI
        // does not raise GotFocus again for this explicit navigation request.
        SelectKeyboardItem(0);
        args.Handled = true;
    }

    private void OnFolderItemGotFocus(object sender, RoutedEventArgs args)
    {
        var view = (ListViewBase)sender;
        var container = FolderItemContainer.FromChild(view, args.OriginalSource as DependencyObject);
        if (container?.FocusState != FocusState.Keyboard || view != ActiveItemView) return;
        var index = view.IndexFromContainer(container);
        if ((uint)index < (uint)_displayedEntries.Count) SelectKeyboardItem(index);
    }

    private void SelectKeyboardItem(int index)
    {
        _selection.Replace(_keyboardSelection.Move(_displayedEntries, index, _selection.Items,
            extend: IsKeyDown(VirtualKey.Shift), preserve: IsKeyDown(VirtualKey.Control)));
        _keyboardSelectionCursor = Native.GetCursorPos(out var cursor) ? cursor : null;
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

    private void ResetKeyboardSelection()
    {
        _keyboardSelection.Reset();
        _keyboardSelectionCursor = null;
    }
}
