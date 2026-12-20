using Xunit;

namespace FolderDock.Shell.Tests;

public sealed class ThumbnailWindowTests
{
    [Theory]
    [InlineData(0, 29, 60)]
    [InlineData(4990, 5019, 90)]
    [InlineData(9970, 9999, 60)]
    public void ReadsVisibleItemsBeforeAdjacentPages(int first, int last, int expected)
    {
        var items = Enumerable.Range(0, 10_000).Select(i => i.ToString()).ToArray();
        var reads = new List<string>();
        var window = new ThumbnailWindow<string, string>((item, _) =>
        {
            reads.Add(item);
            return Task.FromResult<string?>(item);
        }, (_, _) => { });

        window.Update(items, first, last, refresh: false);

        Assert.Equal(items[first..(last + 1)], reads.Take(last - first + 1));
        Assert.Equal(expected, reads.Count);
        Assert.Equal(expected, reads.Distinct().Count());
    }

    [Fact]
    public void ScrollingRetainsOverlappingImagesAndReleasesDistantOnes()
    {
        var items = Enumerable.Range(0, 1_000).Select(i => i.ToString()).ToArray();
        var images = new Dictionary<string, string>();
        var reads = 0;
        var window = new ThumbnailWindow<string, string>(
            (_, _) => Task.FromResult<string?>((++reads).ToString()),
            (item, image) =>
            {
                if (image is null) images.Remove(item);
                else images[item] = image;
            });

        window.Update(items, 10, 19, refresh: false);
        window.Update(items, 11, 20, refresh: false);
        Assert.Equal(31, reads);
        Assert.Equal(30, images.Count);
        Assert.DoesNotContain("0", images.Keys);
        Assert.Equal("1", images["10"]);

        Array.Reverse(items);
        window.Update(items, 979, 988, refresh: false);
        Assert.Equal(31, reads);
        window.Update(items, 979, 988, refresh: true);
        Assert.Equal(61, reads);
        Assert.NotEqual("1", images["10"]);
        window.Clear();
        Assert.Empty(images);
    }

    [Fact]
    public async Task JumpDropsQueuedReadsAndIgnoresLateResultsWithoutStartingExtraWorkers()
    {
        var items = Enumerable.Range(0, 1_000).Select(i => i.ToString()).ToArray();
        var outstanding = new List<(CancellationToken Token, TaskCompletionSource<string?> Result)>();
        var displayed = new List<string>();
        var complete = new TaskCompletionSource(TaskCreationOptions.RunContinuationsAsynchronously);
        Task<string?> Read(string item, CancellationToken token)
        {
            if (outstanding.Count == 3) return Task.FromResult<string?>(item);
            var source = new TaskCompletionSource<string?>(TaskCreationOptions.RunContinuationsAsynchronously);
            outstanding.Add((token, source));
            return source.Task;
        }
        var window = new ThumbnailWindow<string, string>(Read, (_, image) =>
        {
            if (image is null) return;
            displayed.Add(image);
            if (displayed.Count == 20) complete.TrySetResult();
        });

        window.Update(items, 0, 9, refresh: false);
        window.Update(items, 990, 999, refresh: false, preferredIndex: 999);
        Assert.Equal(3, outstanding.Count);
        Assert.All(outstanding, request => Assert.True(request.Token.IsCancellationRequested));
        Assert.Empty(displayed);

        outstanding[0].Result.SetResult("obsolete");
        await complete.Task.WaitAsync(TimeSpan.FromSeconds(5));
        Assert.Equal(items[999], displayed[0]);
        Assert.Equal(items[990..999], displayed.Skip(1).Take(9));
        Assert.Equal(items[980..], displayed.Order());
        outstanding[1].Result.SetResult("obsolete");
        outstanding[2].Result.SetResult("obsolete");
    }
}
