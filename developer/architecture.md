# Architecture

FolderDock separates application rules from operating-system details. Dependencies
point toward `FolderDock.Core`; the application creates and connects adapters in
`App.xaml.cs`.

| Location | Responsibility | Dependencies |
| --- | --- | --- |
| `FolderDock.Core` | Folder navigation, load/search lifetimes, sort/view preferences, available shortcuts, login startup, update scheduling and release selection | .NET base types and interfaces owned by Core |
| `FolderDock.Infrastructure` | Filesystem access, JSON preferences, GitHub releases, installer downloads and login registration | Core and platform/framework APIs |
| WinUI application | Composition, rendering, input, localization, Windows Shell/WinRT integration, built-in preview plugins | Core, Infrastructure and Windows UI APIs |

Windows Shell helpers remain in the outer application assembly because they share
COM/WinRT integration and window handles. They do not become dependencies of Core.
`WindowsFolderShortcutStore` implements Core's shortcut port; windows call
`PinnedFolderService` instead of enumerating the filesystem themselves. UI layout,
icons and localization remain presentation concerns.

## Application boundaries

- `SettingsService` owns the active preference and the fallback to defaults.
  `JsonSettingsStore` persists `autoInstallUpdates` (default `false`), the optional `defaultView` and the optional `preview` object together. It preserves unrelated JSON fields and replaces the settings file atomically. A failed save retains the active session value. A failed reload keeps that value and any outstanding write. The first load starts with defaults. Invalid sort choices are rejected before the active folder changes.
- [FolderViewPolicy](../FolderDock.Core/FolderViewPolicy.cs) defines the initial view, validates choices and switches between Grid and List. The service validates the current default before changing the active folder so a failed open cannot redirect later writes.
- [FolderPreferences](../FolderDock.Core/FolderPreferences.cs) gives a saved view priority over the default. Switching back to a view that matches the default keeps that explicit choice. Sorting and grouping leave the view preference untouched.
- [FolderPreferencesService](../FolderDock.Core/FolderPreferencesService.cs) reads the current default once per folder open. The popup asks the service to toggle views and renders the result. A refresh keeps the open view. After a failed write the service keeps the choice for that folder and retries when the user selects it again.
- `JsonFolderPreferencesStore` hashes the normalized path to locate each folder’s file. Both stores use [FolderViewJson](../FolderDock.Infrastructure/FolderViewJson.cs) to read and write `grid` and `list`. An unknown global value falls back to the initial view. An unknown folder value reports a read error and leaves the file intact.
- `PinnedFolderService` selects shortcuts whose destination folders still exist.
  The manager reads a snapshot on a worker, keeps the previous list when the store fails and coalesces overlapping refreshes. The Windows store opens and releases each Shell link on the same thread. New links are written to a staging file before publication. **Show shortcut** asks the Shell to open the parent folder and select the shortcut by its item identifier within that folder. If Explorer opens an empty selection while it is still populating its view, FolderDock selects the exact shortcut in the foreground tab once it appears. New input or closing the manager ends this operation. Explorer supplies the Share command in its native context menu.
