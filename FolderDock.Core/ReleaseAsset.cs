namespace FolderDock.Core;

public sealed record ReleaseAsset(string Name, string DownloadUrl, string? Digest = null)
{
    public bool IsInstallerFor(Version version, string architecture) =>
        string.Equals(Name, $"FolderDock-Setup-{version}-{architecture}.exe", StringComparison.OrdinalIgnoreCase);
}
