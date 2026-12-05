namespace FolderDock.Core;

public enum PreviewForegroundChange { Wait, FollowViewer, KeepFolder, Dismiss }

public static class PreviewForeground
{
    // A launcher can show a transient console or splash before its actual viewer.
    // Once the viewer is identified, unrelated foreground windows remain unrelated.
    public static PreviewForegroundChange Evaluate(bool hasForeground, bool? belongsToViewer,
        bool trackedViewerVisible, bool trackedViewerIdentified, bool withinLaunchPeriod, bool userSwitching)
    {
        if (!hasForeground)
            return trackedViewerIdentified && !trackedViewerVisible && !userSwitching
                ? PreviewForegroundChange.KeepFolder : PreviewForegroundChange.Wait;
        if (belongsToViewer == true ||
            (belongsToViewer is null && !trackedViewerIdentified && withinLaunchPeriod && !userSwitching))
            return PreviewForegroundChange.FollowViewer;

        return !trackedViewerVisible && !userSwitching
            ? PreviewForegroundChange.KeepFolder : PreviewForegroundChange.Dismiss;
    }
}
