using System;
using System.Collections.Generic;
using System.Threading;
using System.Threading.Tasks;

namespace FolderDock;

/// Keeps only the current viewport and one page on each side. All updates and
/// continuations run on the UI thread, including after a cancelled Shell read.
internal sealed class ThumbnailWindow<TItem, TImage>(
    Func<TItem, CancellationToken, Task<TImage?>> read,
    Action<TItem, TImage?> display) where TItem : class where TImage : class
{
    private const int MaxReaders = 3;
    private readonly Queue<Request> _pending = new();
    private Dictionary<TItem, Request> _window = new(ReferenceEqualityComparer.Instance);
    private Dictionary<TItem, Request> _previous = new(ReferenceEqualityComparer.Instance);
    private int _readers;

    public void Update(IReadOnlyList<TItem> items, int first, int last, bool refresh, int preferredIndex = -1)
    {
        _pending.Clear();
        // Reuse both dictionaries as each scroll moves overlapping requests into the next window.
        (_previous, _window) = (_window, _previous);
        foreach (var index in PrioritizedIndices(items.Count, first, last, preferredIndex))
        {
            var item = items[index];
            _previous.Remove(item, out var request);
            if (refresh)
            {
                // Keep the old image on screen until its replacement arrives.
                request?.Reading?.Cancel();
                request = null;
            }
            request ??= new Request(item);
            _window.Add(item, request);
            if (!request.Started) _pending.Enqueue(request);
        }

        foreach (var stale in _previous.Values)
        {
            stale.Reading?.Cancel();
            display(stale.Item, null);
        }
        _previous.Clear();
        while (_readers < MaxReaders && _pending.Count > 0)
            _ = DrainAsync();
    }

    public void Clear() => Update(Array.Empty<TItem>(), 0, -1, refresh: false);

    private static IEnumerable<int> PrioritizedIndices(int count, int first, int last, int preferredIndex)
    {
        if (preferredIndex >= first && preferredIndex <= last) yield return preferredIndex;
        for (var index = first; index <= last; index++)
            if (index != preferredIndex) yield return index;

        var page = last - first + 1;
        for (var distance = 1; distance <= page; distance++)
        {
            if (distance < count - last) yield return last + distance;
            if (first >= distance) yield return first - distance;
        }
    }

    private async Task DrainAsync()
    {
        _readers++;
        try
        {
            while (_pending.TryDequeue(out var request))
            {
                using var cancellation = new CancellationTokenSource();
                request.Started = true;
                request.Reading = cancellation;
                try
                {
                    var image = await read(request.Item, cancellation.Token);
                    if (!cancellation.IsCancellationRequested) display(request.Item, image);
                }
                catch (OperationCanceledException) when (cancellation.IsCancellationRequested) { }
                finally
                {
                    request.Reading = null;
                }
            }
        }
        finally
        {
            _readers--;
        }
    }

    private sealed class Request(TItem item)
    {
        public TItem Item { get; } = item;
        public bool Started { get; set; }
        public CancellationTokenSource? Reading { get; set; }
    }
}
