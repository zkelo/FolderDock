using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using FolderDock.Core;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;

namespace FolderDock;

public sealed partial class PopupWindow
{
    private readonly FolderLoadSession _folderLoads;
    private readonly FolderSearchSession _folderSearch;

    // Null means the current folder snapshot has not reached the UI yet.
    private FolderContents? _contents;

    private void ReloadAfterNavigation()
    {
        if (_navigation.CurrentFolder is not { } folder || !_chrome.IsVisible) return;
        Root.Focus(FocusState.Programmatic);
        ResetSearch();
        PrepareContentsLoad(folder);
        UpdateFolderMonitor();
        StartContentsLoad();
    }

    private void RefreshContents()
    {
        if (_navigation.CurrentFolder is null || !_chrome.IsVisible) return;
        UpdateFolderMonitor();
        // Keep the current folder visible while its replacement snapshot is
        // read. In particular, the watcher's registration check must not flash
        // an empty/loading view or temporarily shrink an already populated window.
        StartContentsLoad(preserveView: true);
    }

    private void ResetSearch()
    {
        // Navigation already cleared the query before TextChanged can run.
        ResetKeyboardSelection();
        SearchBox.Text = string.Empty;
    }

    private void PrepareContentsLoad(string folder)
    {
        SettingsDiagnostics.Report(_preferences.Open(folder));
        RenderSortMenu();
        RenderFolderView();
        CancelContentsLoad();
        _contents = null;
        ReplaceEntries(Array.Empty<FolderEntry>());
        SearchStatus.Visibility = Visibility.Collapsed;
        ShowLoadingStatus();
        BackButton.Visibility = _navigation.CanNavigateBack
            ? Visibility.Visible
            : Visibility.Collapsed;
        ResizeToFit();
    }

    private void StartContentsLoad(bool preserveView = false)
    {
        // Activation can dismiss a popup, so recheck visibility before reading.
        if (_navigation.CurrentFolder is null || !_chrome.IsVisible) return;
        _ = ReadContentsAsync(_navigation.CurrentFolder, preserveView);
        if (_navigation.HasSearchQuery) ApplySearch(preserveView);
    }

    private async Task ReadContentsAsync(string folder, bool preserveView)
    {
        var preferences = _preferences.Current;
        var completion = await _folderLoads.LoadAsync(folder, preferences.Sort, preferences.FoldersFirst);
        if (completion is null || !_folderLoads.IsCurrent(completion) || !_chrome.IsVisible)
            return;

        var snapshot = completion.Snapshot;
        var retain = preserveView && !_navigation.HasSearchQuery && snapshot.Entries.Count > FolderSearch.MaxResults;
        _contents = FolderContents.FromSnapshot(snapshot, retain ? RetainedDisplayPaths() : null);
        // Search owns the visible results until its query is cleared. Keep the
        // new folder snapshot ready without restarting or replacing that search.
        if (!_navigation.HasSearchQuery) ApplySearch(preserveView);
        ResizeToFit();
    }

    private void ShowLoadingStatus()
    {
        EmptyText.Text = Loc.Get("Folder_Loading");
        EmptyText.Visibility = Visibility.Visible;
    }

    private void OnSearchTextChanged(object sender, TextChangedEventArgs e)
    {
        // TextChanged can fire during InitializeComponent before the window is ready.
        if (_navigation.CurrentFolder is null) return;
        if (SearchBox.Text.Length > 0) RememberSearchCursor();
        var wasSearching = _navigation.HasSearchQuery;
        if (!_navigation.SetSearchQuery(SearchBox.Text)) return;
        ResetKeyboardSelection();
        _selection.Replace(Array.Empty<FolderEntry>());
        UpdateFolderMonitor();
        ApplySearch();
        if (wasSearching != _navigation.HasSearchQuery)
            ResizeToFit();
    }

