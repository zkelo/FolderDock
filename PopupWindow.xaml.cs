using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Threading.Tasks;
using FolderDock.Core;
using Microsoft.UI.Input;
using Microsoft.UI.Dispatching;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Automation;
using Microsoft.UI.Xaml.Controls;
using Microsoft.UI.Xaml.Input;
using Microsoft.UI.Xaml.Media;

namespace FolderDock;

public sealed partial class PopupWindow : Window
{
    /// Дебаунс повторного клика по значку: light-dismiss прячет попап ДО того,
    /// как придёт перенаправленная активация, иначе toggle мгновенно переоткрывает.
    private static readonly TimeSpan ToggleDebounceInterval = TimeSpan.FromMilliseconds(600);

    // Segoe Fluent Icons; дублируют стартовые Glyph в PopupWindow.xaml
    private const string GridModeGlyph = "\uE8FD"; // ViewAll (сетка)
    private const string ListModeGlyph = "\uE80A"; // ViewList (список)
    private const int InlineSearchWidth = 160;
    private const int InlineSearchGap = 8;

    private readonly PopupChrome _chrome;
    private readonly PopupSession _session = new();
    private readonly ThumbnailLoader _thumbnails = new();
    private readonly FolderLoadSession _folderLoads;
    private readonly FolderSearchSession _folderSearch;
    private readonly FolderPreferencesService _preferences;
    private readonly IFileDragDrop _fileDragDrop;
    private readonly FileDragSource _gridDragSource;
    private readonly FileDragSource _listDragSource;
    private readonly FolderItemSelection _selection = new();
    private readonly MarqueeSelection _marquee;
    private readonly FolderRefreshController _folderRefresh;
    private int _popupGeneration;
    private bool _dragInProgress;
    private IReadOnlyList<FolderEntry> _displayedEntries = Array.Empty<FolderEntry>();
    private readonly FolderNavigation _navigation = new();
    // Null means the current folder snapshot has not reached the UI yet.
    private FolderContents? _contents;
    private int _thumbnailRequestVersion;
    private bool _refreshThumbnails;

    private bool IsGridView => _preferences.Current.View == FolderViewMode.Grid;
    private bool _isActive;
    private bool _shellMenuOpen;
    private string? _lastDismissedFolder;
    private DateTime _lastDismissedAt;
    private DateTime _shownAt;

    internal PopupWindow(FolderLoadSession folderLoads, FolderSearchSession folderSearch,
        IFileDragDrop fileDragDrop, IFolderChangeSource folderChanges, FolderPreferencesService preferences,
        PreviewIntegration preview)
    {
        ArgumentNullException.ThrowIfNull(folderLoads);
        ArgumentNullException.ThrowIfNull(folderSearch);
        ArgumentNullException.ThrowIfNull(fileDragDrop);
        ArgumentNullException.ThrowIfNull(folderChanges);
        ArgumentNullException.ThrowIfNull(preferences);
        _preview = preview ?? throw new ArgumentNullException(nameof(preview));
        _preferences = preferences;
        _fileDragDrop = fileDragDrop;
        _folderLoads = folderLoads;
        _folderSearch = folderSearch;
        InitializeComponent();
        // SystemBackdrop сам следует теме, фокусу и настройкам доступности
        // Windows, оставляя видимым живой размытый фон за окном.
        SystemBackdrop = new DesktopAcrylicBackdrop();
        _chrome = new PopupChrome(this);
        _previewFocus = new PopupPreviewFocus(_chrome, DispatcherQueue, _preview,
            () => RequestDismiss(PopupDismissalReason.Deactivated));
        Root.PreviewKeyDown += OnFolderNavigationKeyDown;
        Root.PreviewKeyUp += (_, _) => _selectionFollowsFocus = false;
        Root.AddHandler(UIElement.PointerWheelChangedEvent,
            new PointerEventHandler((_, _) => _presentationVersion++), true);
        Root.AddHandler(UIElement.PointerPressedEvent, new PointerEventHandler(OnFolderPointerPressed), true);
        _gridDragSource = new FileDragSource(ItemsGrid, _chrome.Hwnd, DragEntry);
        _listDragSource = new FileDragSource(ItemsList, _chrome.Hwnd, DragEntry);
        _marquee = new MarqueeSelection(ItemsHost, () => IsGridView ? ItemsGrid : ItemsList,
            SelectionRectangle, _selection, _chrome.Hwnd);
        _folderRefresh = new FolderRefreshController(DispatcherQueue, folderChanges,
            RefreshContents, () => _chrome.IsVisible && !_dragInProgress && !_marquee.IsTracking);
        Closed += OnClosed;
        InitializeHeaderLabels();
        Activated += OnActivationChanged;
    }

