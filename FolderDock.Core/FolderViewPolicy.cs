namespace FolderDock.Core;

public static class FolderViewPolicy
{
    public const FolderViewMode Initial = FolderViewMode.Grid;

    public static FolderViewMode RequireValid(FolderViewMode view) =>
        Enum.IsDefined(view) ? view : throw new ArgumentOutOfRangeException(nameof(view), view, null);

    public static FolderViewMode Toggle(FolderViewMode view) => view switch
    {
        FolderViewMode.Grid => FolderViewMode.List,
        FolderViewMode.List => FolderViewMode.Grid,
        _ => throw new ArgumentOutOfRangeException(nameof(view), view, null)
    };
}
