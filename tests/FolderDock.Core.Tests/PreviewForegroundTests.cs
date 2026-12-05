using FolderDock.Core;
using Xunit;

namespace FolderDock.Core.Tests;

public sealed class PreviewForegroundTests
{
    [Theory]
    // No active window is a valid result of closing a viewer.
    [InlineData(false, null, false, true, false, false, PreviewForegroundChange.KeepFolder)]
    [InlineData(false, null, true, true, false, false, PreviewForegroundChange.Wait)]
    [InlineData(false, null, false, false, true, false, PreviewForegroundChange.Wait)]
    [InlineData(false, null, false, true, false, true, PreviewForegroundChange.Wait)]
    // A PowerShell helper can replace its startup window with the preview dialog.
    [InlineData(true, true, true, false, false, false, PreviewForegroundChange.FollowViewer)]
    [InlineData(true, null, false, false, true, false, PreviewForegroundChange.FollowViewer)]
    // The viewer exits and Windows restores another application.
    [InlineData(true, null, false, true, true, false, PreviewForegroundChange.KeepFolder)]
    [InlineData(true, false, false, true, false, false, PreviewForegroundChange.KeepFolder)]
    // Explicitly choosing another window dismisses the folder.
    [InlineData(true, null, true, false, true, true, PreviewForegroundChange.Dismiss)]
    [InlineData(true, false, true, true, false, true, PreviewForegroundChange.Dismiss)]
    public void DistinguishesLaunchTransitionsAndClosingFromAnOutsideSwitch(bool hasForeground,
        bool? belongs, bool previousVisible, bool previousIdentified, bool withinLaunch, bool userSwitching,
        PreviewForegroundChange expected)
    {
        Assert.Equal(expected, PreviewForeground.Evaluate(hasForeground, belongs, previousVisible,
            previousIdentified, withinLaunch, userSwitching));
    }
}
