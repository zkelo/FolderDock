using System.Text.RegularExpressions;
using FolderDock.Core;

namespace FolderDock.Infrastructure;

internal static partial class InstallerAssetValidation
{
    private const string Downloads = "https://github.com/zkelo/FolderDock/releases/download/";

    public static bool IsValid(ReleaseAsset asset, string? expectedTag = null)
    {
        if (asset.Digest is null || !Sha256Digest().IsMatch(asset.Digest)) return false;

        var url = asset.DownloadUrl;
        if (string.IsNullOrEmpty(url) || !url.StartsWith(Downloads, StringComparison.Ordinal)) return false;
        var tagEnd = url.IndexOf('/', Downloads.Length);
        if (tagEnd < 0 || url[(tagEnd + 1)..] != asset.Name) return false;

        var tag = url[Downloads.Length..tagEnd];
        if (expectedTag is not null && tag != expectedTag) return false;
        return ReleaseInfo.ParseVersion(tag) is { } version &&
            (asset.IsInstallerFor(version, "x64") || asset.IsInstallerFor(version, "arm64"));
    }

    [GeneratedRegex(@"\Asha256:[0-9a-fA-F]{64}\z")]
    private static partial Regex Sha256Digest();
}
