using System;
using System.Collections.Generic;
using System.IO;
using System.Runtime.InteropServices;
using System.Security;
using System.Threading;
using FolderDock.Core;

namespace FolderDock;

/// Adapts the application's shortcut directory and Windows Shell links.
internal sealed class WindowsFolderShortcutStore : IFolderShortcutStore
{
    private readonly string _directory;
    private readonly Func<string, string, string> _createShortcut;

    public WindowsFolderShortcutStore(string directory, Func<string, string, string> createShortcut)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(directory);
        _directory = directory;
        _createShortcut = createShortcut ?? throw new ArgumentNullException(nameof(createShortcut));
    }

    public IReadOnlyList<FolderShortcut> ReadAll(CancellationToken cancellationToken = default)
    {
        cancellationToken.ThrowIfCancellationRequested();
        try
        {
            var shortcuts = new List<FolderShortcut>();
            foreach (var path in Directory.EnumerateFiles(_directory, "*.lnk"))
            {
                cancellationToken.ThrowIfCancellationRequested();
                var folder = ShellFolderLink.ReadFolder(path);
                if (folder is not null)
                    shortcuts.Add(ToShortcut(path, folder));
            }
            return shortcuts;
        }
        catch (DirectoryNotFoundException) when (!File.Exists(_directory))
        {
            return Array.Empty<FolderShortcut>();
        }
        catch (Exception exception) when (IsStorageFailure(exception))
        {
            throw new FolderShortcutException(exception.Message, exception);
        }
    }

    public bool FolderExists(string folderPath) => Directory.Exists(folderPath);

    public FolderShortcut Create(string folderPath)
    {
        try
        {
            return ToShortcut(_createShortcut(folderPath, _directory), folderPath);
        }
        catch (Exception exception) when (IsStorageFailure(exception))
        {
            throw new FolderShortcutException(exception.Message, exception);
        }
    }

    private static FolderShortcut ToShortcut(string path, string folder) =>
        new(Path.GetFileNameWithoutExtension(path), folder, path);

    private static bool IsStorageFailure(Exception exception) =>
        exception is IOException or UnauthorizedAccessException or SecurityException or COMException;
}
