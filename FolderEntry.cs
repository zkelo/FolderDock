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
    public bool UseFileTypeIcon { get; init; }
    public string? RelativePath { get; init; }
    public string DisplayPath => RelativePath ?? FullPath;
    public Visibility PathVisibility => RelativePath is null ? Visibility.Collapsed : Visibility.Visible;

    private FileSyncStatus? _status;
    public string StatusState => _status?.ToString() ?? string.Empty;
    public string StatusText { get; private set; } = string.Empty;
    public string ToolTipText => _status is null ? DisplayPath : $"{DisplayPath}\n{StatusText}";

    internal void UpdateStatus(FileSyncStatus? status)
    {
        if (_status == status) return;
        _status = status;
        StatusText = status is null ? string.Empty : Loc.Get($"FileStatus_{status}");
        PropertyChanged?.Invoke(this, new(nameof(StatusState)));
        PropertyChanged?.Invoke(this, new(nameof(StatusText)));
        PropertyChanged?.Invoke(this, new(nameof(ToolTipText)));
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

    public static FolderEntry Directory(string path) => new()
    {
        Name = Path.GetFileName(path),
        FullPath = path,
        IsDirectory = true
    };

    public static FolderEntry File(string path) => new()
    {
        Name = Path.GetFileName(path),
        FullPath = path,
        IsDirectory = false
    };
}
