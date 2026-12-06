using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Threading.Tasks;
using FolderDock.Core;
using FolderDock.Infrastructure;

namespace FolderDock.BuiltInAdapters;

internal sealed class BuiltInPreviewCatalog : IFilePreviewLauncher
{
    private readonly InstalledApplicationPreview _installedApplication = new();
    private readonly Dictionary<string, IBuiltInPreviewAdapter> _adapters;
    public IReadOnlyList<PreviewViewer> AvailableViewers { get; }

    public BuiltInPreviewCatalog() : this([new QuickLookAdapter()]) { }

    internal BuiltInPreviewCatalog(IBuiltInPreviewAdapter[] adapters)
    {
        _adapters = adapters.ToDictionary(adapter => adapter.Id, StringComparer.Ordinal);
        if (_adapters.Keys.Any(id => string.IsNullOrWhiteSpace(id) || id is PreviewSettings.DisabledId or PreviewSettings.ExecutableId))
            throw new ArgumentException("Each preview adapter must have a nonempty ID distinct from Disabled and Executable.", nameof(adapters));
        AvailableViewers = _adapters.Values.Select(adapter => new PreviewViewer(adapter.Id, adapter.Name)).ToArray();
    }

    public PreviewSettings InspectExecutable(string path) => InstalledApplicationPreview.Inspect(path);

    public bool? IsViewerProcess(PreviewSettings settings, int processId) =>
        FindTarget(settings.ViewerId) is { } target ? target.IsViewerProcess(settings, processId) : false;

    public bool CanToggleFromViewer(PreviewSettings settings, int processId) =>
        _adapters.TryGetValue(settings.ViewerId, out var adapter) && adapter.TogglesOnRepeat &&
        adapter.IsViewerProcess(settings, processId) == true;

    public Task ShowAsync(PreviewSettings settings, string file) => Task.Run(async () =>
    {
        if (FindTarget(settings.ViewerId) is not { } target)
            throw new PreviewException(PreviewFailure.NotConfigured);
        if (!Path.IsPathFullyQualified(file) || !File.Exists(file))
            throw new PreviewException(PreviewFailure.FileMissing);
        await target.ShowAsync(settings, file).ConfigureAwait(false);
    });

    private IPreviewTarget? FindTarget(string id) =>
        id == PreviewSettings.ExecutableId ? _installedApplication : _adapters.GetValueOrDefault(id);
}
