namespace FolderDock.Core;

public readonly record struct PopupDismissalContext(
    bool IsActive,
    bool IsVisible,
    bool IsShellMenuOpen,
    TimeSpan TimeSinceShown,
    bool IsDragInProgress = false);
