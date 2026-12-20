using FolderDock.Core;
using Xunit;

namespace FolderDock.Core.Tests;

public sealed class FolderSnapshotTests
{
    [Fact]
    public void DateOrderKeepsUnknownTimesLastAndBreaksNameTiesByPath()
    {
        var time = new DateTime(2026, 1, 1, 0, 0, 0, DateTimeKind.Utc);
        var unknown = new FolderSnapshotEntry("a", "/a", false);
        var first = new FolderSnapshotEntry("item", "/a/item", false, time);
        var second = new FolderSnapshotEntry("item", "/b/item", false, time);
        var source = new[] { unknown, second, first };

        var ordered = FolderSnapshotEntry.InDisplayOrder(source, FolderSortOrder.DateModified, foldersFirst: false);

        Assert.Equal(new[] { first, second, unknown }, ordered);
        Assert.Equal(new[] { unknown, second, first }, source);
    }

    [Fact]
    public void CancellationAtTheEndOfEnumerationPreventsPublishingAResult()
    {
        using var cancellation = new CancellationTokenSource();
        IEnumerable<FolderSnapshotEntry> Read()
        {
            yield return new FolderSnapshotEntry("file", "/file", false);
            cancellation.Cancel();
        }

        Assert.Throws<OperationCanceledException>(() =>
            FolderSnapshotEntry.InDisplayOrder(Read(), FolderSortOrder.Name, true, cancellation.Token));
    }

    [Fact]
    public void RetentionUsesTheSamePathComparisonOnBothSidesOfTheLimit()
    {
        var entries = Enumerable.Range(0, FolderSearch.MaxResults + 1)
            .Select(i => new FolderSnapshotEntry($"item-{i}", $"/root/item-{i}", false)).ToArray();
        var paths = new HashSet<string>(StringComparer.OrdinalIgnoreCase)
        {
            entries[^2].FullPath.ToUpperInvariant(),
            entries[^1].FullPath.ToUpperInvariant(),
            "/root/deleted"
        };

        var visible = new FolderSnapshot(entries, false).DisplayEntries(paths);

        Assert.Equal(entries.Take(FolderSearch.MaxResults - 2).Concat(entries.TakeLast(2)), visible);
    }
}
