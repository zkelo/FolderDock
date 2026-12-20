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

        var start = index;
        if (_anchor is not null && indexOf is not null)
        {
            var position = indexOf(_anchor);
            if (position >= 0) start = position;
        }
        else if (_anchor is not null)
        {
            for (var i = 0; i < displayed.Count; i++)
            {
                if (!EqualityComparer<T>.Default.Equals(displayed[i], _anchor)) continue;
                start = i;
                break;
            }
        }
        if (start == index) _anchor = current;
        var range = displayed.Skip(Math.Min(start, index)).Take(Math.Abs(start - index) + 1);
        return preserve ? selected.Union(range) : range;
    }
}
