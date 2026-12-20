using System;
using System.Diagnostics;
using System.Threading;
using System.Threading.Tasks;
using FolderDock.Core;
using Microsoft.UI.Dispatching;

namespace FolderDock;

/// Wakes the resident process's update coordinator on the WinUI dispatcher.
internal sealed class UpdateCheckTimer : IDisposable
{
    private readonly DispatcherQueueTimer _timer;
    private readonly UpdateCheckCoordinator _updates;
    private readonly Action<UpdateCheckResult> _receive;
    private readonly CancellationToken _shutdown;

    public UpdateCheckTimer(DispatcherQueue queue, UpdateCheckCoordinator updates,
        Action<UpdateCheckResult> receive, CancellationToken shutdown)
    {
        _updates = updates;
        _receive = receive;
        _shutdown = shutdown;
        _timer = queue.CreateTimer();
        _timer.IsRepeating = true;
        // Re-evaluate the UTC deadline after sleep or a clock change.
        _timer.Interval = TimeSpan.FromMinutes(5);
        _timer.Tick += OnTick;
    }

    public void Start()
    {
        if (_shutdown.IsCancellationRequested) return;
        _timer.Start();
        _ = CheckIfDueAsync();
    }

    private void OnTick(DispatcherQueueTimer sender, object args) => _ = CheckIfDueAsync();

    private async Task CheckIfDueAsync()
    {
        try
        {
            // The first state-file read and the daily write may block.
            var result = await Task.Run(() => _updates.CheckIfDueAsync(_shutdown), _shutdown);
            if (result is not null && !_shutdown.IsCancellationRequested)
                _receive(result);
        }
        catch (OperationCanceledException) when (_shutdown.IsCancellationRequested) { }
        catch (Exception exception)
        {
            Trace.WriteLine($"FolderDock: background update check failed: {exception}");
        }
    }

    public void Dispose()
    {
        _timer.Stop();
        _timer.Tick -= OnTick;
    }
}
