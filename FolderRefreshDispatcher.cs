using System;
using System.Threading;

namespace FolderDock;

/// <summary>Coalesces watcher notifications before they reach the UI queue.</summary>
internal sealed class FolderRefreshDispatcher(Func<Action, bool> tryEnqueue, Action refresh)
{
    private const int Idle = 0;
    private const int Queued = 1;
    private const int Stopped = 2;
    private int _state;

    // FileSystemWatcher can notify concurrently. One queued callback covers
    // all changes to this folder until the UI starts processing them.
    public void Request()
    {
        if (Interlocked.CompareExchange(ref _state, Queued, Idle) != Idle) return;
        if (!tryEnqueue(Dispatch)) Interlocked.CompareExchange(ref _state, Idle, Queued);
    }

    // Stop and Dispatch run on the owning UI thread. A queued callback can
    // outlive its subscription, but cannot refresh a replacement folder.
    public void Stop() => Interlocked.Exchange(ref _state, Stopped);

    private void Dispatch()
    {
        if (Interlocked.CompareExchange(ref _state, Idle, Queued) == Queued)
            refresh();
    }
}
