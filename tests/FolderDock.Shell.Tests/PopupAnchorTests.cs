using System.Drawing;
using FolderDock.Core;
using Xunit;

namespace FolderDock.Shell.Tests;

public sealed class PopupAnchorTests
{
    private static readonly Rectangle SecondaryMonitor = new(1920, -915, 1080, 1920);
    private static readonly Point Click = new(2400, 985);
    private static readonly Size PopupSize = new(340, 196);

    [Fact]
    public void NativeWorkAreaReachesPopupPlacementWithoutAddingTheMonitorOrigin()
    {
        var workArea = new Rectangle(1920, -915, 1080, 1880);
        var explorerTaskbar = Rectangle.FromLTRB(SecondaryMonitor.Left, workArea.Bottom,
            SecondaryMonitor.Right, SecondaryMonitor.Bottom);

        var anchor = PopupAnchor.Read(Click, (SecondaryMonitor, workArea),
            _ => throw new InvalidOperationException("A successful native query should skip the SDK fallback."),
            (monitor, work) => TaskbarGeometry.Measure(monitor, work, TaskbarEdge.Bottom, explorerTaskbar, true));

        Assert.Equal(new Rectangle(2230, 757, 340, 196), anchor.CalculateBounds(PopupSize));
        Assert.Equal(workArea, anchor.Taskbar.WorkArea);
    }

    [Theory]
    [InlineData(1920, -915)]
    [InlineData(0, 0)]
    public void SdkFallbackPreservesBottomToolbarReservationWithoutAnExplorerTaskbar(int workX, int workY)
    {
        var reportedWorkArea = new Rectangle(workX, workY, 1080, 1840);
        var anchor = PopupAnchor.Read(Click, nativeBounds: null,
            _ => (SecondaryMonitor, reportedWorkArea),
            (monitor, work) => TaskbarGeometry.Measure(monitor, work, null, Rectangle.Empty, false));

        Assert.Equal(new Rectangle(2230, 717, 340, 196), anchor.CalculateBounds(PopupSize));
        Assert.Equal(new Rectangle(1920, -915, 1080, 1840), anchor.Taskbar.WorkArea);
        Assert.Equal(TaskbarEdge.Bottom, anchor.Taskbar.Edge);
    }
}
