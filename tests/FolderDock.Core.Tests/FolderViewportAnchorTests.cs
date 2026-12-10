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
        Assert.Equal(121, tile.OffsetAfterLayout(100, 0, 30, 200, 500));
    }

    [Fact]
    public void ReorderingALargeFolderIncludesSelectedAndVisiblePathsBeyondTheLimit()
    {
        var entries = Enumerable.Range(0, FolderSearch.MaxResults + 20)
            .Select(i => new FolderSnapshotEntry($"item-{i}", $"/root/item-{i}", false)).ToArray();
        var sorted = new FolderSnapshot(entries, false);
        var retained = new HashSet<string> { entries[1].FullPath, entries[^2].FullPath, entries[^1].FullPath, "/missing/deleted" };
        var visible = sorted.DisplayEntries(retained).ToArray();

        Assert.Equal(FolderSearch.MaxResults, visible.Length);
        Assert.Equal(entries.Take(FolderSearch.MaxResults - 2).Concat(entries.TakeLast(2)), visible);
        Assert.Equal(entries.Take(FolderSearch.MaxResults), sorted.DisplayEntries());
    }

    [Theory]
    [InlineData(120, 35, 162)]
    [InlineData(0, -25, 0)]
    [InlineData(380, 65, 400)]
    public void NewOffsetKeepsTheSameRowPositionWithinTheAvailableScrollRange(double current, double newTop, double expected) =>
        Assert.Equal(expected, _visible[0].OffsetAfterLayout(current, newTop, 32, 200, 400));
}
