using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Threading.Tasks;
using FolderDock.Core;
using Microsoft.UI.Input;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;
using Microsoft.UI.Xaml.Input;
using Microsoft.UI.Xaml.Media;

namespace FolderDock;

public sealed partial class PopupWindow : Window
{
    private readonly PopupChrome _chrome;
    private readonly PopupSession _session = new();
    private readonly PopupActivation _activation = new(TimeProvider.System);
    private readonly PopupThumbnails _thumbnails;
    private long _shownAt;

    private readonly FolderPreferencesService _preferences;
    private readonly IFileDragDrop _fileDragDrop;
    private readonly FileDragSource _gridDragSource;
    private readonly FileDragSource _listDragSource;
    private readonly FolderItemSelection _selection = new();
    private readonly MarqueeSelection _marquee;
    private readonly FolderRefreshController _folderRefresh;
    private int _popupGeneration;
    private bool _dragInProgress;
    private FolderContents _displayed = FolderContents.Empty;
    private IReadOnlyList<FolderEntry> _displayedEntries => _displayed.Entries;
    private readonly FolderNavigation _navigation = new();

    private bool IsGridView => _preferences.CurrentView == FolderViewMode.Grid;
    private bool _isActive;
    private bool _shellMenuOpen;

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
        _headerNavigation = new PopupHeaderNavigation(BackButton, SearchBox, HeaderActions);
        // SystemBackdrop keeps the background blur live and follows the Windows theme,
        // window focus and accessibility settings.
        SystemBackdrop = new DesktopAcrylicBackdrop();
        _chrome = new PopupChrome(this);
        _thumbnails = new PopupThumbnails(DispatcherQueue, () => _chrome.IsVisible, () => ActiveItemView);
        _previewFocus = new PopupPreviewFocus(_chrome, DispatcherQueue, _preview,
            () => RequestDismiss(PopupDismissalReason.Deactivated));
        Root.PreviewKeyDown += OnFolderNavigationKeyDown;
        Root.AddHandler(UIElement.KeyDownEvent, new KeyEventHandler(OnFolderNavigationKeyProcessed), true);
        Root.PreviewKeyUp += (_, _) => _selectOnTabFocus = false;
        Root.AddHandler(UIElement.PointerWheelChangedEvent,
            new PointerEventHandler((_, _) => _presentationVersion++), true);
        Root.AddHandler(UIElement.PointerPressedEvent, new PointerEventHandler(OnFolderPointerPressed), true);
        var returnFocus = new PointerEventHandler(OnDisplayButtonReleased);
        PinToggle.AddHandler(UIElement.PointerReleasedEvent, returnFocus, true);
        ViewToggle.AddHandler(UIElement.PointerReleasedEvent, returnFocus, true);
        _gridDragSource = new FileDragSource(ItemsGrid, _chrome.Hwnd, DragEntry);
        _listDragSource = new FileDragSource(ItemsList, _chrome.Hwnd, DragEntry);
        _marquee = new MarqueeSelection(ItemsHost, () => ActiveItemView,
            SelectionRectangle, _selection, _chrome.Hwnd);
        _folderRefresh = new FolderRefreshController(DispatcherQueue, folderChanges,
            RefreshContents, () => _chrome.IsVisible && !_dragInProgress && !_marquee.IsTracking);
        Closed += OnClosed;
        InitializeHeaderLabels();
        InitializeBuildLabel();
        Activated += OnActivationChanged;
    }

    private void OnFolderPointerPressed(object sender, PointerRoutedEventArgs args)
    {
        _presentationVersion++;
        _selectOnTabFocus = false;
        _selectAfterNavigation = false;
        _previewFocus.Reset("folder pointer press");

        // WinUI cancels a pressed button if it loses focus before release.
        if (IsPointerWithin(args, PinToggle) || IsPointerWithin(args, ViewToggle) || IsPointerWithin(args, SortButton))
            return;

        ResetKeyboardSelection();
        if (IsPointerWithin(args, SearchBox)) RememberSearchPress(args);
        else if (SearchBox.FocusState != FocusState.Unfocused) Root.Focus(FocusState.Pointer);
    }

    private void OnDisplayButtonReleased(object sender, PointerRoutedEventArgs args)
    {
        // After a pin or view click, arrows should move through the folder again.
        if (FocusedFolderEntry() is null) Root.Focus(FocusState.Pointer);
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
        AddBuildLabelHeight(width, ref height);
        var size = new Windows.Foundation.Size(width, height);
        Root.Measure(size);
        Root.Arrange(new Windows.Foundation.Rect(0, 0, size.Width, size.Height));
        Root.UpdateLayout();
    }

    partial void InitializeBuildLabel();
    partial void AddBuildLabelHeight(int width, ref int height);

    internal void ToggleForFolder(string folder)
    {
        var visibleRoot = _chrome.IsVisible ? _navigation.RootFolder : null;
        switch (_activation.Resolve(folder, visibleRoot))
        {
            case PopupActivationAction.Dismiss:
                Dismiss();
                break;
            case PopupActivationAction.Show:
                ShowForFolder(folder);
                break;
            case PopupActivationAction.Ignore:
                break;
        }
    }

    private void ShowForFolder(string rootFolder)
    {
        _popupGeneration++;
        ResetShellMenu();
        ResetPreview();
        if (PopupDiagnostics.IsEnabled)
            _chrome.LogState("ShowForFolder start", $"generation={_popupGeneration}");
        ResetDragGestures();
        _session.Begin();
        RenderPinState();
        _navigation.Begin(rootFolder);
        // The pinned root folder identifies this window on the taskbar.
        WindowAumid.Apply(_chrome.Hwnd, FolderAumid.For(rootFolder));
        // Anchor the popup where the user clicked the taskbar icon. Reloading the
        // contents during navigation should not move the window with the pointer.
        _chrome.AnchorToCursor();
        SetTitle(rootFolder);
        ResetSearch();
        PrepareContentsLoad(rootFolder);
        ShowPopup();
        StartContentsLoad();
        if (PopupDiagnostics.IsEnabled)
            _chrome.LogState("ShowForFolder end", $"generation={_popupGeneration}");
    }

    private void Dismiss() => RequestDismiss(PopupDismissalReason.Explicit);

    private void RequestDismiss(PopupDismissalReason reason)
    {
        var context = new PopupDismissalContext(
            IsActive: _isActive,
            IsVisible: _chrome.IsVisible,
            IsShellMenuOpen: _shellMenuOpen,
            TimeSinceShown: Stopwatch.GetElapsedTime(_shownAt),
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
        CancelPresentationRestore();
        if (PopupDiagnostics.IsEnabled)
            _chrome.LogState("HidePopup", $"generation={_popupGeneration} reason={reason}");
        _popupGeneration++;
        ResetShellMenu();
        ResetPreview();
        ResetDragGestures();
        _folderRefresh.Stop();
        if (_chrome.IsVisible && _navigation.RootFolder is { } root)
            _activation.RecordDismissal(root);
        CancelContentsLoad();
        _chrome.Hide();
        ResetKeyboardSelection();
        ReleaseContents();
        _chrome.LogState("AppWindow.Hide returned");
    }

    private void SetTitle(string folder)
    {
        var name = Path.GetFileName(folder.TrimEnd(Path.DirectorySeparatorChar));
        TitleText.Text = string.IsNullOrEmpty(name) ? folder : name;
    }

    private void ShowPopup()
    {
        _shownAt = Stopwatch.GetTimestamp();
        _chrome.Show();
        Activate();
        _chrome.LogState("Window.Activate returned");
        // Keep keyboard shortcuts active without putting a caret in the search box.
        var focused = Root.Focus(FocusState.Programmatic);
        if (PopupDiagnostics.IsEnabled)
            _chrome.LogState("Root.Focus returned", $"success={focused}");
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

        // Hide an unpinned popup before opening another window so that dismissal
        // does not depend on the order of activation events.
        RequestDismiss(PopupDismissalReason.ExternalLaunch);

        // NeighboringFilesQuery lets the viewer navigate nearby files with the arrow
        // keys as in File Explorer. Fall back to ShellExecute for executables,
        // inaccessible folders and other cases the launcher cannot handle.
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
        CancelReads();
        try
        {
            await _fileDragDrop.StartAsync(source, pointer, _selection.PathsFor(path, _displayed));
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

    private void OnClosed(object sender, WindowEventArgs args)
    {
        CancelPresentationRestore();
        _popupGeneration++;
        ResetShellMenu();
        DismissPreviewError();
        _previewFocus.Dispose();
        _folderRefresh.Dispose();
        _marquee.Dispose();
        _gridDragSource.Dispose();
        _listDragSource.Dispose();
        CancelContentsLoad();
    }

    private static FolderEntry? EntryFrom(object sender) =>
        (sender as FrameworkElement)?.DataContext as FolderEntry;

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
