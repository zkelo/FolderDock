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

    // The active edge stays distinct inside a multi-selection and during Ctrl+arrow navigation.
    public double OutlineOpacity
    {
        get
        {
            if (_hasKeyboardFocus) return 1;
            return IsSelected ? 0.65 : 0;
        }
    }

    private bool _hasKeyboardFocus;
    internal void SetKeyboardFocus(bool focused)
    {
        if (_hasKeyboardFocus == focused) return;
        _hasKeyboardFocus = focused;
        PropertyChanged?.Invoke(this, new PropertyChangedEventArgs(nameof(OutlineOpacity)));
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
            PropertyChanged?.Invoke(this, new PropertyChangedEventArgs(nameof(OutlineOpacity)));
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

    internal static FolderEntry FromSnapshot(FolderSnapshotEntry entry, string? searchRoot = null) => new()
    {
        Name = entry.Name,
        FullPath = entry.FullPath,
        IsDirectory = entry.IsDirectory,
        RelativePath = searchRoot is null ? null : Path.GetRelativePath(searchRoot, entry.FullPath)
    };
}
