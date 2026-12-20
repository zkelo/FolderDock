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
        var pins = _shortcuts.ReadAll(cancellationToken);
        var available = new List<FolderShortcut>(pins.Count);
        // Different links can point at the same network folder. Probe each exact
        // target once per refresh, including those that cannot be reached.
        var targets = new Dictionary<string, bool>(StringComparer.Ordinal);
        foreach (var shortcut in pins)
        {
            cancellationToken.ThrowIfCancellationRequested();
            if (!targets.TryGetValue(shortcut.FolderPath, out var exists))
            {
                exists = _shortcuts.FolderExists(shortcut.FolderPath);
                targets.Add(shortcut.FolderPath, exists);
            }
            if (exists) available.Add(shortcut);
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
