using System;
using System.Drawing;
using System.Runtime.InteropServices;
using System.Threading;
using System.Threading.Tasks;

namespace FolderDock;

internal sealed record ShellIcon(int Width, int Height, byte[] Pixels)
{
    private static readonly Guid Pbgra32 = new("6fddc324-4e03-4bfe-b185-3d77768dc910");

    private static readonly SemaphoreSlim InternetIconReader = new(1, 1);

    internal static async Task<ShellIcon> ReadAsync(string path, int size, CancellationToken token)
    {
        // Concurrent requests to the Internet Shortcut handler can return blank icons.
        // Serialize only that handler and let obsolete requests leave the queue on scroll.
        var internetShortcut = path.EndsWith(".url", StringComparison.OrdinalIgnoreCase);
        if (internetShortcut) await InternetIconReader.WaitAsync(token).ConfigureAwait(false);
        try
        {
            return await Task.Run(() => Read(path, size), token).ConfigureAwait(false);
        }
        finally
        {
            if (internetShortcut) InternetIconReader.Release();
        }
    }

    internal static ShellIcon Read(string path, int size)
    {
        var internetIcon = InternetShortcutIcon.TryRead(path, size);
        if (internetIcon is not null) return internetIcon;

        var interfaceId = typeof(IShellItemImageFactory).GUID;
        SHCreateItemFromParsingName(path, IntPtr.Zero, ref interfaceId, out var factory);
        try
        {
            // Ask for the item itself so Explorer can apply its per-shortcut icon.
            const uint iconOnly = 0x4; // SIIGBF_ICONONLY
            factory.GetImage(new Size(size, size), iconOnly, out var bitmap);
            try { return CopyPixels(bitmap, isIcon: false); }
            finally { DeleteObject(bitmap); }
        }
        finally { Marshal.ReleaseComObject(factory); }
    }

    internal static ShellIcon CopyIcon(IntPtr icon) => CopyPixels(icon, isIcon: true);

    private static ShellIcon CopyPixels(IntPtr handle, bool isIcon)
    {
        // WIC handles both modern alpha icons and icons with a separate transparency mask.
        IntPtr factory = IntPtr.Zero, bitmap = IntPtr.Zero, source = IntPtr.Zero;
        try
        {
            WICCreateImagingFactory_Proxy(0x0236, out factory);
            if (isIcon)
                IWICImagingFactory_CreateBitmapFromHICON_Proxy(factory, handle, out bitmap);
            else
                IWICImagingFactory_CreateBitmapFromHBITMAP_Proxy(factory, handle, IntPtr.Zero,
                    1 /* WICBitmapUsePremultipliedAlpha */, out bitmap);
            WICConvertBitmapSource(Pbgra32, bitmap, out source);
            IWICBitmapSource_GetSize_Proxy(source, out int width, out int height);
            var pixels = new byte[checked(width * height * 4)];
            IWICBitmapSource_CopyPixels_Proxy(source, IntPtr.Zero, width * 4, pixels.Length, pixels);
            if (!isIcon) RestoreUnusedAlpha(pixels);
            return new ShellIcon(width, height, pixels);
        }
        finally
        {
            if (source != IntPtr.Zero) Marshal.Release(source);
            if (bitmap != IntPtr.Zero) Marshal.Release(bitmap);
            if (factory != IntPtr.Zero) Marshal.Release(factory);
        }
    }

    private static void RestoreUnusedAlpha(byte[] pixels)
    {
        // Old handlers can return BGRX rather than premultiplied BGRA.
        bool hasColor = false;
        for (int i = 0; i < pixels.Length; i += 4)
        {
            if (pixels[i + 3] != 0) return;
            hasColor |= (pixels[i] | pixels[i + 1] | pixels[i + 2]) != 0;
        }
        if (!hasColor) return;
        for (int i = 3; i < pixels.Length; i += 4) pixels[i] = 255;
    }

    [ComImport, Guid("BCC18B79-BA16-442F-80C4-8A59C30C463B")]
    [InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    private interface IShellItemImageFactory
    {
        void GetImage(Size size, uint flags, out IntPtr bitmap);
    }

    [DllImport("shell32.dll", CharSet = CharSet.Unicode, ExactSpelling = true, PreserveSig = false)]
    private static extern void SHCreateItemFromParsingName(string path, IntPtr bindContext,
        ref Guid interfaceId, [MarshalAs(UnmanagedType.Interface)] out IShellItemImageFactory factory);

    [DllImport("windowscodecs.dll", ExactSpelling = true, PreserveSig = false)]
    private static extern void WICCreateImagingFactory_Proxy(uint sdkVersion, out IntPtr factory);

    [DllImport("windowscodecs.dll", ExactSpelling = true, PreserveSig = false)]
    private static extern void IWICImagingFactory_CreateBitmapFromHICON_Proxy(IntPtr factory,
        IntPtr icon, out IntPtr bitmap);

    [DllImport("windowscodecs.dll", ExactSpelling = true, PreserveSig = false)]
    private static extern void IWICImagingFactory_CreateBitmapFromHBITMAP_Proxy(IntPtr factory,
        IntPtr bitmap, IntPtr palette, uint alphaOption, out IntPtr source);

    [DllImport("windowscodecs.dll", ExactSpelling = true, PreserveSig = false)]
    private static extern void WICConvertBitmapSource(in Guid pixelFormat, IntPtr bitmap, out IntPtr source);

    [DllImport("windowscodecs.dll", ExactSpelling = true, PreserveSig = false)]
    private static extern void IWICBitmapSource_GetSize_Proxy(IntPtr source, out int width, out int height);

    [DllImport("windowscodecs.dll", ExactSpelling = true, PreserveSig = false)]
    private static extern void IWICBitmapSource_CopyPixels_Proxy(IntPtr source, IntPtr rect,
        int stride, int bufferSize, [Out] byte[] pixels);

    [DllImport("gdi32.dll")]
    private static extern bool DeleteObject(IntPtr bitmap);
}
