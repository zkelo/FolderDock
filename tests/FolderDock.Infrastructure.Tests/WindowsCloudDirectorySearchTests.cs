using FolderDock.Core;
using FolderDock.Testing;
using Xunit;

namespace FolderDock.Infrastructure.Tests;

public sealed class WindowsCloudDirectorySearchTests
{
    [CloudFilesFact]
    public async Task FindsLocalChildrenOfPopulatedDirectoriesAndSkipsOnDemandDirectories()
    {
        var parent = Directory.CreateTempSubdirectory("FolderDock-CfSearch-");
        try
        {
            // No provider is connected to fetch names or file contents.
            using var provider = WindowsCfFixture.Create(parent.FullName, "FolderDock Search Test");
            provider.CreateLocal("Archive", directory: true, pinned: false);
            var local = provider.CreateLocal(@"Archive\target local.txt", directory: false, pinned: false);
            var remote = provider.CreateOnlineOnly(@"Archive\target online.jpg", directory: false);
            var pending = Path.Combine(provider.RootPath, "Pending");
            Directory.CreateDirectory(pending);
            File.WriteAllText(Path.Combine(pending, "target cached.txt"), "already on disk");
            provider.CreateOnlineOnly("Pending", directory: true);

            var result = await new FileSystemFolderSearch().SearchAsync(provider.RootPath, "target", FolderSortOrder.DateModified);

            Assert.False(result.Failed);
            Assert.False(result.Incomplete);
            Assert.Equal(2, result.Entries.Count);
            Assert.False(Assert.Single(result.Entries, x => x.FullPath == local).UseFileTypeIcon);
            Assert.True(Assert.Single(result.Entries, x => x.FullPath == remote).UseFileTypeIcon);
            Assert.All(result.Entries, x => Assert.NotNull(x.SortTimestampUtc));
        }
        finally
        {
            if (!parent.EnumerateFileSystemInfos().Any()) parent.Delete();
        }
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
