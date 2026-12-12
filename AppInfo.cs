using System;
using System.Globalization;
using System.Linq;
using System.Reflection;

namespace FolderDock;

/// Application metadata displayed in the UI.
/// The build embeds the version and UTC timestamp in the assembly using
/// Version and the BuildTimestampUtc metadata entry in FolderDock.csproj.
public static class AppInfo
{
    public const string RepositoryUrl = "https://github.com/zkelo/FolderDock";

    /// The display version omits the commit suffix from InformationalVersion.
    public static string Version { get; } = ReadVersion();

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
            // Omit the commit hash that SourceLink appends after the plus sign.
            var plus = informational.IndexOf('+');
            return plus > 0 ? informational[..plus] : informational;
        }
        return assembly.GetName().Version?.ToString(3) ?? "0.0.0";
    }

    private static DateTime? ReadBuildTimestamp()
    {
        var raw = typeof(AppInfo).Assembly
            .GetCustomAttributes<AssemblyMetadataAttribute>()
            .FirstOrDefault(a => a.Key == "BuildTimestampUtc")?
            .Value;
        return DateTime.TryParseExact(raw, "o", CultureInfo.InvariantCulture,
            DateTimeStyles.AdjustToUniversal | DateTimeStyles.AssumeUniversal, out var utc)
            ? utc
            : null;
    }
}
