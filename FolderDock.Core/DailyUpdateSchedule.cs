namespace FolderDock.Core;

/// Tracks daily attempts. The coordinator serializes access with other update requests.
internal sealed class DailyUpdateSchedule(IUpdateCheckStore store, TimeProvider clock)
{
    private static readonly TimeSpan Interval = TimeSpan.FromDays(1);
    private DateTimeOffset? _lastAttempt;

    public bool TryStart(out SettingsStoreException? storageError)
    {
        storageError = null;
        var now = clock.GetUtcNow();
        try
        {
            _lastAttempt ??= store.ReadLastCheckUtc();
            if (_lastAttempt is { } last && last <= now && now - last < Interval)
                return false;

            // Reserve the interval before the request so an outage cannot cause a retry loop.
            _lastAttempt = now;
            store.WriteLastCheckUtc(now);
        }
        catch (SettingsStoreException exception)
        {
            // Keep the daily limit in memory while the state file is unavailable.
            _lastAttempt = now;
            storageError = exception;
        }
        return true;
    }
}
