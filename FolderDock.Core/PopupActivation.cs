namespace FolderDock.Core;

public enum PopupActivationAction { Show, Dismiss, Ignore }

/// Resolves taskbar clicks against the root shortcut, even inside a subfolder.
public sealed class PopupActivation(TimeProvider clock)
{
    // Light dismiss may hide the window before the redirected click arrives.
    private static readonly TimeSpan RedirectDelay = TimeSpan.FromMilliseconds(600);
    private string? _dismissedRoot;
    private long _dismissedAt;

    public void RecordDismissal(string root)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(root);
        _dismissedRoot = root;
        _dismissedAt = clock.GetTimestamp();
    }

    public PopupActivationAction Resolve(string folder, string? visibleRoot)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(folder);
        if (SameRoot(visibleRoot, folder)) return PopupActivationAction.Dismiss;
        if (SameRoot(_dismissedRoot, folder) && clock.GetElapsedTime(_dismissedAt) < RedirectDelay)
            return PopupActivationAction.Ignore;
        return PopupActivationAction.Show;
    }

    // The activation adapter supplies full paths. Compare them without filesystem access.
    private static bool SameRoot(string? root, string folder) =>
        root is not null && string.Equals(Path.TrimEndingDirectorySeparator(root),
            Path.TrimEndingDirectorySeparator(folder), StringComparison.OrdinalIgnoreCase);
}
