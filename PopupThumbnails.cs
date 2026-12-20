using System;
using System.Collections.Generic;
using Microsoft.UI.Dispatching;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;
using Microsoft.UI.Xaml.Media;
using Microsoft.UI.Xaml.Media.Imaging;

namespace FolderDock;

/// Defers icon work until WinUI has rendered names in the active view.
internal sealed class PopupThumbnails(
    DispatcherQueue queue, Func<bool> isVisible, Func<ListViewBase> currentView)
{
    private readonly ThumbnailWindow<FolderEntry, BitmapSource> _images = new(
        ThumbnailLoader.TryGetThumbnailAsync, SetImage);
    private IReadOnlyList<FolderEntry> _entries = Array.Empty<FolderEntry>();
    private ListViewBase? _view;
    private ScrollViewer? _scroller;
    private (int First, int Last)? _visible;
    private bool _refresh;
    private bool _scheduled;
    private long _version;

    public void Schedule(IReadOnlyList<FolderEntry> entries, bool refresh)
    {
        if (entries.Count == 0)
        {
            Cancel();
            return;
        }

        _entries = entries;
        _refresh |= refresh;
        ViewChanged();
    }

    public void ViewChanged()
    {
        Detach();
        if (_entries.Count == 0) return;
        _view = currentView();
        _view.SizeChanged += OnSizeChanged;
        _view.ContainerContentChanging += OnContainerChanged;
        ScheduleFrame();
    }

    public void Cancel()
    {
        Detach();
        _entries = Array.Empty<FolderEntry>();
        _refresh = false;
        _images.Clear();
    }

    private void Detach()
    {
        // A dispatcher callback can outlive the frame that queued it.
        _version++;
        if (_scheduled) CompositionTarget.Rendering -= OnRendering;
        _scheduled = false;
        if (_view is not null)
        {
            _view.SizeChanged -= OnSizeChanged;
            _view.ContainerContentChanging -= OnContainerChanged;
            _view = null;
        }
        if (_scroller is not null)
        {
            _scroller.ViewChanged -= OnScrolled;
            _scroller = null;
        }
        _visible = null;
    }

    private void OnScrolled(object? sender, ScrollViewerViewChangedEventArgs args) => ScheduleFrame();

    private void OnSizeChanged(object sender, SizeChangedEventArgs args) => ScheduleFrame();

    private void OnContainerChanged(ListViewBase sender, ContainerContentChangingEventArgs args)
    {
        if (!args.InRecycleQueue) ScheduleFrame();
    }

    private void ScheduleFrame()
    {
        if (_scheduled || _view is null) return;
        _scheduled = true;
        CompositionTarget.Rendering += OnRendering;
    }

    private void OnRendering(object? sender, object args)
    {
        CompositionTarget.Rendering -= OnRendering;
        var version = _version;
        if (!queue.TryEnqueue(DispatcherQueuePriority.Normal, () =>
        {
            if (_version != version) return;
            _scheduled = false;
            if (isVisible() && _view is not null) UpdateViewport(_view);
        })) _scheduled = false;
    }

    private void UpdateViewport(ListViewBase view)
    {
        if (_scroller is null && FolderViewport.Scroller(view) is { } scroller)
        {
            _scroller = scroller;
            scroller.ViewChanged += OnScrolled;
        }

        var range = FolderViewport.VisibleRange(view.ItemsPanelRoot);
        if (_visible == range || range.First < 0 || range.Last < range.First || range.Last >= _entries.Count)
            return;

        _visible = range;
        _images.Update(_entries, range.First, range.Last, _refresh, PreferredIndex(range.First, range.Last));
        _refresh = false;
    }

    private int PreferredIndex(int first, int last)
    {
        var selected = -1;
        for (var index = first; index <= last; index++)
        {
            var entry = _entries[index];
            if (entry.HasKeyboardFocus) return index;
            if (selected < 0 && entry.IsSelected) selected = index;
        }
        return selected;
    }

    private static void SetImage(FolderEntry entry, BitmapSource? image)
    {
        if (!ReferenceEquals(entry.Thumbnail, image)) entry.Thumbnail = image;
    }
}
