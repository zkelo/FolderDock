using FolderDock.Core;
using Xunit;

namespace FolderDock.Core.Tests;

public sealed class PopupSessionTests
{
    private static readonly PopupDismissalContext InactiveVisiblePopup = new(
        IsActive: false,
        IsVisible: true,
        IsShellMenuOpen: false,
        TimeSinceShown: TimeSpan.FromSeconds(1));

    [Fact]
    public void NewSessionStartsUnpinned()
    {
        var session = new PopupSession();

        Assert.False(session.IsPinned);
    }

    [Fact]
    public void PinCanBeToggledOnAndOffWithinSession()
    {
        var session = new PopupSession();

        session.TogglePin();
        Assert.True(session.IsPinned);

        session.TogglePin();
        Assert.False(session.IsPinned);
    }

    [Fact]
    public void ReopeningStartsUnpinnedEvenWhenPreviousSessionWasPinned()
    {
        var session = new PopupSession();
        session.Begin();
        session.TogglePin();

        session.Begin();

        Assert.False(session.IsPinned);
        Assert.True(session.ShouldDismiss(
            PopupDismissalReason.Deactivated, InactiveVisiblePopup));
    }

    [Theory]
    [InlineData(PopupDismissalReason.Deactivated)]
    [InlineData(PopupDismissalReason.ExternalLaunch)]
    [InlineData(PopupDismissalReason.DragCompleted)]
    [InlineData(PopupDismissalReason.ShellMenuCompleted)]
    public void PinKeepsPopupOpenForEveryAutomaticDismissalReason(
        PopupDismissalReason reason)
    {
        var session = new PopupSession();
        session.TogglePin();

        Assert.False(session.ShouldDismiss(reason, InactiveVisiblePopup));
        Assert.True(session.IsPinned);
    }

    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void ExplicitDismissalWorksDespitePinAndAutomaticDismissalBlockers(
        bool pinned)
    {
        var session = new PopupSession();
        if (pinned)
            session.TogglePin();
        var context = new PopupDismissalContext(
            IsActive: true,
            IsVisible: false,
            IsShellMenuOpen: true,
            TimeSinceShown: TimeSpan.FromMilliseconds(-1),
            IsDragInProgress: true);

        Assert.True(session.ShouldDismiss(PopupDismissalReason.Explicit, context));
    }

    [Theory]
    [InlineData(false, false, 301, true)]
    [InlineData(true, false, 301, false)]
    [InlineData(false, true, 301, false)]
    [InlineData(false, false, 299, false)]
    [InlineData(false, false, 0, false)]
    public void DeactivationRespectsActivationAndTransientInteractionState(
        bool isActive,
        bool isShellMenuOpen,
        int elapsedMilliseconds,
        bool expectedDismissal)
    {
        var session = new PopupSession();
        var context = InactiveVisiblePopup with
        {
            IsActive = isActive,
            IsShellMenuOpen = isShellMenuOpen,
            TimeSinceShown = TimeSpan.FromMilliseconds(elapsedMilliseconds)
        };

        Assert.Equal(expectedDismissal,
            session.ShouldDismiss(PopupDismissalReason.Deactivated, context));
    }

    [Fact]
    public void DeactivationAtExactlyThreeHundredMillisecondsKeepsPopupOpen()
    {
        var session = new PopupSession();
        var context = InactiveVisiblePopup with
        {
            TimeSinceShown = TimeSpan.FromMilliseconds(300)
        };

        Assert.False(session.ShouldDismiss(PopupDismissalReason.Deactivated, context));
    }

    [Fact]
    public void NegativeElapsedTimeDoesNotCauseImmediateDeactivationDismissal()
    {
        var session = new PopupSession();
        var context = InactiveVisiblePopup with
        {
            TimeSinceShown = TimeSpan.FromSeconds(-1)
        };

        Assert.False(session.ShouldDismiss(PopupDismissalReason.Deactivated, context));
    }

    [Fact]
    public void OpeningExternalContentDismissesUnpinnedPopupDuringActivationGracePeriod()
    {
        var session = new PopupSession();
        var context = InactiveVisiblePopup with
        {
            IsActive = true,
            TimeSinceShown = TimeSpan.Zero
        };

        Assert.True(session.ShouldDismiss(PopupDismissalReason.ExternalLaunch, context));
    }

    [Theory]
    [InlineData(false, -1)]
    [InlineData(true, -1)]
    [InlineData(false, int.MaxValue)]
    [InlineData(true, int.MaxValue)]
    public void UnknownDismissalReasonsAreRejectedEvenWhenPinned(
        bool pinned,
        int invalidReason)
    {
        var session = new PopupSession();
        if (pinned)
            session.TogglePin();

        Assert.Throws<ArgumentOutOfRangeException>(() =>
            session.ShouldDismiss((PopupDismissalReason)invalidReason, InactiveVisiblePopup));
    }

    [Theory]
    [InlineData(PopupDismissalReason.Deactivated)]
    [InlineData(PopupDismissalReason.ExternalLaunch)]
    [InlineData(PopupDismissalReason.DragCompleted)]
    [InlineData(PopupDismissalReason.ShellMenuCompleted)]
    public void DragKeepsAnUnpinnedPopupAliveUntilTheNativeLoopReturns(
        PopupDismissalReason reason)
    {
        var session = new PopupSession();
        var duringDrag = InactiveVisiblePopup with { IsDragInProgress = true };

        Assert.False(session.ShouldDismiss(reason, duringDrag));
        Assert.True(session.ShouldDismiss(reason, InactiveVisiblePopup));
    }

    [Fact]
    public void ShellMenuCompletionRechecksPreviouslySuppressedDeactivation()
    {
        var session = new PopupSession();
        var menuOpen = InactiveVisiblePopup with { IsShellMenuOpen = true };

        Assert.False(session.ShouldDismiss(PopupDismissalReason.Deactivated, menuOpen));
        Assert.True(session.ShouldDismiss(PopupDismissalReason.ShellMenuCompleted, InactiveVisiblePopup));
    }

    [Theory]
    [InlineData(false, true, false, false, true)]
    [InlineData(true, true, false, false, false)]
    [InlineData(false, false, false, false, false)]
    [InlineData(false, true, true, false, false)]
    [InlineData(false, true, false, true, false)]
    public void ShellMenuCompletionUsesCurrentStateEvenDuringOpeningGracePeriod(
        bool active, bool visible, bool menuOpen, bool pinned, bool expected)
    {
        var session = new PopupSession();
        if (pinned) session.TogglePin();
        var context = InactiveVisiblePopup with
        {
            IsActive = active,
            IsVisible = visible,
            IsShellMenuOpen = menuOpen,
            TimeSinceShown = TimeSpan.Zero
        };

        Assert.Equal(expected, session.ShouldDismiss(PopupDismissalReason.ShellMenuCompleted, context));
    }

    [Theory]
    [InlineData(false, true, false, true)]
    [InlineData(true, true, false, false)]
    [InlineData(false, false, false, false)]
    [InlineData(false, true, true, false)]
    public void DragCompletionUsesCurrentActivationVisibilityAndPinState(
        bool active, bool visible, bool pinned, bool expected)
    {
        var session = new PopupSession();
        if (pinned) session.TogglePin();
        var context = InactiveVisiblePopup with
        {
            IsActive = active,
            IsVisible = visible,
            TimeSinceShown = TimeSpan.Zero
        };

        Assert.Equal(expected, session.ShouldDismiss(PopupDismissalReason.DragCompleted, context));
    }
}
