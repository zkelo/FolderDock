using System;
using System.Runtime.InteropServices;

namespace FolderDock;

// ShellFolderLink and WindowAumid share the Windows property-store ABI.

[StructLayout(LayoutKind.Sequential, Pack = 4)]
internal struct PropertyKey
{
    public Guid fmtid;
    public uint pid;

    public static PropertyKey AppUserModelId => new()
    {
        fmtid = new Guid("9F4C2855-9F79-4B39-A8D0-E1D42DE1D5F3"),
        pid = 5
    };

    public static PropertyKey LinkArguments => new()
    {
        fmtid = new Guid("436F2667-14E2-4FEB-B30A-146C53B5B674"),
        pid = 100
    };
}

[StructLayout(LayoutKind.Explicit, Size = 24)] // Native PROPVARIANT size on the supported x64 and ARM64 targets.
internal sealed class PropVariant : IDisposable
{
    [FieldOffset(0)] private ushort vt;
    [FieldOffset(8)] private IntPtr ptr;
    private const ushort UnicodeString = 31; // VT_LPWSTR

    public string? StringValue => vt == UnicodeString ? Marshal.PtrToStringUni(ptr) : null;

    public static PropVariant FromString(string value) => new()
    {
        vt = UnicodeString,
        ptr = Marshal.StringToCoTaskMemUni(value)
    };

    public void Dispose() => PropVariantClear(this);

    [DllImport("ole32.dll", ExactSpelling = true)]
    private static extern int PropVariantClear([In, Out] PropVariant value);
}

[ComImport, InterfaceType(ComInterfaceType.InterfaceIsIUnknown),
 Guid("886D8EEB-8CF2-4446-8D02-CDBA1DBDCF99")]
internal interface IPropertyStore
{
    void GetCount(out uint cProps);
    void GetAt(uint iProp, out PropertyKey pkey);
    void GetValue(ref PropertyKey key, [Out] PropVariant pv);
    void SetValue(ref PropertyKey key, [In] PropVariant pv);
    void Commit();
}
