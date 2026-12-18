using System;
using System.Globalization;
using System.Linq;
using System.Reflection;

namespace FolderDock;

/// Application metadata displayed in the UI.
public static class AppInfo
{
    public const string RepositoryUrl = "https://github.com/zkelo/FolderDock";

    /// The update service and GitHub client need the numeric version without build metadata.
    public static string Version { get; } = ReadVersion();

    public static string? PullRequestNumber { get; } = ReadMetadata("PullRequestNumber");

    public static string DisplayVersion =>
        PullRequestNumber is { } number ? $"{Version} (PR #{number})" : Version;

    /// Build time in UTC, or null if the assembly lacks the timestamp,
    /// as can happen when a local build skips the MSBuild target.
    public static DateTime? BuiltAtUtc { get; } = ReadBuildTimestamp();

    /// The footer shows a timestamp such as 11.08.2026 21:15 UTC or an empty string.
    public static string BuildStampText =>
        BuiltAtUtc is { } utc
            ? utc.ToString("dd.MM.yyyy HH:mm 'UTC'", CultureInfo.InvariantCulture)
            : string.Empty;

    private static string ReadVersion()
    {
        var assembly = typeof(AppInfo).Assembly;
        var informational = assembly
            .GetCustomAttribute<AssemblyInformationalVersionAttribute>()?
            .InformationalVersion;
        if (!string.IsNullOrEmpty(informational))
        {
            // Build metadata can identify either a pull request or a source revision.
            var plus = informational.IndexOf('+');
            return plus > 0 ? informational[..plus] : informational;
        }
        return assembly.GetName().Version?.ToString(3) ?? "0.0.0";
    }

    private static string? ReadMetadata(string key) =>
        typeof(AppInfo).Assembly.GetCustomAttributes<AssemblyMetadataAttribute>()
            .FirstOrDefault(attribute => attribute.Key == key)?.Value;

    private static DateTime? ReadBuildTimestamp()
    {
        var raw = ReadMetadata("BuildTimestampUtc");
        return DateTime.TryParseExact(raw, "o", CultureInfo.InvariantCulture,
            DateTimeStyles.AdjustToUniversal | DateTimeStyles.AssumeUniversal, out var utc)
            ? utc
            : null;
    }
}
