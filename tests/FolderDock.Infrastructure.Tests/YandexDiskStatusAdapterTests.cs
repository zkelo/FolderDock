using FolderDock.BuiltInAdapters;
using FolderDock.Core;
using Xunit;

namespace FolderDock.Infrastructure.Tests;

public sealed class YandexDiskStatusAdapterTests
{
    private static readonly string Root = Path.Combine(Path.GetTempPath(), "Архив за год");
    private static readonly CloudRootRegistration Yandex = new(101, "Yandex Disk");
    private const uint DirectoryAttribute = 0x10;
    private const uint ReparsePoint = 0x400;
    private const uint OfflineAttribute = 0x1000;
    private const uint PinnedAttribute = 0x80000;
    private const uint UnpinnedAttribute = 0x100000;
    private const uint RecallOnDataAccess = 0x400000;
    private const uint Placeholder = 0x1;
    private const uint InSync = 0x8;
    private const uint Partial = 0x10;
    private const uint PartiallyOnDisk = 0x20;
    private const uint NeedsUpload = 1, NeedsDownload = 2;
    private const uint Transferring = 0x4;
    private const uint Paused = 0x8;
    private const uint Error = 0x10;

    [Theory]
    [InlineData("Yandex Disk")]
    [InlineData("YANDEX.DISK")]
    [InlineData("Яндекс Диск")]
    [InlineData("Яндекс\u00a0Диск")]
    [InlineData("Яндекс.Диск")]
    [InlineData("YandexDisk")]
    [InlineData("ЯндексДиск")]
    public void RecognizesTheRegisteredProviderForBothItsRenamedRootAndItsSubfolder(string provider)
    {
        var subfolder = Path.Combine(Root, "Команда");
        var adapter = new YandexDiskStatusAdapter(_ => new CloudRootRegistration(42, provider), _ => null);

        Assert.True(adapter.SupportsFolder(Root, default));
        Assert.True(adapter.SupportsFolder(subfolder, default));
    }

    [Theory]
    [InlineData(null)]
    [InlineData("OneDrive")]
    [InlineData("Dropbox")]
    [InlineData("Yandex Disk Backup")]
    [InlineData("NotYandex.Disk")]
    public void AFolderNameCannotTurnAnUnregisteredOrForeignFolderIntoAYandexRoot(string? provider)
    {
        var folder = Path.Combine(Path.GetTempPath(), "Яндекс.Диск");
        var adapter = new YandexDiskStatusAdapter(
            _ => provider is null ? null : new CloudRootRegistration(101, provider),
            _ => throw new InvalidOperationException("Unsupported folders have no status to read."));

        Assert.False(adapter.SupportsFolder(folder, default));
        Assert.Empty(adapter.ReadStatuses(folder, [Path.Combine(folder, "cover.png")], default));
    }

    [Fact]
    public void RecognizesAnExactShellProviderIdOnlyForRegisteredRoots()
    {
        var item = Path.Combine(Root, "photo.jpg");
        var uncommonName = new CloudRootRegistration(42, "Corporate account");
        var adapter = new YandexDiskStatusAdapter(_ => uncommonName,
            _ => new CloudFileMetadata(0, Placeholder, null, 1), readProviderId: _ => "Yandex.Disk");
        Assert.True(adapter.SupportsFolder(Root, default));
        Assert.Equal(FileSyncStatus.AvailableLocally, adapter.ReadStatuses(Root, [item], default)[item]);

        var ordinary = new YandexDiskStatusAdapter(_ => null, _ => null,
            readProviderId: _ => throw new InvalidOperationException("An ordinary folder has no registered provider."));
        Assert.False(ordinary.SupportsFolder(Root, default));
    }

