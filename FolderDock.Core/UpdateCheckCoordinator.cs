namespace FolderDock.Core;

/// Coordinates release queries across the lifetime of the resident application.
public sealed class UpdateCheckCoordinator : IDisposable
{
    private readonly Lazy<UpdateService> _updates;
    private readonly DailyUpdateSchedule _schedule;
    private readonly Action<Exception>? _reportFailure;
    private readonly CancellationToken _applicationStopping;
    private readonly object _gate = new();
    private Task<UpdateCheckResult>? _current;
    private CancellationTokenSource? _automaticInstall;
    private Task? _installation;

    public UpdateCheckCoordinator(Func<UpdateService> createUpdates, IUpdateCheckStore store, TimeProvider clock,
        CancellationToken applicationStopping = default, Action<Exception>? reportFailure = null)
    {
        ArgumentNullException.ThrowIfNull(createUpdates);
        ArgumentNullException.ThrowIfNull(store);
        ArgumentNullException.ThrowIfNull(clock);
        _updates = new Lazy<UpdateService>(createUpdates);
        _schedule = new DailyUpdateSchedule(store, clock);
        _reportFailure = reportFailure;
        _applicationStopping = applicationStopping;
    }

    public void SetAutomaticInstallation(bool enabled)
    {
        CancellationTokenSource? previous;
        lock (_gate)
        {
            if (enabled)
            {
                _automaticInstall ??= CancellationTokenSource.CreateLinkedTokenSource(_applicationStopping);
                return;
            }

            previous = _automaticInstall;
            _automaticInstall = null;
        }
        // Never run cancellation callbacks while holding the scheduling lock.
        previous?.Cancel();
        previous?.Dispose();
    }

    public void Dispose() => SetAutomaticInstallation(false);

    public async Task<UpdateCheckResult?> CheckIfDueAsync(CancellationToken cancellationToken = default)
    {
        Task<UpdateCheckResult> check;
        SettingsStoreException? storageError;
        lock (_gate)
        {
            cancellationToken.ThrowIfCancellationRequested();
            if (_current is { IsCompleted: false } || _installation is { IsCompleted: false }) return null;
            if (!_schedule.TryStart(out storageError)) return null;
            check = StartCheck();
        }
        if (storageError is not null) _reportFailure?.Invoke(storageError);
        return await check.WaitAsync(cancellationToken).ConfigureAwait(false);
    }

    public Task<UpdateCheckResult> CheckManuallyAsync(CancellationToken cancellationToken = default)
    {
        if (cancellationToken.IsCancellationRequested)
            return Task.FromCanceled<UpdateCheckResult>(cancellationToken);

        lock (_gate)
        {
            var check = _current is { IsCompleted: false } active ? active : StartCheck();
            return check.WaitAsync(cancellationToken);
        }
    }

    public Task InstallAsync(UpdateCheckResult.Available update, CancellationToken cancellationToken)
    {
        lock (_gate)
        {
            if (_installation is { IsCompleted: false } active)
                return active.WaitAsync(cancellationToken);
            _installation = Task.Run(() => _updates.Value.InstallAsync(update, cancellationToken), cancellationToken);
            return _installation;
        }
    }

    // Closing a manager cancels its own wait, even if it started the shared query.
    private Task<UpdateCheckResult> StartCheck()
    {
        // A synchronous release source or failure reporter must not run inside the lock.
        _current = Task.Run(CheckAndApplyAsync, _applicationStopping);
        return _current;
    }

    private async Task<UpdateCheckResult> CheckAndApplyAsync()
    {
        var result = await _updates.Value.CheckAsync(_applicationStopping).ConfigureAwait(false);
        if (result is not UpdateCheckResult.Available update) return result;

        // A window can close or the user can change preferences during the request.
        CancellationToken permission;
        lock (_gate)
        {
            if (_automaticInstall is null) return update;
            permission = _automaticInstall.Token;
        }

        try
        {
            await InstallAsync(update, permission).ConfigureAwait(false);
            return new UpdateCheckResult.Installing(update.LatestVersion);
        }
        catch (OperationCanceledException) when (permission.IsCancellationRequested)
        {
            _applicationStopping.ThrowIfCancellationRequested();
            return update;
        }
        catch (Exception exception)
        {
            _reportFailure?.Invoke(exception);
            return new UpdateCheckResult.Failure(UpdateError.InstallationFailed, exception.Message);
        }
    }
}
