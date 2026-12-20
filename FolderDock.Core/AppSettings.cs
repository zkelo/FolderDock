namespace FolderDock.Core;

public sealed record AppSettings(
    bool AutoInstallUpdates = false,
    PreviewSettings? Preview = null,
    FolderViewMode DefaultView = FolderViewPolicy.Initial);
