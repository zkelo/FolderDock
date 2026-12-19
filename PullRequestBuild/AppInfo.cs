using System;

namespace FolderDock;

public static partial class AppInfo
{
    internal static string PullRequestNumber { get; } = ReadMetadata("PullRequestNumber")
        ?? throw new InvalidOperationException("The pull request number was not embedded in this build.");

    static AppInfo() => DisplayVersion = $"{Version} (PR #{PullRequestNumber})";
}
