namespace FolderDock.Core;

public interface IFilePreviewLauncher
{
    IReadOnlyList<PreviewViewer> AvailableViewers { get; }
    PreviewSettings InspectExecutable(string path);

    // Null means the adapter may forward to an unidentified program.
    bool? IsViewerProcess(PreviewSettings settings, int processId);
    bool CanToggleFromViewer(PreviewSettings settings, int processId);
    Task ShowAsync(PreviewSettings settings, string file);
}
