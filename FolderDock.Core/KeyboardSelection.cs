namespace FolderDock.Core;

/// Tracks the start of an Explorer-style selection range in display order.
public sealed class KeyboardSelection<T> where T : class
{
    private T? _anchor;

    public T? Current { get; private set; }

    public void Reset()
    {
        Current = null;
        _anchor = null;
    }

    public void RestoreFocus(T item)
    {
        Current = item;
        _anchor ??= item;
    }

    public IEnumerable<T> Move(IReadOnlyList<T> displayed, int index, IReadOnlyCollection<T> selected,
        bool extend, bool preserve, Func<T, int>? indexOf = null)
    {
        var current = displayed[index];
        Current = current;
        if (!extend)
        {
            if (preserve)
            {
                _anchor ??= current;
                return selected;
            }
            _anchor = current;
            return new[] { current };
        }

        var anchorIndex = FindAnchor(displayed, indexOf);
        var start = anchorIndex < 0 ? index : anchorIndex;
        if (start == index) _anchor = current;
        var range = displayed.Skip(Math.Min(start, index)).Take(Math.Abs(start - index) + 1);
        return preserve ? selected.Union(range) : range;
    }

    private int FindAnchor(IReadOnlyList<T> displayed, Func<T, int>? indexOf)
    {
        if (_anchor is null) return -1;
        if (indexOf is not null) return indexOf(_anchor);

        for (var index = 0; index < displayed.Count; index++)
            if (EqualityComparer<T>.Default.Equals(displayed[index], _anchor)) return index;
        return -1;
    }
}