    private void OnFolderPointerPressed(object sender, PointerRoutedEventArgs args)
    {
        _presentationVersion++;
        _selectionFollowsFocus = false;
        _previewFocus.Reset("folder pointer press");
        if (IsPointerWithin(args, PinToggle) || IsPointerWithin(args, ViewToggle) || IsPointerWithin(args, SortButton))
        {
            // Display controls keep the active item and the start of its selection range.
            if (FocusedFolderEntry() is null) Root.Focus(FocusState.Pointer);
            return;
        }

        ResetKeyboardSelection();
        if (IsPointerWithin(args, SearchBox)) RememberSearchCursor();
        else if (SearchBox.FocusState != FocusState.Unfocused) Root.Focus(FocusState.Pointer);
    }

    private static bool IsPointerWithin(PointerRoutedEventArgs args, UIElement target)
    {
        for (var element = args.OriginalSource as DependencyObject; element is not null;
             element = VisualTreeHelper.GetParent(element))
        {
            if (element == target) return true;
        }
        return false;
    }

    /// Prepare control templates while resident in the background. This never
    /// shows or activates the window and does not touch any user folder.
    public void PrepareForFirstShow()
    {
        if (_chrome.IsVisible) return;
        var (width, height) = PopupLayout.Measure(0, IsGridView, separateSearchRow: true);
        var size = new Windows.Foundation.Size(width, height);
        Root.Measure(size);
        Root.Arrange(new Windows.Foundation.Rect(0, 0, width, height));
        Root.UpdateLayout();
    }

    private void InitializeHeaderLabels()
    {
        // Тултипы из ресурсов: x:Uid не умеет attached-свойства с обычным Text
        ToolTipService.SetToolTip(BackButton, Loc.Get("Tooltip_Back"));
        ToolTipService.SetToolTip(ViewToggle, Loc.Get("Tooltip_ViewToggle"));
        var sortLabel = Loc.Get("Tooltip_SortBy");
        ToolTipService.SetToolTip(SortButton, sortLabel);
        AutomationProperties.SetName(SortButton, sortLabel);
        ToolTipService.SetToolTip(OpenExplorerButton, Loc.Get("Tooltip_OpenInExplorer"));
        var closeLabel = Loc.Get("Tooltip_ClosePopup");
        ToolTipService.SetToolTip(CloseButton, closeLabel);
        AutomationProperties.SetName(CloseButton, closeLabel);
        var searchLabel = Loc.Get("Search_Placeholder");
        SearchBox.PlaceholderText = searchLabel;
        AutomationProperties.SetName(SearchBox, searchLabel);
        RenderPinState();
    }

    private void RenderPinState()
    {
        PinToggle.IsChecked = _session.IsPinned;
        var label = Loc.Get(_session.IsPinned ? "Tooltip_UnpinPopup" : "Tooltip_PinPopup");
        ToolTipService.SetToolTip(PinToggle, label);
        AutomationProperties.SetName(PinToggle, label);
    }

    public bool IsOpenFor(string folder) =>
        _chrome.IsVisible && PathsEqual(_navigation.RootFolder, folder);

