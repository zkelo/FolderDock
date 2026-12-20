namespace FolderDock.Core;

/// Owns cancellation and latest-request-wins policy independently of a window.
public sealed class FolderLoadSession
{
    private readonly IFolderSnapshotReader _reader;
    private readonly LatestRequestSession<FolderSnapshot> _requests = new();

    public FolderLoadSession(IFolderSnapshotReader reader)
    {
        ArgumentNullException.ThrowIfNull(reader);
        _reader = reader;
    }

    public bool IsLoading => _requests.IsPending;

    /// Returns null for a cancelled or superseded read. Check IsCurrent after
    /// awaiting, before presenting a completion on the UI thread.
    public Task<FolderLoadCompletion?> LoadAsync(
        string folder, FolderSortOrder sortOrder = FolderSortOrder.Name, bool foldersFirst = true)
    {
        ArgumentNullException.ThrowIfNull(folder);
        return RunAsync(token => _reader.ReadAsync(folder, sortOrder, foldersFirst, token));
    }

    public Task<FolderLoadCompletion?> ReorderAsync(FolderSnapshot snapshot, FolderSortOrder order, bool foldersFirst)
    {
        ArgumentNullException.ThrowIfNull(snapshot);
        return RunAsync(token => Task.Run(() => snapshot with
        {
            Entries = FolderSnapshotEntry.InDisplayOrder(snapshot.Entries, order, foldersFirst, token)
        }, token));
    }

    private async Task<FolderLoadCompletion?> RunAsync(Func<CancellationToken, Task<FolderSnapshot>> load)
    {
        var completion = await _requests.RunAsync(load).ConfigureAwait(false);
        return completion is null ? null
            : new FolderLoadCompletion(completion.RequestId, completion.Result);
    }

    public bool IsCurrent(FolderLoadCompletion completion)
    {
        ArgumentNullException.ThrowIfNull(completion);
        return _requests.IsCurrent(completion.RequestId);
    }

    public void Cancel() => _requests.Cancel();
}
