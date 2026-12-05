using FolderDock.Core;
using Xunit;

namespace FolderDock.Core.Tests;

public sealed class PreviewForegroundTests
{
    [Theory]
    [InlineData(true, false, false, PreviewForegroundChange.FollowViewer)]
    [InlineData(null, true, false, PreviewForegroundChange.FollowViewer)]
    [InlineData(false, true, false, PreviewForegroundChange.Wait)]
    [InlineData(false, true, true, PreviewForegroundChange.Dismiss)]
    [InlineData(null, false, false, PreviewForegroundChange.Dismiss)]
    public void HandlesIntermediateWindowsDuringAnExplicitPreviewLaunch(bool? belongs, bool withinLaunch,
        bool userSwitching, PreviewForegroundChange expected) =>
        Assert.Equal(expected, PreviewForeground.OnLaunch(belongs, withinLaunch, userSwitching));

    [Theory]
    // No active window is a valid result of closing a viewer.
    [InlineData(false, null, false, true, false, false, PreviewForegroundChange.KeepFolder)]
    [InlineData(false, null, true, true, false, false, PreviewForegroundChange.Wait)]
    [InlineData(false, null, false, false, true, false, PreviewForegroundChange.Wait)]
    [InlineData(false, null, false, true, false, true, PreviewForegroundChange.Wait)]
    // A PowerShell helper can replace its startup window with the preview dialog.
    [InlineData(true, true, true, false, false, false, PreviewForegroundChange.FollowViewer)]
    [InlineData(true, true, false, true, false, true, PreviewForegroundChange.FollowViewer)]
    [InlineData(true, null, false, false, true, false, PreviewForegroundChange.FollowViewer)]
    // A visible viewer can lose activation briefly while opening another window.
    [InlineData(true, false, true, true, true, false, PreviewForegroundChange.Wait)]
    [InlineData(true, null, true, true, true, false, PreviewForegroundChange.Wait)]
    [InlineData(true, null, true, true, false, false, PreviewForegroundChange.Dismiss)]
    // The viewer exits and Windows restores another application.
    [InlineData(true, null, false, true, true, false, PreviewForegroundChange.KeepFolder)]
    [InlineData(true, false, false, true, false, false, PreviewForegroundChange.KeepFolder)]
    // Explicitly choosing another window dismisses the folder.
    [InlineData(true, null, true, false, true, true, PreviewForegroundChange.Dismiss)]
    [InlineData(true, null, false, false, true, true, PreviewForegroundChange.Dismiss)]
    [InlineData(true, false, true, true, false, true, PreviewForegroundChange.Dismiss)]
    public void DistinguishesLaunchTransitionsAndClosingFromAnOutsideSwitch(bool hasForeground,
        bool? belongs, bool previousVisible, bool previousIdentified, bool withinLaunch, bool userSwitching,
        PreviewForegroundChange expected)
    {
        Assert.Equal(expected, PreviewForeground.Evaluate(hasForeground, belongs, previousVisible,
            previousIdentified, withinLaunch, userSwitching));
    }
}
