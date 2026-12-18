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
        (origin, arrow) switch
        {
            // Modified arrows can start a selection, but never cross into the header.
            (PopupFocusArea.Folder, _) when modified && HasItems => PopupArrowAction.EnterItems,
            _ when modified => PopupArrowAction.PassThrough,

            (PopupFocusArea.Folder, _) when !HasItems => PopupArrowAction.FocusSearch,
            (PopupFocusArea.Folder or PopupFocusArea.FirstRow, PopupArrow.Up) => PopupArrowAction.FocusSearch,
            (PopupFocusArea.Folder, _) => PopupArrowAction.EnterItems,

            (PopupFocusArea.Search, PopupArrow.Down) =>
                HasItems ? PopupArrowAction.SelectFirstItem : PopupArrowAction.KeepFocus,
            (PopupFocusArea.Search, PopupArrow.Up) => PopupArrowAction.NextHeaderControl,
            (PopupFocusArea.Search, _) when canMoveCaret => PopupArrowAction.PassThrough,

            (PopupFocusArea.HeaderButton, PopupArrow.Down) =>
                SearchOnSeparateRow || !HasItems ? PopupArrowAction.FocusSearch : PopupArrowAction.SelectFirstItem,
            (PopupFocusArea.Search or PopupFocusArea.HeaderButton, PopupArrow.Left) =>
                PopupArrowAction.PreviousHeaderControl,
            (PopupFocusArea.Search or PopupFocusArea.HeaderButton, PopupArrow.Right) =>
                PopupArrowAction.NextHeaderControl,

            _ => PopupArrowAction.PassThrough
        };
}
