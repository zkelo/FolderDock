using System.Diagnostics;

namespace FolderDock.Core;

/// Coordinates release queries across the lifetime of the resident application.
public sealed class UpdateCheckCoordinator
{
    private static readonly TimeSpan Interval = TimeSpan.FromDays(1);
    private readonly UpdateService _updates;
    private readonly IUpdateCheckStore _store;
    private readonly TimeProvider _clock;
    private readonly object _gate = new();
    private DateTimeOffset? _lastAttempt;
    private Task<UpdateCheckResult>? _current;

    public UpdateCheckCoordinator(UpdateService updates, IUpdateCheckStore store, TimeProvider clock)
    {
        ArgumentNullException.ThrowIfNull(updates);
        ArgumentNullException.ThrowIfNull(store);
        ArgumentNullException.ThrowIfNull(clock);
        _updates = updates;
        _store = store;
        _clock = clock;
    }

    public async Task<UpdateCheckResult?> CheckIfDueAsync(bool enabled, CancellationToken cancellationToken = default)
    {
        if (!enabled) return null;
        Task<UpdateCheckResult> check;
        lock (_gate)
        {
            cancellationToken.ThrowIfCancellationRequested();
            if (_current is { IsCompleted: false } || !TryStartDailyCheck()) return null;
            check = _current = _updates.CheckAsync(cancellationToken);
        }
        return await check.ConfigureAwait(false);
    }

    public Task<UpdateCheckResult> CheckManuallyAsync(CancellationToken cancellationToken = default)
    {
        lock (_gate)
        {
            if (_current is { IsCompleted: false } active)
                return active.WaitAsync(cancellationToken);

            return _current = _updates.CheckAsync(cancellationToken);
        }
    }

    public Task InstallAsync(UpdateCheckResult.Available update, CancellationToken cancellationToken) =>
        _updates.InstallAsync(update, cancellationToken);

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
