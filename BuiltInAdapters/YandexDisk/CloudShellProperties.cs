using System;
using System.Runtime.InteropServices;
using System.Runtime.Versioning;

namespace FolderDock.BuiltInAdapters;

[SupportedOSPlatform("windows")]
internal static class CloudShellProperties
{
    private static readonly PropertyKey SyncTransferStatus = new() { fmtid = new("FCEFF153-E839-4CF3-A9E7-EA22832094B8"), pid = 103 };
    private static readonly PropertyKey OfflineAvailability = new() { fmtid = new("A94688B6-7D9F-4570-A648-E3DFC0AB2B3F"), pid = 100 };

    private static readonly PropertyKey ProviderId = new() { fmtid = new("FCEFF153-E839-4CF3-A9E7-EA22832094B8"), pid = 108 };

    public static (uint? Transfer, uint? Availability) Read(string path) =>
        ReadStore(path, static store => (ReadNumber(store, SyncTransferStatus), ReadNumber(store, OfflineAvailability)));

    public static string? ReadProviderId(string path) => ReadStore(path, static store =>
    {
        var key = ProviderId;
        using var value = new PropVariant();
        return store.GetValue(ref key, value) >= 0 ? value.StringValue : null;
    });

    private static T? ReadStore<T>(string path, Func<IPropertyStore, T> read)
    {
        const int apartmentAlreadyInitialized = unchecked((int)0x80010106); // RPC_E_CHANGED_MODE
        var initialization = CoInitializeEx(0, 0);
        if (initialization < 0 && initialization != apartmentAlreadyInitialized) return default;
        IPropertyStore? store = null;
        try
        {
            // GPS_FASTPROPERTIESONLY requests Shell's innate/cache properties.
            // It excludes file-content handlers and offline item recall.
            const uint fastPropertiesOnly = 0x8;
            var iid = typeof(IPropertyStore).GUID;
            if (SHGetPropertyStoreFromParsingName(path, 0, fastPropertiesOnly, in iid, out store) < 0 || store is null)
                return default;
            return read(store);
        }
        finally
        {
            if (store is not null) Marshal.ReleaseComObject(store);
            if (initialization >= 0) CoUninitialize();
        }
    }

    private static uint? ReadNumber(IPropertyStore store, PropertyKey key)
    {
        using var value = new PropVariant();
        return store.GetValue(ref key, value) >= 0 ? value.UInt32Value : null;
    }

    [DllImport("shell32.dll", CharSet = CharSet.Unicode, ExactSpelling = true)]
    private static extern int SHGetPropertyStoreFromParsingName(string path, nint bindContext, uint flags,
        in Guid iid, [MarshalAs(UnmanagedType.Interface)] out IPropertyStore? store);

    [DllImport("ole32.dll", ExactSpelling = true)]
    private static extern int CoInitializeEx(nint reserved, uint flags);

    [DllImport("ole32.dll", ExactSpelling = true)]
    private static extern void CoUninitialize();
}
