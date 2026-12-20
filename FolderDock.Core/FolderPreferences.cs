namespace FolderDock.Core;

public sealed record FolderPreferences(
    FolderSortOrder Sort = FolderSortOrder.Name,
    FolderViewMode? ViewOverride = null,
    bool FoldersFirst = true)
{
    public FolderViewMode ResolveView(FolderViewMode defaultView) => ViewOverride ?? defaultView;

    public FolderPreferences WithSort(FolderSortOrder sort) =>
        Enum.IsDefined(sort)
            ? this with { Sort = sort }
            : throw new ArgumentOutOfRangeException(nameof(sort), sort, null);

    public FolderPreferences WithView(FolderViewMode view, FolderViewMode defaultView)
    {
        FolderViewPolicy.RequireValid(view);
        return view == ResolveView(defaultView) ? this : this with { ViewOverride = view };
    }
}
