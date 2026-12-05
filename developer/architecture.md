# Architecture

FolderDock separates application rules from operating-system details. Dependencies
point toward `FolderDock.Core`; the application creates and connects adapters in
`App.xaml.cs`.

| Location | Responsibility | Dependencies |
| --- | --- | --- |
| `FolderDock.Core` | Folder navigation, load/search lifetimes, sort/view preferences, available shortcuts, login startup and update selection | .NET base types and interfaces owned by Core |
| `FolderDock.Infrastructure` | Filesystem access, JSON preferences, GitHub releases, installer downloads and login registration | Core and platform/framework APIs |
| WinUI application | Composition, rendering, input, localization, Windows Shell/WinRT integration, built-in preview and file status adapters | Core, Infrastructure and Windows UI APIs |

Windows Shell helpers remain in the outer application assembly because they share
COM/WinRT integration and window handles. They do not become dependencies of Core.
`WindowsFolderShortcutStore` implements Core's shortcut port; windows call
`PinnedFolderService` instead of enumerating the filesystem themselves. UI layout,
icons and localization remain presentation concerns.

## Application boundaries

- `SettingsService` owns the active preference and the fallback to defaults.
  `JsonSettingsStore` persists `autoCheckUpdates` and the optional `preview` object together. It preserves unrelated JSON fields and replaces the settings file atomically. A failed save retains the active session value.
- `FolderPreferencesService` loads sort order, folders-first grouping and view for the current folder on
  navigation. `JsonFolderPreferencesStore` resolves that folder's individual file
  by hashing its normalized path. Refreshing the listing reuses the active values.
- `PinnedFolderService` selects shortcuts whose destination folders still exist.
  The Windows adapter reads and writes `.lnk` files and owns COM resources.
- `UpdateService` compares versions and selects the installer for the injected
  architecture. Release parsing, HTTP requests, downloading and process execution
  are separate adapters. Only a user-confirmed update invokes installation.
  Typed update failures are localized by the presentation layer.
- `FolderNavigation` owns root/current folder identity, back history and query
  resets. `FolderLoadSession` and `FolderSearchSession` share cancellation and
  latest-request ownership. Search waits 180 ms by default before reading folders.
- A completion is only a receipt, not permission to render: the UI must check
  `IsCurrent` after awaiting and confirm the window is still showing that folder.
  Cancelling also invalidates results that already completed but have not rendered.

## File previews

The popup resolves the file under the pointer in the grid, list or search results. Space in an active text field remains available for typing. The manager’s **Test with a file…** action obtains a path from the file picker. Both call `PreviewIntegration.ShowAsync` with that path and use the same saved viewer choice.

The main application dispatches the request through the registered `IBuiltInPreviewAdapter` for the selected mode. [QuickLook](../BuiltInAdapters/QuickLook/), [Peek](../BuiltInAdapters/Peek/) and the [installed-executable adapter](../BuiltInAdapters/Executable/) are C# source folders compiled into `FolderDock.exe`. The app uses the adapter’s process identification to follow the preview when it receives focus. The external application reads the file and controls the preview window. The manager and settings store use the same registered viewer IDs as the dispatcher. Each preview adapter supplies its stable ID and can declare that sending the same file again toggles its preview. [Registration and adapter contract](preview-plugins.md)

## File status indicators

The app registers the C# adapters once in `BuiltInAdapterCatalog`. It exposes preview and file status as independent capabilities. An adapter may implement either or both. `FileStatusService` chooses the first registered status provider that recognizes the pinned folder. A `FileStatusScope` reads statuses for batches of paths in that scope. Status reads run in the background and accept cancellation so a previous folder or search cannot supply indicators for new entries. [Status provider interface](../FolderDock.Core/IFileStatusAdapter.cs) · [Built-in registration](../BuiltInAdapters/BuiltInAdapterCatalog.cs)

