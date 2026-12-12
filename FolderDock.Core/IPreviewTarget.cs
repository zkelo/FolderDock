namespace FolderDock.Core;

public interface IPreviewTarget
{
    Task ShowAsync(PreviewSettings settings, string file);

    // Null means the viewer may have forwarded the request to an unidentified process.
    bool? IsViewerProcess(PreviewSettings settings, int processId);
}
