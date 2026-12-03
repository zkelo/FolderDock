using System;
using System.ComponentModel;
using System.Drawing;
using System.Runtime.InteropServices;

namespace FolderDock;

internal sealed record ShellIcon(int Width, int Height, byte[] Pixels)
{
    internal static ShellIcon Read(string path, int size)
    {
        var interfaceId = typeof(IShellItemImageFactory).GUID;
        SHCreateItemFromParsingName(path, IntPtr.Zero, ref interfaceId, out var factory);
        try
        {
            // Ask for the item itself so Explorer can apply its per-shortcut icon.
            const uint iconOnly = 0x4; // SIIGBF_ICONONLY
            factory.GetImage(new Size(size, size), iconOnly, out var bitmap);
            try { return CopyPixels(bitmap); }
            finally { DeleteObject(bitmap); }
        }
        finally { Marshal.ReleaseComObject(factory); }
    }

    private static ShellIcon CopyPixels(IntPtr bitmap)
    {
        var dc = CreateCompatibleDC(IntPtr.Zero);
        if (dc == IntPtr.Zero) throw new Win32Exception();
        try
        {
            var header = new BitmapInfoHeader { Size = (uint)Marshal.SizeOf<BitmapInfoHeader>() };
            if (GetDIBits(dc, bitmap, 0, 0, null, ref header, 0) == 0)
                throw new Win32Exception();

            var sourceBitCount = header.BitCount;
            var height = Math.Abs(header.Height);
            var pixels = new byte[checked(header.Width * height * 4)];
            // A negative height requests top-down BGRA for the WinUI pixel buffer.
            header = new BitmapInfoHeader
            {
                Size = header.Size, Width = header.Width, Height = -height, Planes = 1, BitCount = 32
            };
            if (GetDIBits(dc, bitmap, 0, (uint)height, pixels, ref header, 0) != height)
                throw new Win32Exception();

            // Older Shell handlers may return RGB with an unused fourth byte.
            if (sourceBitCount < 32)
            {
                for (int alpha = 3; alpha < pixels.Length; alpha += 4) pixels[alpha] = 255;
            }
            return new ShellIcon(header.Width, height, pixels);
        }
        finally { DeleteDC(dc); }
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct BitmapInfoHeader
    {
        public uint Size;
        public int Width, Height;
        public ushort Planes, BitCount;
        public uint Compression, SizeImage;
        public int XPelsPerMeter, YPelsPerMeter;
        public uint ClrUsed, ClrImportant;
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

    [DllImport("gdi32.dll", SetLastError = true)]
    private static extern IntPtr CreateCompatibleDC(IntPtr dc);

    [DllImport("gdi32.dll", SetLastError = true)]
    private static extern int GetDIBits(IntPtr dc, IntPtr bitmap, uint firstLine, uint lineCount,
        [Out] byte[]? pixels, ref BitmapInfoHeader info, uint colorUse);

    [DllImport("gdi32.dll")]
    private static extern bool DeleteDC(IntPtr dc);

    [DllImport("gdi32.dll")]
    private static extern bool DeleteObject(IntPtr bitmap);
}
