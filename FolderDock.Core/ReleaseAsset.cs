namespace FolderDock.Core;

public sealed record ReleaseAsset(string Name, string DownloadUrl, string? Digest = null);
