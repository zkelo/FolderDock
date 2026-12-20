namespace FolderDock.Infrastructure;

internal static class PreviewExecutablePath
{
    // Reading settings must not probe a network share or forget a temporarily missing viewer.
    public static bool IsValid(string? path) =>
        !string.IsNullOrWhiteSpace(path) && !path.Contains('\0') &&
        Path.IsPathFullyQualified(path) &&
        string.Equals(Path.GetExtension(path), ".exe", StringComparison.OrdinalIgnoreCase);

    public static string RequireInstalled(string? programPath)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(programPath);
        if (!IsValid(programPath))
            throw new ArgumentException("Choose an installed .exe file by its full path.", nameof(programPath));

        var program = Path.GetFullPath(programPath);
        if (!File.Exists(program))
            throw new FileNotFoundException("The selected program could not be found.", program);
        return program;
    }
}
