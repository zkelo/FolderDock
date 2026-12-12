using FolderDock.Core;

namespace FolderDock;

/// A manager list row representing a pinned folder and its shortcut.
public sealed class PinInfo
{
    public required string Name { get; init; }
    public required string Folder { get; init; }
    public required string Lnk { get; init; }

    public static PinInfo FromShortcut(FolderShortcut shortcut) => new()
    {
        Name = shortcut.Name,
        Folder = shortcut.FolderPath,
        Lnk = shortcut.ShortcutPath
    };
}
