namespace FolderDock.Core;

public sealed record FolderPreferences(
    FolderSortOrder Sort = FolderSortOrder.Name,
    FolderViewMode? ViewOverride = null,
    bool FoldersFirst = true)
{
    public FolderViewMode ResolveView(FolderViewMode defaultView) => ViewOverride ?? defaultView;

    public FolderPreferences WithView(FolderViewMode view, FolderViewMode defaultView)
    {
        if (!Enum.IsDefined(view)) throw new ArgumentOutOfRangeException(nameof(view));
        return view == ResolveView(defaultView) ? this : this with { ViewOverride = view };
    }
}
