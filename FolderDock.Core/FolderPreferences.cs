namespace FolderDock.Core;

public sealed record FolderPreferences(
    FolderSortOrder Sort = FolderSortOrder.Name,
    FolderViewMode? ViewOverride = null,
    bool FoldersFirst = true);
