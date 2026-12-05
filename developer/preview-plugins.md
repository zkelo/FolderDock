# Developing a built-in FolderDock adapter

**English** · [Русский](preview-plugins.ru.md)

A built-in adapter supplies one or both capabilities. A preview adapter sends a file path to an installed viewer when the user presses **Space**. A file status adapter supplies small indicators for files and folders as the popup displays them. Yandex Disk 4.0 is an example of a status adapter that never appears in the viewer menu.

Before writing an adapter, try **Choose an installed application…** in the manager. Does your viewer open a preview when its executable receives a single file path? If so, that option already supports it. A viewer with a dedicated preview command or a local communication channel can have its own C# adapter.

## How FolderDock chooses an adapter

```mermaid
flowchart TD
    Registry["BuiltInAdapterCatalog"] --> Preview["IBuiltInPreviewAdapter"]
    Registry --> Status["IFileStatusAdapter"]
    Space["Space or Test with a file"] --> Preview
    Folder["Open a pinned folder"] --> Status
    Preview --> Viewer["QuickLook, Peek or selected application"]
    Status -->|"Supported folder"| Batch["Read visible item statuses"]
    Batch -->|"Known state"| Badge["Show indicator"]
```

| Adapter source | Capability |
| --- | --- |
| [QuickLook](../BuiltInAdapters/QuickLook/) | Sends a toggle request and the path over the running user's QuickLook pipe. Sending the same path again closes its preview. Start QuickLook before testing. |
| [Peek](../BuiltInAdapters/Peek/) | Locates the installed PowerToys Peek executable and passes the file path on its command line. Install PowerToys 0.96 or later. |
| [Executable](../BuiltInAdapters/Executable/) | Launches the executable chosen in the manager and passes the full path as one argument. Spaces and punctuation remain part of that argument. |
| [Yandex Disk](../BuiltInAdapters/YandexDisk/) | Reads Windows status metadata for items in a registered Yandex Disk 4.0 folder or its subfolders. The popup asks automatically as it displays files and folders. |

## Implement and register an adapter

1. Create a branch and put the adapter's C# source in its own folder under `BuiltInAdapters/`. The main application project compiles it into `FolderDock.exe`. [Application project](../FolderDock.csproj)
2. Choose the capability your adapter supplies. Each capability inherits the `Name` property from `IBuiltInAdapter`. In a viewer’s implementation, give `Id` a stable, case-sensitive value such as `"ExampleViewer"`. FolderDock saves this ID separately from `Name`, so the displayed name can change. A status provider implements `IFileStatusAdapter` and is eligible for automatic selection when a supported folder opens. An adapter that provides both can implement both interfaces. [Common interface](../FolderDock.Core/IBuiltInAdapter.cs) · [Saved viewer settings](../FolderDock.Core/PreviewSettings.cs)
3. Add one instance to the adapter array in `BuiltInAdapterCatalog`. FolderDock derives its preview choices and status providers from the capabilities implemented by that instance. The manager handles the **Off** option and the executable picker. [Adapter registration](../BuiltInAdapters/BuiltInAdapterCatalog.cs)
4. Test selecting your adapter, restoring it from saved settings and opening a file. Its implementation and single catalog entry are the only production changes a standard viewer requires. Update both language versions of this guide. Open a pull request against FolderDock for review by the repository owner. After merging, the adapter ships in the next build that includes it.

### Opening a preview

```csharp
internal interface IBuiltInPreviewAdapter : IBuiltInAdapter
{
    string Id { get; }
    bool TogglesOnRepeat => false;
    Task ShowAsync(PreviewSettings settings, string file);
    bool? IsViewerProcess(PreviewSettings settings, int processId);
}
```

