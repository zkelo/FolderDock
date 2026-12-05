namespace FolderDock.Core;

public interface IFilePreviewLauncher
{
    PreviewSettings Inspect(PreviewMode mode, string path);
    Task ShowAsync(PreviewSettings settings, string file);
}
