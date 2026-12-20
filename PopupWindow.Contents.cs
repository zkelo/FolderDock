using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using FolderDock.Core;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;

namespace FolderDock;

public sealed partial class PopupWindow
{
    private readonly FolderLoadSession _folderLoads;
    private readonly FolderSearchSession _folderSearch;
    private FolderContents? _contents;
    private RecursiveSearchResult? _searchResult;
    private bool _readingFolder;

    private void ReloadAfterNavigation()
    {
        if (_navigation.CurrentFolder is not { } folder || !_chrome.IsVisible) return;
        Root.Focus(FocusState.Programmatic);
        ResetSearch();
        PrepareContentsLoad(folder);
        StartContentsLoad();
    }

    private void RefreshContents() => StartContentsLoad(preserveView: true);

    private void ResetSearch()
    {
        ResetKeyboardSelection();
        SearchBox.Text = string.Empty;
    }

    private void ReleaseContents()
    {
        _contents = null;
        _searchResult = null;
        _readingFolder = false;
        ReplaceEntries(FolderContents.Empty);
    }

    private void PrepareContentsLoad(string folder)
    {
        CancelContentsLoad();
        ReleaseContents();
        SettingsDiagnostics.Report(_preferences.Open(folder));
        RenderSortMenu();
        RenderFolderView();
        SearchStatus.Visibility = Visibility.Collapsed;
        ShowLoadingStatus("Folder_Loading");
        BackButton.Visibility = _navigation.CanNavigateBack
            ? Visibility.Visible
            : Visibility.Collapsed;
        ResizeToFit();
    }

    private void StartContentsLoad(bool preserveView = false, bool reorder = false)
    {
        if (_navigation.CurrentFolder is not { } folder || !_chrome.IsVisible) return;
        var canReorder = reorder && _folderRefresh.IsWatching;
        _folderRefresh.Watch(folder, _navigation.HasSearchQuery, () =>
        {
            if (!_chrome.IsVisible || _dragInProgress) return;
            var useSnapshot = canReorder && _folderRefresh.IsWatching;
            if (_navigation.HasSearchQuery)
                _ = SearchRecursivelyAsync(folder, _navigation.SearchQuery, preserveView, useSnapshot);
            else
                _ = ReadContentsAsync(folder, preserveView, useSnapshot);
        });
    }

    private async Task ReadContentsAsync(string folder, bool preserveView, bool reorder)
    {
        var previous = _contents ?? FolderContents.Empty;
        var reuse = reorder && CanReuseListing();
        var completion = await RequestListingAsync(folder, reuse ? previous.Snapshot : null);
        if (completion is null || !_folderLoads.IsCurrent(completion)) return;

        // Only immutable row data is accessed here. No UI objects or images are created on this worker.
        var contents = await Task.Run(() => FolderContents.FromSnapshot(completion.Snapshot, previous));
        if (!_folderLoads.IsCurrent(completion) || !_chrome.IsVisible) return;

        _readingFolder = false;
        _contents = contents;
        ShowFolder(contents, preserveView, refreshImages: preserveView && !reuse);
        if (previous.Entries.Length != contents.Entries.Length) ResizeToFit();
    }

    // Never cancel a filesystem refresh in favor of sorting an outdated snapshot.
    private bool CanReuseListing() => !_readingFolder && _contents is { Snapshot.Failed: false };

    private Task<FolderLoadCompletion?> RequestListingAsync(string folder, FolderSnapshot? cached)
    {
        _readingFolder = cached is null;
        var preferences = _preferences.Current;
        return cached is null
            ? _folderLoads.LoadAsync(folder, preferences.Sort, preferences.FoldersFirst)
            : _folderLoads.ReorderAsync(cached, preferences.Sort, preferences.FoldersFirst);
    }

    private void ShowFolder(FolderContents contents, bool preserveView, bool refreshImages)
    {
        ShowEntries(contents, preserveView, refreshImages);
        EmptyText.Text = Loc.Get(contents.Snapshot.Failed ? "Folder_AccessDenied" : "Folder_Empty");
        EmptyText.Visibility = contents.Entries.Length == 0 ? Visibility.Visible : Visibility.Collapsed;
    }

