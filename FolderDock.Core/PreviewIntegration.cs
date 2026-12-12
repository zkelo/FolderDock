namespace FolderDock.Core;

public sealed class PreviewIntegration(SettingsService preferences, IFilePreviewLauncher launcher)
{
    public PreviewSettings Settings => preferences.Current.Preview ?? PreviewSettings.Disabled;
    public IReadOnlyList<PreviewViewer> AvailableViewers => launcher.AvailableViewers;
    public bool IsConfigured => Settings.ViewerId != PreviewSettings.DisabledId;

    public void Configure(string viewerId, string? path = null)
    {
        if (viewerId != PreviewSettings.DisabledId && viewerId != PreviewSettings.ExecutableId &&
            !AvailableViewers.Any(viewer => viewer.Id == viewerId))
            throw new ArgumentOutOfRangeException(nameof(viewerId));

        var selection = new PreviewSettings(viewerId);
        if (viewerId == PreviewSettings.ExecutableId)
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

    public bool CanToggleFromViewer(PreviewSettings settings, int processId) =>
        launcher.CanToggleFromViewer(settings, processId);

    public Task ShowAsync(string file) => launcher.ShowAsync(Settings, file);
}
