using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using FolderDock.Core;
using FolderDock.Infrastructure;
using Xunit;

namespace FolderDock.Infrastructure.Tests;

public sealed class JsonFolderPreferencesStoreTests : IDisposable
{
    private readonly string _root = Path.Combine(Path.GetTempPath(), "FolderDock-preferences-" + Guid.NewGuid().ToString("N"));
    private readonly string _directory;
    private readonly string _folder;
    private readonly JsonFolderPreferencesStore _store;

    public JsonFolderPreferencesStoreTests()
    {
        Directory.CreateDirectory(_root);
        _directory = Path.Combine(_root, "FolderPreferences");
        _folder = Path.Combine(_root, "Downloads");
        _store = new JsonFolderPreferencesStore(_directory);
    }

    [Fact]
    public void ReadingOrResettingAnUncustomizedFolderCreatesNothing()
    {
        Assert.Equal(new FolderPreferences(), _store.Read(_folder));
        _store.Write(_folder, new FolderPreferences());
        Assert.Empty(Directory.EnumerateFileSystemEntries(_root));
    }

    [Theory]
    [InlineData(FolderSortOrder.Name, FolderViewMode.Grid, false, "name", "grid")]
    [InlineData(FolderSortOrder.DateAdded, FolderViewMode.Grid, true, "dateAdded", "grid")]
    [InlineData(FolderSortOrder.DateModified, FolderViewMode.List, false, "dateModified", "list")]
    public void WritesOneHashedFileAndRestoresPreferences(FolderSortOrder sort, FolderViewMode view,
        bool foldersFirst, string savedSort, string savedView)
    {
        var preferences = new FolderPreferences(sort, view, foldersFirst);
        _store.Write(_folder, preferences);

        var hash = Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(_folder.ToUpperInvariant())));
        var expectedPath = Path.Combine(_directory, hash + ".json");
        Assert.Equal(new[] { _directory }, Directory.EnumerateFileSystemEntries(_root));
        Assert.Equal(new[] { expectedPath }, Directory.EnumerateFileSystemEntries(_directory));
        using var document = JsonDocument.Parse(File.ReadAllText(expectedPath));
        Assert.Equal(savedSort, document.RootElement.GetProperty("sort").GetString());
        Assert.Equal(savedView, document.RootElement.GetProperty("view").GetString());
        Assert.Equal(foldersFirst, document.RootElement.GetProperty("foldersFirst").GetBoolean());
        Assert.Equal(preferences, new JsonFolderPreferencesStore(_directory).Read(_folder));
    }

    [Theory]
    [InlineData("grid", FolderViewMode.List, FolderViewMode.Grid)]
    [InlineData("list", FolderViewMode.Grid, FolderViewMode.List)]
    public void LegacyViewTakesPriorityAndMissingGroupingDefaultsToFoldersFirst(
        string savedView, FolderViewMode defaultView, FolderViewMode expectedView)
    {
        _store.Write(_folder, new FolderPreferences(FolderSortOrder.DateAdded));
        var path = Assert.Single(Directory.EnumerateFiles(_directory));
        File.WriteAllText(path, $$"""{"sort":"dateModified","view":"{{savedView}}"}""");
        var service = new FolderPreferencesService(_store, () => defaultView);

        Assert.Null(service.Open(_folder));

        Assert.Equal(expectedView, service.CurrentView);
        Assert.Equal(new FolderPreferences(FolderSortOrder.DateModified, expectedView, FoldersFirst: true),
            service.Current);
    }

    [Fact]
    public void ExplicitGridSurvivesRestartEvenWhenItMatchedTheDefaultAtSelection()
    {
        var service = new FolderPreferencesService(_store, () => FolderViewMode.Grid);
        service.Open(_folder);
        service.SetView(FolderViewMode.List);
        service.SetView(FolderViewMode.Grid);

        var reopened = new FolderPreferencesService(new JsonFolderPreferencesStore(_directory), () => FolderViewMode.List);
        Assert.Null(reopened.Open(_folder));
        Assert.Equal(FolderViewMode.Grid, reopened.CurrentView);
        Assert.Null(reopened.Open(Path.Combine(_folder, "Archive")));
        Assert.Equal(FolderViewMode.List, reopened.CurrentView);
    }

    [Fact]
    public void SortAndGroupingAloneInheritTheViewAndResettingThemRemovesTheFile()
    {
        var service = new FolderPreferencesService(_store, () => FolderViewMode.List);
        Assert.Null(service.Open(_folder));
        Assert.Null(service.SetSort(FolderSortOrder.DateAdded));
        Assert.Null(service.SetFoldersFirst(false));
        Assert.Null(service.SetSort(FolderSortOrder.Name));
        var path = Assert.Single(Directory.EnumerateFiles(_directory));
        using var saved = JsonDocument.Parse(File.ReadAllText(path));
        Assert.False(saved.RootElement.TryGetProperty("view", out _));
        Assert.Null(service.Open(_folder));
        Assert.Equal(FolderViewMode.List, service.CurrentView);
        Assert.False(service.Current.FoldersFirst);

        Assert.Null(service.SetFoldersFirst(true));
        Assert.Empty(Directory.EnumerateFiles(_directory));
    }

    [Fact]
    public async Task ConcurrentReadsAndReplacementsSeeOnlyCompletePreferences()
    {
        var first = new FolderPreferences(FolderSortOrder.DateAdded);
        var second = new FolderPreferences(FolderSortOrder.DateModified, FolderViewMode.List);
        var expected = new[] { first, second };
        _store.Write(_folder, first);
        using var start = new Barrier(2);
        var reader = Task.Run(() =>
        {
            start.SignalAndWait();
            for (var i = 0; i < 160; i++)
                Assert.Contains(_store.Read(_folder), expected);
        });
        var writer = Task.Run(() =>
        {
            start.SignalAndWait();
            for (var i = 0; i < 40; i++)
                _store.Write(_folder, expected[i % 2]);
        });

        await Task.WhenAll(reader, writer);
        Assert.Equal(second, _store.Read(_folder));
        Assert.Single(Directory.EnumerateFiles(_directory));
    }

    [Fact]
    public void CaseTrailingSeparatorAndDotSegmentsShareTheSameFile()
    {
        var alias = Path.Combine(_folder.ToLowerInvariant(), "nested", "..") + Path.DirectorySeparatorChar;
        var first = new FolderPreferences(FolderSortOrder.DateAdded);
        var second = new FolderPreferences(FolderSortOrder.DateModified, FolderViewMode.List);

        _store.Write(_folder, first);
        Assert.Equal(first, _store.Read(alias));
        _store.Write(alias, second);
        Assert.Equal(second, _store.Read(_folder));
        Assert.Single(Directory.EnumerateFiles(_directory));
    }

    [Fact]
    public void WindowsRootAliasesCanBeLookedUpWithoutAccessingTheDriveOrShare()
    {
        var drive = new FolderPreferences(FolderSortOrder.DateAdded);
        var share = new FolderPreferences(FolderSortOrder.DateModified);

        _store.Write(@"Q:\", drive);
        _store.Write(@"\\FileServer\Shared", share);

        Assert.Equal(drive, _store.Read("q:/"));
        Assert.Equal(share, _store.Read(@"\\fileserver\shared\"));
        Assert.Equal(2, Directory.EnumerateFiles(_directory).Count());
    }

    [Fact]
    public void ResetDeletesOnlyThatFoldersFile()
    {
        var nested = Path.Combine(_folder, "Archive");
        var childSettings = new FolderPreferences(FolderSortOrder.Name, FolderViewMode.List);
        _store.Write(_folder, new FolderPreferences(FolderSortOrder.DateAdded));
        _store.Write(nested, childSettings);

        _store.Write(_folder, new FolderPreferences());

        Assert.Equal(new FolderPreferences(), _store.Read(_folder));
        Assert.Equal(childSettings, _store.Read(nested));
        Assert.Single(Directory.EnumerateFileSystemEntries(_directory));
    }

    [Theory]
    [InlineData("{")]
    [InlineData("""{"sort":"unknown","view":"list"}""")]
    [InlineData("""{"sort":"dateAdded","view":"unknown"}""")]
    public void InvalidDocumentDoesNotAffectOtherFolders(string json)
    {
        _store.Write(_folder, new FolderPreferences(FolderSortOrder.DateModified));
        var path = Assert.Single(Directory.EnumerateFiles(_directory));
        File.WriteAllText(path, json);

        Assert.Throws<SettingsStoreException>(() => _store.Read(_folder));
        Assert.Equal(json, File.ReadAllText(path));
        Assert.Equal(new FolderPreferences(), _store.Read(Path.Combine(_folder, "Archive")));
    }

    [Fact]
    public void FailedReplacementPreservesTheDestinationAndCleansUpTemporaryFiles()
    {
        _store.Write(_folder, new FolderPreferences(FolderSortOrder.DateAdded));
        var path = Assert.Single(Directory.EnumerateFiles(_directory));
        File.Delete(path);
        Directory.CreateDirectory(path);
        var existing = Path.Combine(path, "keep.txt");
        File.WriteAllText(existing, "keep");

        Assert.Throws<SettingsStoreException>(() =>
            _store.Write(_folder, new FolderPreferences(FolderSortOrder.DateModified)));
        Assert.Equal("keep", File.ReadAllText(existing));
        Assert.Equal(new[] { path }, Directory.EnumerateFileSystemEntries(_directory));
    }

    public void Dispose() => Directory.Delete(_root, recursive: true);
}
