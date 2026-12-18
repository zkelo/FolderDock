using System;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;
using Microsoft.UI.Xaml.Controls.Primitives;
using Microsoft.UI.Xaml.Media;

namespace FolderDock;

internal static class FolderItemContainer
{
    private const double RowTolerance = 1;

    public static bool IsInFirstRow(ListViewBase view, SelectorItem item)
    {
        if (view.IndexFromContainer(item) == 0) return true;
        // Compare with item zero, since scrolling changes which row is visible first.
        if (view is not GridView || view.ContainerFromIndex(0) is not UIElement first) return false;
        var verticalOffset = item.TransformToVisual(first).TransformPoint(default).Y;
        return Math.Abs(verticalOffset) < RowTolerance;
    }

    public static SelectorItem? FromChild(ListViewBase view, DependencyObject? child)
    {
        for (var element = child; element is not null && element != view;
             element = VisualTreeHelper.GetParent(element))
        {
            if (element is SelectorItem item) return item;
        }
        return null;
    }
}
