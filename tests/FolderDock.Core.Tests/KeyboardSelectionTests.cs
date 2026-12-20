using FolderDock.Core;
using Xunit;

namespace FolderDock.Core.Tests;

public sealed class KeyboardSelectionTests
{
    private readonly KeyboardSelection<string> _keyboard = new();
    private readonly string[] _items = ["a", "b", "c", "d", "e"];

    [Fact]
    public void IndexedRangeFollowsReorderedAnchorAndHandlesRemoval()
    {
        Move(2);
        Assert.Equal(["d", "c"], _keyboard.Move(["a", "d", "c"], 1, [], true, false, item => item == "c" ? 2 : -1));
        Assert.Equal(["b"], _keyboard.Move(["d", "b"], 1, [], true, false, _ => -1));
    }

    [Fact]
    public void ShiftExtendsShrinksAndReversesAroundTheSameItem()
    {
        Assert.Equal(["c"], Move(2));
        Assert.Equal(["c", "d", "e"], Move(4, extend: true));
        Assert.Equal(["c", "d"], Move(3, extend: true));
        Assert.Equal(["b", "c"], Move(1, extend: true));
        Assert.Equal(["a"], Move(0));
        Assert.Equal(["a", "b"], Move(1, extend: true));
    }

    [Fact]
    public void ControlPreservesTheExistingSelection()
    {
        Assert.Equal(["b"], Move(1));
        Assert.Equal(["b"], _keyboard.Move(_items, 3, ["b"], extend: false, preserve: true));
        Assert.Equal(["b", "c", "d", "e"],
            _keyboard.Move(_items, 4, ["b"], extend: true, preserve: true));
    }

    [Fact]
    public void RangeTracksDisplayOrderAndStartsAgainWhenItsAnchorDisappears()
    {
        Move(2);
        Assert.Equal(["c", "a"], _keyboard.Move(["d", "b", "c", "a"], 3, [], true, false));
        Assert.Equal(["e"], _keyboard.Move(["b", "e"], 1, [], true, false));
        _keyboard.Reset();
        Assert.Equal(["a"], Move(0, extend: true));
    }

    [Fact]
    public void RestoringFocusedItemAfterReorderingPreservesTheOriginalRangeAnchor()
    {
        Move(1);
        Move(3, extend: true);
        _keyboard.RestoreFocus("d");
        Assert.Equal("d", _keyboard.Current);
        Assert.Equal(["d", "c", "b"], _keyboard.Move(["e", "d", "c", "b", "a"], 1, [], true, false));
        _keyboard.Reset();
        Assert.Null(_keyboard.Current);
    }

    private string[] Move(int index, bool extend = false) =>
        _keyboard.Move(_items, index, [], extend, preserve: false).ToArray();
}
