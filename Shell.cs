using System;
using System.Diagnostics;
using System.IO;
using System.Threading;
using System.Threading.Tasks;
using Windows.Storage;
using Windows.Storage.Search;
using Windows.System;

namespace FolderDock;

public static class Shell
{
    /// Opens a file with its neighbors so viewers such as Photos can support
    /// arrow-key navigation through the folder, just as File Explorer does.
    /// A plain ShellExecute call omits the NeighboringFilesQuery that these
    /// viewers use to find other files.
    /// Returns false if the launch fails, for example because Launcher rejects
    /// executable files. The caller then falls back to Open().
    public static async Task<bool> OpenWithNeighborsAsync(string path)
    {
        try
        {
            // On Windows 11, Photos ignores NeighboringFilesQuery on a normal
            // launch. Use the same workaround as the Files app when Photos is
            // the default viewer. The ms-photos:viewer URI lets Photos discover
            // neighboring files for arrow-key navigation.
            if (FileAssociation.IsMicrosoftPhotosDefault(Path.GetExtension(path)))
            {
                var uri = new Uri($"ms-photos:viewer?fileName={Uri.EscapeDataString(path)}");
                if (await Launcher.LaunchUriAsync(uri))
                    return true;
                // A stale association can outlive Photos. Try the normal launch path.
            }

            var directory = Path.GetDirectoryName(path);
            if (string.IsNullOrEmpty(directory)) return false;

            var file = await StorageFile.GetFileFromPathAsync(path);
            var folder = await StorageFolder.GetFolderFromPathAsync(directory);
            var options = new LauncherOptions
            {
                // Leave the query unfiltered so the viewer can choose which
                // neighboring files to include. This works with Photos on
                // Windows 10, Movies & TV, and other UWP viewers.
                NeighboringFilesQuery = folder.CreateFileQueryWithOptions(new QueryOptions())
            };
            return await Launcher.LaunchFileAsync(file, options);
        }
        catch (Exception exception)
        {
            // The caller falls back to ShellExecute if the folder is inaccessible,
            // the file disappeared, or Launcher does not support the file type.
            Debug.WriteLine($"FolderDock: neighboring-file launch failed: {exception}");
            return false;
        }
    }

    public static void Open(string path)
    {
        try
        {
            using var process = Process.Start(new ProcessStartInfo
            {
                FileName = path,
                UseShellExecute = true
            });
        }
        catch (Exception exception)
        {
            // The Shell usually shows its own error dialog if the association
            // is broken or the file disappeared before the user clicked it.
            Debug.WriteLine($"FolderDock: shell launch failed: {exception}");
        }
    }

    public static void OpenFolder(string folder) =>
        StartExplorer($"\"{folder}\"");

    public static async Task RevealInExplorerAsync(string path, CancellationToken cancellation)
    {
        try
        {
            await ExplorerSelection.RevealAsync(path, cancellation);
        }
        catch (OperationCanceledException) when (cancellation.IsCancellationRequested) { }
        catch (Exception exception)
        {
            Debug.WriteLine($"FolderDock: selecting the shortcut in Explorer failed: {exception}");
        }
    }

    private static void StartExplorer(string arguments)
    {
        try
        {
            using var process = Process.Start(new ProcessStartInfo
            {
                FileName = "explorer.exe",
                Arguments = arguments,
                UseShellExecute = true
            });
        }
        catch (Exception exception)
        {
            // Some minimal Windows installations lack explorer.exe.
            // A failed attempt to open Explorer should not crash FolderDock.
            Debug.WriteLine($"FolderDock: Explorer launch failed: {exception}");
        }
    }
}
