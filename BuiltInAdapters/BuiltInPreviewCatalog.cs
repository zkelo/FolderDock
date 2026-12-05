using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Threading.Tasks;
using FolderDock.Core;

namespace FolderDock.BuiltInAdapters;

internal sealed class BuiltInPreviewCatalog : IFilePreviewLauncher
{
    private readonly Dictionary<string, IBuiltInPreviewAdapter> _adapters;
    public IReadOnlyList<PreviewViewer> AvailableViewers { get; }

    public BuiltInPreviewCatalog() : this([new QuickLookAdapter(), new PeekAdapter(), new ExecutableAdapter()]) { }

    internal BuiltInPreviewCatalog(IBuiltInPreviewAdapter[] adapters)
    {
        _adapters = adapters.ToDictionary(adapter => adapter.Id, StringComparer.Ordinal);
        if (_adapters.Keys.Any(id => string.IsNullOrWhiteSpace(id) || id == PreviewSettings.DisabledId))
            throw new ArgumentException("Each preview adapter must have a nonempty ID distinct from Disabled.", nameof(adapters));
        AvailableViewers = _adapters.Values.Where(adapter => adapter.Id != PreviewSettings.ExecutableId)
            .Select(adapter => new PreviewViewer(adapter.Id, adapter.Name)).ToArray();
    }

    public PreviewSettings InspectExecutable(string path) => ExecutableAdapter.Inspect(path);

    public bool? IsViewerProcess(PreviewSettings settings, int processId) =>
        _adapters.TryGetValue(settings.ViewerId, out var adapter) ? adapter.IsViewerProcess(settings, processId) : false;

    public bool CanToggleFromViewer(PreviewSettings settings, int processId) =>
        _adapters.TryGetValue(settings.ViewerId, out var adapter) && adapter.TogglesOnRepeat &&
        adapter.IsViewerProcess(settings, processId) == true;

    public Task ShowAsync(PreviewSettings settings, string file) => Task.Run(async () =>
    {
        if (!_adapters.TryGetValue(settings.ViewerId, out var adapter))
            throw new PreviewException(PreviewFailure.NotConfigured);
        if (!Path.IsPathFullyQualified(file) || !File.Exists(file))
            throw new PreviewException(PreviewFailure.FileMissing);
        await adapter.ShowAsync(settings, file).ConfigureAwait(false);
    });
}
