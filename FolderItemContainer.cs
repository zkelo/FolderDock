using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;
using Microsoft.UI.Xaml.Controls.Primitives;
using Microsoft.UI.Xaml.Media;

namespace FolderDock;

internal static class FolderItemContainer
{
    public static SelectorItem? FromChild(ListViewBase view, DependencyObject? child)
    {
        for (var element = child; element is not null && element != view;
             element = VisualTreeHelper.GetParent(element))
        {
            if (element is SelectorItem item) return item;
        }
        return null;
    }
}
