namespace FolderDock.Core;

/// <summary>Pin state and dismissal rules for a single popup session.</summary>
public sealed class PopupSession
{
    // A newly opened popup may briefly lose activation while being shown.
    private static readonly TimeSpan DismissGracePeriod = TimeSpan.FromMilliseconds(300);

    public bool IsPinned { get; private set; }

    public void Begin() => IsPinned = false;

    public void TogglePin() => IsPinned = !IsPinned;

    public bool ShouldDismiss(PopupDismissalReason reason, PopupDismissalContext context)
    {
        var allowedByEvent = reason switch
        {
            PopupDismissalReason.Explicit => true,
            PopupDismissalReason.Deactivated =>
                !context.IsActive &&
                !context.IsShellMenuOpen &&
                context.TimeSinceShown > DismissGracePeriod,
            PopupDismissalReason.DragCompleted => !context.IsActive && context.IsVisible,
            PopupDismissalReason.ShellMenuCompleted =>
                !context.IsActive && context.IsVisible && !context.IsShellMenuOpen,
            PopupDismissalReason.ExternalLaunch => true,
            _ => throw new ArgumentOutOfRangeException(nameof(reason), reason, null)
        };

        return allowedByEvent && (reason == PopupDismissalReason.Explicit ||
            (!IsPinned && !context.IsDragInProgress));
    }
}
