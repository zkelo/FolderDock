namespace FolderDock.Core;

public sealed class PreviewIntegration(SettingsService preferences, IFilePreviewLauncher launcher)
{
    public PreviewSettings Settings => preferences.Current.Preview ?? PreviewSettings.Disabled;
    public IReadOnlyList<PreviewViewer> AvailableViewers => launcher.AvailableViewers;
    public bool IsConfigured => Settings.Mode != PreviewMode.Disabled;

    public void Configure(PreviewMode mode, string? path = null)
    {
        if (!Enum.IsDefined(mode)) throw new ArgumentOutOfRangeException(nameof(mode));
        var selection = new PreviewSettings(mode);
        if (mode == PreviewMode.Executable)
        {
            ArgumentException.ThrowIfNullOrWhiteSpace(path);
            selection = launcher.InspectExecutable(path);
        }
        var result = preferences.SetPreview(selection);
        if (result.Error is { } error)
            throw new SettingsStoreException(error);
    }

    public bool? IsViewerProcess(PreviewSettings settings, int processId) =>
        launcher.IsViewerProcess(settings, processId);

    public Task ShowAsync(string file) => launcher.ShowAsync(Settings, file);
}
