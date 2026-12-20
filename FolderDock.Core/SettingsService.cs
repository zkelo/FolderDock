namespace FolderDock.Core;

/// Keeps the active preferences usable even when persistence is unavailable.
public sealed class SettingsService
{
    private readonly ISettingsStore _store;
    private bool _needsSave;

    public SettingsService(ISettingsStore store)
    {
        ArgumentNullException.ThrowIfNull(store);
        _store = store;
    }

    public AppSettings Current { get; private set; } = new();

    public SettingsResult Load()
    {
        try
        {
            Current = _store.Read();
            _needsSave = false;
            return new(Current);
        }
        catch (SettingsStoreException exception)
        {
            // Current starts with defaults. A failed reload must not discard a pending choice.
            return new(Current, exception.Message);
        }
    }

    public SettingsResult SetAutoInstallUpdates(bool enabled) =>
        Save(Current with { AutoInstallUpdates = enabled });

    public SettingsResult SetDefaultView(FolderViewMode view) =>
        Save(Current with { DefaultView = FolderViewPolicy.RequireValid(view) });

    public SettingsResult SetPreview(PreviewSettings selection) =>
        Save(Current with { Preview = selection.ViewerId == PreviewSettings.DisabledId ? null : selection });

    private SettingsResult Save(AppSettings next)
    {
        if (!_needsSave && Current == next)
            return new(Current);

        Current = next;
        try
        {
            _store.Write(Current);
            _needsSave = false;
            return new(Current);
        }
        catch (SettingsStoreException exception)
        {
            // Keep the user's choice for this session and allow retrying the same change.
            _needsSave = true;
            return new(Current, exception.Message);
        }
    }
}