    [Fact]
    public void OnlyThePinnedSubtreeReceivesStatusesEvenWhenSiblingPathsHaveTheSameRegistration()
    {
        var pin = Path.Combine(Root, "Team");
        var file = Path.Combine(pin, "Фото.jpg");
        var subdirectory = Path.Combine(pin, "Photographs");
        var nestedFile = Path.Combine(subdirectory, "Day 1.jpg");
        var lookalike = Path.Combine(Root, "Team2", "other.txt");
        var normalizedEscape = Path.Combine(pin, "..", "Team2", "other.txt");
        var adapter = new YandexDiskStatusAdapter(_ => Yandex,
            path => new CloudFileMetadata(path == subdirectory ? DirectoryAttribute | PinnedAttribute : 0,
                Placeholder | InSync, null, path == subdirectory ? 2u : null));

        var result = adapter.ReadStatuses(pin, [file, subdirectory, nestedFile, lookalike, normalizedEscape], default);

        Assert.Equal(3, result.Count);
        Assert.Equal(FileSyncStatus.AvailableLocally, result[file]);
        Assert.Equal(FileSyncStatus.AlwaysAvailable, result[subdirectory]);
        Assert.Equal(FileSyncStatus.AvailableLocally, result[nestedFile]);
    }

    [Fact]
    public void NormalizesDotSegmentsAndTrailingSeparatorsForNativeReadsButKeepsTheRequestedKey()
    {
        var pin = Path.Combine(Root, "Team");
        var requested = Path.Combine(pin, ".", "archive", "..", "итог.pdf");
        var canonical = Path.Combine(pin, "итог.pdf");
        var calls = new List<string>();
        var adapter = new YandexDiskStatusAdapter(_ => Yandex, path =>
        {
            calls.Add(path);
            return new CloudFileMetadata(0, Placeholder | InSync, null, null);
        });

        var result = adapter.ReadStatuses(pin + Path.DirectorySeparatorChar, [requested], default);

        Assert.Equal(FileSyncStatus.AvailableLocally, result[requested]);
        Assert.Equal([canonical], calls);
    }

    [Fact]
    public void SkipsNestedRegistrationsForAnotherProviderOrAnotherAccountAndUnregisteredItems()
    {
        var first = Path.Combine(Root, "first");
        var otherAccount = Path.Combine(Root, "second");
        var otherProvider = Path.Combine(Root, "third");
        var unregistered = Path.Combine(Root, "fourth");
        var registrations = new Dictionary<string, CloudRootRegistration>(StringComparer.OrdinalIgnoreCase)
        {
            [Root] = Yandex,
            [first] = Yandex,
            [otherAccount] = new(202, Yandex.ProviderName),
            [otherProvider] = new(Yandex.FileId, "OneDrive")
        };
        var adapter = new YandexDiskStatusAdapter(
            path => registrations.TryGetValue(path, out var registration) ? registration : null,
            _ => new CloudFileMetadata(0, Placeholder | InSync, null, null));

        var result = adapter.ReadStatuses(Root, [first, otherAccount, otherProvider, unregistered], default);

        Assert.Equal(new KeyValuePair<string, FileSyncStatus>(first, FileSyncStatus.AvailableLocally), Assert.Single(result));
    }

    [Theory]
    [InlineData(RecallOnDataAccess, Placeholder | Partial, null, 0u, FileSyncStatus.OnlineOnly)]
    [InlineData(0u, Placeholder | InSync, null, 1u, FileSyncStatus.AvailableLocally)]
    [InlineData(0u, Placeholder | InSync, null, 2u, FileSyncStatus.AlwaysAvailable)]
    [InlineData(PinnedAttribute, Placeholder | InSync, Error | Paused | Transferring, 2u, FileSyncStatus.Error)]
    [InlineData(PinnedAttribute, Placeholder | InSync, Paused | Transferring, 2u, FileSyncStatus.Paused)]
    [InlineData(PinnedAttribute, Placeholder | InSync, Transferring | NeedsUpload, 2u, FileSyncStatus.Syncing)]
    [InlineData(PinnedAttribute, Placeholder | InSync, NeedsUpload, 2u, FileSyncStatus.Pending)]
    [InlineData(0u, Placeholder | InSync, NeedsDownload, 1u, FileSyncStatus.Pending)]
    [InlineData(0u, 0u, NeedsUpload | NeedsDownload, null, FileSyncStatus.Pending)]
    public void TranslatesDocumentedCloudFilesAndShellValuesForBothFilesAndDirectories(
        uint attributes, uint state, uint? transfer, uint? availability, FileSyncStatus expected)
    {
        var file = Path.Combine(Root, "item.txt");
        var directory = Path.Combine(Root, "subdirectory");
        var adapter = new YandexDiskStatusAdapter(_ => Yandex, path =>
            new CloudFileMetadata(path == directory ? attributes | DirectoryAttribute : attributes, state, transfer, availability));

        var result = adapter.ReadStatuses(Root, [file, directory], default);

        Assert.Equal(expected, result[file]);
        Assert.Equal(expected, result[directory]);
    }

