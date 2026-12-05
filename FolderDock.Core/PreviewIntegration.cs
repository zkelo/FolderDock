namespace FolderDock.Core;

public sealed class PreviewIntegration(SettingsService preferences, IFilePreviewLauncher launcher)
{
    public PreviewSettings Settings => preferences.Current.Preview ?? PreviewSettings.Disabled;
    public bool IsConfigured => Settings.Mode != PreviewMode.Disabled;

    public void Configure(PreviewMode mode, string? path = null)
    {
        PreviewSettings selection;
        if (mode is PreviewMode.Executable or PreviewMode.Manifest)
        {
            ArgumentException.ThrowIfNullOrWhiteSpace(path);
            selection = launcher.Inspect(mode, path);
        }
        else
        {
            if (!Enum.IsDefined(mode))
                throw new ArgumentOutOfRangeException(nameof(mode));
            selection = new(mode);
        }

        var result = preferences.SetPreview(selection);
        if (result.Error is { } error)
            throw new SettingsStoreException(error);
    }

    public bool? IsViewerProcess(PreviewSettings settings, int processId) =>
        launcher.IsViewerProcess(settings, processId);

    public Task ShowAsync(string file) => launcher.ShowAsync(Settings, file);
}
