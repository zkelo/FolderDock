using System;
using FolderDock.Core;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Automation;
using Microsoft.UI.Xaml.Controls;

namespace FolderDock;

public sealed partial class PopupWindow
{
    // These Segoe Fluent Icons match the initial glyphs in PopupWindow.xaml.
    private const string GridModeGlyph = "\uE8FD"; // ViewAll (grid)
    private const string ListModeGlyph = "\uE80A"; // ViewList (list)
    private const int InlineSearchWidth = 160;
    private const int InlineSearchGap = 8;

    private void InitializeHeaderLabels()
    {
        SetHeaderButtonLabel(BackButton, "Tooltip_Back");
        SetHeaderButtonLabel(ViewToggle, "Tooltip_ViewToggle");
        SetHeaderButtonLabel(SortButton, "Tooltip_SortBy");
        SetHeaderButtonLabel(OpenExplorerButton, "Tooltip_OpenInExplorer");
        SetHeaderButtonLabel(CloseButton, "Tooltip_ClosePopup");
        var searchLabel = Loc.Get("Search_Placeholder");
        SearchBox.PlaceholderText = searchLabel;
        AutomationProperties.SetName(SearchBox, searchLabel);
        RenderPinState();
    }

    private void RenderPinState()
    {
        PinToggle.IsChecked = _session.IsPinned;
        SetHeaderButtonLabel(PinToggle, _session.IsPinned ? "Tooltip_UnpinPopup" : "Tooltip_PinPopup");
    }

    private static void SetHeaderButtonLabel(Control button, string resourceKey)
    {
        var label = Loc.Get(resourceKey);
        ToolTipService.SetToolTip(button, label);
        AutomationProperties.SetName(button, label);
    }

    private void ResizeToFit()
    {
        // Use the same results height for every nonempty query.
        var count = _contents?.Entries.Length ?? 0;
        var (width, _) = PopupLayout.Measure(count, IsGridView);
        var searchMode = _navigation.HasSearchQuery;
        _chrome.FitToTaskbar(width, availableWidth =>
        {
            var inlineSearch = PlaceSearchInHeader(availableWidth);
            var (_, height) = PopupLayout.Measure(searchMode ? FolderSearch.MaxResults : count,
                IsGridView, separateSearchRow: !inlineSearch);
            if (searchMode) height += 40; // Room for incomplete search and result limit messages.
            AddBuildLabelHeight(availableWidth, ref height);
            return height;
        });
    }

    private bool PlaceSearchInHeader(int width)
    {
        // Measure the full title even when the Grid clips it. Basing the decision on
        // the window width prevents layout loops when the search box changes rows.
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
        StartContentsLoad(preserveView: true, reorder: true);
    }

    private void OnToggleView(object sender, RoutedEventArgs e)
    {
        if (_navigation.CurrentFolder is null) return;
        ResetDragGestures();
        ChangePresentation(() =>
        {
            SettingsDiagnostics.Report(_preferences.ToggleView());
            RenderFolderView();
            ResizeToFit();
        }, returnFocus: true);
    }

    private void RenderFolderView()
    {
        ItemsGrid.Visibility = IsGridView ? Visibility.Visible : Visibility.Collapsed;
        ItemsList.Visibility = IsGridView ? Visibility.Collapsed : Visibility.Visible;
        BindActiveView();
        _thumbnails.ViewChanged();
        ViewToggleIcon.Glyph = IsGridView ? GridModeGlyph : ListModeGlyph;
    }

    private void OnTogglePin(object sender, RoutedEventArgs e)
    {
        _session.TogglePin();
        RenderPinState();
    }
}
