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

    public bool CanMoveCaret(PopupArrow arrow)
    {
        if (arrow is not (PopupArrow.Left or PopupArrow.Right)) return false;
        if (_search.SelectionLength > 0) return true;
        return arrow == PopupArrow.Left
            ? _search.SelectionStart > 0
            : _search.SelectionStart < _search.Text.Length;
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