    [Theory]
    [InlineData(RecallOnDataAccess, Placeholder, FileSyncStatus.OnlineOnly, null)]
    [InlineData(OfflineAttribute, Placeholder, FileSyncStatus.OnlineOnly, null)]
    [InlineData(0u, Placeholder | PartiallyOnDisk, FileSyncStatus.OnlineOnly, null)]
    [InlineData(PinnedAttribute, Placeholder | InSync, FileSyncStatus.AlwaysAvailable, FileSyncStatus.AlwaysAvailable)]
    [InlineData(UnpinnedAttribute | RecallOnDataAccess, Placeholder | Partial, FileSyncStatus.OnlineOnly, FileSyncStatus.OnlineOnly)]
    [InlineData(UnpinnedAttribute, Placeholder | Partial, null, FileSyncStatus.OnlineOnly)]
    [InlineData(0u, Placeholder | InSync, FileSyncStatus.AvailableLocally, null)]
    public void DirectoryFallbackRequiresAnExplicitPolicyForThatEntry(uint attributes, uint state,
        FileSyncStatus? expectedFile, FileSyncStatus? expectedDirectory)
    {
        var file = Path.Combine(Root, "media.mov");
        var directory = Path.Combine(Root, "media");
        var adapter = new YandexDiskStatusAdapter(_ => Yandex, path =>
            new CloudFileMetadata(path == directory ? attributes | DirectoryAttribute : attributes, state, null, null));

        var result = adapter.ReadStatuses(Root, [file, directory], default);
        Assert.Equal(expectedFile, result.TryGetValue(file, out var fileStatus) ? fileStatus : null);
        Assert.Equal(expectedDirectory, result.TryGetValue(directory, out var folderStatus) ? folderStatus : null);
    }

    [Theory]
    [InlineData(RecallOnDataAccess, 1u, FileSyncStatus.OnlineOnly)]
    [InlineData(OfflineAttribute, 2u, FileSyncStatus.OnlineOnly)]
    [InlineData(PinnedAttribute, 0u, FileSyncStatus.AlwaysAvailable)]
    [InlineData(UnpinnedAttribute, 2u, FileSyncStatus.AvailableLocally)]
    [InlineData(0u, 0u, FileSyncStatus.AvailableLocally)]
    [InlineData(0u, 99u, FileSyncStatus.AvailableLocally)]
    public void ObservedCloudFileResidencyTakesPriorityOverCachedShellAvailability(
        uint attributes, uint availability, FileSyncStatus expected)
    {
        var adapter = new YandexDiskStatusAdapter(_ => Yandex,
            _ => new CloudFileMetadata(attributes, Placeholder, null, availability));

        var path = Path.Combine(Root, "item.txt");
        Assert.Equal(expected, adapter.ReadStatuses(Root, [path], default)[path]);
    }

    [Theory]
    [InlineData(0u, 0u, null)]
    [InlineData(0u, uint.MaxValue, null)]
    [InlineData(0u, uint.MaxValue, Transferring)]
    [InlineData(ReparsePoint, 0u, Transferring)]
    [InlineData(0u, Placeholder | Partial, null)]
    [InlineData(PinnedAttribute, 0u, null)]
    [InlineData(DirectoryAttribute, Placeholder | Partial, null)]
    [InlineData(PinnedAttribute | UnpinnedAttribute, Placeholder, null)]
    [InlineData(0u, 0u, 0x20u)]
    [InlineData(0u, 0u, 0x100u)]
    public void UnconfirmedAvailabilityAndMetadataOrExcludedFlagsDoNotInventABadge(uint attributes, uint state, uint? transfer)
    {
        var adapter = new YandexDiskStatusAdapter(_ => Yandex, _ => new CloudFileMetadata(attributes, state, transfer, null));
        Assert.Empty(adapter.ReadStatuses(Root, [Path.Combine(Root, "item")], default));
    }

