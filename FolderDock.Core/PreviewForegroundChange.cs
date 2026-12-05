namespace FolderDock.Core;

public enum PreviewForegroundChange { Wait, FollowViewer, KeepFolder, Dismiss }

public static class PreviewForeground
{
    public static PreviewForegroundChange OnLaunch(bool? belongsToViewer, bool withinLaunchPeriod, bool userSwitching)
    {
        if (belongsToViewer == true) return PreviewForegroundChange.FollowViewer;
        if (userSwitching || !withinLaunchPeriod) return PreviewForegroundChange.Dismiss;
        // A known unrelated window can surface while the requested process is starting.
        // An unidentified window could itself belong to a forwarded preview request.
        return belongsToViewer is null ? PreviewForegroundChange.FollowViewer : PreviewForegroundChange.Wait;
    }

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

        if (trackedViewerVisible && withinLaunchPeriod && !userSwitching)
            return PreviewForegroundChange.Wait;
        return !trackedViewerVisible && !userSwitching
            ? PreviewForegroundChange.KeepFolder : PreviewForegroundChange.Dismiss;
    }
}