- [DailyUpdateSchedule](../FolderDock.Core/DailyUpdateSchedule.cs) records attempts and decides when a check is due. [UpdateCheckTimer](../UpdateCheckTimer.cs) asks the coordinator at startup and every five minutes for the lifetime of the resident process, including `--background` launches. A storage error leaves the in-memory deadline intact. The coordinator reports errors through a callback supplied by `App`. Core never writes to the diagnostic log. Daily checks are unconditional. The old `autoCheckUpdates` value is ignored and never opts a user into automatic installation. `JsonUpdateCheckStore` saves the UTC timestamp of the last automatic attempt in the `lastCheckUtc` field of `update-check.json`. The first check is due when there is no previous attempt. Subsequent attempts are due 24 hours apart. If that time passes while FolderDock is stopped or Windows sleeps, a check runs at the next launch or shortly after wake. Manual checks remain available independently of the schedule.
- `UpdateService` compares versions and selects the installer for the running architecture. `UpdateCheckCoordinator` shares one check and automatic download across callers. Closing a window only cancels its wait. Disabling automatic installation cancels an outstanding automatic download. When installation is off, the manager offers the release immediately or when next opened in that session. [ReleaseInfo](../FolderDock.Core/ReleaseInfo.cs) accepts the canonical numeric version with an optional single `v` or `V` prefix. Both the release selector and [GitHub validation](../FolderDock.Infrastructure/InstallerAssetValidation.cs) match installer names through [ReleaseAsset](../FolderDock.Core/ReleaseAsset.cs). The adapter also checks the exact release URL, supported architecture and SHA-256 digest format. The downloader verifies the digest before launch and applies the HTTP timeout to stalled body reads. The launcher observes early Setup failures while the previous process is still alive. Setup uses the running installation’s registered scope and directory and restarts the resident process with `--background`. Windows may require elevation for all-users installations.
- `FolderNavigation` owns root/current folder identity, back history and query
  resets. `FolderLoadSession` and `FolderSearchSession` share cancellation and
  latest-request ownership. Search waits 180 ms by default before reading folders.
- A completion is only a receipt, not permission to render: the UI must check
  `IsCurrent` after awaiting and confirm the window is still showing that folder.
  Cancelling also invalidates results that already completed but have not rendered.

## Build-specific presentation

Only builds with a `FolderDockPullRequest` number compile the [presentation extensions](../PullRequestBuild/) and their localized resource map. The manager uses the display version, while update checks use the numeric version. The PR extension adds a row and label to the folder window and measures it during warmup and resizing. Without these extensions, the compiler removes the optional partial methods and their calls. The shared XAML contains no label or reserved row.

## Taskbar activation

[PopupActivation](../FolderDock.Core/PopupActivation.cs) compares the requested folder with the visible root. Clicking its taskbar button closes the popup even when browsing a child. Windows can dismiss the popup before forwarding that click. For the next 600 ms the same shortcut cannot reopen it. The comparison ignores case and a trailing directory separator. A different shortcut opens immediately. Both this delay and the activation grace period use elapsed time so a wall-clock adjustment cannot extend them. [Boundary tests](../tests/FolderDock.Core.Tests/PopupActivationTests.cs)

## Popup keyboard navigation

On open or folder navigation, the focusable XAML root receives keyboard input. Clicking the search box or pressing **Ctrl+F** focuses the editor. Clicking the folder background or title ends editing and preserves the query. Pin, View and Sort preserve the active item and the start of its selection range. WinUI cancels a click if the pressed button loses focus, including when a user reaches the button with the keyboard first. The popup waits for pointer release on Pin and View before returning arrow navigation to the folder. Sort keeps focus for its flyout. All header buttons expose their localized tooltip as their accessible name.

[PopupArrowNavigation](../FolderDock.Core/PopupArrowNavigation.cs) routes an arrow according to the current focus area. The folder, search box and header buttons each have their own rules. A modified arrow can start a selection in the folder. Otherwise the focused control handles it. The [unit tests](../tests/FolderDock.Core.Tests/PopupArrowNavigationTests.cs) exercise both header layouts, empty results and the boundary between editing and navigation. The rule uses no Windows types.

[PopupWindow.Keyboard.cs](../PopupWindow.Keyboard.cs) translates WinUI input and applies the chosen action. WinUI handles caret movement, selection modifiers and scrolling within a view. [PopupHeaderNavigation](../PopupHeaderNavigation.cs) reads the caret and finds the next available control. It captures the control order once and checks visibility and availability on each move. [FolderItemContainer](../FolderItemContainer.cs) measures the first row.

**Up** from the root, the first list item or any tile in the first row focuses search. The grid compares the focused tile with the first tile in the layout, so scrolling does not turn a later row into the first row. **Down** in search focuses and selects the first displayed item even if another item was selected. With no results, focus stays in search.

