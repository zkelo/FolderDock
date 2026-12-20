using System.Text.RegularExpressions;
using FolderDock.Core;

namespace FolderDock.Infrastructure;

internal static partial class InstallerAssetValidation
{
    private const string Downloads = "https://github.com/zkelo/FolderDock/releases/download/";

    public static bool IsValid(ReleaseAsset asset, string? expectedTag = null)
    {
        if (asset.Digest is null || !Sha256Digest().IsMatch(asset.Digest)) return false;

        var tag = ReadDownloadTag(asset);
        if (tag is null) return false;
        if (expectedTag is not null && tag != expectedTag) return false;
        return ReleaseInfo.ParseVersion(tag) is { } version &&
            (asset.IsInstallerFor(version, "x64") || asset.IsInstallerFor(version, "arm64"));
    }

    private static string? ReadDownloadTag(ReleaseAsset asset)
    {
        var url = asset.DownloadUrl;
        if (string.IsNullOrEmpty(url) || !url.StartsWith(Downloads, StringComparison.Ordinal)) return null;

        var tagEnd = url.IndexOf('/', Downloads.Length);
        if (tagEnd < 0 || !url.AsSpan(tagEnd + 1).SequenceEqual(asset.Name.AsSpan())) return null;
        return url[Downloads.Length..tagEnd];
    }

    [GeneratedRegex(@"\Asha256:[0-9a-fA-F]{64}\z")]
    private static partial Regex Sha256Digest();
}
