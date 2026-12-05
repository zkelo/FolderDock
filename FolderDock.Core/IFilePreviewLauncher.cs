namespace FolderDock.Core;

public interface IFilePreviewLauncher
{
    PreviewSettings Inspect(PreviewMode mode, string path);
    // Null means the adapter may forward to an unidentified program.
    bool? IsViewerProcess(PreviewSettings settings, int processId);
    Task ShowAsync(PreviewSettings settings, string file);
}
