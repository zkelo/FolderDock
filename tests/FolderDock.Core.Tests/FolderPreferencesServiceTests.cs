using FolderDock.Core;
using Xunit;

namespace FolderDock.Core.Tests;

public sealed class FolderPreferencesServiceTests
{
    [Fact]
    public void OpeningAndSelectingTheCurrentChoicesNeverWrites()
    {
        var store = new FakeStore();
        var service = new FolderPreferencesService(store, () => FolderViewMode.Grid);

        Assert.Null(service.Open("Downloads"));
        Assert.Null(service.SetSort(FolderSortOrder.Name));
        Assert.Null(service.SetView(FolderViewMode.Grid));
        Assert.Null(service.SetFoldersFirst(true));
        Assert.Equal(new FolderPreferences(), service.Current);
        Assert.Equal(1, store.Reads);
        Assert.Equal(0, store.Writes);
    }

    [Fact]
    public void ChangingTheDefaultOnlyAffectsFoldersWithoutAViewOverrideOnTheirNextOpen()
    {
        var store = new FakeStore();
        var defaultView = FolderViewMode.Grid;
        var service = new FolderPreferencesService(store, () => defaultView);
        service.Open("Downloads");
        service.SetView(FolderViewMode.List);
        service.Open("Photos");
        service.SetView(FolderViewMode.List);
        service.SetView(FolderViewMode.Grid);

        var child = Path.Combine("Photos", "Archive");
        service.Open(child);
        service.SetSort(FolderSortOrder.DateAdded);
        service.SetFoldersFirst(false);
        var writes = store.Writes;

        foreach (var next in new[] { FolderViewMode.List, FolderViewMode.Grid, FolderViewMode.List })
        {
            defaultView = next;
            service.Open("Downloads");
            Assert.Equal(FolderViewMode.List, service.CurrentView);
            service.Open("Photos");
            Assert.Equal(FolderViewMode.Grid, service.CurrentView);
            service.Open(child);
            Assert.Equal(next, service.CurrentView);
            Assert.Equal(FolderSortOrder.DateAdded, service.Current.Sort);
            Assert.False(service.Current.FoldersFirst);
        }

        Assert.Equal(writes, store.Writes);
    }

    [Fact]
    public void ChangingTheDefaultDoesNotSwitchAnOpenFolderOrPinItsViewWhenSorting()
    {
        var defaultView = FolderViewMode.List;
        var service = new FolderPreferencesService(new FakeStore(), () => defaultView);
        service.Open("Downloads");

        defaultView = FolderViewMode.Grid;
        service.SetSort(FolderSortOrder.DateModified);
        Assert.Equal(FolderViewMode.List, service.CurrentView);
        service.Open("Downloads");
        Assert.Equal(FolderViewMode.Grid, service.CurrentView);
    }

    [Fact]
    public void EditingPreferencesPreservesOtherChoicesAndFollowsTheSelectedFolder()
    {
        var store = new FakeStore();
        var service = new FolderPreferencesService(store, () => FolderViewMode.Grid);
        service.Open("Downloads");
        service.SetView(FolderViewMode.List);
        service.SetSort(FolderSortOrder.DateModified);
        service.SetFoldersFirst(false);
        service.Open("Documents");
        Assert.Equal(new FolderPreferences(), service.Current);
        service.SetSort(FolderSortOrder.DateAdded);

        var reopened = new FolderPreferencesService(store, () => FolderViewMode.Grid);
        reopened.Open("Downloads");
        Assert.Equal(new FolderPreferences(FolderSortOrder.DateModified, FolderViewMode.List, FoldersFirst: false),
            reopened.Current);
        reopened.SetSort(FolderSortOrder.Name);
        Assert.Equal(new FolderPreferences(FolderSortOrder.Name, FolderViewMode.List, FoldersFirst: false),
            store.Read("Downloads"));
        reopened.Open("Documents");
        Assert.Equal(new FolderPreferences(FolderSortOrder.DateAdded), reopened.Current);
        Assert.Equal(FolderViewMode.Grid, reopened.CurrentView);
    }

    [Fact]
    public void FailedWritesKeepTheChoiceOnReturnAndLaterChangesSaveBothPreferences()
    {
        var store = new FakeStore { WriteFailure = new("write denied") };
        var service = new FolderPreferencesService(store, () => FolderViewMode.Grid);
        service.Open("Downloads");
        Assert.Equal("write denied", service.SetView(FolderViewMode.List));

        service.Open("Documents");
        Assert.Equal(new FolderPreferences(), service.Current);
        service.Open("downloads" + Path.DirectorySeparatorChar);
        Assert.Equal(FolderViewMode.List, service.CurrentView);
        store.WriteFailure = null;
        Assert.Null(service.SetSort(FolderSortOrder.DateAdded));

        Assert.Equal(new FolderPreferences(FolderSortOrder.DateAdded, FolderViewMode.List), store.Read("Downloads"));
    }

    [Fact]
    public void RepeatingTheSameSortRetriesOnlyTheUnsavedFolder()
    {
        var store = new FakeStore { WriteFailure = new("write denied") };
        var service = new FolderPreferencesService(store, () => FolderViewMode.Grid);
        service.Open("Downloads");
        Assert.Equal("write denied", service.SetSort(FolderSortOrder.DateModified));

        service.Open("Documents");
        Assert.Null(service.SetSort(FolderSortOrder.Name));
        Assert.Equal(1, store.Writes);
        service.Open("Downloads");
        Assert.Equal("write denied", service.SetSort(FolderSortOrder.DateModified));

        store.WriteFailure = null;
        Assert.Null(service.SetSort(FolderSortOrder.DateModified));
        Assert.Equal(FolderSortOrder.DateModified, store.Read("Downloads").Sort);
        Assert.Null(service.SetSort(FolderSortOrder.DateModified));
        Assert.Equal(3, store.Writes);
    }

    [Fact]
    public void ReadFailureUsesDefaultsWithoutSavingOverTheUnreadableFolder()
    {
        var store = new FakeStore();
        var service = new FolderPreferencesService(store, () => FolderViewMode.List);
        service.Open("Downloads");
        service.SetView(FolderViewMode.Grid);
        store.ReadFailure = new("cannot read folder preferences");

        Assert.Equal("cannot read folder preferences", service.Open("Documents"));
        Assert.Equal(new FolderPreferences(), service.Current);
        Assert.Equal(FolderViewMode.List, service.CurrentView);
        Assert.Equal(1, store.Writes);
    }

    private sealed class FakeStore : IFolderPreferencesStore
    {
        private readonly Dictionary<string, FolderPreferences> _saved = new(StringComparer.OrdinalIgnoreCase);

        public SettingsStoreException? ReadFailure { get; set; }
        public SettingsStoreException? WriteFailure { get; set; }
        public int Reads { get; private set; }
        public int Writes { get; private set; }

        public FolderPreferences Read(string folder)
        {
            Reads++;
            if (ReadFailure is not null) throw ReadFailure;
            return _saved.GetValueOrDefault(folder) ?? new FolderPreferences();
        }

        public void Write(string folder, FolderPreferences preferences)
        {
            Writes++;
            if (WriteFailure is not null) throw WriteFailure;
            _saved[folder] = preferences;
        }
    }
}
