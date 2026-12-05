using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using FolderDock.Core;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;
using Microsoft.UI.Xaml.Media;

namespace FolderDock;

internal sealed class PopupFileStatuses(FileStatusService service, Func<ListViewBase> currentView)
{
    private static readonly TimeSpan RefreshInterval = TimeSpan.FromSeconds(4);
    private CancellationTokenSource? _session;
    private SemaphoreSlim? _changed;
    private CancellationTokenSource? _read;
    private ScrollViewer? _scroller;

    public void Open(string pinnedFolder)
    {
        Stop();
        _session = new CancellationTokenSource();
        _changed = new SemaphoreSlim(0, 1);
        _ = WatchAsync(pinnedFolder, _session, _changed);
    }

    public void ViewChanged()
    {
        _read?.Cancel();
        RequestRefresh();
    }

    public void RequestRefresh()
    {
        if (_changed is { CurrentCount: 0 } changed) changed.Release();
    }

    public void Stop()
    {
        var session = _session;
        _session = null;
        _changed = null;
        _read = null;
        ObserveScroller(null);
        session?.Cancel();
    }

    private async Task WatchAsync(string pinnedFolder, CancellationTokenSource session, SemaphoreSlim changed)
    {
        var token = session.Token;
        try
        {
            var scope = await service.OpenAsync(pinnedFolder, token);
            if (scope is null) return;
            while (!token.IsCancellationRequested)
            {
                var entries = VisibleEntries();
                if (entries.Count > 0) await UpdateAsync(scope, entries, token);
                await changed.WaitAsync(RefreshInterval, token);
            }
        }
        catch (OperationCanceledException) when (token.IsCancellationRequested) { }
        catch (Exception error)
        {
            Debug.WriteLine($"FolderDock: file status monitoring unavailable: {error}");
        }
        finally
        {
            if (ReferenceEquals(_session, session))
            {
                _session = null;
                _changed = null;
                ObserveScroller(null);
            }
            changed.Dispose();
            session.Dispose();
        }
    }

    private IReadOnlyList<FolderEntry> VisibleEntries()
    {
        var view = currentView();
        var panel = view.ItemsPanelRoot;
        ObserveScroller(panel);
        var (first, last) = panel switch
        {
            ItemsWrapGrid grid => (grid.FirstVisibleIndex, grid.LastVisibleIndex),
            ItemsStackPanel list => (list.FirstVisibleIndex, list.LastVisibleIndex),
            _ => (-1, -1)
        };
        if (first < 0 || last < first) return Array.Empty<FolderEntry>();
        var entries = new List<FolderEntry>();
        for (var index = first; index <= last && index < view.Items.Count; index++)
            if (view.ContainerFromIndex(index) is { } container && view.ItemFromContainer(container) is FolderEntry entry)
                entries.Add(entry);
        return entries;
    }

    private void ObserveScroller(DependencyObject? element)
    {
        while (element is not null and not ScrollViewer) element = VisualTreeHelper.GetParent(element);
        var scroller = element as ScrollViewer;
        if (ReferenceEquals(_scroller, scroller)) return;
        if (_scroller is not null) _scroller.ViewChanged -= OnScrolled;
        _scroller = scroller;
        if (_scroller is not null) _scroller.ViewChanged += OnScrolled;
    }

    private void OnScrolled(object? sender, ScrollViewerViewChangedEventArgs args)
    {
        if (!args.IsIntermediate) RequestRefresh();
    }

    private async Task UpdateAsync(FileStatusScope scope, IReadOnlyList<FolderEntry> entries, CancellationToken session)
    {
        using var read = CancellationTokenSource.CreateLinkedTokenSource(session);
        _read = read;
        try
        {
            var paths = entries.Select(entry => entry.FullPath).ToArray();
            var statuses = await scope.ReadAsync(paths, read.Token);
            if (read.IsCancellationRequested) return;
            foreach (var entry in entries)
                entry.UpdateStatus(statuses.TryGetValue(entry.FullPath, out var status) ? status : null);
        }
        catch (OperationCanceledException) when (read.IsCancellationRequested) { }
        catch (Exception error)
        {
            Debug.WriteLine($"FolderDock: could not read file statuses: {error}");
            if (!read.IsCancellationRequested)
                foreach (var entry in entries) entry.UpdateStatus(null);
        }
        finally
        {
            if (ReferenceEquals(_read, read)) _read = null;
        }
    }
}
