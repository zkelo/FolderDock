using FolderDock.Core;
using Xunit;

namespace FolderDock.Core.Tests;

public sealed class FolderViewportAnchorTests
{
    private readonly FolderViewportAnchor[] _visible = [
        new(@"C:\root\one\same.txt", -7, 32, false),
        new(@"C:\root\two\same.txt", 24, 32, true),
        new(@"C:\root\three.txt", 55, 32, true)];

    [Fact]
    public void VisibleKeyboardFocusTakesPriorityOverOtherSelectedItems() =>
        Assert.Same(_visible[2], FolderViewportAnchor.Choose(_visible, _visible[2].Path));

    [Fact]
    public void AnOffscreenFocusKeepsTheFirstVisibleSelectedPath() =>
        Assert.Same(_visible[1], FolderViewportAnchor.Choose(_visible, @"C:\root\four.txt"));

    [Fact]
    public void ScrollingAwayFromSelectionKeepsTheFirstPartlyVisibleItem()
    {
        var visible = _visible.Select(item => item with { Selected = false }).ToArray();
        Assert.Same(visible[0], FolderViewportAnchor.Choose(visible, @"C:\root\offscreen.txt"));
        Assert.Null(FolderViewportAnchor.Choose([], null));
    }

    [Fact]
    public void AClippedTileRemainsVisibleWhenItBecomesAShorterListRow()
    {
        var tile = new FolderViewportAnchor("file", -70, 100, false);
        Assert.Equal(121, tile.OffsetAfterLayout(100, 30, 200, 500));
    }

    [Fact]
    public void FocusedItemCanAnchorTheLastRowsAfterReorderingALargeFolder()
    {
        var entries = Enumerable.Range(0, 2_000).Reverse()
            .Select(i => new FolderSnapshotEntry($"item-{i:D4}", $"/root/item-{i:D4}", false)).ToArray();
        var focused = entries[0].FullPath;
        var sorted = FolderSnapshotEntry.InDisplayOrder(entries, FolderSortOrder.Name, true);
        var visible = sorted.TakeLast(8)
            .Select((item, index) => new FolderViewportAnchor(item.FullPath, index * 32, 32, true));

        var anchor = FolderViewportAnchor.Choose(visible, focused);

        Assert.NotNull(anchor);
        Assert.Equal(focused, anchor.Path);
        Assert.Equal(7 * 32, anchor.Top);
    }

    [Theory]
    [InlineData(155, 162)]
    [InlineData(-25, 0)]
    [InlineData(445, 400)]
    public void NewOffsetKeepsTheSameRowPositionWithinTheAvailableScrollRange(double contentTop, double expected) =>
        Assert.Equal(expected, _visible[0].OffsetAfterLayout(contentTop, 32, 200, 400));
}
