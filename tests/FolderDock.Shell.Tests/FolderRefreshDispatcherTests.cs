using System.Collections.Concurrent;
using Xunit;

namespace FolderDock.Shell.Tests;

public sealed class FolderRefreshDispatcherTests
{
    [Fact]
    public void ConcurrentNotificationsQueueOnlyOneCallbackPerBurst()
    {
        var queue = new ConcurrentQueue<Action>();
        var deliveries = 0;
        var dispatcher = new FolderRefreshDispatcher(action => { queue.Enqueue(action); return true; }, () => deliveries++);

        for (var burst = 0; burst < 2; burst++)
        {
            Parallel.For(0, 1000, _ => dispatcher.Request());
            Assert.True(queue.TryDequeue(out var callback));
            Assert.Empty(queue);
            callback();
        }

        Assert.Equal(2, deliveries);
    }

    [Fact]
    public void LeavingFolderInvalidatesQueuedAndLateNotifications()
    {
        var queue = new Queue<Action>();
        bool Enqueue(Action action) { queue.Enqueue(action); return true; }
        var deliveries = new List<string>();
        var previous = new FolderRefreshDispatcher(Enqueue, () => deliveries.Add("previous"));
        var current = new FolderRefreshDispatcher(Enqueue, () => deliveries.Add("current"));

        previous.Request();
        previous.Stop();
        current.Request();
        previous.Request();

        Assert.Equal(2, queue.Count);
        while (queue.TryDequeue(out var callback)) callback();
        Assert.Equal(new[] { "current" }, deliveries);
    }

    [Fact]
    public void RejectedEnqueueAllowsTheNextNotificationToTryAgain()
    {
        var attempts = 0;
        var deliveries = 0;
        bool Enqueue(Action callback)
        {
            if (++attempts == 1) return false;
            callback();
            return true;
        }

        var dispatcher = new FolderRefreshDispatcher(Enqueue, () => deliveries++);
        dispatcher.Request();
        dispatcher.Request();

        Assert.Equal(1, deliveries);
    }
}
