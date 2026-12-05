using System.Threading.Tasks;
using FolderDock.Core;

namespace FolderDock.BuiltInAdapters;

internal interface IBuiltInPreviewAdapter
{
    PreviewMode Mode { get; }
    string Name { get; }
    Task ShowAsync(PreviewSettings settings, string file);
    // Null means the viewer may have forwarded the file to another process.
    bool? IsViewerProcess(PreviewSettings settings, int processId);
}
