using System.ComponentModel;
using System.IO;
using FolderDock.Core;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Media.Imaging;

namespace FolderDock;

public sealed class FolderEntry : INotifyPropertyChanged
{
    public required string Name { get; init; }
    public required string FullPath { get; init; }
    public required bool IsDirectory { get; init; }
    public string? RelativePath { get; init; }
    public string DisplayPath => RelativePath ?? FullPath;
    public Visibility PathVisibility => RelativePath is null ? Visibility.Collapsed : Visibility.Visible;

    public string SelectionStatus => IsSelected ? Loc.Get("Folder_Selected") : string.Empty;

    public bool HasKeyboardFocus { get; private set; }

    internal void SetKeyboardFocus(bool focused)
    {
        if (HasKeyboardFocus == focused) return;
        HasKeyboardFocus = focused;
        PropertyChanged?.Invoke(this, new PropertyChangedEventArgs(nameof(HasKeyboardFocus)));
    }

    private bool _isSelected;
    public bool IsSelected
    {
        get => _isSelected;
        internal set
        {
            if (_isSelected == value) return;
            _isSelected = value;
            PropertyChanged?.Invoke(this, new PropertyChangedEventArgs(nameof(IsSelected)));
            PropertyChanged?.Invoke(this, new PropertyChangedEventArgs(nameof(SelectionStatus)));
        }
    }

    private BitmapSource? _thumbnail;
    public BitmapSource? Thumbnail
    {
        get => _thumbnail;
        set
        {
            _thumbnail = value;
            PropertyChanged?.Invoke(this, new PropertyChangedEventArgs(nameof(Thumbnail)));
        }
    }

    public event PropertyChangedEventHandler? PropertyChanged;

    // Only the data bound to a row determines whether its current view can be reused.
    internal bool Matches(FolderSnapshotEntry other, string? searchRoot) =>
        FullPath == other.FullPath && Name == other.Name &&
        IsDirectory == other.IsDirectory && (searchRoot is null) == (RelativePath is null);

    internal static FolderEntry FromSnapshot(FolderSnapshotEntry entry, string? searchRoot = null) => new()
    {
        Name = entry.Name,
        FullPath = entry.FullPath,
        IsDirectory = entry.IsDirectory,
        RelativePath = searchRoot is null ? null : Path.GetRelativePath(searchRoot, entry.FullPath)
    };
}
