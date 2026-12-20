using System.Text.RegularExpressions;
using FolderDock.Core;

namespace FolderDock.Infrastructure;

internal static partial class InstallerAssetValidation
{
    private const string Downloads = "https://github.com/zkelo/FolderDock/releases/download";

    public static bool IsValid(ReleaseAsset asset, string? expectedTag = null)
    {
        if (string.IsNullOrEmpty(asset.Name) || asset.Digest is null || !Sha256Digest().IsMatch(asset.Digest))
            return false;

        var match = InstallerName().Match(asset.Name);
        if (!match.Success) return false;
        var version = match.Groups["version"].Value;
        return MatchesTag($"v{version}") || MatchesTag(version) || MatchesTag($"V{version}");

        bool MatchesTag(string tag) =>
            (expectedTag is null || tag == expectedTag) && asset.DownloadUrl == $"{Downloads}/{tag}/{asset.Name}";
    }

    [GeneratedRegex(@"\AFolderDock-Setup-(?<version>[0-9]+(?:\.[0-9]+){1,3})-(?:x64|arm64)\.exe\z",
        RegexOptions.IgnoreCase | RegexOptions.CultureInvariant)]
    private static partial Regex InstallerName();

    [GeneratedRegex(@"\Asha256:[0-9a-fA-F]{64}\z")]
    private static partial Regex Sha256Digest();
}
