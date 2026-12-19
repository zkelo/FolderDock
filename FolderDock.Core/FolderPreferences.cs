namespace FolderDock.Core;

public sealed record FolderPreferences(
    FolderSortOrder Sort = FolderSortOrder.Name,
    FolderViewMode? ViewOverride = null,
    bool FoldersFirst = true)
{
    public FolderViewMode ResolveView(FolderViewMode defaultView) => ViewOverride ?? defaultView;

    public FolderPreferences WithView(FolderViewMode view, FolderViewMode defaultView)
    {
        FolderViewPolicy.RequireValid(view);
        return view == ResolveView(defaultView) ? this : this with { ViewOverride = view };
    }
}
