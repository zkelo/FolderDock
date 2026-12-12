using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Runtime.InteropServices.WindowsRuntime;
using System.Threading;
using System.Threading.Tasks;
using Windows.Storage;
using Windows.Storage.FileProperties;
using Microsoft.UI.Xaml.Media.Imaging;

namespace FolderDock;

public sealed class ThumbnailLoader
{
    private const uint ThumbnailSize = 64;
    private CancellationTokenSource? _current;

    /// Cancels the previous load and fetches thumbnails one at a time.
    /// An error leaves that item without a thumbnail and loading continues.
    public async Task LoadAsync(IReadOnlyList<FolderEntry> entries)
    {
        ArgumentNullException.ThrowIfNull(entries);
        CancelPending();
        using var cancellation = new CancellationTokenSource();
        var token = cancellation.Token;
        _current = cancellation;
        try
        {
            foreach (var entry in entries)
            {
                if (token.IsCancellationRequested) return;
                var thumbnail = await TryGetThumbnailAsync(entry, token);
                // The user may have switched folders during the await.
                // Check cancellation again before assigning the thumbnail.
                if (token.IsCancellationRequested) return;
                entry.Thumbnail = thumbnail;
            }
        }
        finally
        {
            if (ReferenceEquals(_current, cancellation)) _current = null;
        }
    }

    /// Cancels background loading, for example when the popup is hidden.
    public void CancelPending()
    {
        // Called on the UI thread. Each load owns disposal after its final await;
        // cancellation must not dispose a source still used by that operation.
        var pending = _current;
        _current = null;
        pending?.Cancel();
    }

    private static async Task<BitmapSource?> TryGetThumbnailAsync(FolderEntry entry, CancellationToken token)
    {
        using var thumbnail = await TryOpenStorageThumbnailAsync(entry);
        if (token.IsCancellationRequested) return null;
        if (thumbnail is null) return await TryGetShellIconAsync(entry.FullPath);

        // A registered file type can have a per-item icon even when StorageFile returns a class icon.
        if (!entry.IsDirectory && thumbnail.Type == ThumbnailType.Icon)
        {
            var icon = await TryGetShellIconAsync(entry.FullPath);
            if (icon is not null || token.IsCancellationRequested) return icon;
            return await TryDecodeAsync(thumbnail);
        }

        var image = await TryDecodeAsync(thumbnail);
        if (image is not null || token.IsCancellationRequested) return image;
        return await TryGetShellIconAsync(entry.FullPath);
    }

    private static async Task<WriteableBitmap?> TryGetShellIconAsync(string path)
    {
        try
        {
            var icon = await Task.Run(() => ShellIcon.Read(path, (int)ThumbnailSize));
            var bitmap = new WriteableBitmap(icon.Width, icon.Height);
            using var stream = bitmap.PixelBuffer.AsStream();
            stream.Write(icon.Pixels, 0, icon.Pixels.Length);
            bitmap.Invalidate();
            return bitmap;
        }
        catch (Exception exception)
        {
            Debug.WriteLine($"FolderDock: Shell icon unavailable: {exception}");
            return null;
        }
    }

    private static async Task<BitmapImage?> TryDecodeAsync(StorageItemThumbnail thumbnail)
    {
        try
        {
            var image = new BitmapImage();
            await image.SetSourceAsync(thumbnail);
            return image;
        }
        catch (Exception exception)
        {
            Debug.WriteLine($"FolderDock: thumbnail could not be decoded: {exception}");
            return null;
        }
    }

    private static async Task<StorageItemThumbnail?> TryOpenStorageThumbnailAsync(FolderEntry entry)
    {
        try
        {
            if (entry.IsDirectory)
            {
                var folder = await StorageFolder.GetFolderFromPathAsync(entry.FullPath);
                return await folder.GetThumbnailAsync(ThumbnailMode.SingleItem, ThumbnailSize);
            }

            // StorageFile cannot represent these formats. Load their Shell icons directly.
            if (Path.GetExtension(entry.FullPath).ToUpperInvariant() is ".LNK" or ".URL" or ".WSH")
                return null;

            var file = await StorageFile.GetFileFromPathAsync(entry.FullPath);
            return await file.GetThumbnailAsync(ThumbnailMode.SingleItem, ThumbnailSize);
        }
        catch (Exception exception)
        {
            Debug.WriteLine($"FolderDock: thumbnail unavailable: {exception}");
            return null;
        }
    }
}
