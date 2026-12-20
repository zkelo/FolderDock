using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Runtime.InteropServices;
using System.Security;
using System.Threading;
using FolderDock.Core;

namespace FolderDock;

/// Adapts the application's shortcut directory and Windows Shell links.
internal sealed class WindowsFolderShortcutStore : IFolderShortcutStore
{
    private const int MaxConcurrentLinkReads = 4;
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
            // Each worker owns a complete COM link lifetime. Preserve directory order
            // regardless of which link finishes first.
            return Directory.EnumerateFiles(_directory, "*.lnk")
                .AsParallel().AsOrdered()
                .WithDegreeOfParallelism(MaxConcurrentLinkReads)
                .WithCancellation(cancellationToken)
                .Select(path => ReadShortcut(path, cancellationToken))
                .OfType<FolderShortcut>()
                .ToArray();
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

    private static FolderShortcut? ReadShortcut(string path, CancellationToken cancellationToken)
    {
        cancellationToken.ThrowIfCancellationRequested();
        return ShellFolderLink.ReadFolder(path) is { } folder ? ToShortcut(path, folder) : null;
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
        exception is IOException or UnauthorizedAccessException or SecurityException or COMException ||
        (exception is AggregateException aggregate && aggregate.InnerExceptions.All(IsStorageFailure));
}
