namespace FolderDock.Core;

public sealed record PreviewSettings(string ViewerId, string? Path = null, string? Name = null)
{
    public const string DisabledId = "Disabled";
    public const string ExecutableId = "Executable";
    public static PreviewSettings Disabled { get; } = new(DisabledId);
}
