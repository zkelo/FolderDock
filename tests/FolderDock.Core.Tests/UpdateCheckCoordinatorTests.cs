using FolderDock.Core;
using Xunit;

namespace FolderDock.Core.Tests;

public sealed class UpdateCheckCoordinatorTests
{
    private static readonly DateTimeOffset Start = new(2026, 1, 15, 9, 0, 0, TimeSpan.Zero);
    private static readonly ReleaseInfo Release = new("1.0.0", []);

    private static readonly ReleaseAsset Installer = new("FolderDock-Setup-2.0.0-x64.exe", "https://example.test/installer");
    private static readonly ReleaseInfo NewRelease = new("v2.0.0", [Installer]);

    [Fact]
    public async Task IdleChecksSkipInitializationAndAllActualChecksShareOneService()
    {
        var clock = new Clock();
        var store = new CheckStore { LastCheckUtc = Start };
        var source = new ReleaseSource();
        var creations = 0;
        using var coordinator = new UpdateCheckCoordinator(() =>
        {
            Interlocked.Increment(ref creations);
            return new UpdateService(source, new UnexpectedInstaller(), "1.0.0", "x64");
        }, store, clock);

        coordinator.SetAutomaticInstallation(true);
        Assert.Null(await coordinator.CheckIfDueAsync());
        Assert.Equal(0, creations);

        Assert.IsType<UpdateCheckResult.UpToDate>(await coordinator.CheckManuallyAsync());
        clock.Now = Start.AddDays(1);
        Assert.IsType<UpdateCheckResult.UpToDate>(await coordinator.CheckIfDueAsync());
        Assert.Equal(1, creations);
        Assert.Equal(2, source.Calls);
    }

    [Fact]
    public async Task DefaultDailyCheckReportsTheNewVersionWithoutInstallingIt()
    {
        var source = new ReleaseSource(Task.FromResult(NewRelease));
        using var coordinator = Create(source, new CheckStore(), new Clock());

        var update = Assert.IsType<UpdateCheckResult.Available>(await coordinator.CheckIfDueAsync());

        Assert.Equal(new Version(2, 0, 0), update.LatestVersion);
        Assert.Same(Installer, update.Installer);
        Assert.Null(await coordinator.CheckIfDueAsync());
        Assert.Equal(1, source.Calls);
    }

    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public async Task AutomaticInstallationOutlivesTheManagerWhetherItStartsOrJoinsTheCheck(bool scheduled)
    {
        var source = new ReleaseSource(Task.FromResult(NewRelease));
        var installer = new PausedInstaller();
        var store = new CheckStore { LastCheckUtc = scheduled ? null : Start };
        using var coordinator = Create(source, store, new Clock(), installer);
        coordinator.SetAutomaticInstallation(true);
        using var window = new CancellationTokenSource();

        var background = scheduled ? coordinator.CheckIfDueAsync() : null;
        var manual = coordinator.CheckManuallyAsync(window.Token);
        await installer.Started.Task.WaitAsync(TimeSpan.FromSeconds(5));
        window.Cancel();
        await Assert.ThrowsAnyAsync<OperationCanceledException>(() => manual);
        var reopened = coordinator.CheckManuallyAsync();
        Assert.Null(await coordinator.CheckIfDueAsync());
        installer.Finish.SetResult();

        var result = Assert.IsType<UpdateCheckResult.Installing>(await reopened);
        if (background is not null) Assert.Same(result, await background);
        Assert.Equal(new Version(2, 0, 0), result.LatestVersion);
        Assert.Equal(1, source.Calls);
        Assert.Equal(1, installer.Calls);
        Assert.Same(Installer, installer.Launched);
    }

    [Fact]
    public async Task RevokingPermissionDuringTheQueryKeepsTheOfferAndSkipsTheDownload()
    {
        var response = new TaskCompletionSource<ReleaseInfo>(TaskCreationOptions.RunContinuationsAsynchronously);
        using var coordinator = Create(new ReleaseSource(response.Task), new CheckStore(), new Clock());
        coordinator.SetAutomaticInstallation(true);
        var check = coordinator.CheckIfDueAsync();

        coordinator.SetAutomaticInstallation(false);
        response.SetResult(NewRelease);

        Assert.IsType<UpdateCheckResult.Available>(await check);
    }

