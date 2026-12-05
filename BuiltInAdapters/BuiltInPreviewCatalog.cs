using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Threading.Tasks;
using FolderDock.Core;

namespace FolderDock.BuiltInAdapters;

internal sealed class BuiltInPreviewCatalog : IFilePreviewLauncher
{
    private readonly Dictionary<PreviewMode, IBuiltInPreviewAdapter> _adapters;
    public IReadOnlyList<PreviewViewer> AvailableViewers { get; }

    public BuiltInPreviewCatalog()
    {
        IBuiltInPreviewAdapter[] adapters = [new QuickLookAdapter(), new PeekAdapter(), new ExecutableAdapter()];
        _adapters = adapters.ToDictionary(adapter => adapter.Mode);
        AvailableViewers = adapters.Where(adapter => adapter.Mode != PreviewMode.Executable)
            .Select(adapter => new PreviewViewer(adapter.Mode, adapter.Name)).ToArray();
    }

    public PreviewSettings InspectExecutable(string path) => ExecutableAdapter.Inspect(path);

    public bool? IsViewerProcess(PreviewSettings settings, int processId) =>
        _adapters.TryGetValue(settings.Mode, out var adapter) ? adapter.IsViewerProcess(settings, processId) : false;

    public Task ShowAsync(PreviewSettings settings, string file) => Task.Run(async () =>
    {
        if (!_adapters.TryGetValue(settings.Mode, out var adapter))
            throw new PreviewException(PreviewFailure.NotConfigured);
        if (!Path.IsPathFullyQualified(file) || !File.Exists(file))
            throw new PreviewException(PreviewFailure.FileMissing);
        await adapter.ShowAsync(settings, file).ConfigureAwait(false);
    });
}