The saved `preview.mode` field contains `Id` exactly as supplied. IDs must be unique. `Disabled` and `Executable` belong to the built-in Off option and executable picker. If a previously saved viewer ID is no longer registered, FolderDock starts with preview off. `Name` is the viewer's display name. `ShowAsync` receives the requested file's full path. Send it through the viewer's documented interface. For a command-line viewer, put it in `ProcessStartInfo.ArgumentList` as one argument. Report an unavailable viewer to the caller so the manager or popup can explain the failure.

`IsViewerProcess` helps the popup follow the preview when it takes focus. Return `true` for a process identified as the viewer, `false` when you can identify a different process and `null` when the viewer may have passed the request to an unidentified process. The QuickLook adapter can identify the process at the other end of its pipe. Set `TogglesOnRepeat` to `true` for viewers that close their preview when sent the same file again. FolderDock can then repeat that request while the pointer is over a window positively identified as belonging to that viewer.

### Reporting file status

```csharp
public interface IFileStatusAdapter : IBuiltInAdapter
{
    bool SupportsFolder(string pinnedFolder, CancellationToken cancellationToken);
    IReadOnlyDictionary<string, FileSyncStatus> ReadStatuses(string pinnedFolder,
        IReadOnlyList<string> paths, CancellationToken cancellationToken);
}
```

`SupportsFolder` receives the original pinned folder even when the user navigates or searches. The service chooses the first adapter that accepts it. `ReadStatuses` runs in the background with batches of requested paths. Use the same path strings as dictionary keys, check cancellation during the batch, and omit entries whose state is unavailable. Read status metadata without opening the file contents. [Status contract](../FolderDock.Core/IFileStatusAdapter.cs) · [Status service](../FolderDock.Core/FileStatusService.cs)

`FileSyncStatus` supports online-only, available locally, always available, waiting to sync, syncing, paused and error. The clock (`Pending`) requires an explicit `STS_NEEDSUPLOAD` or `STS_NEEDSDOWNLOAD` for that item. An active transfer (`STS_TRANSFERRING`) takes precedence and displays `Syncing`. The Windows provider may report only some of these for an individual item. Lack of transfer activity alone does not establish that the item is synchronized. [Status values](../FolderDock.Core/FileSyncStatus.cs) · [Windows transfer flags](https://learn.microsoft.com/en-us/windows/win32/api/shobjidl_core/ne-shobjidl_core-sync_transfer_status)

The Yandex Disk adapter checks the provider name Windows reports for the registered sync root and then reads per-item metadata. Folder names can be changed by the user. For directories, the state describes the directory entry itself and says nothing about whether every file below it is stored locally. Report a live-client test separately from tests that provide simulated status flags or a temporary Windows Cloud Files root. [Windows sync root information](https://learn.microsoft.com/en-us/windows/win32/api/cfapi/ns-cfapi-cf_sync_root_standard_info) · [Yandex Disk 4.0 statuses](https://yandex.com/support/yandex-360/customers/disk/4/windows/en/synchronization/status)

Recursive search includes locally populated Windows Cloud Files folders. It asks Windows for directory entries already on disk and skips junctions and folders that require a provider to fetch their contents. An online-only file already listed in a local directory can still appear in the results.

## Verify the change on Windows

- Select the viewer in **Quick preview with Space**. Click **Test with a file…** and choose a supported file with spaces or non-ASCII characters in its name. Check that the selected viewer displays that exact file.
- Open a folder and press **Space** over a file in grid view, list view and search results. Close the preview and check that you can continue in the same folder. Also try a second preview and the viewer's unavailable case.
- For a status adapter, pin a supported folder and view a known cloud-only file, a locally available file, and a subfolder. Compare the indicators with File Explorer. Repeat in search results and an unrelated pinned folder. An unknown state leaves the indicator empty. Reading status for a cloud-only file should leave it cloud-only.
- Run the relevant tests and review the Windows build and visual checks on the pull request. Describe the viewer version, the launch method and the Windows checks you performed. [Build and test commands](architecture.md#changes-and-validation) · [Windows visual checks](../.github/workflows/visual.yml)

[Developer guide](README.md) · [User guide](../README.md)
