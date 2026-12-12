namespace FolderDock.Core;

public sealed class PinnedFolderService
{
    private readonly IFolderShortcutStore _shortcuts;

    public PinnedFolderService(IFolderShortcutStore shortcuts)
    {
        ArgumentNullException.ThrowIfNull(shortcuts);
        _shortcuts = shortcuts;
    }

    public IReadOnlyList<FolderShortcut> GetAvailable(CancellationToken cancellationToken = default)
    {
        cancellationToken.ThrowIfCancellationRequested();
        var available = new List<FolderShortcut>();
        foreach (var shortcut in _shortcuts.ReadAll(cancellationToken))
        {
            cancellationToken.ThrowIfCancellationRequested();
            if (_shortcuts.FolderExists(shortcut.FolderPath)) available.Add(shortcut);
        }
        cancellationToken.ThrowIfCancellationRequested();
        return available;
    }

    public FolderShortcut Create(string folderPath)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(folderPath);
        return _shortcuts.Create(folderPath);
    }
}
