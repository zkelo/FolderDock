namespace FolderDock.Core;

public static class FolderSearch
{
    public const int MaxResults = 500;

    public static string NormalizeQuery(string? query) => query?.Trim() ?? string.Empty;

    public static bool MatchesName(ReadOnlySpan<char> name, ReadOnlySpan<char> normalizedQuery) =>
        normalizedQuery.Length > 0 && name.Contains(normalizedQuery, StringComparison.CurrentCultureIgnoreCase);
}
