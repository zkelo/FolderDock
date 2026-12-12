using System;

namespace FolderDock;

/// Calculates popup dimensions without UI dependencies.
/// These constants reflect the templates in PopupWindow.xaml.
/// A grid tile spans about 100 by 96 pixels with a 92-pixel StackPanel and GridView padding.
/// A list row is about 36 pixels tall with a 20-pixel image and padding.
/// Update the corresponding constants whenever the XAML templates change.
public static class PopupLayout
{
    private const int GridCellWidth = 100;
    private const int GridCellHeight = 96;
    private const int GridChromeWidth = 40; // GridView padding and window border
    private const int HeaderHeight = 60;    // Header with inline search
    private const int SearchRowHeight = 40; // Separate search row with padding
    private const int MinColumns = 3;
    private const int MaxColumns = 6;
    private const int MaxRows = 5;

    private const int ListWidth = 340;
    private const int ListRowHeight = 36;
    private const int MaxListRows = 14;

    public static (int Width, int Height) Measure(
        int itemCount, bool gridMode, bool separateSearchRow = false)
    {
        var (width, height) = gridMode ? Grid(itemCount) : List(itemCount);
        return (width, height + (separateSearchRow ? SearchRowHeight : 0));
    }

    private static (int Width, int Height) Grid(int count)
    {
        var columns = Math.Clamp(
            (int)Math.Ceiling(Math.Sqrt(Math.Max(count, 1))), MinColumns, MaxColumns);
        var rows = Math.Clamp((int)Math.Ceiling(count / (double)columns), 1, MaxRows);
        return ((columns * GridCellWidth) + GridChromeWidth,
                (rows * GridCellHeight) + HeaderHeight);
    }

    private static (int Width, int Height) List(int count) =>
        (ListWidth, (Math.Clamp(count, 1, MaxListRows) * ListRowHeight) + HeaderHeight);
}