**Up** in search focuses Pin. **Left** and **Right** follow the visible controls in header order, including Back inside a subfolder. The search editor keeps these keys while it can move the caret or collapse a selection. **Down** from a button enters the separate search row when present, or the first item when search is inline. The sort menu handles its own arrows.

Switching between grid and list, changing a sort field, and toggling folders-first grouping keep selected entries by full path. The popup captures a visible file or folder and its distance from the top of the viewport, then restores that position in the new order or layout. A visible keyboard-focused item takes priority, followed by a visible selected item and the first visible item. Scrolling away from the selection therefore preserves the reading position. At either end of the list Windows clamps the scroll offset to the available range. The path index covers the entire listing, including offscreen rows.

From the folder root, **Down**, **Right** or **Left** restores the last active item or selects the first one if there is no previous selection. The native grid or list then moves keyboard focus and scrolls the item into view. The popup projects focus changes onto the same selection used for dragging and the Shell menu. **Shift+arrow** selects a range in display order, while **Ctrl+arrow** moves focus independently of the selection.

The list and grid use the same [selection and focus styles](../PopupWindow.xaml). The fill follows `FolderEntry.IsSelected` and the left indicator follows `FolderEntry.HasKeyboardFocus`. Only the focused item gets the indicator, including when **Ctrl+arrow** moves focus outside the selection. List padding belongs to the icon and text so the background spans the row.

## File previews

**Space** previews the keyboard-focused file while the pointer stays in place. Moving the pointer to another file makes it the preview target. The preview cursor position never determines where keyboard navigation resumes, even when **Ctrl+Space** deselects the only selected file. Space in an active text field remains available for typing. A search click records the pointer event position in screen pixels so a later move over a result can target that file even if WinUI was still processing the click. The manager’s **Test with a file…** action obtains a path from the file picker. Both call `PreviewIntegration.ShowAsync` with that path and use the same saved viewer choice.

[PreviewSettingsJson](../FolderDock.Infrastructure/PreviewSettingsJson.cs) maps viewer IDs and validates the stored executable path without probing the disk. [PreviewExecutablePath](../FolderDock.Infrastructure/PreviewExecutablePath.cs) requires the program to exist when it is selected or launched. A temporarily unavailable viewer stays configured.

The [preview catalog](../BuiltInPlugins/BuiltInPreviewCatalog.cs) dispatches requests using the saved viewer ID. [QuickLook](../BuiltInPlugins/QuickLook/QuickLookPlugin.cs) is the only program-specific plugin. It sends the path to the running QuickLook process. The **Choose an installed application…** option uses the stored executable path and passes the file path as a single argument. In both cases, the external viewer reads the file and controls its window. The popup uses process identification to follow focus. Saved process identities combine the process ID with the start time so a recycled ID cannot identify a previous viewer. A plugin that cannot reach its viewer reports the viewer name for the localized recovery message. The popup dismisses its current error dialog when switching folders or closing the window. The manager and settings store use the same registry of viewer IDs as the dispatcher. [Registration and plugin contract](preview-plugins.md)

## Folder loading

[FileSystemFolderEntry](../FolderDock.Infrastructure/FileSystemFolderEntry.cs) enumerates visible entries lazily and checks cancellation. The listing includes all visible direct children and retains both timestamps so sorting a monitored folder can reuse its snapshot. Search stops after 500 matches, then applies the same [ordering rules](../FolderDock.Core/FolderSnapshot.cs). It never descends into reparse points. [Listing tests](../tests/FolderDock.Core.Tests/FolderSnapshotTests.cs)

[PopupWindow.Contents.cs](../PopupWindow.Contents.cs) switches between listing and search results. [FolderContents](../FolderContents.cs) prepares a path index and reuses unchanged rows on a worker. Only the active view receives the rows. Hiding the popup drops the index and its images. [PopupThumbnails](../PopupThumbnails.cs) waits for the first frame and passes visible indices to [ThumbnailWindow](../ThumbnailWindow.cs). See the [performance audit](performance.md) for measurements and limits. [PopupWindow.Header.cs](../PopupWindow.Header.cs) lays out the header and renders sort and view preferences.

