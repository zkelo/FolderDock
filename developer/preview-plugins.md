# Developing a built-in FolderDock adapter

**English** · [Русский](preview-plugins.ru.md)

A built-in adapter connects FolderDock to a preview application. When the user presses **Space**, FolderDock sends the full path of the file under the pointer. The viewer reads the file, decides which formats it supports and displays the preview window.

Before writing an adapter, try **Choose an installed application…** in the manager. Does your viewer open a preview when its executable receives a single file path? If so, that option already supports it. A viewer with a dedicated preview command or a local communication channel can have its own C# adapter.

## How FolderDock chooses an adapter

```mermaid
flowchart TD
    Hover["Press Space over a file"] --> Select{"Viewer selected?"}
    Test["Test with a file"] --> Select
    Select -->|No| Off["Preview is off"]
    Select -->|Yes| Adapter["Look up the adapter by saved Id"]
    Adapter -->|Request accepted| Viewer["External viewer displays the file"]
    Adapter -->|Failure| Error["FolderDock explains the error"]
```

| Adapter source | Capability |
| --- | --- |
| [QuickLook](../BuiltInAdapters/QuickLook/) | Sends a toggle request and the path over the running user's QuickLook pipe. Sending the same path again closes its preview. Start QuickLook before testing. |
| [Peek](../BuiltInAdapters/Peek/) | Locates the installed PowerToys Peek executable and passes the file path on its command line. Install PowerToys 0.96 or later. |
| [Executable](../BuiltInAdapters/Executable/) | Launches the executable chosen in the manager and passes the full path as one argument. Spaces and punctuation remain part of that argument. |

## Implement and register an adapter

1. Create a branch and put the adapter's C# source in its own folder under `BuiltInAdapters/`. The main application project compiles it into `FolderDock.exe`. [Application project](../FolderDock.csproj)
2. Implement [IBuiltInPreviewAdapter](../BuiltInAdapters/IBuiltInPreviewAdapter.cs). Give the viewer a display `Name` and a stable, case-sensitive `Id` such as `"ExampleViewer"`. FolderDock saves the ID, so the display name can change. [Saved viewer settings](../FolderDock.Core/PreviewSettings.cs)
3. Register an instance in [BuiltInPreviewCatalog](../BuiltInAdapters/BuiltInPreviewCatalog.cs). The manager lists the new viewer using the catalog.
4. Test selecting your adapter, restoring it from saved settings and opening a file. Its implementation and single catalog entry are the only production changes a standard viewer requires. Update both language versions of this guide. Open a pull request against FolderDock for review by the repository owner. After merging, the adapter ships in the next build that includes it.

### Opening a preview

```csharp
internal interface IBuiltInPreviewAdapter
{
    string Name { get; }
    string Id { get; }
    bool TogglesOnRepeat => false;
    Task ShowAsync(PreviewSettings settings, string file);
    bool? IsViewerProcess(PreviewSettings settings, int processId);
}
```

The saved `preview.mode` field contains `Id` exactly as supplied. IDs must be unique. `Disabled` and `Executable` belong to the built-in Off option and executable picker. If a previously saved viewer ID is no longer registered, FolderDock starts with preview off. `Name` is the viewer's display name. `ShowAsync` receives the requested file's full path. Send it through the viewer's documented interface. For a command-line viewer, put it in `ProcessStartInfo.ArgumentList` as one argument. Report an unavailable viewer to the caller so the manager or popup can explain the failure.

`IsViewerProcess` helps the popup follow the preview when it takes focus. Return `true` for a process identified as the viewer, `false` when you can identify a different process and `null` when the viewer may have passed the request to an unidentified process. The QuickLook adapter can identify the process at the other end of its pipe. Set `TogglesOnRepeat` to `true` for viewers that close their preview when sent the same file again. FolderDock can then repeat that request while the pointer is over a window positively identified as belonging to that viewer.

## Verify the change on Windows

- Select the viewer in **Quick preview with Space**. Click **Test with a file…** and choose a supported file with spaces or non-ASCII characters in its name. Check that the selected viewer displays that exact file.
- Open a folder and press **Space** over a file in grid view, list view and search results. Close the preview and check that you can continue in the same folder. Also try a second preview and the viewer's unavailable case.
- Run the relevant tests and review the Windows build and visual checks on the pull request. Describe the viewer version, the launch method and the Windows checks you performed. [Build and test commands](architecture.md#changes-and-validation) · [Windows visual checks](../.github/workflows/visual.yml)

[Developer guide](README.md) · [User guide](../README.md)
