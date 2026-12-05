using FolderDock.Core;

namespace FolderDock.Infrastructure;

public sealed class FilePreviewLauncher : IFilePreviewLauncher
{
    public PreviewSettings Inspect(PreviewMode mode, string path)
    {
        var adapter = LoadAdapter(mode, path);
        return new PreviewSettings(mode, Path.GetFullPath(path), adapter.Name);
    }

    public Task ShowAsync(PreviewSettings settings, string file) =>
        Task.Run(() => ShowFileAsync(settings, file));

    private static async Task ShowFileAsync(PreviewSettings settings, string file)
    {
        if (settings.Mode == PreviewMode.Disabled)
            throw new PreviewException(PreviewFailure.NotConfigured);
        if (!Path.IsPathFullyQualified(file) || !File.Exists(file))
            throw new PreviewException(PreviewFailure.FileMissing);

        switch (settings.Mode)
        {
            case PreviewMode.QuickLook when OperatingSystem.IsWindows():
                try
                {
                    await BuiltInPreviewAdapters.PreviewQuickLookAsync(file).ConfigureAwait(false);
                }
                catch (Exception ex) when (ex is IOException or TimeoutException or UnauthorizedAccessException)
                {
                    throw new PreviewException(PreviewFailure.QuickLookUnavailable, ex);
                }
                break;
            case PreviewMode.Peek when OperatingSystem.IsWindows():
                try
                {
                    BuiltInPreviewAdapters.PreviewWithPeek(file);
                }
                catch (FileNotFoundException ex)
                {
                    throw new PreviewException(PreviewFailure.PeekUnavailable, ex);
                }
                break;
            case PreviewMode.Manifest:
            case PreviewMode.Executable:
                LoadAdapter(settings.Mode, settings.Path!).Show(file);
                break;
            default:
                throw new PlatformNotSupportedException();
        }
    }

    private static PreviewAdapter LoadAdapter(PreviewMode mode, string path) => mode switch
    {
        PreviewMode.Manifest => PreviewAdapter.FromManifest(path),
        PreviewMode.Executable => PreviewAdapter.FromExecutable(path),
        _ => throw new ArgumentOutOfRangeException(nameof(mode))
    };
}
