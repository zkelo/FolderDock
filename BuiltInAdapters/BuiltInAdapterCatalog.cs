using System.Collections.Generic;
using System.Linq;
using FolderDock.Core;

namespace FolderDock.BuiltInAdapters;

internal sealed class BuiltInAdapterCatalog
{
    public IFilePreviewLauncher Previews { get; }
    public IReadOnlyList<IFileStatusAdapter> FileStatusAdapters { get; }

    public BuiltInAdapterCatalog() : this(
        [new QuickLookAdapter(), new PeekAdapter(), new ExecutableAdapter(), new YandexDiskStatusAdapter()]) { }

    internal BuiltInAdapterCatalog(IEnumerable<IBuiltInAdapter> adapters)
    {
        var registered = adapters.ToArray();
        Previews = new BuiltInPreviewCatalog(registered.OfType<IBuiltInPreviewAdapter>());
        FileStatusAdapters = registered.OfType<IFileStatusAdapter>().ToArray();
    }
}
