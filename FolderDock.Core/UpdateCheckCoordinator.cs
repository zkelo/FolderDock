using System.Diagnostics;

namespace FolderDock.Core;

/// Coordinates release queries across the lifetime of the resident application.
public sealed class UpdateCheckCoordinator : IDisposable
{
    private static readonly TimeSpan Interval = TimeSpan.FromDays(1);
    private readonly UpdateService _updates;
    private readonly IUpdateCheckStore _store;
    private readonly TimeProvider _clock;
    private readonly CancellationToken _applicationStopping;
    private readonly object _gate = new();
    private DateTimeOffset? _lastAttempt;
    private Task<UpdateCheckResult>? _current;
    private CancellationTokenSource? _automaticInstall;
    private Task? _installation;

    public UpdateCheckCoordinator(UpdateService updates, IUpdateCheckStore store, TimeProvider clock,
        CancellationToken applicationStopping = default)
    {
        ArgumentNullException.ThrowIfNull(updates);
        ArgumentNullException.ThrowIfNull(store);
        ArgumentNullException.ThrowIfNull(clock);
        _updates = updates;
        _store = store;
        _clock = clock;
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
        lock (_gate)
        {
            cancellationToken.ThrowIfCancellationRequested();
            if (_current is { IsCompleted: false } ||
                _installation is { IsCompleted: false } || !TryStartDailyCheck()) return null;
            check = StartCheck();
        }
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
            _installation = _updates.InstallAsync(update, cancellationToken);
            return _installation;
        }
    }

    // Closing a manager cancels its own wait, even if it started the shared query.
    private Task<UpdateCheckResult> StartCheck()
    {
        _current = CheckAndApplyAsync();
        return _current;
    }

    private async Task<UpdateCheckResult> CheckAndApplyAsync()
    {
        var result = await _updates.CheckAsync(_applicationStopping).ConfigureAwait(false);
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
            Trace.WriteLine($"FolderDock: automatic installation failed: {exception}");
            return new UpdateCheckResult.Failure(UpdateError.InstallationFailed, exception.Message);
        }
    }

    private bool TryStartDailyCheck()
    {
        var now = _clock.GetUtcNow();
        try
        {
            _lastAttempt ??= _store.ReadLastCheckUtc();
            if (_lastAttempt is { } last && last <= now && now - last < Interval)
                return false;

            // Record attempts before contacting GitHub so an outage cannot cause a retry loop.
            _lastAttempt = now;
            _store.WriteLastCheckUtc(now);
        }
        catch (SettingsStoreException exception)
        {
            // Keep the daily limit in memory if the local state file is unavailable.
            _lastAttempt = now;
            Trace.WriteLine($"FolderDock: update check state unavailable: {exception.Message}");
        }
        return true;
    }
}