Yandex Disk 4.0 is a status provider. It recognizes Windows-registered sync folders and reads available item metadata. The popup draws a small status indicator for each supported entry in the grid, list or search results and leaves unknown states blank. The thumbnail loader uses a file-type icon for items whose Windows attributes indicate that accessing the contents could recall them. [Yandex Disk status meanings](https://yandex.com/support/yandex-360/customers/disk/4/windows/en/synchronization/status)

## Folder loading

The application loads global settings at startup. Warming the popup does not
read per-folder preferences. Listing and thumbnail requests start after the
popup is shown. Grid and list entries use Windows Storage thumbnails or per-item Shell icons. Shortcut formats such as `.lnk` go directly to the Shell icon lookup. A local `.url` may also provide a custom icon through `IconFile` and `IconIndex`.

## File dragging

`FileDragGesture` is a platform-independent gesture state machine: it owns
pointer identity, the drag threshold and cancellation. `FileDragSource` translates
WinUI mouse events and Windows DPI metrics into that policy. Automatic item
dragging is disabled for both item hosts; the recognized mouse gesture starts
WinUI's asynchronous drag operation on the pressed item container.
Ordinary clicks remain single-click actions; the release after a drag cannot
open the source item.

`IFileDragDrop` is a presentation-side port because it accepts a WinUI source
element and pointer. `ShellDragDrop` uses `UIElement.StartDragAsync` so WinUI owns
pointer release and cancellation. `ShellSelection` obtains the Shell `IDataObject`
or context menu for the selected paths. `ShellDataPackage` bridges the data object into the drag's `DataPackage` through
`IDataObjectProvider`, preserving native file and shortcut identity. Windows owns
modifier keys, destination negotiation and filesystem operations.
Neither Core nor the UI deletes sources based on a returned drop effect.

The Windows App SDK package is pinned to `1.8.260921001` because older runtime versions
can crash when the finalizer releases a completed native drag operation
([upstream issue](https://github.com/microsoft/microsoft-ui-xaml/issues/10948)).
Interactive acceptance and remaining target limitations are recorded in
[drag verification](drag-verification.md).

Windows Shell tests consume the production package through `IDataObjectProvider`
after releasing the source wrapper and forcing collection. They check native
file formats and real filesystem drop-target operations without launching WinUI.

`PopupSession` owns dismissal policy, including keeping an unpinned popup alive
during a drag. The window invalidates stale drag completions when it is reopened
or hidden. `IFolderChangeSource` belongs to Core; its filesystem adapter reports
changes, while `FolderRefreshController` marshals and coalesces notifications on
the UI queue. Watcher registration runs off the UI thread and stale registrations
are disposed. Unhealthy subscriptions are replaced on the next refresh; failed
registration remains a graceful fallback. Recursive observation is enabled for
search results only.

## Changes and validation

Add application decisions to Core and introduce an interface only for a real
external dependency. Implement that dependency in an outer adapter and wire it
in `App`. Do not introduce HTTP, persistence formats, registry access, processes,
native imports or UI framework types into Core.

Architecture tests inspect assembly references and metadata to enforce those
boundaries. Behavioral tests cover cancellation races, navigation, preference
fallbacks, shortcut selection, release responses and installer staging with fakes
and temporary directories; they do not install updates or edit real settings.

```powershell
dotnet test tests/FolderDock.Core.Tests/FolderDock.Core.Tests.csproj -c Release
dotnet test tests/FolderDock.Infrastructure.Tests/FolderDock.Infrastructure.Tests.csproj -c Release
# Windows only: query actual Shell formats without moving user files
dotnet test tests/FolderDock.Shell.Tests/FolderDock.Shell.Tests.csproj -c Release
dotnet publish FolderDock.csproj -c Release -r win-x64 -p:Platform=x64
dotnet publish FolderDock.csproj -c Release -r win-arm64 -p:Platform=ARM64
```

The [test workflow](../.github/workflows/tests.yml) runs Core and Infrastructure tests on Ubuntu and Windows x64, runs native Shell tests on Windows x64, and publishes both Windows architectures and their installers. The [visual workflow](../.github/workflows/visual.yml) exercises the desktop on Windows, including popup placement, shortcut icons, menus and drag-and-drop. Use the [drag verification guide](drag-verification.md) for additional destinations and input devices. Verify viewer-specific formats and behavior with the external app installed.
