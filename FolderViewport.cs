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
        if (scroller?.Content is not UIElement content || view.ItemsPanelRoot is not { } panel) return new(null, 0);
        (int First, int Last) visibleRange = panel switch
        {
            ItemsStackPanel list => (list.FirstVisibleIndex, list.LastVisibleIndex),
            ItemsWrapGrid grid => (grid.FirstVisibleIndex, grid.LastVisibleIndex),
            _ => (-1, -1)
        };
        var visible = panel.Children.OfType<SelectorItem>()
            .Select(container => (Item: view.ItemFromContainer(container) as FolderEntry,
                Bounds: ContentBounds(container, content), Index: view.IndexFromContainer(container)))
            .Where(row => row.Index >= 0 && row.Item is not null && row.Bounds.Height > 0 &&
                (visibleRange.First >= 0
                    ? row.Index >= visibleRange.First && row.Index <= visibleRange.Last
                    : row.Bounds.Bottom > scroller.VerticalOffset && row.Bounds.Top < scroller.VerticalOffset + scroller.ViewportHeight))
            .OrderBy(row => row.Index)
            .Select(row => new FolderViewportAnchor(row.Item!.FullPath, row.Bounds.Top - scroller.VerticalOffset, row.Bounds.Height, row.Item.IsSelected));
        return new(FolderViewportAnchor.Choose(visible, focused?.FullPath), scroller.VerticalOffset);
    }

    public bool TryRestore(ListViewBase view, IReadOnlyList<FolderEntry> entries, nint owner)
    {
        view.UpdateLayout();
        var scroller = Scroller(view);
        if (scroller?.Content is not UIElement content) return Anchor is null;
        var offset = Offset;
        if (FindAnchorEntry(entries) is { } item)
        {
            if (!TryMeasureAnchor(view, item, content, out var bounds)) return false;
            offset = Anchor!.OffsetAfterLayout(bounds.Top, bounds.Height,
                scroller.ViewportHeight, scroller.ScrollableHeight);
            LogRestoration(view, scroller, item, bounds, offset, owner);
        }
        scroller.ChangeView(null, Math.Clamp(offset, 0, scroller.ScrollableHeight), null, true);
        return true;
    }

    private FolderEntry? FindAnchorEntry(IReadOnlyList<FolderEntry> entries) =>
        Anchor is { } anchor ? entries.FirstOrDefault(entry => entry.FullPath == anchor.Path) : null;

    private static bool TryMeasureAnchor(ListViewBase view, FolderEntry item, UIElement content, out Rect bounds)
    {
        bounds = default;
        if (view.ContainerFromItem(item) is not SelectorItem)
        {
            view.ScrollIntoView(item, ScrollIntoViewAlignment.Leading);
            // Realization can expose a container before its coordinates reach the new layout.
            // Measure it on the next rendering frame.
            return false;
        }
        if (view.ContainerFromItem(item) is not SelectorItem container || container.ActualHeight <= 0)
            return false;
        // The scroll offset can change before the compositor applies its translation.
        // Measure in the unscrolled content so that offset is never counted twice.
        bounds = ContentBounds(container, content);
        return true;
    }

    private void LogRestoration(ListViewBase view, ScrollViewer scroller, FolderEntry item,
        Rect bounds, double offset, nint owner)
    {
        if (!PopupDiagnostics.IsEnabled) return;
        PopupDiagnostics.Write(owner, "Restore viewport", $"panel={view.ItemsPanelRoot?.GetType().Name} " +
            $"path={item.FullPath} anchorTop={Anchor!.Top} contentTop={bounds.Top} current={scroller.VerticalOffset} target={offset} " +
            $"viewWidth={view.ActualWidth} panelWidth={view.ItemsPanelRoot?.ActualWidth} viewport={scroller.ViewportHeight}");
    }

    private static Rect ContentBounds(FrameworkElement element, UIElement content) =>
        element.TransformToVisual(content).TransformBounds(new Rect(0, 0, element.ActualWidth, element.ActualHeight));

    private static ScrollViewer? Scroller(ListViewBase view)
    {
        for (DependencyObject? element = view.ItemsPanelRoot; element is not null; element = VisualTreeHelper.GetParent(element))
            if (element is ScrollViewer scroller) return scroller;
        return null;
    }
}
