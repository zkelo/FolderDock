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
    public void ReorderingALargeListingKeepsEveryEntryAndDoesNotMutateTheSource()
    {
        const int count = 10_000;
        var start = new DateTime(2026, 1, 1, 0, 0, 0, DateTimeKind.Utc);
        var entries = Enumerable.Range(0, count)
            .Select(i => new FolderSnapshotEntry($"item-{i:D4}", $"/root/item-{i:D4}", false,
                start.AddSeconds(i), start.AddSeconds(-i))).ToArray();

        var modified = FolderSnapshotEntry.InDisplayOrder(entries, FolderSortOrder.DateModified, false);
        var added = FolderSnapshotEntry.InDisplayOrder(modified, FolderSortOrder.DateAdded, false);

        Assert.Equal(count, modified.Length);
        Assert.Equal("item-0000", entries[0].Name);
        Assert.Equal(entries.Reverse(), modified);
        Assert.Equal(entries, added);
        Assert.Same(entries[^1], modified[0]);
    }

    [Fact]
    public void ADateMissingFromOneFieldDoesNotBorrowTheOtherTimestamp()
    {
        var time = new DateTime(2026, 1, 1, 0, 0, 0, DateTimeKind.Utc);
        var created = new FolderSnapshotEntry("a", "/a", false, CreationTimeUtc: time);
        var modified = new FolderSnapshotEntry("z", "/z", false, LastWriteTimeUtc: time);
        var entries = new[] { created, modified };

        Assert.Same(created, FolderSnapshotEntry.InDisplayOrder(entries, FolderSortOrder.DateAdded, true)[0]);
        Assert.Same(modified, FolderSnapshotEntry.InDisplayOrder(entries, FolderSortOrder.DateModified, true)[0]);
    }
}
