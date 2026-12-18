namespace FolderDock.Core;

public enum PopupArrow { Left, Right, Up, Down }

public enum PopupFocusArea { Folder, FirstRow, Item, Search, HeaderButton }

public enum PopupArrowAction
{
    PassThrough,
    KeepFocus,
    FocusSearch,
    SelectFirstItem,
    PreviousHeaderControl,
    NextHeaderControl
}

/// Routes unmodified arrows across the folder, search editor and header.
/// PassThrough leaves normal editing and item navigation to the host.
public readonly record struct PopupArrowNavigation(bool HasItems, bool SearchOnSeparateRow)
{
    public PopupArrowAction Resolve(PopupFocusArea origin, PopupArrow arrow, bool canMoveCaret = false) =>
        (origin, arrow) switch
        {
            (PopupFocusArea.Folder, _) when !HasItems => PopupArrowAction.FocusSearch,
            (PopupFocusArea.Folder or PopupFocusArea.FirstRow, PopupArrow.Up) => PopupArrowAction.FocusSearch,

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
