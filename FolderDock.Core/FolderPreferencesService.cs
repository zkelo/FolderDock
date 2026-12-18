namespace FolderDock.Core;

public sealed class FolderPreferencesService
{
    private readonly IFolderPreferencesStore _store;
    private readonly Func<FolderViewMode> _getDefaultView;
    private readonly Dictionary<string, FolderPreferences> _unsaved = new(StringComparer.OrdinalIgnoreCase);
    private string? _folder;
    private FolderViewMode _defaultViewOnOpen = AppSettings.InitialFolderView;

    public FolderPreferencesService(IFolderPreferencesStore store, Func<FolderViewMode> getDefaultView)
    {
        _store = store ?? throw new ArgumentNullException(nameof(store));
        _getDefaultView = getDefaultView ?? throw new ArgumentNullException(nameof(getDefaultView));
    }

    public FolderPreferences Current { get; private set; } = new();

    public FolderViewMode CurrentView => Current.ResolveView(_defaultViewOnOpen);

    public string? Open(string folder)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(folder);
        _folder = Path.TrimEndingDirectorySeparator(folder);
        _defaultViewOnOpen = _getDefaultView();
        try
        {
            Current = _unsaved.TryGetValue(_folder, out var pending) ? pending : _store.Read(_folder);
            return null;
        }
        catch (SettingsStoreException exception)
        {
            Current = new FolderPreferences();
            return exception.Message;
        }
    }

    public string? SetSort(FolderSortOrder sort) => Save(Current with { Sort = sort });

    public string? SetFoldersFirst(bool foldersFirst) => Save(Current with { FoldersFirst = foldersFirst });

    public string? ToggleView() =>
        SetView(CurrentView == FolderViewMode.Grid ? FolderViewMode.List : FolderViewMode.Grid);

    public string? SetView(FolderViewMode view) =>
        Save(Current.WithView(view, _defaultViewOnOpen));

    private string? Save(FolderPreferences preferences)
    {
        if (_folder is null) throw new InvalidOperationException("Open a folder before changing its preferences.");
        if (preferences == Current && !_unsaved.ContainsKey(_folder)) return null;

        Current = preferences;
        try
        {
            _store.Write(_folder, preferences);
            _unsaved.Remove(_folder);
            return null;
        }
        catch (SettingsStoreException exception)
        {
            _unsaved[_folder] = preferences;
            return exception.Message;
        }
    }
}
