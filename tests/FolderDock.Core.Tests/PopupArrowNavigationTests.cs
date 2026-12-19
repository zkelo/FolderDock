using FolderDock.Core;
using Xunit;

namespace FolderDock.Core.Tests;

public sealed class PopupArrowNavigationTests
{
    private static readonly PopupArrowNavigation Inline = new(HasItems: true, SearchOnSeparateRow: false);

    [Theory]
    [InlineData(PopupFocusArea.Folder, PopupArrow.Up, PopupArrowAction.FocusSearch)]
    [InlineData(PopupFocusArea.Folder, PopupArrow.Down, PopupArrowAction.EnterItems)]
    [InlineData(PopupFocusArea.Folder, PopupArrow.Left, PopupArrowAction.EnterItems)]
    [InlineData(PopupFocusArea.Folder, PopupArrow.Right, PopupArrowAction.EnterItems)]
    [InlineData(PopupFocusArea.FirstRow, PopupArrow.Up, PopupArrowAction.FocusSearch)]
    [InlineData(PopupFocusArea.FirstRow, PopupArrow.Right, PopupArrowAction.PassThrough)]
    [InlineData(PopupFocusArea.Item, PopupArrow.Up, PopupArrowAction.PassThrough)]
    [InlineData(PopupFocusArea.Item, PopupArrow.Down, PopupArrowAction.PassThrough)]
    [InlineData(PopupFocusArea.Search, PopupArrow.Down, PopupArrowAction.SelectFirstItem)]
    [InlineData(PopupFocusArea.Search, PopupArrow.Up, PopupArrowAction.NextHeaderControl)]
    [InlineData(PopupFocusArea.HeaderButton, PopupArrow.Up, PopupArrowAction.PassThrough)]
    public void RoutesArrowsBetweenTheFolderSearchAndHeader(
        PopupFocusArea origin, PopupArrow arrow, PopupArrowAction expected)
    {
        Assert.Equal(expected, Inline.Resolve(origin, arrow));
    }

    [Theory]
    [InlineData(false, false, PopupArrowAction.FocusSearch)]
    [InlineData(false, true, PopupArrowAction.FocusSearch)]
    [InlineData(true, false, PopupArrowAction.SelectFirstItem)]
    [InlineData(true, true, PopupArrowAction.FocusSearch)]
    public void DownFromAButtonFollowsTheLayout(bool hasItems, bool separateRow, PopupArrowAction expected)
    {
        var navigation = new PopupArrowNavigation(hasItems, separateRow);

        Assert.Equal(expected, navigation.Resolve(PopupFocusArea.HeaderButton, PopupArrow.Down));
    }

    [Theory]
    [InlineData(PopupArrow.Left)]
    [InlineData(PopupArrow.Right)]
    [InlineData(PopupArrow.Up)]
    [InlineData(PopupArrow.Down)]
    public void EveryArrowReachesSearchFromAnEmptyFolder(PopupArrow arrow)
    {
        var empty = new PopupArrowNavigation(HasItems: false, SearchOnSeparateRow: true);

        Assert.Equal(PopupArrowAction.FocusSearch, empty.Resolve(PopupFocusArea.Folder, arrow));
    }

    [Theory]
    [InlineData(PopupFocusArea.Folder, PopupArrow.Up, true, PopupArrowAction.EnterItems)]
    [InlineData(PopupFocusArea.Folder, PopupArrow.Right, true, PopupArrowAction.EnterItems)]
    [InlineData(PopupFocusArea.Folder, PopupArrow.Down, false, PopupArrowAction.PassThrough)]
    [InlineData(PopupFocusArea.FirstRow, PopupArrow.Up, true, PopupArrowAction.PassThrough)]
    [InlineData(PopupFocusArea.Search, PopupArrow.Right, true, PopupArrowAction.PassThrough)]
    [InlineData(PopupFocusArea.Search, PopupArrow.Down, true, PopupArrowAction.PassThrough)]
    [InlineData(PopupFocusArea.HeaderButton, PopupArrow.Left, true, PopupArrowAction.PassThrough)]
    [InlineData(PopupFocusArea.HeaderButton, PopupArrow.Down, true, PopupArrowAction.PassThrough)]
    public void ModifiedArrowsStayInTheirOwnArea(
        PopupFocusArea origin, PopupArrow arrow, bool hasItems, PopupArrowAction expected)
    {
        var navigation = new PopupArrowNavigation(hasItems, SearchOnSeparateRow: false);

        Assert.Equal(expected, navigation.Resolve(origin, arrow, modified: true));
    }

    [Fact]
    public void DownInEmptySearchIsConsumedWithoutSelectingAnItem()
    {
        var empty = new PopupArrowNavigation(HasItems: false, SearchOnSeparateRow: false);

        Assert.Equal(PopupArrowAction.KeepFocus, empty.Resolve(PopupFocusArea.Search, PopupArrow.Down));
    }

    [Theory]
    [InlineData(PopupArrow.Left, PopupArrowAction.PreviousHeaderControl)]
    [InlineData(PopupArrow.Right, PopupArrowAction.NextHeaderControl)]
    public void EditingTakesPriorityOverHorizontalNavigation(PopupArrow arrow, PopupArrowAction expected)
    {
        Assert.Equal(PopupArrowAction.PassThrough, Inline.Resolve(PopupFocusArea.Search, arrow, canMoveCaret: true));
        Assert.Equal(expected, Inline.Resolve(PopupFocusArea.Search, arrow, canMoveCaret: false));
        Assert.Equal(expected, Inline.Resolve(PopupFocusArea.HeaderButton, arrow));
    }
}