The application owns the manager and reusable folder window. A native close releases the folder window so a later activation creates a fresh one. The application loads global settings at startup. Warming the popup does not
read per-folder preferences. Listing and thumbnail requests start after the
popup is shown. Grid and list entries use Windows Storage thumbnails or per-item Shell icons. Shortcut formats such as `.lnk` go directly to the Shell icon lookup. A local `.url` may also provide a custom icon through `IconFile` and `IconIndex`.

## File dragging

`FileDragGesture` is a platform-independent gesture state machine: it owns
pointer identity, the drag threshold and cancellation. `FileDragSource` translates
WinUI mouse events and Windows DPI metrics into that policy. Automatic item
dragging is disabled for both item hosts; the recognized mouse gesture starts
WinUI's asynchronous drag operation on the pressed item container. Until the drag threshold is crossed, the item keeps its normal pointer capture and click behavior.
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
during a drag or Shell context-menu interaction. `PopupWindow.ContextMenu.cs`
rechecks the actual foreground after a menu command, cancellation or failure,
because a deactivation suppressed by the native menu need not repeat on later
outside clicks. Completion respects pinning and dragging, but does not reuse
the initial opening grace period. A temporary null foreground or an owned Shell
dialog keeps dismissal suspended until Windows resolves the foreground. Popup
generation and menu-version guards discard stale completions after another menu,
reopening, hiding or closing. The window also invalidates stale drag completions.
`IFolderChangeSource` belongs to Core; its filesystem adapter reports
changes, while `FolderRefreshController` coalesces notifications before posting work to
the UI queue. Watcher registration runs off the UI thread and stale registrations
are disposed. A read normally starts after registration. If registration takes more than 40 ms, reading proceeds and a follow-up refresh closes the gap. A change to either timestamp or the hidden flag also invalidates the listing. Unhealthy subscriptions are replaced on the next refresh; failed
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
# Query actual Windows Shell formats without moving user files
dotnet test tests/FolderDock.Shell.Tests/FolderDock.Shell.Tests.csproj -c Release
dotnet publish FolderDock.csproj -c Release -r win-x64 -p:Platform=x64
dotnet publish FolderDock.csproj -c Release -r win-arm64 -p:Platform=ARM64
```

The [test workflow](../.github/workflows/tests.yml) runs Core, Infrastructure and Shell tests on Windows x64 and publishes both Windows architectures and their installers. All GitHub Actions jobs run on Windows, including security scans, release preparation and cleanup. The [unattended upgrade test](../scripts/Test-BackgroundUpgrade.ps1) serves a simulated release to an older installed build and verifies that the candidate installer replaces it without opening the manager. A separate test on the disposable x64 runner installs the candidate package, upgrades it into a second directory, verifies the original user’s startup command and uninstalls it. Setup invokes the new executable with `--migrate-startup-from` as the original desktop user after a move. This short-lived process only replaces an existing command matching the previous executable. The [visual workflow](../.github/workflows/visual.yml) exercises the desktop on Windows, including popup placement, shortcut icons, menus and drag-and-drop. The [default view scenario](../scripts/visual/Test-ManagerInteractions.ps1) checks the selected radio button, opens a folder in the running process, then repeats the check after a restart. It waits for the grid tile to settle, clicks it and verifies that the Back button appears before checking the subfolder’s inherited view. [Storage tests](../tests/FolderDock.Infrastructure.Tests/JsonSettingsStoreTests.cs) verify the JSON format separately. Use the [repository architecture review](architecture-review.md) for findings and coverage and the [drag verification guide](drag-verification.md) for additional destinations and input devices. Verify viewer-specific formats and behavior with the external app installed.
