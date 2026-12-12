using System;
using System.Diagnostics;
using System.Threading.Tasks;
using FolderDock.Core;
using Microsoft.UI.Dispatching;

namespace FolderDock;

/// <summary>Watches the visible folder and schedules a refresh after filesystem activity settles.</summary>
internal sealed class FolderRefreshController : IDisposable
{
    private readonly DispatcherQueue _queue;
    private readonly IFolderChangeSource _changes;
    private readonly Action _refresh;
    private readonly Func<bool> _canRefresh;
    private readonly DispatcherQueueTimer _timer;
    private IFolderChangeSubscription? _subscription;
    private string? _folder;
    private bool _recursive;
    private FolderSortOrder _sortOrder;
    private FolderRefreshDispatcher? _notifications;
    private bool _disposed;

    public FolderRefreshController(DispatcherQueue queue, IFolderChangeSource changes,
        Action refresh, Func<bool> canRefresh)
    {
        _queue = queue;
        _changes = changes;
        _refresh = refresh;
        _canRefresh = canRefresh;
        _timer = queue.CreateTimer();
        _timer.Interval = TimeSpan.FromMilliseconds(200);
        _timer.IsRepeating = false;
        _timer.Tick += OnTick;
    }

    public void Watch(string folder, bool recursive, FolderSortOrder sortOrder)
    {
        if (_disposed) return;
        if (_folder == folder && _recursive == recursive && _sortOrder == sortOrder
            && (_subscription is null || _subscription.IsWatching))
            return;

        Stop();
        _folder = folder;
        _recursive = recursive;
        _sortOrder = sortOrder;
        _notifications = new FolderRefreshDispatcher(action => _queue.TryEnqueue(() => action()), RestartTimer);
        _ = StartWatchingAsync(folder, recursive, sortOrder, _notifications);
    }

    private async Task StartWatchingAsync(string folder, bool recursive, FolderSortOrder sortOrder,
        FolderRefreshDispatcher notifications)
    {
        try
        {
            // Opening a watcher can access a network path; keep that work off
            // the UI thread and dispose results belonging to an earlier view.
            var subscription = await Task.Run(() =>
                _changes.Watch(folder, recursive, notifications.Request, sortOrder));
            if (_notifications != notifications)
            {
                subscription.Dispose();
                return;
            }
            _subscription = subscription;
            // Close the gap between the initial folder read and registration.
            notifications.Request();
        }
        catch (FolderWatchException ex)
        {
            if (_notifications != notifications) return;
            Stop();
            // Folder loading reports access failures separately. A failed watcher
            // must not prevent opening a folder or starting a drag.
            Debug.WriteLine($"FolderDock: folder monitoring unavailable: {ex.Message}");
        }
    }

    private void RestartTimer()
    {
        _timer.Stop();
        _timer.Start();
    }

    private void OnTick(DispatcherQueueTimer sender, object args)
    {
        // The owner refreshes after its WinUI drag completes. Rebuilding the
        // collection during the drag would invalidate the gesture source.
        if (_disposed || _folder is null) return;
        if (_canRefresh()) _refresh();
        else _timer.Start();
    }

    public void Stop()
    {
        _notifications?.Stop();
        _notifications = null;
        _timer.Stop();
        _subscription?.Dispose();
        _subscription = null;
        _folder = null;
    }

    public void Dispose()
    {
        if (_disposed) return;
        _disposed = true;
        Stop();
        _timer.Tick -= OnTick;
    }
}
