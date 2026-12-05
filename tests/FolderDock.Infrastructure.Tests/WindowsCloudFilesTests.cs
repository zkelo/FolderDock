using System.Runtime.InteropServices;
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
            // Some hosts disguise the CF tag. Exercise this explicitly, even on a
            // runner which normally exposes tags. No await while the mode is set.
            const sbyte disguise = 1;
            var previous = RtlSetThreadPlaceholderCompatibilityMode(disguise);
            Assert.InRange(previous, (sbyte)0, (sbyte)2);
            try
            {
                var statuses = adapter.ReadStatuses(provider.RootPath, paths, default);
                VerifyStatuses(provider.RootPath, statuses, (remote, FileSyncStatus.OnlineOnly),
                    (local, FileSyncStatus.AvailableLocally), (pinned, FileSyncStatus.AlwaysAvailable));
                Assert.Equal(disguise, RtlQueryThreadPlaceholderCompatibilityMode());
            }
            finally { RtlSetThreadPlaceholderCompatibilityMode(previous); }

            var snapshot = await new FileSystemFolderSnapshotReader().ReadAsync(provider.RootPath);
            Assert.False(snapshot.Failed);
            Assert.True(Assert.Single(snapshot.Entries, entry => entry.FullPath == remote).UseFileTypeIcon);
            var results = await new FileSystemFolderSearch().SearchAsync(provider.RootPath, "photos online");
            Assert.False(results.Failed);
            Assert.True(Assert.Single(results.Entries).UseFileTypeIcon);

            var remoteInDifferentCase = remote.ToUpperInvariant();
            var afterEnumeration = adapter.ReadStatuses(provider.RootPath, [remoteInDifferentCase], default);
            VerifyStatuses(provider.RootPath, afterEnumeration, (remoteInDifferentCase, FileSyncStatus.OnlineOnly));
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

    private static void VerifyStatuses(string root, IReadOnlyDictionary<string, FileSyncStatus> actual,
        params (string Path, FileSyncStatus Expected)[] rows)
    {
        if (rows.All(row => actual.TryGetValue(row.Path, out var value) && value == row.Expected)) return;

        var details = new List<string>();
        void Describe(string path, string caption)
        {
            var fields = new List<string>();
            var owner = WindowsCloudFiles.ReadRegistration(path, fields.Add);
            var file = WindowsCloudFiles.ReadMetadata(path, fields.Add);
            fields.Add($"registered={owner?.ToString() ?? "<absent>"}");
            fields.Add($"mapped={(file is { } metadata ? YandexDiskFileStatus.From(metadata)?.ToString() : null) ?? "<absent>"}");
            details.Add($"{caption} — {Path.GetFileName(path)}: {string.Join(", ", fields)}");
        }
        Describe(root, "pinned root");
        foreach (var (path, expected) in rows)
            Describe(path, $"expected={expected} actual={(actual.TryGetValue(path, out var status) ? status.ToString() : "<absent>")}");
        Assert.Fail(string.Join(Environment.NewLine, details));
    }

    private static void DeleteIfEmpty(DirectoryInfo directory)
    {
        // Preserve the original registration/cleanup failure if a sync root could not be removed.
        if (!directory.EnumerateFileSystemInfos().Any()) directory.Delete();
    }

    [DllImport("ntdll.dll", ExactSpelling = true)]
    private static extern sbyte RtlSetThreadPlaceholderCompatibilityMode(sbyte mode);

    [DllImport("ntdll.dll", ExactSpelling = true)]
    private static extern sbyte RtlQueryThreadPlaceholderCompatibilityMode();

    private sealed class CloudFilesFactAttribute : FactAttribute
    {
        public CloudFilesFactAttribute()
        {
            if (!OperatingSystem.IsWindowsVersionAtLeast(10, 0, 17763))
                Skip = "Requires the Windows Cloud Files platform.";
        }
    }
}
