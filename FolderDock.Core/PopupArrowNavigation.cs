namespace FolderDock.Core;

public enum PopupArrow { Left, Right, Up, Down }

public enum PopupFocusArea { Folder, FirstRow, Item, Search, HeaderButton }

public enum PopupArrowAction
{
    PassThrough,
    KeepFocus,
    FocusSearch,
    EnterItems,
    SelectFirstItem,
    PreviousHeaderControl,
    NextHeaderControl
}

/// Routes arrows across the folder, search editor and header.
/// PassThrough leaves normal editing and item navigation to the host.
public readonly record struct PopupArrowNavigation(bool HasItems, bool SearchOnSeparateRow)
{
    public PopupArrowAction Resolve(PopupFocusArea origin, PopupArrow arrow,
        bool canMoveCaret = false, bool modified = false) =>
        origin switch
        {
            // Modified arrows can start a selection, but never cross into the header.
            PopupFocusArea.Folder when modified && HasItems => PopupArrowAction.EnterItems,
            _ when modified => PopupArrowAction.PassThrough,
            PopupFocusArea.Folder => FromFolder(arrow),
            PopupFocusArea.FirstRow when arrow == PopupArrow.Up => PopupArrowAction.FocusSearch,
            PopupFocusArea.Search => FromSearch(arrow, canMoveCaret),
            PopupFocusArea.HeaderButton => FromHeaderButton(arrow),
            _ => PopupArrowAction.PassThrough
        };

    private PopupArrowAction FromFolder(PopupArrow arrow) =>
        !HasItems || arrow == PopupArrow.Up ? PopupArrowAction.FocusSearch : PopupArrowAction.EnterItems;

    private PopupArrowAction FromSearch(PopupArrow arrow, bool canMoveCaret) =>
        arrow switch
        {
            PopupArrow.Up => PopupArrowAction.NextHeaderControl,
            PopupArrow.Down => HasItems ? PopupArrowAction.SelectFirstItem : PopupArrowAction.KeepFocus,
            _ when canMoveCaret => PopupArrowAction.PassThrough,
            _ => AlongHeader(arrow)
        };

    private PopupArrowAction FromHeaderButton(PopupArrow arrow)
    {
        if (arrow != PopupArrow.Down) return AlongHeader(arrow);
        return SearchOnSeparateRow || !HasItems ? PopupArrowAction.FocusSearch : PopupArrowAction.SelectFirstItem;
    }

    private static PopupArrowAction AlongHeader(PopupArrow arrow) =>
        arrow switch
        {
            PopupArrow.Left => PopupArrowAction.PreviousHeaderControl,
            PopupArrow.Right => PopupArrowAction.NextHeaderControl,
            _ => PopupArrowAction.PassThrough
        };
}
