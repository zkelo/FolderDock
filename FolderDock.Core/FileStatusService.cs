namespace FolderDock.Core;

public sealed class FileStatusService(IEnumerable<IFileStatusAdapter> adapters)
{
    private readonly IFileStatusAdapter[] _adapters = adapters.ToArray();
    private readonly SemaphoreSlim _worker = new(1, 1);

    public Task<FileStatusScope?> OpenAsync(string pinnedFolder, CancellationToken cancellationToken)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(pinnedFolder);
        if (!Path.IsPathFullyQualified(pinnedFolder))
            throw new ArgumentException("The pinned folder must have an absolute path.", nameof(pinnedFolder));
        return RunAsync(() =>
        {
            foreach (var adapter in _adapters)
            {
                cancellationToken.ThrowIfCancellationRequested();
                if (adapter.SupportsFolder(pinnedFolder, cancellationToken))
                    return new FileStatusScope(this, adapter, pinnedFolder);
            }
            return null;
        }, cancellationToken);
    }

    // Native metadata reads can remain busy after cancellation. A single worker prevents
    // rapid scrolling or reopening a popup from stacking more blocking calls behind them.
    internal async Task<T> RunAsync<T>(Func<T> operation, CancellationToken cancellationToken)
    {
        await _worker.WaitAsync(cancellationToken).ConfigureAwait(false);
        try
        {
            var result = await Task.Run(operation, cancellationToken).ConfigureAwait(false);
            cancellationToken.ThrowIfCancellationRequested();
            return result;
        }
        finally
        {
            _worker.Release();
        }
    }
}
