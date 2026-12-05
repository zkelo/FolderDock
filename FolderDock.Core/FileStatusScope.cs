namespace FolderDock.Core;

public sealed class FileStatusScope
{
    private readonly FileStatusService _service;
    private readonly IFileStatusAdapter _adapter;
    private readonly string _pinnedFolder;

    internal FileStatusScope(FileStatusService service, IFileStatusAdapter adapter, string pinnedFolder)
    {
        _service = service;
        _adapter = adapter;
        _pinnedFolder = pinnedFolder;
    }

    public Task<IReadOnlyDictionary<string, FileSyncStatus>> ReadAsync(IReadOnlyList<string> paths,
        CancellationToken cancellationToken)
    {
        ArgumentNullException.ThrowIfNull(paths);
        cancellationToken.ThrowIfCancellationRequested();
        var snapshot = paths.ToArray();
        return _service.RunAsync(() =>
        {
            var requested = snapshot.Where(IsInPinnedFolder).Distinct(StringComparer.Ordinal).ToArray();
            if (requested.Length == 0) return new Dictionary<string, FileSyncStatus>();
            cancellationToken.ThrowIfCancellationRequested();
            return _adapter.ReadStatuses(_pinnedFolder, requested, cancellationToken);
        }, cancellationToken);
    }

    private bool IsInPinnedFolder(string path)
    {
        if (!Path.IsPathFullyQualified(path)) return false;
        var relative = Path.GetRelativePath(_pinnedFolder, path);
        return !Path.IsPathRooted(relative) && relative != "." && relative != ".." &&
            !relative.StartsWith(".." + Path.DirectorySeparatorChar, StringComparison.Ordinal);
    }
}
