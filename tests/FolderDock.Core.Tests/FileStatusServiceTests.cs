using FolderDock.Core;
using Xunit;

namespace FolderDock.Core.Tests;

public sealed class FileStatusServiceTests
{
    private static readonly string Root = Path.Combine(Path.GetTempPath(), "Pinned folder");

    [Fact]
    public async Task UnrelatedPinnedRootNeverReadsItemMetadata()
    {
        var supportedRoot = Path.Combine(Root, "Sync folder");
        var adapter = new TestAdapter(root => root == supportedRoot,
            (_, _, _) => throw new InvalidOperationException("An unrelated popup must not request item status."));

        var scope = await new FileStatusService([adapter]).OpenAsync(Root, CancellationToken.None);

        Assert.Null(scope);
    }

    [Fact]
    public async Task UsesTheFirstAdapterThatSupportsThePinnedFolder()
    {
        var file = Path.Combine(Root, "selected.txt");
        var unrelated = new TestAdapter(_ => false, (_, _, _) => throw new InvalidOperationException());
        var selected = new TestAdapter(_ => true, (_, _, _) =>
            new Dictionary<string, FileSyncStatus> { [file] = FileSyncStatus.OnlineOnly });
        var next = new TestAdapter(_ => throw new InvalidOperationException(), (_, _, _) => throw new InvalidOperationException());
        var scope = await new FileStatusService([unrelated, selected, next]).OpenAsync(Root, CancellationToken.None);

        var statuses = await scope!.ReadAsync([file], CancellationToken.None);

        Assert.Equal(FileSyncStatus.OnlineOnly, statuses[file]);
    }

    [Fact]
    public async Task NavigationAndSearchReadOnlyTheRequestedItemsUnderTheOriginalPinnedRoot()
    {
        var direct = Path.Combine(Root, "document.txt");
        var nested = Path.Combine(Root, "subfolder", "document.txt");
        var neighbor = Path.Combine(Root + " neighbor", "document.txt");
        var supportedRoots = new List<string>();
        var adapter = new TestAdapter(root =>
        {
            supportedRoots.Add(root);
            return true;
        }, (root, paths, _) =>
        {
            Assert.Equal(Root, root);
            Assert.Equal(new[] { direct, nested }, paths);
            return new Dictionary<string, FileSyncStatus> { [nested] = FileSyncStatus.Syncing };
        });
        var scope = await new FileStatusService([adapter]).OpenAsync(Root, CancellationToken.None);

        var statuses = await scope!.ReadAsync([direct, nested, nested, neighbor, Root, "relative.txt"], CancellationToken.None);

        Assert.Equal(new[] { Root }, supportedRoots);
        Assert.Equal(FileSyncStatus.Syncing, statuses[nested]);
        Assert.Single(statuses);
    }

    [Fact]
    public async Task EmptyViewportDoesNotQueryTheAdapter()
    {
        var adapter = new TestAdapter(_ => true, (_, _, _) => throw new InvalidOperationException());
        var scope = await new FileStatusService([adapter]).OpenAsync(Root, CancellationToken.None);

        Assert.Empty(await scope!.ReadAsync([], CancellationToken.None));
    }

    [Fact]
    public async Task CancellingAViewportDiscardsTheOldNativeResultAndDoesNotStackBlockingReads()
    {
        using var release = new ManualResetEventSlim();
        using var firstCancellation = new CancellationTokenSource();
        using var queuedCancellation = new CancellationTokenSource();
        var entered = new TaskCompletionSource(TaskCreationOptions.RunContinuationsAsynchronously);
        var file = Path.Combine(Root, "item.txt");
        var readCount = 0;
        var adapter = new TestAdapter(_ => true, (_, _, _) =>
        {
            if (Interlocked.Increment(ref readCount) == 1)
            {
                entered.SetResult();
                if (!release.Wait(TimeSpan.FromSeconds(10))) throw new TimeoutException();
            }
            return new Dictionary<string, FileSyncStatus> { [file] = FileSyncStatus.AvailableLocally };
        });
        var scope = (await new FileStatusService([adapter]).OpenAsync(Root, CancellationToken.None))!;

        var old = scope.ReadAsync([file], firstCancellation.Token);
        try
        {
            await entered.Task.WaitAsync(TimeSpan.FromSeconds(5));
            firstCancellation.Cancel();
            var queued = scope.ReadAsync([file], queuedCancellation.Token);
            queuedCancellation.Cancel();
            await Assert.ThrowsAnyAsync<OperationCanceledException>(() => queued.WaitAsync(TimeSpan.FromSeconds(5)));
            Assert.Equal(1, readCount);
        }
        finally
        {
            release.Set();
        }
        await Assert.ThrowsAnyAsync<OperationCanceledException>(() => old);
        Assert.Equal(FileSyncStatus.AvailableLocally, (await scope.ReadAsync([file], CancellationToken.None))[file]);
        Assert.Equal(2, readCount);
    }

    private sealed class TestAdapter(Func<string, bool> supports,
        Func<string, IReadOnlyList<string>, CancellationToken, IReadOnlyDictionary<string, FileSyncStatus>> read)
        : IFileStatusAdapter
    {
        public string Name => "Test";
        public bool SupportsFolder(string pinnedFolder, CancellationToken cancellationToken) => supports(pinnedFolder);
        public IReadOnlyDictionary<string, FileSyncStatus> ReadStatuses(string pinnedFolder,
            IReadOnlyList<string> paths, CancellationToken cancellationToken) => read(pinnedFolder, paths, cancellationToken);
    }
}