    public bool WasJustDismissed(string folder) =>
        PathsEqual(_lastDismissedFolder, folder) &&
        DateTime.UtcNow - _lastDismissedAt < ToggleDebounceInterval;

    public void ShowForFolder(string folder)
    {
        _popupGeneration++;
        ResetPreview();
        if (PopupDiagnostics.IsEnabled)
            _chrome.LogState("ShowForFolder start", $"generation={_popupGeneration}");
        ResetDragGestures();
        _session.Begin();
        RenderPinState();
        var rootFolder = Path.GetFullPath(folder);
        _navigation.Begin(rootFolder);
        // Идентичность окна на панели задач — закреплённая (корневая) папка
        WindowAumid.Apply(_chrome.Hwnd, FolderAumid.For(rootFolder));
        // Привязка к точке клика по значку панели задач: последующие Reload
        // (навигация по папкам) не должны двигать окно за курсором
        _chrome.AnchorToCursor();
        SetTitle(rootFolder);
        ResetSearch();
        PrepareContentsLoad(rootFolder);
        ShowPopup();
        UpdateFolderMonitor();
        StartContentsLoad();
        if (PopupDiagnostics.IsEnabled)
            _chrome.LogState("ShowForFolder end", $"generation={_popupGeneration}");
    }

    public void Dismiss() => RequestDismiss(PopupDismissalReason.Explicit);

    private void RequestDismiss(PopupDismissalReason reason)
    {
        var context = new PopupDismissalContext(
            IsActive: _isActive,
            IsVisible: _chrome.IsVisible,
            IsShellMenuOpen: _shellMenuOpen,
            TimeSinceShown: DateTime.UtcNow - _shownAt,
            IsDragInProgress: _dragInProgress);

        var shouldDismiss = _session.ShouldDismiss(reason, context);
        if (PopupDiagnostics.IsEnabled)
            _chrome.LogState("RequestDismiss", $"generation={_popupGeneration} reason={reason} " +
                $"allowed={shouldDismiss} elapsedMs={context.TimeSinceShown.TotalMilliseconds:F0}");
        if (shouldDismiss)
            HidePopup(reason);
    }

    private void HidePopup(PopupDismissalReason reason)
    {
        if (PopupDiagnostics.IsEnabled)
            _chrome.LogState("HidePopup", $"generation={_popupGeneration} reason={reason}");
        _popupGeneration++;
        ResetPreview();
        ResetDragGestures();
        _folderRefresh.Stop();
        if (_chrome.IsVisible)
        {
            // Для toggle-дебаунса запоминаем КОРНЕВУЮ папку: повторный клик
            // по значку приходит с ней, даже если внутри попапа ушли вглубь
            _lastDismissedFolder = _navigation.RootFolder;
            _lastDismissedAt = DateTime.UtcNow;
        }
        CancelSearch();
        _folderLoads.Cancel();
        CancelThumbnails();
        _chrome.Hide();
        _chrome.LogState("AppWindow.Hide returned");
    }

    private static bool PathsEqual(string? left, string right) =>
        left is not null &&
        string.Equals(left, Path.GetFullPath(right), StringComparison.OrdinalIgnoreCase);

    private void SetTitle(string folder)
    {
        var name = Path.GetFileName(folder.TrimEnd(Path.DirectorySeparatorChar));
        TitleText.Text = string.IsNullOrEmpty(name) ? folder : name;
    }

    private void Reload()
    {
        if (_navigation.CurrentFolder is not { } folder || !_chrome.IsVisible) return;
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
        // Change the query first so TextChanged does not start a duplicate search.
        ResetKeyboardSelection();
        _navigation.ClearSearch();
        SearchBox.Text = string.Empty;
    }

    private void ReloadAfterNavigation()
    {
        Root.Focus(FocusState.Programmatic);
        ResetSearch();
        Reload();
    }