    [Fact]
    public async Task DisablingAutomaticInstallationCancelsTheDownloadButKeepsTheDailySchedule()
    {
        var installer = new PausedInstaller();
        var clock = new Clock();
        var source = new ReleaseSource(Task.FromResult(NewRelease));
        using var coordinator = Create(source, new CheckStore(), clock, installer);
        coordinator.SetAutomaticInstallation(true);
        var automatic = coordinator.CheckIfDueAsync();
        await installer.Started.Task.WaitAsync(TimeSpan.FromSeconds(5));

        coordinator.SetAutomaticInstallation(false);
        Assert.IsType<UpdateCheckResult.Available>(await automatic.WaitAsync(TimeSpan.FromSeconds(5)));
        Assert.Null(installer.Launched);
        Assert.Null(await coordinator.CheckIfDueAsync());
        clock.Now = Start.AddDays(1);
        Assert.IsType<UpdateCheckResult.Available>(await coordinator.CheckIfDueAsync());
        Assert.Equal(2, source.Calls);
        Assert.Equal(1, installer.Calls);
    }

    [Fact]
    public async Task AFailedAutomaticInstallDoesNotRetryOnEveryTimerTick()
    {
        var installer = new PausedInstaller();
        var failure = new InvalidDataException("Invalid installer");
        installer.Finish.SetException(failure);
        var source = new ReleaseSource(Task.FromResult(NewRelease));
        var errors = new List<Exception>();
        using var coordinator = Create(source, new CheckStore(), new Clock(), installer, errors.Add);
        coordinator.SetAutomaticInstallation(true);

        var result = Assert.IsType<UpdateCheckResult.Failure>(await coordinator.CheckIfDueAsync());

        Assert.Equal(UpdateError.InstallationFailed, result.Error);
        Assert.Same(failure, Assert.Single(errors));
        Assert.Null(installer.Launched);
        Assert.Null(await coordinator.CheckIfDueAsync());
        Assert.Equal(1, installer.Calls);
    }

    [Fact]
    public async Task RestartUsesTheStoredAttemptUntilExactlyTwentyFourHoursHaveElapsed()
    {
        var clock = new Clock();
        var store = new CheckStore();
        var source = new ReleaseSource();
        var coordinator = Create(source, store, clock);

        Assert.IsType<UpdateCheckResult.UpToDate>(await coordinator.CheckIfDueAsync());
        Assert.Equal(Start, store.LastCheckUtc);

        clock.Now = Start.AddDays(1).AddTicks(-1);
        var restarted = Create(source, store, clock);
        Assert.Null(await restarted.CheckIfDueAsync());
        Assert.Equal(1, source.Calls);
        Assert.Equal(Start, store.LastCheckUtc);

        clock.Now = Start.AddDays(1);
        Assert.IsType<UpdateCheckResult.UpToDate>(await restarted.CheckIfDueAsync());
        Assert.Equal(clock.Now, store.LastCheckUtc);
        Assert.Equal(2, source.Calls);
    }

