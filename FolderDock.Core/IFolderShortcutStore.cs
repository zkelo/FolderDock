namespace FolderDock.Core;

public interface IFolderShortcutStore
{
    IReadOnlyList<FolderShortcut> ReadAll(CancellationToken cancellationToken = default);
    bool FolderExists(string folderPath);
    FolderShortcut Create(string folderPath);
}
