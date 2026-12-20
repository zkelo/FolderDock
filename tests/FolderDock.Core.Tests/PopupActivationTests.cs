using FolderDock.Core;
using Xunit;

namespace FolderDock.Core.Tests;

public sealed class PopupActivationTests
{
    private const string Root = @"C:\Folder";

    [Fact]
    public void FirstClickOpensAndClickingTheVisibleRootCloses()
    {
        var activation = new PopupActivation(new Clock());

        Assert.Equal(PopupActivationAction.Show, activation.Resolve(Root, null));
        Assert.Equal(PopupActivationAction.Dismiss, activation.Resolve(@"C:\folder\", Root));
        Assert.Equal(PopupActivationAction.Show, activation.Resolve(@"C:\Folder\Child", Root));
    }

    [Theory]
    [InlineData(0, PopupActivationAction.Ignore)]
    [InlineData(599, PopupActivationAction.Ignore)]
    [InlineData(600, PopupActivationAction.Show)]
    public void RedirectedClickOnlyDebouncesTheDismissedRoot(int elapsed, PopupActivationAction expected)
    {
        var clock = new Clock();
        var activation = new PopupActivation(clock);
        activation.RecordDismissal(Root);
        clock.Milliseconds += elapsed;

        Assert.Equal(expected, activation.Resolve(@"C:\FOLDER\", null));
        Assert.Equal(PopupActivationAction.Show, activation.Resolve(@"C:\Other", null));
    }

    [Fact]
    public void ANewDismissalReplacesThePreviousOne()
    {
        var activation = new PopupActivation(new Clock());
        activation.RecordDismissal(Root);
        activation.RecordDismissal(@"C:\Other");

        Assert.Equal(PopupActivationAction.Show, activation.Resolve(Root, null));
    }

    private sealed class Clock : TimeProvider
    {
        public long Milliseconds { get; set; }
        public override long TimestampFrequency => 1000;
        public override long GetTimestamp() => Milliseconds;
    }
}
