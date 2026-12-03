using System;
using System.Drawing;
using FolderDock.Core;

namespace FolderDock;

internal sealed record PopupAnchor(Point Click, Rectangle Monitor, Rectangle WorkArea,
    TaskbarLayout Taskbar, Rectangle ReportedWorkArea)
{
    internal static PopupAnchor Read(Point click,
        (Rectangle OuterBounds, Rectangle WorkArea)? nativeBounds,
        Func<Point, (Rectangle OuterBounds, Rectangle WorkArea)> readDisplayBounds,
        Func<Rectangle, Rectangle, TaskbarLayout> locateTaskbar, PopupAnchor? previous = null)
    {
        var (monitor, reportedWorkArea) = nativeBounds ?? readDisplayBounds(click);
        var workArea = nativeBounds.HasValue
            ? reportedWorkArea
            : ResolveDisplayWorkArea(monitor, reportedWorkArea);

        // Keep the captured taskbar still while auto-hide animates.
        if (previous is not null && previous.Monitor == monitor && previous.WorkArea == workArea)
            return previous;

        return new PopupAnchor(click, monitor, workArea, locateTaskbar(monitor, workArea), reportedWorkArea);
    }

    internal Rectangle CalculateBounds(Size requested) =>
        PopupPlacement.Calculate(Taskbar.WorkArea, Taskbar.Edge, Click, requested);

    private static Rectangle ResolveDisplayWorkArea(Rectangle monitor, Rectangle reportedWorkArea)
    {
        if (reportedWorkArea.Width <= 0 || reportedWorkArea.Height <= 0)
            return monitor;

        // The SDK documents monitor-relative offsets but can report desktop coordinates.
        // Prefer a rectangle that already fits before trying to add the origin.
        if (monitor.Contains(reportedWorkArea))
            return reportedWorkArea;

        reportedWorkArea.Offset(monitor.Location);
        return monitor.Contains(reportedWorkArea) ? reportedWorkArea : monitor;
    }
}
