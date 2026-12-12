using FolderDock.Core;
using Xunit;

namespace FolderDock.Core.Tests;

public sealed class UpdateCheckCoordinatorTests
{
    private static readonly DateTimeOffset Start = new(2026, 1, 15, 9, 0, 0, TimeSpan.Zero);
    private static readonly ReleaseInfo Release = new("1.0.0", []);

    [Fact]
    public async Task DisabledChecksDoNotRecordOrRequestAnUpdate()
    {
        var store = new CheckStore();
        var source = new ReleaseSource();
        var coordinator = Create(source, store, new Clock());

        Assert.Null(await coordinator.CheckIfDueAsync(false));
        Assert.Null(store.LastCheckUtc);
        Assert.Equal(0, source.Calls);
    }

    [Fact]
    public async Task RestartUsesTheStoredAttemptUntilExactlyTwentyFourHoursHaveElapsed()
    {
        var clock = new Clock();
        var store = new CheckStore();
        var source = new ReleaseSource();
        var coordinator = Create(source, store, clock);

        Assert.IsType<UpdateCheckResult.UpToDate>(await coordinator.CheckIfDueAsync(true));
        Assert.Equal(Start, store.LastCheckUtc);

        clock.Now = Start.AddDays(1).AddTicks(-1);
        var restarted = Create(source, store, clock);
        Assert.Null(await restarted.CheckIfDueAsync(true));
        Assert.Equal(1, source.Calls);
        Assert.Equal(Start, store.LastCheckUtc);

        clock.Now = Start.AddDays(1);
        Assert.IsType<UpdateCheckResult.UpToDate>(await restarted.CheckIfDueAsync(true));
        Assert.Equal(clock.Now, store.LastCheckUtc);
        Assert.Equal(2, source.Calls);
    }

    [Fact]
    public async Task FutureTimestampAllowsNewAttemptAndIsReplaced()
    {
        var store = new CheckStore { LastCheckUtc = Start.AddDays(2) };
        var source = new ReleaseSource();
        var coordinator = Create(source, store, new Clock());

        Assert.IsType<UpdateCheckResult.UpToDate>(await coordinator.CheckIfDueAsync(true));
        Assert.Equal(Start, store.LastCheckUtc);
        Assert.Null(await coordinator.CheckIfDueAsync(true));
        Assert.Equal(1, source.Calls);
    }

    [Fact]
    public async Task ReleaseFailureIsReturnedAndThrottledAcrossRestarts()
    {
        var clock = new Clock();
        var store = new CheckStore();
        var unavailable = new ReleaseSourceException(UpdateError.HttpFailure, "HTTP 503");
        var source = new ReleaseSource(Task.FromException<ReleaseInfo>(unavailable));
        var coordinator = Create(source, store, clock);

        Assert.Equal(new UpdateCheckResult.Failure(UpdateError.HttpFailure, "HTTP 503"),
            await coordinator.CheckIfDueAsync(true));
        Assert.Null(await Create(source, store, clock).CheckIfDueAsync(true));
        Assert.Equal(1, source.Calls);
    }

    [Fact]
    public async Task FailedTimestampWriteStillLimitsAttemptsForTheCurrentSession()
    {
        var clock = new Clock();
        var store = new CheckStore { FailWrites = true };
        var source = new ReleaseSource();
        var coordinator = Create(source, store, clock);

        Assert.IsType<UpdateCheckResult.UpToDate>(await coordinator.CheckIfDueAsync(true));
        Assert.Null(store.LastCheckUtc);
        Assert.Null(await coordinator.CheckIfDueAsync(true));
        clock.Now = Start.AddDays(1);
        Assert.IsType<UpdateCheckResult.UpToDate>(await coordinator.CheckIfDueAsync(true));
        Assert.Equal(2, source.Calls);
    }

    [Fact]
    public async Task ManualRequestsBypassTheAutomaticPreferenceAndCooldown()
    {
        var clock = new Clock();
        var store = new CheckStore { LastCheckUtc = Start };
        var source = new ReleaseSource();
        var coordinator = Create(source, store, clock);

        Assert.Null(await coordinator.CheckIfDueAsync(false));
        Assert.IsType<UpdateCheckResult.UpToDate>(await coordinator.CheckManuallyAsync());
        Assert.IsType<UpdateCheckResult.UpToDate>(await coordinator.CheckManuallyAsync());
        Assert.Equal(2, source.Calls);
    }

