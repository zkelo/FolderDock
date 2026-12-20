using System;
using System.Collections.Generic;
using System.Linq;
using Microsoft.UI.Dispatching;
using Microsoft.UI.Xaml.Media;

namespace FolderDock;

/// Defers icon work until WinUI has rendered the names of the current entries.
internal sealed class PopupThumbnails(DispatcherQueue queue, Func<bool> isVisible)
{
    private readonly ThumbnailLoader _loader = new();
    private EventHandler<object>? _afterLayout;
    private long _version;

    public void Schedule(IReadOnlyList<FolderEntry> entries, bool refresh)
    {
        Cancel();
        if (entries.Count == 0) return;

        var version = _version;
        _afterLayout = (_, _) =>
        {
            if (_version != version) return;
            Detach();
            queue.TryEnqueue(DispatcherQueuePriority.Low, () =>
            {
                if (_version != version || !isVisible()) return;
                var pending = refresh ? entries : entries.Where(entry => entry.Thumbnail is null).ToArray();
                _ = _loader.LoadAsync(pending);
            });
        };
        CompositionTarget.Rendering += _afterLayout;
    }

    public void Cancel()
    {
        // Detaching the frame handler alone cannot recall work already on the queue.
        _version++;
        Detach();
        _loader.CancelPending();
    }

    private void Detach()
    {
        if (_afterLayout is null) return;
        CompositionTarget.Rendering -= _afterLayout;
        _afterLayout = null;
    }
}
