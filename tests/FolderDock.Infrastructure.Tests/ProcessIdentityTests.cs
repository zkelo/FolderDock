using System.Diagnostics;
using FolderDock.Infrastructure;
using Xunit;

namespace FolderDock.Infrastructure.Tests;

public sealed class ProcessIdentityTests
{
    [Fact]
    public void ProcessIdAndCreationTimeMustBothMatch()
    {
        using var current = Process.GetCurrentProcess();
        var identity = Assert.IsType<ProcessIdentity>(ProcessIdentity.Capture(current.Id));
        var earlierLifetime = new ProcessIdentity(current.Id, current.StartTime.ToUniversalTime().AddSeconds(-1));

        Assert.True(identity.Matches(current.Id));
        Assert.False(identity.Matches(0));
        Assert.False(earlierLifetime.Matches(current.Id));
    }
}