    private void ApplySearch(bool preserveView = false)
    {
        _folderSearch.Cancel();
        if (!preserveView) SearchStatus.Visibility = Visibility.Collapsed;
        if (_navigation.HasSearchQuery && _navigation.CurrentFolder is not null)
        {
            if (!preserveView)
            {
                ReplaceEntries(Array.Empty<FolderEntry>());
                EmptyText.Text = Loc.Get("Search_InProgress");
                EmptyText.Visibility = Visibility.Visible;
            }
            _ = SearchRecursivelyAsync(_navigation.CurrentFolder, _navigation.SearchQuery, preserveView);
            return;
        }

        if (_contents is null)
        {
            if (!preserveView)
            {
                ReplaceEntries(Array.Empty<FolderEntry>());
                ShowLoadingStatus();
            }
            return;
        }

        var matches = _contents.Entries;
        ShowEntries(matches, preserveView);
        EmptyText.Text = Loc.Get(_contents.Failed ? "Folder_AccessDenied" : "Folder_Empty");
        EmptyText.Visibility = matches.Count == 0 ? Visibility.Visible : Visibility.Collapsed;
    }

    private void CancelContentsLoad()
    {
        _folderLoads.Cancel();
        _folderSearch.Cancel();
        _thumbnails.Cancel();
    }

    private async Task SearchRecursivelyAsync(string folder, string query, bool preserveView)
    {
        var preferences = _preferences.Current;
        var completion = await _folderSearch.SearchAsync(folder, query, preferences.Sort, preferences.FoldersFirst);
        if (completion is null || !_folderSearch.IsCurrent(completion)
            || _navigation.CurrentFolder != folder
            || _navigation.SearchQuery != query || !_chrome.IsVisible)
            return;

        ShowSearchResults(folder, completion.Result, preserveView);
    }

    private void ShowSearchResults(string folder, RecursiveSearchResult result, bool preserveView)
    {
        var matches = result.Entries.Select(entry => FolderEntry.FromSnapshot(entry, folder)).ToArray();
        ShowEntries(matches, preserveView);
        EmptyText.Text = Loc.Get(result.Failed ? "Folder_AccessDenied" : "Search_NoResults");
        EmptyText.Visibility = matches.Length == 0 ? Visibility.Visible : Visibility.Collapsed;

        var status = new List<string>();
        if (result.Incomplete || (result.Failed && matches.Length > 0))
            status.Add(Loc.Get("Search_PartialResults"));
        if (result.LimitReached) status.Add(Loc.Get("Search_ResultLimit"));
        SearchStatus.Text = string.Join(" · ", status);
        SearchStatus.Visibility = status.Count > 0 ? Visibility.Visible : Visibility.Collapsed;
    }

    private void ShowEntries(IReadOnlyList<FolderEntry> matches, bool preserveView)
    {
        var entries = FolderContents.ReuseEntries(_displayedEntries, matches);
        if (!ReferenceEquals(entries, _displayedEntries))
        {
            if (preserveView && _displayedEntries.Count > 0)
                ChangePresentation(() => ReplaceEntries(entries), returnFocus: false);
            else
                ReplaceEntries(entries);
        }

        // Even when paths are unchanged, a file's contents may have changed.
        _thumbnails.Schedule(entries, refresh: preserveView);
    }

    private void ReplaceEntries(IReadOnlyList<FolderEntry> entries)
    {
        ResetDragGestures();
        _thumbnails.Cancel();
        _selection.KeepDisplayed(entries);
        _displayedEntries = entries;
        // One replacement per host instead of notifying both hosts for each item.
        ItemsGrid.ItemsSource = entries;
        ItemsList.ItemsSource = entries;
    }

    private void UpdateFolderMonitor()
    {
        if (_chrome.IsVisible && _navigation.CurrentFolder is { } folder)
            _folderRefresh.Watch(folder, _navigation.HasSearchQuery, _preferences.Current.Sort);
    }
}
