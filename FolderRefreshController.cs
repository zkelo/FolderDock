using System;
using System.Diagnostics;
using System.Threading.Tasks;
using FolderDock.Core;
using Microsoft.UI.Dispatching;

namespace FolderDock;

/// <summary>Watches the visible folder and schedules a refresh after filesystem activity settles.</summary>
internal sealed class FolderRefreshController : IDisposable
{
    private static readonly TimeSpan RegistrationBudget = TimeSpan.FromMilliseconds(40);
    private readonly DispatcherQueue _queue;
    private readonly IFolderChangeSource _changes;
    private readonly Action _refresh;
    private readonly Func<bool> _canRefresh;
    private readonly DispatcherQueueTimer _timer;
    private IFolderChangeSubscription? _subscription;
    private string? _folder;
    private bool _recursive;
    private Action? _onReady;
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

    public bool IsWatching => _subscription?.IsWatching == true;

    public void Watch(string folder, bool recursive, Action read)
    {
        if (_disposed) return;
        if (_folder == folder && _recursive == recursive && (_subscription is null || IsWatching))
        {
            if (_onReady is null) read();
            else _onReady = read;
            return;
        }

        Stop();
        _folder = folder;
        _recursive = recursive;
        _onReady = read;
        _notifications = new FolderRefreshDispatcher(action => _queue.TryEnqueue(() => action()), RestartTimer);
        _ = StartWatchingAsync(folder, recursive, _notifications);
    }

    private async Task StartWatchingAsync(string folder, bool recursive, FolderRefreshDispatcher notifications)
    {
        // Register before enumerating to avoid a second full read on every open.
        // Network paths may take longer. In that case start reading and reconcile once registered.
        var opening = Task.Run(() => _changes.Watch(folder, recursive, notifications.Request));
        if (await Task.WhenAny(opening, Task.Delay(RegistrationBudget)) != opening && _notifications == notifications)
            BeginRead();

        IFolderChangeSubscription subscription;
        try
        {
            subscription = await opening;
        }
        catch (FolderWatchException ex)
        {
            if (_notifications != notifications) return;
            var read = _onReady;
            Stop();
            Debug.WriteLine($"FolderDock: folder monitoring unavailable: {ex.Message}");
            read?.Invoke();
            return;
        }

        if (_notifications != notifications)
        {
            subscription.Dispose();
            return;
        }
        _subscription = subscription;
        if (_onReady is null) notifications.Request();
        else BeginRead();
    }

    private void BeginRead()
    {
        var read = _onReady;
        _onReady = null;
        read?.Invoke();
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
        _onReady = null;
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
