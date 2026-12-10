using System;
using System.Collections.Generic;
using System.Linq;
using FolderDock.Core;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;
using Microsoft.UI.Xaml.Controls.Primitives;
using Microsoft.UI.Xaml.Media;
using Windows.Foundation;

namespace FolderDock;

internal sealed record FolderViewport(FolderViewportAnchor? Anchor, double Offset)
{
    public static FolderViewport Capture(ListViewBase view, FolderEntry? focused)
    {
        var scroller = Scroller(view);
        if (scroller is null || view.ItemsPanelRoot is not { } panel) return new(null, 0);
        var visible = panel.Children.OfType<SelectorItem>()
            .Select(container => (Item: view.ItemFromContainer(container) as FolderEntry,
                Bounds: Bounds(container, scroller), Index: view.IndexFromContainer(container)))
            .Where(row => row.Index >= 0 && row.Item is not null && row.Bounds.Height > 0 &&
                row.Bounds.Bottom > 0 && row.Bounds.Top < scroller.ViewportHeight)
            .OrderBy(row => row.Index)
            .Select(row => new FolderViewportAnchor(row.Item!.FullPath, row.Bounds.Top, row.Bounds.Height, row.Item.IsSelected));
        return new(FolderViewportAnchor.Choose(visible, focused?.FullPath), scroller.VerticalOffset);
    }

    public bool TryRestore(ListViewBase view, IReadOnlyList<FolderEntry> entries)
    {
        view.UpdateLayout();
        var scroller = Scroller(view);
        if (scroller is null) return Anchor is null;
        var offset = Offset;
        var item = Anchor is null ? null : entries.FirstOrDefault(entry => entry.FullPath == Anchor.Path);
        if (item is not null)
        {
            if (view.ContainerFromItem(item) is not SelectorItem)
            {
                view.ScrollIntoView(item, ScrollIntoViewAlignment.Leading);
                view.UpdateLayout();
            }
            if (view.ContainerFromItem(item) is not SelectorItem container || container.ActualHeight <= 0)
                return false;
            var bounds = Bounds(container, scroller);
            offset = Anchor!.OffsetAfterLayout(scroller.VerticalOffset, bounds.Top, bounds.Height,
                scroller.ViewportHeight, scroller.ScrollableHeight);
        }
        scroller.ChangeView(null, Math.Clamp(offset, 0, scroller.ScrollableHeight), null, true);
        return true;
    }

    private static Rect Bounds(FrameworkElement element, ScrollViewer scroller) =>
        element.TransformToVisual(scroller).TransformBounds(new Rect(0, 0, element.ActualWidth, element.ActualHeight));

    private static ScrollViewer? Scroller(ListViewBase view)
    {
        for (DependencyObject? element = view.ItemsPanelRoot; element is not null; element = VisualTreeHelper.GetParent(element))
            if (element is ScrollViewer scroller) return scroller;
        return null;
    }
}
