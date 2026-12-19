namespace FolderDock.Core;

public sealed record AppSettings(
    bool AutoCheckUpdates = true,
    PreviewSettings? Preview = null,
    FolderViewMode DefaultView = FolderViewPolicy.Initial);
