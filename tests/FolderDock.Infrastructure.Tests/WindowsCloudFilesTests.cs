using FolderDock.BuiltInAdapters;
using FolderDock.Core;
using FolderDock.Testing;
using Xunit;

namespace FolderDock.Infrastructure.Tests;

public sealed class WindowsCloudFilesTests
{
    [CloudFilesFact]
    public async Task ReadsNativeStatusesAndEnumeratesAnOnlineOnlyFileWithoutHydration()
    {
        var parent = Directory.CreateTempSubdirectory("FolderDock-Cf-");
        try
        {
            using var provider = WindowsCfFixture.Create(parent.FullName, "Yandex Disk");
            var remote = provider.CreateOnlineOnly("photos online.jpg", directory: false);
            var local = provider.CreateLocal("a local copy.txt", directory: false, pinned: false);
            var pinned = provider.CreateLocal("always here.txt", directory: false, pinned: true);
            var subfolder = provider.CreateLocal("local subfolder", directory: true, pinned: false);
            var adapter = new YandexDiskStatusAdapter();
            Assert.True(adapter.SupportsFolder(provider.RootPath, default));
            Assert.True(adapter.SupportsFolder(subfolder, default));

            var paths = new[] { remote, local, pinned };
            var statuses = adapter.ReadStatuses(provider.RootPath, paths, default);
            Assert.Equal(FileSyncStatus.OnlineOnly, statuses[remote]);
            Assert.Equal(FileSyncStatus.AvailableLocally, statuses[local]);
            Assert.Equal(FileSyncStatus.AlwaysAvailable, statuses[pinned]);

            var snapshot = await new FileSystemFolderSnapshotReader().ReadAsync(provider.RootPath);
            Assert.False(snapshot.Failed);
            Assert.True(Assert.Single(snapshot.Entries, entry => entry.FullPath == remote).UseFileTypeIcon);
            var results = await new FileSystemFolderSearch().SearchAsync(provider.RootPath, "photos online");
            Assert.False(results.Failed);
            Assert.True(Assert.Single(results.Entries).UseFileTypeIcon);

            var remoteInDifferentCase = remote.ToUpperInvariant();
            var afterEnumeration = adapter.ReadStatuses(provider.RootPath, [remoteInDifferentCase], default);
            Assert.Equal(FileSyncStatus.OnlineOnly, afterEnumeration[remoteInDifferentCase]);
        }
        finally
        {
            DeleteIfEmpty(parent);
        }
    }

    [CloudFilesFact]
    public void IgnoresAnUnregisteredFolderAndRealPlaceholdersFromAnotherProvider()
    {
        var parent = Directory.CreateTempSubdirectory("FolderDock-Cf-");
        var ordinary = parent.CreateSubdirectory("Яндекс Диск");
        try
        {
            using var provider = WindowsCfFixture.Create(ordinary.FullName, "FolderDock Test Provider");
            var remote = provider.CreateOnlineOnly("cloud.txt", directory: false);
            var adapter = new YandexDiskStatusAdapter();

            Assert.False(adapter.SupportsFolder(ordinary.FullName, default));
            Assert.False(adapter.SupportsFolder(provider.RootPath, default));
            Assert.Empty(adapter.ReadStatuses(provider.RootPath, [remote], default));
        }
        finally
        {
            DeleteIfEmpty(ordinary);
            DeleteIfEmpty(parent);
        }
    }

    private static void DeleteIfEmpty(DirectoryInfo directory)
    {
        // Preserve the original registration/cleanup failure if a sync root could not be removed.
        if (!directory.EnumerateFileSystemInfos().Any()) directory.Delete();
    }

    private sealed class CloudFilesFactAttribute : FactAttribute
    {
        public CloudFilesFactAttribute()
        {
            if (!OperatingSystem.IsWindowsVersionAtLeast(10, 0, 17763))
                Skip = "Requires the Windows Cloud Files platform.";
        }
    }
}