    private void PrepareContentsLoad(string folder)
    {
        SettingsDiagnostics.Report(_preferences.Open(folder));
        RenderSortMenu();
        RenderFolderView();
        _folderLoads.Cancel();
        CancelSearch();
        _contents = null;
        ReplaceEntries(Array.Empty<FolderEntry>());
        SearchStatus.Visibility = Visibility.Collapsed;
        ShowLoadingStatus();
        BackButton.Visibility = _navigation.CanNavigateBack
            ? Visibility.Visible
            : Visibility.Collapsed;
        ResizeToFit();
    }

    private void ShowPopup()
    {
        _shownAt = DateTime.UtcNow;
        _chrome.Show();
        Activate();
        _chrome.LogState("Window.Activate returned");
        // Keep keyboard shortcuts active without putting a caret in the search box.
        var focused = Root.Focus(FocusState.Programmatic);
        if (PopupDiagnostics.IsEnabled)
            _chrome.LogState("Root.Focus returned", $"success={focused}");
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
        // TextChanged может прийти при InitializeComponent, до готовности окна.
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
        CancelSearch();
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

    private void CancelSearch() => _folderSearch.Cancel();

    private async Task SearchRecursivelyAsync(string folder, string query, bool preserveView)
    {
        var preferences = _preferences.Current;
        var completion = await _folderSearch.SearchAsync(folder, query, preferences.Sort, preferences.FoldersFirst);
        if (completion is null || !_folderSearch.IsCurrent(completion)
            || !PathsEqual(_navigation.CurrentFolder, folder)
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
        var entries = ReuseDisplayedEntries(matches);
        if (ReferenceEquals(entries, _displayedEntries)) CancelThumbnails();
        else if (preserveView && _displayedEntries.Count > 0)
            ChangePresentation(() => ReplaceEntries(entries), returnFocus: false);
        else ReplaceEntries(entries);
        _refreshThumbnails = preserveView;
        if (matches.Count > 0)
            CompositionTarget.Rendering += OnContentsRendering;
    }

    private IReadOnlyList<FolderEntry> ReuseDisplayedEntries(IReadOnlyList<FolderEntry> matches)
    {
        if (_displayedEntries.Count == 0 || matches.Count == 0) return matches;

        var previousByPath = _displayedEntries.ToDictionary(entry => entry.FullPath, StringComparer.Ordinal);
        var entries = new FolderEntry[matches.Count];
        var unchanged = matches.Count == _displayedEntries.Count;
        for (var index = 0; index < matches.Count; index++)
        {
            var entry = matches[index];
            if (previousByPath.TryGetValue(entry.FullPath, out var previous) &&
                previous.Name == entry.Name && previous.IsDirectory == entry.IsDirectory &&
                previous.RelativePath == entry.RelativePath)
                entry = previous;
            entries[index] = entry;
            unchanged &= index < _displayedEntries.Count && ReferenceEquals(entry, _displayedEntries[index]);
        }

        // The listing has no content timestamps. Retain the bindings and current
        // icons, but a refresh still requests fresh thumbnails asynchronously.
        return unchanged ? _displayedEntries : entries;
    }

    private void ReplaceEntries(IReadOnlyList<FolderEntry> entries)
    {
        ResetDragGestures();
        CancelThumbnails();
        _selection.KeepDisplayed(entries);
        _displayedEntries = entries;
        // One replacement per host instead of notifying both hosts for each item.
        ItemsGrid.ItemsSource = entries;
        ItemsList.ItemsSource = entries;
    }

    private void CancelThumbnails()
    {
        _thumbnailRequestVersion++;
        _refreshThumbnails = false;
        CompositionTarget.Rendering -= OnContentsRendering;
        _thumbnails.CancelPending();
    }

    private void OnContentsRendering(object? sender, object args)
    {
        CompositionTarget.Rendering -= OnContentsRendering;
        var version = _thumbnailRequestVersion;
        var refreshThumbnails = _refreshThumbnails;
        // Let this frame render the names before initializing Windows thumbnail
        // services. A dismissed/replaced folder must not start queued work.
        DispatcherQueue.TryEnqueue(DispatcherQueuePriority.Low, () =>
        {
            if (version != _thumbnailRequestVersion || !_chrome.IsVisible) return;
            _ = _thumbnails.LoadAsync(refreshThumbnails ? _displayedEntries :
                _displayedEntries.Where(entry => entry.Thumbnail is null).ToArray());
        });
    }

    private void ResizeToFit()
    {
        // Все непустые запросы используют одинаковую высоту для результатов.
        var count = Math.Min(_contents?.Entries.Count ?? 0, FolderSearch.MaxResults);
        var (width, _) = PopupLayout.Measure(count, IsGridView);
        var searchMode = _navigation.HasSearchQuery;
        _chrome.FitToTaskbar(width, availableWidth =>
        {
            var inlineSearch = PlaceSearchInHeader(availableWidth);
            var (_, height) = PopupLayout.Measure(searchMode ? FolderSearch.MaxResults : count,
                IsGridView, separateSearchRow: !inlineSearch);
            return searchMode ? height + 40 : height; // сообщения о неполном поиске и лимите
        });
        ArrangePopupContents();
    }

    private void ArrangePopupContents()
    {
        // AppWindow updates the native size before XAML receives its resize notification.
        // Restore scroll positions only after the grid has its final number of columns.
        var client = _chrome.AppWindow.ClientSize;
        var scale = Root.XamlRoot?.RasterizationScale ?? 1;
        var size = new Windows.Foundation.Size(client.Width / scale, client.Height / scale);
        Root.Measure(size);
        Root.Arrange(new Windows.Foundation.Rect(0, 0, size.Width, size.Height));
        Root.UpdateLayout();
    }

    private bool PlaceSearchInHeader(int width)
    {
        // Измеряем полное название независимо от текущего обрезания в Grid.
        // Решение зависит от ширины окна, поэтому смена строки не создаёт цикл.
        var title = new TextBlock { Text = TitleText.Text, Style = TitleText.Style };
        var unconstrained = new Windows.Foundation.Size(double.PositiveInfinity, double.PositiveInfinity);
        title.Measure(unconstrained);
        BackButton.Measure(unconstrained);
        HeaderActions.Measure(unconstrained);
        var requiredWidth = title.DesiredSize.Width + BackButton.DesiredSize.Width
            + HeaderActions.DesiredSize.Width + InlineSearchWidth + InlineSearchGap
            + Header.Padding.Left + Header.Padding.Right
            + Root.BorderThickness.Left + Root.BorderThickness.Right;
        var inline = Math.Ceiling(requiredWidth) <= width;

        Grid.SetRow(SearchBox, inline ? 0 : 1);
        Grid.SetColumn(SearchBox, inline ? 2 : 0);
        Grid.SetColumnSpan(SearchBox, inline ? 1 : 4);
        SearchColumn.Width = new GridLength(inline ? InlineSearchWidth + InlineSearchGap : 0);
        SearchBox.Margin = inline
            ? new Thickness(InlineSearchGap, 0, 0, 0)
            : new Thickness(2, 6, 2, 2);
        SearchBox.PlaceholderText = Loc.Get(inline ? "Search_CompactPlaceholder" : "Search_Placeholder");
        return inline;
    }

    private void OnActivationChanged(object sender, WindowActivatedEventArgs e)
    {
        if (PopupDiagnostics.IsEnabled)
            _chrome.LogState("Window.Activated", $"generation={_popupGeneration} state={e.WindowActivationState}");
        _isActive = e.WindowActivationState != WindowActivationState.Deactivated;
        if (_isActive)
        {
            _previewFocus.ReturnToPopup();
            return;
        }

        _previewKeyPath = null;
        _marquee.Cancel();
        if (!_previewFocus.TryFollowViewer())
            RequestDismiss(PopupDismissalReason.Deactivated);
    }

    private async void OnItemClick(object sender, ItemClickEventArgs e)
    {
        var dragSource = sender is GridView ? _gridDragSource : _listDragSource;
        if (_dragInProgress || dragSource.SuppressClick) return;
        if (e.ClickedItem is FolderEntry entry)
        {
            _selection.Replace(Array.Empty<FolderEntry>());
            await OpenEntryAsync(entry);
        }
    }

    private async Task OpenEntryAsync(FolderEntry entry)
    {
        if (entry.IsDirectory)
        {
            _navigation.NavigateTo(entry.FullPath);
            TitleText.Text = entry.Name;
            ReloadAfterNavigation();
            return;
        }

        // Незакреплённый попап прячем до запуска чужого окна, чтобы
        // light-dismiss не зависел от порядка событий активации.
        RequestDismiss(PopupDismissalReason.ExternalLaunch);

        // Launcher с NeighboringFilesQuery — просмотрщик получает соседей
        // по папке (листание стрелками, как из Проводника); при неудаче
        // (exe, недоступная папка) — обычный ShellExecute
        if (!await Shell.OpenWithNeighborsAsync(entry.FullPath))
            Shell.Open(entry.FullPath);
    }

    private void OnNavigateBack(object sender, RoutedEventArgs e)
    {
        if (!_navigation.TryNavigateBack() || _navigation.CurrentFolder is not { } folder) return;
        SetTitle(folder);
        ReloadAfterNavigation();
    }

    private async Task DragEntry(UIElement source, PointerPoint pointer, string path)
    {
        if (_dragInProgress || !_chrome.IsVisible) return;
        var generation = _popupGeneration;
        _dragInProgress = true;
        // Pending reads must not replace the source control while WinUI owns
        // its pointer gesture and the destination is reading the Shell data.
        _folderLoads.Cancel();
        CancelSearch();
        CancelThumbnails();
        try
        {
            await _fileDragDrop.StartAsync(source, pointer, _selection.PathsFor(path, _displayedEntries));
        }
        catch (OperationCanceledException)
        {
            // Closing the source window may cancel the asynchronous operation.
        }
        catch (Exception ex) when (ex is System.Runtime.InteropServices.COMException
                                       or IOException or UnauthorizedAccessException
                                       or InvalidOperationException)
        {
            Debug.WriteLine($"FolderDock: file drag failed: {ex.Message}");
        }
        finally
        {
            _dragInProgress = false;
            if (generation == _popupGeneration && _chrome.IsVisible)
            {
                // Optimized moves may report no effect; deferred moves are also
                // observed by the folder monitor. The destination owns removal.
                RefreshContents();
                RequestDismiss(PopupDismissalReason.DragCompleted);
            }
        }
    }

    private void ResetDragGestures()
    {
        _marquee.Cancel();
        _gridDragSource.Reset();
        _listDragSource.Reset();
    }

    private void UpdateFolderMonitor()
    {
        if (_chrome.IsVisible && _navigation.CurrentFolder is { } folder)
            _folderRefresh.Watch(folder, _navigation.HasSearchQuery, _preferences.Current.Sort);
    }

    private void OnClosed(object sender, WindowEventArgs args)
    {
        _popupGeneration++;
        DismissPreviewError();
        _previewFocus.Dispose();
        _folderRefresh.Dispose();
        _marquee.Dispose();
        _gridDragSource.Dispose();
        _listDragSource.Dispose();
        _folderLoads.Cancel();
        CancelSearch();
        CancelThumbnails();
    }

    private static FolderEntry? EntryFrom(object sender) =>
        (sender as FrameworkElement)?.DataContext as FolderEntry;

    private void OnItemRightTapped(object sender, RightTappedRoutedEventArgs e)
    {
        e.Handled = true;
        if (EntryFrom(sender) is not { } entry) return;

        // TrackPopupMenuEx крутит модальный цикл на UI-потоке; флаг не даёт
        // light-dismiss спрятать попап, если Windows дёрнет Deactivated
        _shellMenuOpen = true;
        try
        {
            ShellContextMenu.Show(_chrome.Hwnd, _selection.PathsFor(entry.FullPath, _displayedEntries));
        }
        catch (Exception exception)
        {
            Trace.WriteLine($"FolderDock: item context menu failed: {exception}");
        }
        finally
        {
            _shellMenuOpen = false;
        }

        // Команда могла изменить папку (удаление, переименование, вставка);
        // InvokeCommand асинхронен на стороне шелла, но обновиться дёшево
        RefreshContents();
    }

    private void RenderSortMenu()
    {
        var order = _preferences.Current.Sort;
        SortByName.IsChecked = order == FolderSortOrder.Name;
        SortByDateAdded.IsChecked = order == FolderSortOrder.DateAdded;
        SortByDateModified.IsChecked = order == FolderSortOrder.DateModified;
        FoldersFirstMenuItem.IsChecked = _preferences.Current.FoldersFirst;
    }

    private void OnSortByName(object sender, RoutedEventArgs e) => SetSortOrder(FolderSortOrder.Name);

    private void OnSortByDateAdded(object sender, RoutedEventArgs e) => SetSortOrder(FolderSortOrder.DateAdded);

    private void OnSortByDateModified(object sender, RoutedEventArgs e) => SetSortOrder(FolderSortOrder.DateModified);

    private void SetSortOrder(FolderSortOrder order)
    {
        if (_navigation.CurrentFolder is null) return;
        var previous = _preferences.Current.Sort;
        SettingsDiagnostics.Report(_preferences.SetSort(order));
        if (previous != _preferences.Current.Sort) RefreshSortedContents();
    }

    private void OnToggleFoldersFirst(object sender, RoutedEventArgs e)
    {
        if (_navigation.CurrentFolder is null) return;
        SettingsDiagnostics.Report(_preferences.SetFoldersFirst(FoldersFirstMenuItem.IsChecked));
        RefreshSortedContents();
    }

    private void RefreshSortedContents()
    {
        _returnFocusAfterSort = RetainedItem() is not null;
        RefreshContents();
    }

    private void OnToggleView(object sender, RoutedEventArgs e)
    {
        if (_navigation.CurrentFolder is null) return;
        ResetDragGestures();
        ChangePresentation(() =>
        {
            SettingsDiagnostics.Report(_preferences.SetView(IsGridView ? FolderViewMode.List : FolderViewMode.Grid));
            RenderFolderView();
            ResizeToFit();
        }, returnFocus: true);
    }

    private void RenderFolderView()
    {
        ItemsGrid.Visibility = IsGridView ? Visibility.Visible : Visibility.Collapsed;
        ItemsList.Visibility = IsGridView ? Visibility.Collapsed : Visibility.Visible;
        ViewToggleIcon.Glyph = IsGridView ? GridModeGlyph : ListModeGlyph;
    }

    private void OnTogglePin(object sender, RoutedEventArgs e)
    {
        _session.TogglePin();
        RenderPinState();
    }

    private void OnClosePopup(object sender, RoutedEventArgs e) => Dismiss();

    private void OnDismissAccelerator(KeyboardAccelerator sender, KeyboardAcceleratorInvokedEventArgs args)
    {
        args.Handled = true;
        if (SortButton.Flyout.IsOpen)
        {
            SortButton.Flyout.Hide();
            return;
        }
        if (_dragInProgress || _marquee.Cancel()) return;
        if (SearchBox.Text.Length > 0)
        {
            SearchBox.Text = string.Empty;
            return;
        }
        Dismiss();
    }

    private void OnSearchAccelerator(KeyboardAccelerator sender, KeyboardAcceleratorInvokedEventArgs args)
    {
        args.Handled = true;
        SearchBox.Focus(FocusState.Programmatic);
        SearchBox.SelectAll();
        RememberSearchCursor();
    }

    private void OnOpenInExplorer(object sender, RoutedEventArgs e)
    {
        if (_navigation.CurrentFolder is null) return;
        Shell.OpenFolder(_navigation.CurrentFolder);
        RequestDismiss(PopupDismissalReason.ExternalLaunch);
    }
}
