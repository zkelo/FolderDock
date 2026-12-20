using System.Runtime.InteropServices;
using System.Text;
using Xunit;

namespace FolderDock.Shell.Tests;

[Collection("Windows Shell")]
public sealed class ShellFolderLinkTests : IDisposable
{
    private readonly DirectoryInfo _pins = Directory.CreateTempSubdirectory("FolderDock-pin-tests-");
    private readonly string _executable = Path.Combine(Environment.SystemDirectory, "notepad.exe");

    [Fact]
    public async Task BackgroundReaderReturnsTheCompletePathFromALongShellLink()
    {
        var segments = Enumerable.Repeat("Long Unicode folder Ω", 53);
        var folder = Path.Combine(_pins.FullName, Path.Combine(segments.ToArray()), "Photos");
        Assert.True(folder.Length > 1024);

        var path = Create(folder);
        var savedArguments = Encoding.Unicode.GetBytes($"--folder \"{folder}\"");
        Assert.True(File.ReadAllBytes(path).AsSpan().IndexOf(savedArguments) >= 0,
            "The saved .lnk does not contain the complete Unicode command line.");

        var restored = await Task.Run(() =>
        {
            Assert.Equal(ApartmentState.MTA, Thread.CurrentThread.GetApartmentState());
            return ShellFolderLink.ReadFolder(path);
        });

        Assert.Equal(folder, restored);
    }

    [Fact]
    public void ExistingBaseAndHashNamesAreBothPreserved()
    {
        var folder = Path.Combine(_pins.FullName, "Documents");
        var occupied = Path.Combine(_pins.FullName, "Documents.lnk");
        var occupiedWithHash = Path.Combine(_pins.FullName, $"Documents ({FolderAumid.ShortSuffix(folder)}).lnk");
        File.WriteAllText(occupied, "first");
        File.WriteAllText(occupiedWithHash, "second");

        var path = Create(folder);

        Assert.Equal(folder, ShellFolderLink.ReadFolder(path));
        Assert.Equal("first", File.ReadAllText(occupied));
        Assert.Equal("second", File.ReadAllText(occupiedWithHash));
        Assert.Equal(3, _pins.GetFileSystemInfos().Length);
    }

    [Fact]
    public void OrdinaryShellLinkWithoutArgumentsIsNotAPin()
    {
        using var files = new ShellIconTestFolder();
        var link = files.CreateShortcut("Plain.lnk");

        Assert.Null(ShellFolderLink.ReadFolder(link));
    }

    [Fact]
    public void DriveRootLaunchesWithAnAbsoluteArgument()
    {
        var root = Path.GetPathRoot(_pins.FullName)!;
        var path = Create(root);
        Assert.Equal(root, ShellFolderLink.ReadFolder(path));

        var shellType = Type.GetTypeFromProgID("WScript.Shell", throwOnError: true)!;
        dynamic shell = Activator.CreateInstance(shellType)!;
        try
        {
            dynamic link = shell.CreateShortcut(path);
            try { Assert.Equal("--folder " + root, (string)link.Arguments); }
            finally { Marshal.ReleaseComObject(link); }
        }
        finally { Marshal.ReleaseComObject(shell); }
    }

    [Fact]
    public async Task ParallelReadKeepsDirectoryOrderAndReflectsChangesToExistingLinks()
    {
        var store = new WindowsFolderShortcutStore(_pins.FullName, (folder, _) => Create(folder));
        for (var index = 0; index < 24; index++)
            Create(Path.Combine(_pins.FullName, $"Folder {index}"));
        var expected = Directory.GetFiles(_pins.FullName, "*.lnk");
        var first = await Task.Run(() => store.ReadAll());
        Assert.Equal(expected, first.Select(pin => pin.ShortcutPath));

        var replacement = Path.Combine(_pins.FullName, "New target");
        File.Move(Create(replacement), expected[0], overwrite: true);
        File.Delete(expected[1]);
        var refreshed = await Task.Run(() => store.ReadAll());

        Assert.Equal(expected.Length - 1, refreshed.Count);
        Assert.Equal(replacement, Assert.Single(refreshed, pin => pin.ShortcutPath == expected[0]).FolderPath);
        Assert.DoesNotContain(refreshed, pin => pin.ShortcutPath == expected[1]);
    }

    [Fact]
    public void MissingStoreIsEmptyButAnInvalidStoreReportsFailure()
    {
        var path = Path.Combine(_pins.FullName, "Shortcuts");
        var store = new WindowsFolderShortcutStore(path, (folder, directory) =>
            ShellFolderLink.Create(folder, directory, _executable, drive => $"Drive {drive}"));
        Assert.Empty(store.ReadAll());

        File.WriteAllText(path, "This path already belongs to a file.");
        Assert.Throws<FolderDock.Core.FolderShortcutException>(() => store.ReadAll());
    }

    [Fact]
    public void NetworkShareRootUsesItsShareNameAndPreservesTheQuotedTarget()
    {
        const string share = @"\\FolderDock-offline\Team Photos";
        var path = Create(share + @"\");

        Assert.Equal("Team Photos.lnk", Path.GetFileName(path));
        Assert.Equal(share, ShellFolderLink.ReadFolder(path));
    }

    private string Create(string folder) =>
        ShellFolderLink.Create(folder, _pins.FullName, _executable, drive => $"Drive {drive}");

    public void Dispose() => _pins.Delete(recursive: true);
}
