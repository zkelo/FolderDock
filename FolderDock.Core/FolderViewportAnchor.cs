namespace FolderDock.Core;

/// The position of one visible item relative to the top of the folder viewport.
public sealed record FolderViewportAnchor(string Path, double Top, double Height, bool Selected)
{
    public static FolderViewportAnchor? Choose(IEnumerable<FolderViewportAnchor> visible, string? focusedPath)
    {
        FolderViewportAnchor? first = null;
        FolderViewportAnchor? selected = null;
        foreach (var item in visible)
        {
            if (item.Path == focusedPath) return item;
            first ??= item;
            if (item.Selected) selected ??= item;
        }
        return selected ?? first;
    }

    public double OffsetAfterLayout(double currentOffset, double newTop, double newHeight,
        double viewportHeight, double scrollableHeight)
    {
        // A partly clipped tile can be taller than an entire list row.
        var top = Top < 0 ? Top / Height * newHeight : Top;
        var visibleTop = Math.Clamp(top, Math.Min(0, 1 - newHeight), Math.Max(0, viewportHeight - 1));
        return Math.Clamp(currentOffset + newTop - visibleTop, 0, scrollableHeight);
    }
}
