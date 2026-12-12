using System.Diagnostics;

namespace FolderDock.Core;

/// Coordinates release queries across the lifetime of the resident application.
public sealed class UpdateCheckCoordinator
{
    private static readonly TimeSpan Interval = TimeSpan.FromDays(1);
    private readonly UpdateService _updates;
    private readonly IUpdateCheckStore _store;
    private readonly TimeProvider _clock;
    private readonly CancellationToken _applicationStopping;
    private readonly object _gate = new();
    private DateTimeOffset? _lastAttempt;
    private Task<UpdateCheckResult>? _current;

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

    public async Task<UpdateCheckResult?> CheckIfDueAsync(bool enabled, CancellationToken cancellationToken = default)
    {
        if (!enabled) return null;
        Task<UpdateCheckResult> check;
        lock (_gate)
        {
            cancellationToken.ThrowIfCancellationRequested();
            if (_current is { IsCompleted: false } || !TryStartDailyCheck()) return null;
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

    public Task InstallAsync(UpdateCheckResult.Available update, CancellationToken cancellationToken) =>
        _updates.InstallAsync(update, cancellationToken);

    // Closing a manager cancels its own wait, even if it started the shared query.
    private Task<UpdateCheckResult> StartCheck()
    {
        _current = _updates.CheckAsync(_applicationStopping);
        return _current;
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