    [Fact]
    public void DisappearingOrInaccessibleItemsDoNotHideAHealthySibling()
    {
        var gone = Path.Combine(Root, "deleted.pdf");
        var denied = Path.Combine(Root, "private.pdf");
        var healthy = Path.Combine(Root, "present.pdf");
        var adapter = new YandexDiskStatusAdapter(
            path => path == gone ? throw new FileNotFoundException() : Yandex,
            path => path == denied ? throw new UnauthorizedAccessException() : new CloudFileMetadata(0, Placeholder, null, 1));

        var result = adapter.ReadStatuses(Root, [gone, denied, healthy], default);

        Assert.Equal(new KeyValuePair<string, FileSyncStatus>(healthy, FileSyncStatus.AvailableLocally), Assert.Single(result));
    }

    [Fact]
    public void RefreshReadsTheCurrentItemMetadataAndRemovesAnObsoleteBadge()
    {
        var item = Path.Combine(Root, "mail.pdf");
        CloudFileMetadata? current = new(RecallOnDataAccess, Placeholder, null, null);
        var adapter = new YandexDiskStatusAdapter(_ => Yandex, _ => current);

        Assert.Equal(FileSyncStatus.OnlineOnly, adapter.ReadStatuses(Root, [item], default)[item]);
        current = new(PinnedAttribute, Placeholder | InSync, null, null);
        Assert.Equal(FileSyncStatus.AlwaysAvailable, adapter.ReadStatuses(Root, [item], default)[item]);
        current = null;
        Assert.Empty(adapter.ReadStatuses(Root, [item], default));
    }

    [Fact]
    public void ARegistrationChangeIsObservedWhenTheShortLivedFolderCacheExpires()
    {
        var clock = new ManualClock();
        CloudRootRegistration? current = null;
        var adapter = new YandexDiskStatusAdapter(_ => current, _ => null, clock);

        Assert.False(adapter.SupportsFolder(Root, default));
        current = Yandex;
        clock.Advance(TimeSpan.FromSeconds(11));
        Assert.True(adapter.SupportsFolder(Root, default));
        current = null;
        clock.Advance(TimeSpan.FromSeconds(11));
        Assert.False(adapter.SupportsFolder(Root, default));
    }

    private sealed class ManualClock : TimeProvider
    {
        private long _ticks;
        public override long TimestampFrequency => TimeSpan.TicksPerSecond;
        public override long GetTimestamp() => _ticks;
        public void Advance(TimeSpan duration) => _ticks += duration.Ticks;
    }

    [Fact]
    public void CancellationDuringOwnershipCheckStopsTheMetadataRead()
    {
        var item = Path.Combine(Root, "item.pdf");
        using var cancellation = new CancellationTokenSource();
        var adapter = new YandexDiskStatusAdapter(path =>
        {
            if (path == item) cancellation.Cancel();
            return Yandex;
        }, _ => throw new InvalidOperationException("Metadata should not be read after cancellation."));

        Assert.ThrowsAny<OperationCanceledException>(() => adapter.ReadStatuses(Root, [item], cancellation.Token));
    }

    [Fact]
    public void CancellationStopsReadingTheRemainingItems()
    {
        var first = Path.Combine(Root, "first.pdf");
        var second = Path.Combine(Root, "second.pdf");
        using var cancellation = new CancellationTokenSource();
        var reads = new List<string>();
        var adapter = new YandexDiskStatusAdapter(_ => Yandex, path =>
        {
            reads.Add(path);
            cancellation.Cancel();
            return new CloudFileMetadata(0, Placeholder | InSync, null, null);
        });

        Assert.ThrowsAny<OperationCanceledException>(() => adapter.ReadStatuses(Root, [first, second], cancellation.Token));
        Assert.Equal([first], reads);
    }
}
