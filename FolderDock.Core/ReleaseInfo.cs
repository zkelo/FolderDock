namespace FolderDock.Core;

public sealed record ReleaseInfo(string Tag, IReadOnlyList<ReleaseAsset> Assets)
{
    public static Version? ParseVersion(string tag)
    {
        var number = tag.StartsWith('v') || tag.StartsWith('V') ? tag[1..] : tag;
        return Version.TryParse(number, out var version) && version.ToString() == number ? version : null;
    }
}