    private void ShowLoadingStatus(string message)
    {
        EmptyText.Text = Loc.Get(message);
        EmptyText.Visibility = Visibility.Visible;
    }

    private void OnSearchTextChanged(object sender, TextChangedEventArgs e)
    {
        if (_navigation.CurrentFolder is null) return;
        if (SearchBox.Text.Length > 0) RememberSearchCursor();
        var wasSearching = _navigation.HasSearchQuery;
        if (!_navigation.SetSearchQuery(SearchBox.Text)) return;
        RefreshQuery();
        if (wasSearching != _navigation.HasSearchQuery) ResizeToFit();
    }

    private void RefreshQuery()
    {
        ResetKeyboardSelection();
        CancelReads();
        _searchResult = null;
        SearchStatus.Visibility = Visibility.Collapsed;
        ReplaceEntries(FolderContents.Empty);

        // A recursive scan already visits the root. Reconcile its listing only when leaving search.
        var cached = _navigation.HasSearchQuery ? null : _contents;
        if (cached is not null)
            ShowFolder(cached, preserveView: false, refreshImages: false);
        else
            ShowLoadingStatus(_navigation.HasSearchQuery ? "Search_InProgress" : "Folder_Loading");

        StartContentsLoad(preserveView: cached is not null);
    }

    private void CancelReads()
    {
        _folderLoads.Cancel();
        _folderSearch.Cancel();
        _readingFolder = false;
    }

    private void CancelContentsLoad()
    {
        CancelReads();
        _thumbnails.Cancel();
    }

    private async Task SearchRecursivelyAsync(string folder, string query, bool preserveView, bool reorder)
    {
        var preferences = _preferences.Current;
        if (!reorder) _searchResult = null;
        var cached = _searchResult;
        var completion = cached is { Failed: false }
            ? await _folderSearch.ReorderAsync(cached, preferences.Sort, preferences.FoldersFirst)
            : await _folderSearch.SearchAsync(folder, query, preferences.Sort, preferences.FoldersFirst);
        if (completion is null || !_folderSearch.IsCurrent(completion)) return;

        var result = completion.Result;
        var previous = _displayed;
        var snapshot = new FolderSnapshot(result.Entries, result.Failed);
        var matches = await Task.Run(() => FolderContents.FromSnapshot(snapshot, previous, folder));
        if (!_folderSearch.IsCurrent(completion) || _navigation.CurrentFolder != folder
            || _navigation.SearchQuery != query || !_chrome.IsVisible) return;

        _searchResult = result;
        ShowEntries(matches, preserveView, refreshImages: preserveView && cached is null);
        ShowSearchStatus(result);
    }

    private void ShowSearchStatus(RecursiveSearchResult result)
    {
        EmptyText.Text = Loc.Get(result.Failed ? "Folder_AccessDenied" : "Search_NoResults");
        EmptyText.Visibility = result.Entries.Count == 0 ? Visibility.Visible : Visibility.Collapsed;

        var status = new List<string>();
        if (result.Incomplete || (result.Failed && result.Entries.Count > 0))
            status.Add(Loc.Get("Search_PartialResults"));
        if (result.LimitReached) status.Add(Loc.Get("Search_ResultLimit"));
        SearchStatus.Text = string.Join(" · ", status);
        SearchStatus.Visibility = status.Count > 0 ? Visibility.Visible : Visibility.Collapsed;
    }

    private void ShowEntries(FolderContents contents, bool preserveView, bool refreshImages)
    {
        if (ReferenceEquals(contents.Entries, _displayedEntries))
            _displayed = contents;
        else if (preserveView && _displayedEntries.Count > 0)
            ChangePresentation(() => ReplaceEntries(contents), returnFocus: false);
        else
            ReplaceEntries(contents);

        _thumbnails.Schedule(contents.Entries, refreshImages);
    }

    private void ReplaceEntries(FolderContents contents)
    {
        ResetDragGestures();
        if (contents.Entries.Length == 0) _thumbnails.Cancel();
        _selection.KeepDisplayed(contents);
        _displayed = contents;
        BindActiveView();
    }

    private void BindActiveView()
    {
        var inactive = IsGridView ? (ListViewBase)ItemsList : ItemsGrid;
        inactive.ItemsSource = null;
        ActiveItemView.ItemsSource = _displayed.Entries;
    }
}