    [Fact]
    public async Task FutureTimestampAllowsNewAttemptAndIsReplaced()
    {
        var store = new CheckStore { LastCheckUtc = Start.AddDays(2) };
        var source = new ReleaseSource();
        var coordinator = Create(source, store, new Clock());

        Assert.IsType<UpdateCheckResult.UpToDate>(await coordinator.CheckIfDueAsync());
        Assert.Equal(Start, store.LastCheckUtc);
        Assert.Null(await coordinator.CheckIfDueAsync());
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
            await coordinator.CheckIfDueAsync());
        Assert.Null(await Create(source, store, clock).CheckIfDueAsync());
        Assert.Equal(1, source.Calls);
    }

    [Fact]
    public async Task FailedTimestampWriteStillLimitsAttemptsForTheCurrentSession()
    {
        var clock = new Clock();
        var store = new CheckStore { FailWrites = true };
        var source = new ReleaseSource();
        var coordinator = Create(source, store, clock);

        Assert.IsType<UpdateCheckResult.UpToDate>(await coordinator.CheckIfDueAsync());
        Assert.Null(store.LastCheckUtc);
        Assert.Null(await coordinator.CheckIfDueAsync());
        clock.Now = Start.AddDays(1);
        Assert.IsType<UpdateCheckResult.UpToDate>(await coordinator.CheckIfDueAsync());
        Assert.Equal(2, source.Calls);
    }

    [Fact]
    public async Task FailedTimestampReadIsReportedOnceAndDoesNotDisableTheDailyLimit()
    {
        var clock = new Clock();
        var failure = new SettingsStoreException("Cannot read the timestamp.");
        var store = new CheckStore { ReadFailure = failure };
        var source = new ReleaseSource();
        var errors = new List<Exception>();
        using var coordinator = Create(source, store, clock, reportFailure: errors.Add);

        Assert.IsType<UpdateCheckResult.UpToDate>(await coordinator.CheckIfDueAsync());
        Assert.Null(await coordinator.CheckIfDueAsync());
        clock.Now = Start.AddDays(1);
        Assert.IsType<UpdateCheckResult.UpToDate>(await coordinator.CheckIfDueAsync());

        Assert.Same(failure, Assert.Single(errors));
        Assert.Equal(clock.Now, store.LastCheckUtc);
        Assert.Equal(2, source.Calls);
    }

    [Fact]
    public async Task CancelledTimerDoesNotReserveAnAttempt()
    {
        var store = new CheckStore();
        var source = new ReleaseSource();
        using var coordinator = Create(source, store, new Clock());

        await Assert.ThrowsAnyAsync<OperationCanceledException>(() =>
            coordinator.CheckIfDueAsync(new CancellationToken(canceled: true)));

        Assert.Null(store.LastCheckUtc);
        Assert.Equal(0, source.Calls);
        Assert.IsType<UpdateCheckResult.UpToDate>(await coordinator.CheckIfDueAsync());
    }

    [Fact]
    public async Task ManualRequestsBypassTheDailyCooldown()
    {
        var clock = new Clock();
        var store = new CheckStore { LastCheckUtc = Start };
        var source = new ReleaseSource();
        var coordinator = Create(source, store, clock);

        Assert.Null(await coordinator.CheckIfDueAsync());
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

        var automatic = coordinator.CheckIfDueAsync();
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

    private static UpdateCheckCoordinator Create(IReleaseSource source, CheckStore store, Clock clock,
        IUpdateInstaller? installer = null, Action<Exception>? reportFailure = null) =>
        new(() => new UpdateService(source, installer ?? new UnexpectedInstaller(), "1.0.0", "x64"),
            store, clock, reportFailure: reportFailure);

    private sealed class Clock : TimeProvider
    {
        public DateTimeOffset Now { get; set; } = Start;
        public override DateTimeOffset GetUtcNow() => Now;
    }

    private sealed class CheckStore : IUpdateCheckStore
    {
        public DateTimeOffset? LastCheckUtc { get; set; }
        public bool FailWrites { get; init; }
        public SettingsStoreException? ReadFailure { get; init; }

        public DateTimeOffset? ReadLastCheckUtc() =>
            ReadFailure is null ? LastCheckUtc : throw ReadFailure;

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

    private sealed class PausedInstaller : IUpdateInstaller
    {
        public TaskCompletionSource Started { get; } = new(TaskCreationOptions.RunContinuationsAsynchronously);
        public TaskCompletionSource Finish { get; } = new(TaskCreationOptions.RunContinuationsAsynchronously);
        public ReleaseAsset? Launched { get; private set; }
        public int Calls { get; private set; }

        public async Task InstallAsync(ReleaseAsset installer, CancellationToken cancellationToken = default)
        {
            Calls++;
            Started.TrySetResult();
            await Finish.Task.WaitAsync(cancellationToken);
            Launched = installer;
        }
    }

    private sealed class UnexpectedInstaller : IUpdateInstaller
    {
        public Task InstallAsync(ReleaseAsset installer, CancellationToken cancellationToken = default) =>
            throw new InvalidOperationException("Checking for updates must not install a release.");
    }
}