    [Fact]
    public async Task ManualCallersShareAnAutomaticRequestAndCanCancelTheirOwnWait()
    {
        var response = new TaskCompletionSource<ReleaseInfo>(TaskCreationOptions.RunContinuationsAsynchronously);
        var source = new ReleaseSource(response.Task);
        var store = new CheckStore();
        var clock = new Clock();
        var coordinator = Create(source, store, clock);
        using var cancellation = new CancellationTokenSource();

        var automatic = coordinator.CheckIfDueAsync(true);
        await source.Started.Task.WaitAsync(TimeSpan.FromSeconds(5));
        Assert.Equal(Start, store.LastCheckUtc);
        var manual = coordinator.CheckManuallyAsync();
        var cancelled = coordinator.CheckManuallyAsync(cancellation.Token);
        clock.Now = Start.AddHours(1);

        try
        {
            cancellation.Cancel();
            await Assert.ThrowsAnyAsync<OperationCanceledException>(
                () => cancelled.WaitAsync(TimeSpan.FromSeconds(5)));
            Assert.False(automatic.IsCompleted);
        }
        finally
        {
            response.TrySetResult(Release);
        }

        var result = Assert.IsType<UpdateCheckResult.UpToDate>(await automatic);
        Assert.Equal(result, await manual);
        Assert.Equal(1, source.Calls);
        Assert.Equal(Start, store.LastCheckUtc);
    }

    [Fact]
    public async Task ReopeningManagerCanJoinAnEarlierManualCheckAfterTheFirstWindowCloses()
    {
        var response = new TaskCompletionSource<ReleaseInfo>(TaskCreationOptions.RunContinuationsAsynchronously);
        var source = new ReleaseSource(response.Task);
        var coordinator = Create(source, new CheckStore(), new Clock());
        using var firstWindow = new CancellationTokenSource();

        var first = coordinator.CheckManuallyAsync(firstWindow.Token);
        firstWindow.Cancel();
        await Assert.ThrowsAnyAsync<OperationCanceledException>(() => first.WaitAsync(TimeSpan.FromSeconds(5)));

        var reopened = coordinator.CheckManuallyAsync();
        response.SetResult(Release);
        Assert.IsType<UpdateCheckResult.UpToDate>(await reopened);
        Assert.Equal(1, source.Calls);
    }

    private static UpdateCheckCoordinator Create(IReleaseSource source, CheckStore store, Clock clock) =>
        new(new UpdateService(source, new UnexpectedInstaller(), "1.0.0", "x64"), store, clock);

    private sealed class Clock : TimeProvider
    {
        public DateTimeOffset Now { get; set; } = Start;
        public override DateTimeOffset GetUtcNow() => Now;
    }

    private sealed class CheckStore : IUpdateCheckStore
    {
        public DateTimeOffset? LastCheckUtc { get; set; }
        public bool FailWrites { get; init; }
        public DateTimeOffset? ReadLastCheckUtc() => LastCheckUtc;

        public void WriteLastCheckUtc(DateTimeOffset checkedAtUtc)
        {
            if (FailWrites) throw new SettingsStoreException("Cannot save the timestamp.");
            LastCheckUtc = checkedAtUtc;
        }
    }

    private sealed class ReleaseSource(Task<ReleaseInfo>? response = null) : IReleaseSource
    {
        private int _calls;
        public int Calls => Volatile.Read(ref _calls);
        public TaskCompletionSource Started { get; } = new(TaskCreationOptions.RunContinuationsAsynchronously);

        public Task<ReleaseInfo> GetLatestAsync(CancellationToken cancellationToken = default)
        {
            Interlocked.Increment(ref _calls);
            Started.TrySetResult();
            return (response ?? Task.FromResult(Release)).WaitAsync(cancellationToken);
        }
    }

    private sealed class UnexpectedInstaller : IUpdateInstaller
    {
        public Task InstallAsync(ReleaseAsset installer, CancellationToken cancellationToken = default) =>
            throw new InvalidOperationException("Checking for updates must not install a release.");
    }
}
