# Developing a file preview adapter

**English** · [Русский](preview-plugins.ru.md)

A preview adapter connects FolderDock to an installed Windows application. When a user points to a file and presses **Space**, FolderDock identifies the file and sends the viewer its full path. The viewer reads it and owns the preview window, supported formats and controls.

Before writing an adapter, try **Choose an installed application…** in the manager. Does your viewer open a preview when its executable receives a single file path? If so, that option already supports it. A viewer with a dedicated preview command or a local communication channel can have its own C# adapter.

## How a request reaches the viewer

```mermaid
flowchart TD
    Popup["Space on a file"] --> Request["PreviewIntegration"]
    Manager["Test with a file"] --> Request
    Request --> Catalog["BuiltInPreviewCatalog in FolderDock.exe"]
    Catalog --> QL["QuickLook adapter"]
    Catalog --> Peek["Peek adapter"]
    Catalog --> Exe["Executable adapter"]
    QL -->|"Local Windows pipe"| Viewer["Installed viewer"]
    Peek -->|"Peek command line"| Viewer
    Exe -->|"One file path argument"| Viewer
```

| Adapter source | What it sends |
| --- | --- |
| [QuickLook](../BuiltInAdapters/QuickLook/) | Sends a toggle request and the path over the running user's QuickLook pipe. Sending the same path again closes its preview. Start QuickLook before testing. |
| [Peek](../BuiltInAdapters/Peek/) | Locates the installed PowerToys Peek executable and passes the file path on its command line. Install PowerToys 0.96 or later. |
| [Executable](../BuiltInAdapters/Executable/) | Launches the executable chosen in the manager and passes the full path as one argument. Spaces and punctuation remain part of that argument. |

## Implement and register an adapter

1. Create a branch for your change. Add a directory under `BuiltInAdapters/` named after the viewer and put its C# implementation there. These files are compiled by the main application project into `FolderDock.exe`. The external viewer remains a separate application. [Application project](../FolderDock.csproj)
2. Give the viewer its own member in `PreviewMode` and implement `IBuiltInPreviewAdapter`. Keep viewer-specific launch and process detection in this directory. [Preview modes](../FolderDock.Core/PreviewSettings.cs) · [Adapter interface](../BuiltInAdapters/IBuiltInPreviewAdapter.cs)
3. Add an instance to `BuiltInPreviewCatalog`. The manager builds the viewer list from this catalog. A standard adapter becomes available through this registration. The **Off** setting and the installed-executable picker are handled by the manager. [Adapter registration](../BuiltInAdapters/BuiltInPreviewCatalog.cs)
4. Include tests and update the viewer table in this guide in both languages. Open a pull request against FolderDock for review by the repository owner. After the change is merged, the adapter ships in the next build that includes it.

```csharp
internal interface IBuiltInPreviewAdapter
{
    PreviewMode Mode { get; }
    string Name { get; }
    Task ShowAsync(PreviewSettings settings, string file);
    bool? IsViewerProcess(PreviewSettings settings, int processId);
}
```

`Mode` identifies the saved choice. `Name` is the viewer's display name. `ShowAsync` receives the requested file's full path. Send it through the viewer's documented interface. For a command-line viewer, put it in `ProcessStartInfo.ArgumentList` as one argument. Report an unavailable viewer to the caller so the manager or popup can explain the failure.

`IsViewerProcess` helps the popup follow the preview when it takes focus. Return `true` for a process identified as the viewer, `false` when you can identify a different process and `null` when the viewer may have passed the request to an unidentified process. The QuickLook adapter can identify the process at the other end of its pipe.

## Verify the change on Windows

- Select the viewer in **Quick preview with Space**. Click **Test with a file…** and choose a supported file with spaces or non-ASCII characters in its name. Check that the selected viewer displays that exact file.
- Open a folder and press **Space** over a file in grid view, list view and search results. Close the preview and check that you can continue in the same folder. Also try a second preview and the viewer's unavailable case.
- Run the relevant tests and review the Windows build and visual checks on the pull request. Describe the viewer version, the launch method and the Windows checks you performed. [Build and test commands](architecture.md#changes-and-validation) · [Windows visual checks](../.github/workflows/visual.yml)

[Developer guide](README.md) · [User guide](../README.md)
