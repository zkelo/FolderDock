namespace FolderDock.Core;

public enum PreviewMode { Disabled, QuickLook, Peek, Executable, Manifest }

public sealed record PreviewSettings(PreviewMode Mode, string? Path = null, string? Name = null)
{
    public static PreviewSettings Disabled { get; } = new(PreviewMode.Disabled);
}
