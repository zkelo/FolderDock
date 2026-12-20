using System;
using System.Diagnostics;
using System.IO;
using System.Runtime.InteropServices.WindowsRuntime;
using System.Threading;
using System.Threading.Tasks;
using Windows.Storage;
using Windows.Storage.FileProperties;
using Microsoft.UI.Xaml.Media.Imaging;

namespace FolderDock;

internal static class ThumbnailLoader
{
    private const uint ThumbnailSize = 64;

    public static async Task<BitmapSource?> TryGetThumbnailAsync(FolderEntry entry, CancellationToken token)
    {
        using var thumbnail = await TryOpenStorageThumbnailAsync(entry, token);
        if (token.IsCancellationRequested) return null;
        if (thumbnail is null) return await TryGetShellIconAsync(entry.FullPath, token);

        // A registered file type can have a per-item icon even when StorageFile returns a class icon.
        if (!entry.IsDirectory && thumbnail.Type == ThumbnailType.Icon)
        {
            var icon = await TryGetShellIconAsync(entry.FullPath, token);
            if (icon is not null || token.IsCancellationRequested) return icon;
            return await TryDecodeAsync(thumbnail, token);
        }

        var image = await TryDecodeAsync(thumbnail, token);
        if (image is not null || token.IsCancellationRequested) return image;
        return await TryGetShellIconAsync(entry.FullPath, token);
    }

    private static async Task<WriteableBitmap?> TryGetShellIconAsync(string path, CancellationToken token)
    {
        try
        {
            var icon = await Task.Run(() => ShellIcon.Read(path, (int)ThumbnailSize), token);
            if (token.IsCancellationRequested) return null;
            var bitmap = new WriteableBitmap(icon.Width, icon.Height);
            using var stream = bitmap.PixelBuffer.AsStream();
            stream.Write(icon.Pixels, 0, icon.Pixels.Length);
            bitmap.Invalidate();
            return bitmap;
        }
        catch (Exception exception)
        {
            if (!token.IsCancellationRequested)
                Debug.WriteLine($"FolderDock: Shell icon unavailable: {exception}");
            return null;
        }
    }

    private static async Task<BitmapImage?> TryDecodeAsync(StorageItemThumbnail thumbnail, CancellationToken token)
    {
        try
        {
            var image = new BitmapImage();
            await image.SetSourceAsync(thumbnail).AsTask(token);
            return image;
        }
        catch (Exception exception)
        {
            if (!token.IsCancellationRequested)
                Debug.WriteLine($"FolderDock: thumbnail could not be decoded: {exception}");
            return null;
        }
    }

    private static async Task<StorageItemThumbnail?> TryOpenStorageThumbnailAsync(
        FolderEntry entry, CancellationToken token)
    {
        try
        {
            if (entry.IsDirectory)
            {
                var folder = await StorageFolder.GetFolderFromPathAsync(entry.FullPath).AsTask(token);
                return await folder.GetThumbnailAsync(ThumbnailMode.SingleItem, ThumbnailSize).AsTask(token);
            }

            // StorageFile cannot represent these formats. Load their Shell icons directly.
            if (IsShortcut(entry.FullPath))
                return null;

            var file = await StorageFile.GetFileFromPathAsync(entry.FullPath).AsTask(token);
            return await file.GetThumbnailAsync(ThumbnailMode.SingleItem, ThumbnailSize).AsTask(token);
        }
        catch (Exception exception)
        {
            if (!token.IsCancellationRequested)
                Debug.WriteLine($"FolderDock: thumbnail unavailable: {exception}");
            return null;
        }
    }

    private static bool IsShortcut(string path)
    {
        var extension = Path.GetExtension(path.AsSpan());
        return extension.Equals(".lnk", StringComparison.OrdinalIgnoreCase)
            || extension.Equals(".url", StringComparison.OrdinalIgnoreCase)
            || extension.Equals(".wsh", StringComparison.OrdinalIgnoreCase);
    }
}
