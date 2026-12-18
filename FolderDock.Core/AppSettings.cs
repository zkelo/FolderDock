namespace FolderDock.Core;

public sealed record AppSettings(
    bool AutoCheckUpdates = true,
    PreviewSettings? Preview = null,
    FolderViewMode DefaultView = AppSettings.InitialFolderView)
{
    public const FolderViewMode InitialFolderView = FolderViewMode.Grid;
}
