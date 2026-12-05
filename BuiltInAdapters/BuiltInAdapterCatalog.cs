using System.Collections.Generic;
using System.Linq;
using FolderDock.Core;

namespace FolderDock.BuiltInAdapters;

internal sealed class BuiltInAdapterCatalog
{
    public IFilePreviewLauncher Previews { get; }
    public IReadOnlyList<IFileStatusAdapter> FileStatusAdapters { get; }

    public BuiltInAdapterCatalog()
    {
        IBuiltInAdapter[] adapters =
        [
            new QuickLookAdapter(),
            new PeekAdapter(),
            new ExecutableAdapter(),
            new YandexDiskStatusAdapter()
        ];
        Previews = new BuiltInPreviewCatalog(adapters.OfType<IBuiltInPreviewAdapter>());
        FileStatusAdapters = adapters.OfType<IFileStatusAdapter>().ToArray();
    }
}
