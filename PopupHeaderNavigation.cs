using System;
using System.Linq;
using FolderDock.Core;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;

namespace FolderDock;

internal sealed class PopupHeaderNavigation
{
    private readonly TextBox _search;
    private readonly Control[] _controls;

    public PopupHeaderNavigation(Button back, TextBox search, StackPanel actions)
    {
        _search = search;
        // The header can wrap without changing its logical order. Back appears only in subfolders.
        _controls = [back, search, .. actions.Children.OfType<Control>()];
    }

    public bool Contains(DependencyObject element) =>
        element is Control control && Array.IndexOf(_controls, control) >= 0;

    public PopupArrow InReadingOrder(PopupArrow arrow) =>
        _search.FlowDirection == FlowDirection.LeftToRight ? arrow : arrow switch
        {
            PopupArrow.Left => PopupArrow.Right,
            PopupArrow.Right => PopupArrow.Left,
            _ => arrow
        };

    public bool CanMoveCaret(PopupArrow arrow)
    {
        if (arrow is not (PopupArrow.Left or PopupArrow.Right)) return false;
        if (_search.SelectionLength > 0) return true;
        var length = _search.Text.Length;
        if (length == 0) return false;
        var caret = _search.SelectionStart;
        if (caret > 0 && caret < length) return true;

        // A Latin file name can run in the opposite direction to the header.
        // Compare both ends of the query in window coordinates.
        var transform = _search.TransformToVisual(null);
        var start = transform.TransformBounds(_search.GetRectFromCharacterIndex(0, false));
        var end = transform.TransformBounds(_search.GetRectFromCharacterIndex(length - 1, true));
        if (start.X == end.X) return true;
        var atLeft = (caret == 0) == (start.X < end.X);
        return arrow == PopupArrow.Left ? !atLeft : atLeft;
    }

    public bool FocusPrevious(DependencyObject? current) => FocusAdjacent(current, -1);

    public bool FocusNext(DependencyObject? current) => FocusAdjacent(current, 1);

    private bool FocusAdjacent(DependencyObject? current, int step)
    {
        if (current is not Control control) return false;
        var index = Array.IndexOf(_controls, control);
        if (index < 0) return false;

        for (var i = index + step; i >= 0 && i < _controls.Length; i += step)
        {
            var candidate = _controls[i];
            if (candidate.Visibility == Visibility.Visible && candidate.IsEnabled && candidate.IsTabStop &&
                candidate.Focus(FocusState.Keyboard)) return true;
        }
        return false;
    }
}
