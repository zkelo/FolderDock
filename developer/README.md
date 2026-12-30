![App logo](../Assets/FolderDock.png)

# FolderDock developer guide

**English** | [Русский](README.ru.md)

Back to the [user guide](../README.md). See the [plugin guide](preview-plugins.md) for the C# interfaces, registration, tests and pull request workflow. The [architecture guide](architecture.md) describes the layer boundaries. See the [architecture review](architecture-review.md) for audit findings and the [drag verification guide](drag-verification.md) for Windows integration checks.

Folders on the Windows 11 taskbar — like the macOS Dock. Click a pinned folder icon to open its contents in a grid or list beside the taskbar on that monitor.

This project is maintained entirely by AI models.

## Features

- **Pin any folder** to the taskbar via a shortcut with its own AppUserModelID — every folder gets a separate button, they never group with each other.
- **Popup at any taskbar edge.** Folders open toward the desktop from the top, bottom, left or right taskbar and use that monitor’s display scale. Use the header button to switch between thumbnails and a compact list.
- **Sort each folder separately.** Open **Sort by** in the popup header and choose **Name**, **Date added**, or **Date modified**. **Folders first** is on by default. Clear it to sort files and folders together. Names sort alphabetically and both date options show the newest items first. FolderDock remembers both choices for each folder. **Date added** uses the Windows creation time, which can stay the same when you move a file.
- **Recursive search** in grid and list views: a nonempty query searches file and folder names in the current folder and its subfolders by a case-insensitive substring, in the background after a short typing delay. Relative paths appear in the list and in grid/list item tooltips; results are limited to the first 500 matches. Hidden items and inaccessible subfolders are skipped; directory links and junctions can match but are not followed. The popup reports incomplete searches and the result limit. Clearing the query restores the current folder's contents. Opening or reopening a folder gives keyboard focus to the folder. Arrow keys select items in display order. Shift extends the selection and Enter opens the focused item. Clicking the search box or pressing **Ctrl+F** starts text entry; the query clears when navigating to another folder or reopening the popup. Changing the query, navigating, or hiding the popup cancels the previous search.
- **Adaptive search field**: the search box shares the folder-title row when the complete title and header controls fit; otherwise it moves to a separate row below.
- Click a file → opens with the default app, passing **folder context** (`NeighboringFilesQuery`) to supported viewers so they can browse neighboring files. Windows Photos uses its viewer URI when it is the default app. If these launch methods fail, the app falls back to the normal shell launch. Popup closes unless pinned.
- Click a subfolder → navigate inside right in the popup; a **Back** button returns to the previous folder in navigation history.
- **Select several items with the mouse.** In the grid or list, hold the left mouse button on empty space (or the left margin) and drag a rectangle across the items. Hold **Ctrl** to add to the selection. Drag a selected item or right-click it to act on the whole group.
- **Native file drag-and-drop**: drag an item with the mouse from the grid, list, or search results into Explorer, the desktop, the Recycle Bin, or applications that accept file drops. Files of any extension, folders, and shortcuts are transferred as actual Shell items; `.lnk` and `.url` files remain shortcuts. Windows selects the default operation and handles **Ctrl** (copy), **Shift** (move), **Ctrl+Shift** (shortcut), and **Esc** (cancel), including modifier changes during the drag. The popup stays open throughout the gesture and refreshes after file operations, including deferred moves. Each destination decides which items it accepts. In Notepad++, drop on the tab strip; the editor pane rejected file drops in verification. See the [tested targets and limitations](drag-verification.md).
- **Explorer context menu.** Windows supplies the available commands for the selected item, including installed extensions and sharing when available. Right-click a manager row to act on its shortcut, for example to delete it. **Show shortcut** selects the file in Explorer, where **F2** renames it.
- "Open in Explorer" button.
- **Pin the popup** with the button in its header to keep it open and on top when clicking outside, opening files, or choosing "Open in Explorer". Pinning survives navigation and grid/list changes, and resets each time a popup opens, including for another folder.
- Click outside an unpinned window → popup closes (flyout behavior).
- Close with the header's **Close** button or another click on the taskbar icon, even when pinned. **Esc** clears a nonempty search first; with the search empty, it closes the popup.
- The manager refreshes its pinned-folder list in the background when the window opens or regains focus. Shortcuts whose target folders have been deleted are filtered out.
- **Updates from GitHub Releases.** The resident process checks every 24 hours, including after a `--background` launch. A missed check runs at the next launch or shortly after wake. **Download and install updates automatically** lets the application download, verify and install updates with the manager open or closed. Otherwise the manager asks for confirmation now or on its next opening during that session. **Check for updates** uses the same installation preference and bypasses the daily interval.
- Launching from the app's own shortcut (Start Menu) keeps its own taskbar identity — it never masquerades as one of the pinned folders.
- **Native Windows Acrylic** in the manager and folder popup, with rounded content surfaces and translucent edges. The blurred colors come from the desktop and windows behind FolderDock, so their appearance varies with the background.
- **System accent and theme**: controls and highlights follow the Windows accent color and light/dark theme. Windows supplies accessible solid-color fallbacks when transparency is disabled, a contrast theme is active, or Acrylic cannot be rendered.
- Windows 11 rounded popup corners and no Alt-Tab entry. The popup normally stays on top and yields to the external viewer during preview.
- **Faster first opening after Windows sign-in**: the first normal launch enables background startup for the current user. At sign-in the app prepares a hidden folder window, without opening the manager or reading any folders. Disable “Start in the background when I sign in” in the manager; Windows Startup Apps can also disable it separately. Closing the manager leaves the prepared process resident.
- **Large folders.** The active view displays every visible entry. Sorting can reuse the current snapshot. Thumbnails load for the visible rows first, then for up to one page on either side. See the [performance audit and measurement procedure](performance.md).
- Single-instance: repeated launches are redirected to the running instance (AppInstance redirect).

## Installation

Grab `FolderDock-Setup-<version>-<arch>.exe` from [Releases](https://github.com/zkelo/FolderDock/releases) and run it. The installer lets you pick the install folder, optionally creates a Start Menu group, and silently removes the previous version registered in the selected installation scope. A current-user upgrade must run without elevation. Choosing a different scope keeps the other installation. Setup and older FolderDock uninstallers may close any accessible process named `FolderDock.exe`, including a copy running from another directory.

A push to `main` creates a release when it changes the application, its build inputs, or the installer. Changes limited to CI, tests, or documentation skip publication.

Installers are available for **x64** and **ARM64**. Releases publish only `FolderDock-Setup-<version>-x64.exe` and `FolderDock-Setup-<version>-arm64.exe`; portable application archives are not attached.

### Pull request builds

Each successful PR build publishes two Windows installers, one for **x64** and one for **ARM64**, for up to 3 days. Open the PR's **Checks**, select **Unit and integration tests and builds**, and follow the download links in the run summary or choose a file under **Artifacts**. Sign in to GitHub to download. Artifact names include the PR number, architecture, package type, workflow run number, and attempt; the summary records the tested merge commit.

PR builds show the pull request number in the manager title, footer and update dialogs. Both folder views display **Test build · PR #31** (with the actual PR number) below the contents, including empty folders and search results. The window reserves the measured label height only for PR builds. For example, PR #31 produces `FolderDock-Setup-1.0.0-PR-31-arm64.exe`. The installer and Windows display `1.0.0 (PR #31)`. The installed application reports `1.0.0+PR.31` in its file properties. The numeric version used for updates stays unchanged.

[Build-TestInstaller.ps1](../scripts/Build-TestInstaller.ps1) checks the app and installer versions for both architectures. The x64 upgrade test also checks the registered version. Both PR workflows pass `FolderDockPullRequest` to MSBuild. Release builds omit it and retain their normal names and signing metadata.

[FolderDock.csproj](../FolderDock.csproj) excludes [the label code](../PullRequestBuild/) and `Strings/*/PullRequest.resw` when the PR number is absent. Both variants use the Release configuration. For each architecture, [CI](../.github/workflows/tests.yml) also publishes an unmarked build on a separate runner without uploading it. [Test-BuildLabelIsolation.ps1](../scripts/Test-BuildLabelIsolation.ps1) reads the method table in `FolderDock.dll` and the localized strings in `FolderDock.pri`. It checks that only PR builds contain the label methods and translations. The release workflow repeats this check before signing.

These are unsigned test builds. Extract the downloaded ZIP and run the installer. It replaces the previous installation in the same scope. Test-build downloads are published only for PR events.

Closing a PR from a branch in this repository triggers cleanup of its builds. A push to `main` also cleans up builds for closed PRs, including merged forks. A sweep scheduled every 15 minutes catches fork PRs closed without merging and any builds uploaded after closure. Cleanup checks the current PR state and also recognizes older portable archives.

All GitHub Actions jobs run on Windows. The required **Core tests** job runs the Core, Infrastructure and Shell suites on Windows x64 in parallel with the x64 and ARM64 package builds. A new commit in a PR cancels superseded build and desktop UI runs for that PR.

### Windows desktop UI tests

The [Windows desktop UI tests workflow](../.github/workflows/visual.yml) runs when a pull request is opened or updated. To run it manually, choose **Run workflow** in Actions and enter the PR number. In either case, one **Windows desktop UI tests** job builds the PR’s merge revision and runs the desktop scenarios once against that build. Local runs also produce a screenshot report by default.

The [desktop test setup](../scripts/visual/Invoke-VisualTests.ps1) seeds a recent check to isolate the preference and restart scenarios. The [schedule test](../scripts/visual/Test-ManagerInteractions.ps1) clears the timestamp and verifies it survives a second background launch. A separate [background upgrade test](../scripts/Test-BackgroundUpgrade.ps1) installs version 0.0.1 on a disposable Windows x64 runner. Only that source build includes a [test HTTP handler](../tests/BackgroundUpgrade/ReleaseFixture.cs). It serves a simulated GitHub release and the unmodified candidate installer. The test verifies both requests, the new installed version, installation path and a new hidden `--background` process. [Build checks](../scripts/Test-BuildLabelIsolation.ps1) reject the test transport in distributable binaries.

The [keyboard scenarios](../scripts/visual/Test-FolderFocus.ps1) check focus and selection independently in the grid, list and filtered results. They verify the left focus bar and the selection background separately, including after **Ctrl+arrow** and **Ctrl+Space**. They use arrows to reach every header button and return from an empty subfolder with **Enter**. The [preview test](../scripts/visual/Test-PreviewExecutable.ps1) checks that the next arrow advances from a deselected file after the pointer moves and the user presses **Space**. The [adaptive header check](../scripts/visual/Test-FolderInteractions.ps1) also exercises the single-row layout. See [popup keyboard navigation](architecture.md#popup-keyboard-navigation) for the transitions.

The [header checks](../scripts/visual/Test-FolderFocus.ps1) combine arrow navigation, Space and mouse clicks on Pin and View. After each click, an arrow key must select the first file. The tests also open the current folder in Explorer and close the popup using both the mouse and Enter. With file previews enabled, Space on **Sort by** opens the menu even when the pointer rests on a file. Esc returns focus to the button and preserves the selection. The [manager checks](../scripts/visual/Test-ManagerInteractions.ps1) click the preview selector, QuickLook and **Test with a file** using the mouse.

The [sort-order scenario](../scripts/visual/Test-FolderInteractions.ps1) clicks **Sort by** and **Date modified** with the mouse, then verifies the order of the visible rows. It also checks keyboard selection of menu options and the saved order after reopening the folder. In the grid, the date-added scenario clicks **Name** and verifies that the selected file stays selected when it moves.

The context-menu checks cancel with Esc, dismiss an open menu by clicking outside, and execute the real Shell **Copy** command before clicking outside. They verify the exact copied path and confirm that unpinned popups close while pinned popups stay visible. The outside click does not reactivate the popup first, so it also catches windows left visible but already inactive by a menu command.

Open **Checks → Windows desktop UI tests** in the PR and follow the link to the run summary. Its Markdown table lists **Scenario**, **Status** and **Video start** for each scenario. The summary links directly to the desktop recording `FolderDock UI tests.mp4` and to the self-contained `FolderDock-visual-report.html`. Sign in to GitHub to open them in your browser. Both files are available for three days.

FFmpeg records the desktop at 10 fps and encodes the recording and title cards in H.264. The recorder saves the frame count and dimensions of each clip. The video assembler uses these values to size the cards and calculate chapter times for the interactive report. It joins the clips without re-encoding.

Choose **Open interactive report** to search by scenario name or code, filter by status and sort any column. Video start times sort chronologically, with missing times last. The [report generator](../scripts/visual/visual_report.py) uses the [HTML template](../scripts/visual/visual_report.html) to embed the data, styles and scripts in the report. Each scenario is recorded as running before its desktop actions and passes only after its assertions finish. If the desktop process stops, the workflow marks the interrupted scenario as failed, keeps completed results and reads matching Windows application crash events. Managed failures include the script location and stack trace.

Each scenario starts with a two-second title and ends with its result. **Unit and integration tests and builds** links to the individual test results for Windows.

New desktop scenarios use `Invoke-VisualScenario` to capture the initial and final states and the point of failure. Use `Save-VisualFrame` at significant intermediate states. Popup placement is checked on each connected monitor. The PR workflow tries to create a second monitor on GitHub-hosted runners and passes `-RequireTwoMonitors`. An unavailable second display fails the secondary placement check. Local runs without this flag can record it as skipped. On a disposable Windows test desktop, run `powershell.exe -NoProfile -STA -File scripts/visual/Invoke-VisualTests.ps1 -AppPath <published-FolderDock.exe> -OutputPath <empty-evidence-directory>`. The test interacts with Explorer and records the entire desktop. For local MP4 recording, make Python 3, `ffmpeg` with `libx264` available on `PATH`. To run only placement scenarios, add `-PlacementOnly`. To use a dedicated test desktop for PRs, set `FOLDERDOCK_MIXED_DPI_RUNNER` to its Windows runner label.

Appearance and localization scenarios run on disposable GitHub-hosted desktops. One switches the session to its Windows contrast scheme, checks the folder background against the system palette and measures a contrast ratio of at least 3:1 between the focus bar and each of the selected and unselected backgrounds. They check the visible tile background and keyboard selection in the Windows light and dark themes. Twelve language settings exercise the empty-folder message, search and button accessibility names, PR label, manager settings and control positions. The Arabic scenario also exercises mirrored arrow navigation and editing a Latin search query. Each scenario restores the original profile settings. Local and self-hosted runs mark these checks as skipped.

## Building (on Windows)

Requirements:
- Windows 10 17763+ / Windows 11
- [.NET 8 SDK](https://dotnet.microsoft.com/download/dotnet/8.0)
- Visual Studio 2022 with the **Windows application development** workload is optional; the commands below use the SDK directly

Command line:

```powershell
cd FolderDock
dotnet build FolderDock.csproj -c Release -r win-x64 -p:Platform=x64
# Publish a self-contained x64 build without MSIX.
dotnet publish FolderDock.csproj -c Release -r win-x64 -p:Platform=x64
# Publish the ARM64 build.
dotnet publish FolderDock.csproj -c Release -r win-arm64 -p:Platform=ARM64
```

Output: `bin\x64\Release\net8.0-windows10.0.19041.0\win-x64\publish\FolderDock.exe` (ARM64: `bin\ARM64\Release\net8.0-windows10.0.19041.0\win-arm64\publish\FolderDock.exe`). Keep the complete publish directory with the executable.

> Build and run the test suites on Windows with the .NET 8 SDK.

## Tests

[Taskbar activation tests](../tests/FolderDock.Core.Tests/PopupActivationTests.cs) cover the 600 ms boundary with a controlled clock. [Listing tests](../tests/FolderDock.Core.Tests/FolderSnapshotTests.cs) exercise sorting, cancellation and 10,000-entry listings. [Desktop checks](../scripts/visual/Test-FolderPresentation.ps1) exercise both views with 1,200 files. [Dependency tests](../tests/FolderDock.Core.Tests/ArchitectureTests.cs) reject direct calls to `Trace` and `Debug` in Core.

Both installer scenarios use [shared setup helpers](../scripts/InstallerTestSupport.ps1) to check for a clean runner, limit Setup to two minutes and allow up to 30 seconds for uninstall cleanup. In the manager, schedule and preview scenarios, [Invoke-WithVisualSettings](../scripts/visual/VisualSettings.ps1) stops the test process and restores both `settings.json` and `update-check.json`, including on failure.

[Popup arrow tests](../tests/FolderDock.Core.Tests/PopupArrowNavigationTests.cs) cover the navigation rules without starting WinUI. Core tests also cover popup sessions, navigation and search state, cancelled and stale requests, login-startup policy, settings fallback, available shortcuts, release selection, and dependency boundaries. Infrastructure tests cover launch parsing, activation buffering, directory snapshots, recursive search, JSON settings compatibility, GitHub response parsing, and installer download failure and cancellation. HTTP responses and installer launches are simulated; filesystem tests use temporary directories. The preview tests use a Windows test executable to check the file argument and the lifetime of the viewer process.

```powershell
dotnet test tests/FolderDock.Core.Tests/FolderDock.Core.Tests.csproj -c Release
dotnet test tests/FolderDock.Infrastructure.Tests/FolderDock.Infrastructure.Tests.csproj -c Release
dotnet test tests/FolderDock.Shell.Tests/FolderDock.Shell.Tests.csproj -c Release
```

[Security scanning](../.github/workflows/security-scanning.yml) runs the native Windows build of Semgrep separately on C# and GitHub Actions. Check both job summaries for findings in the full scan. GitHub’s pull request check highlights new alerts on changed lines. If Semgrep cannot parse a file, the scan log includes the affected path and source locations. The JSON reports remain available as workflow artifacts.

External actions are pinned to full commit hashes. When upgrading an action, check its runtime and inputs, then update the hash and the version comment together. Keep GitHub expressions in step inputs or environment variables. The [desktop workflow](../.github/workflows/visual.yml) calls PowerShell scripts for the test run, crash diagnostics, recording and summary.

Core tests reference only `FolderDock.Core`; infrastructure tests reference `FolderDock.Infrastructure`. Architecture tests inspect compiled dependencies and guard Core against filesystem, registry, network, process, serialization, and native/COM dependencies. They also reject references from Infrastructure back to the UI. [CI](../.github/workflows/tests.yml) runs all three suites on Windows x64 and builds the WinUI app with ReadyToRun and its installer for both x64 and ARM64. On a clean GitHub-hosted Windows x64 runner, [Test-InstallerUpgrade.ps1](../scripts/Test-InstallerUpgrade.ps1) installs the package in Simplified Chinese for all users, upgrades into a second directory in Pashto, verifies each registered language, the files, uninstall registration, login startup path and Windows Startup Apps setting, then runs the uninstaller and checks cleanup. The [security workflow](../.github/workflows/security-scanning.yml) scans the C# sources and GitHub Actions with Semgrep and publishes a report for each.

Windows integration tests exercise the QuickLook named-pipe exchange. Desktop checks cover launching a user-selected executable. The [QuickLook scenario](../scripts/visual/Test-QuickLookPreview.ps1) opens one file from the grid and another from the list in the same folder window. A separate test process verifies both commands and paths, then displays each file. Like QuickLook, it lets Windows assign the pipe owner. The log reports ownership checks, request progress and the exit code.

Both test viewers show the file name first in the title so it stays readable in the recording. The manager’s **Test with a file…** button opens a document picker and sends the selected document to the configured viewer. The checks match the full path and contents, including for files with identical names. On GitHub-hosted Windows, a [separate scenario](../scripts/visual/Test-QuickLookApplication.ps1) launches the verified official portable QuickLook 4.6.0 release and checks the colors of the selected PNG in its own window. On an isolated local Windows desktop, set `FOLDERDOCK_TEST_QUICKLOOK` to the portable executable before running the visual suite. Use the [manual test steps](preview-plugins.md#verify-the-change-on-windows) to check other builds or file formats.

## Releases

The [release workflow](../.github/workflows/release.yml) uses the Angular preset to calculate the next version. For a new release, it takes the higher of that value and `VersionPrefix` in [FolderDock.csproj](../FolderDock.csproj). This moves `0.15.15` to the first stable release, `1.0.0`. Subsequent releases keep automatic versioning. The app, installers, signing requests and tag share the selected version. Local builds and PR packages use `VersionPrefix`.

A rerun skips an already published release with both installers. If a previous attempt created a tag on this exact commit but failed during publication, the rerun reuses the tag and uploads any missing installers. [Build-Installers.ps1](../scripts/Build-Installers.ps1) runs Inno Setup for both architectures and stops on the first failure.

### WinGet

After publication, the [WinGet workflow](../.github/workflows/winget.yml) downloads both installers for that exact tag. It verifies GitHub SHA256 digests and signatures before writing manifests. WinGet uses these already signed files without modifying them. [Localized tags](../scripts/winget/locales.json) cover every app and installer locale for `zkelo.FolderDock`. Separate x64 and ARM64 Windows runners use `winget download` to select and hash-check the native installer. Both verify the installer signature before silent installation, then the signature, version and architecture of the installed `FolderDock.exe`. Submission requires both runners to pass. While 1.2.0 is latest, PR and maintenance checks expect both unsigned files to be rejected before manifest generation or installation.

The required **Core tests** check and manifest generation both run [the language coverage check](../scripts/Test-LanguageCoverage.ps1). When adding or removing a locale, update `Strings/language-*/Resources.resw`, the installer language files and registrations, and `scripts/winget/locales.json` together. Use the same language, region and script codes in each. Each WinGet locale needs a short description and 1–16 distinct search tags.

For submission, create a [classic GitHub token](https://github.com/microsoft/winget-create/blob/main/doc/token.md) with only `public_repo` and store it as the `WINGET_TOKEN` Actions secret. Rotate it before expiration. WinGetCreate uses a fork of `microsoft/winget-pkgs` and creates one if needed. Check the [submission](https://github.com/microsoft/winget-pkgs/pulls?q=is%3Apr+zkelo.FolderDock) for validation results or a contributor agreement request. Catalog availability depends on Microsoft accepting the PR.

Changes to the WinGet workflow or its scripts on `main` also submit the latest stable version if missing. To retry, run **Actions → WinGet → Run workflow** on `main` with a signed release tag or leave the tag blank for the latest release. Existing versions and open submissions are skipped. When the installer changes, keep the product code, scopes and registry checks in [the packaging scripts](../scripts/winget/) in sync with [Inno Setup](../installer/FolderDock.iss).

## Built-in plugins

A preview plugin connects an installed viewer to FolderDock. Place its C# source under `BuiltInPlugins/`, give it a stable ID, and register it in [BuiltInPreviewCatalog](../BuiltInPlugins/BuiltInPreviewCatalog.cs). Users can select the viewer in the manager and open a preview with **Space**. [Plugin interface, registration and tests](preview-plugins.md)

## Usage

Quick preview is off by default. Select **QuickLook** or choose an installed application that accepts a file path under **Quick preview with Space** in the manager. Use **Test with a file…** to try the choice. In a folder, point to a file in the grid, list or search results and press **Space**. QuickLook is the sole program-specific plugin shipped with FolderDock. To contribute another, submit a pull request to the repository owner. [Preview plugin development](preview-plugins.md)

1. Run `FolderDock.exe` with no arguments → the manager window.
2. "Add folder" → pick a folder → a shortcut is created in `%LOCALAPPDATA%\FolderDock\Shortcuts`.
3. Right-click the folder and use **Pin to taskbar** when Windows offers it. Otherwise select **Show shortcut** and use the shortcut’s context menu in Explorer.
4. Click the pinned icon → a popup with the folder contents.

Pin as many folders as you like — each one gets its own icon.

The manager’s **Default folder view** applies when opening a folder or subfolder without a saved view. Choosing **List** writes `"defaultView":"list"` to `%LOCALAPPDATA%\FolderDock\settings.json`. Choosing **Grid** removes this field. A missing or unrecognized value also selects Grid.

FolderDock stores each folder’s preferences in `%LOCALAPPDATA%\FolderDock\FolderPreferences\<FolderHash>.json`. The filename uses the SHA-256 hash of the normalized full folder path. Switching to Grid in the popup saves `{"sort":"name","view":"grid","foldersFirst":true}` with the standard sort options. A saved `view` always takes priority, including in older files and when it matches the current default. Changing only the sort order or **Folders first** leaves an inherited view unset. Restoring sorting by name and folders first removes the file if it has no saved view. Older files without `foldersFirst` use `true`. If a write fails, the choice takes effect for the session. Selecting the same value again retries the write.

## Localization

The app and installer offer 78 locales across 75 languages. The app follows the Windows preferred language list with US English as the fallback. Setup has its own language selection.

1. Copy the [English resources](../Strings/language-en-US/) to `Strings/language-<BCP 47 tag>/`. The explicit `language-` qualifier lets Windows identify the language when it builds the PRI index.
2. Translate the values in `Resources.resw`. Keep the keys, format arguments and keyboard shortcuts intact. Dotted keys set XAML properties via `x:Uid`. Other keys are read through `Loc.Get` and `Loc.Format`. Set `WindowContent.FlowDirection` for the writing system. Translate the test build label in `PullRequest.resw`.
3. Add `installer/Languages/<tag>.isl` in UTF-8 with a BOM. Register it in [FolderDock.iss](../installer/FolderDock.iss). If Inno Setup supplies the wizard translation, list that file first and translate only the FolderDock messages in the local file. Otherwise supply the complete wizard translation. Preserve arguments such as `%1` and `[name]`, line breaks (`%n`), access keys and translator credits.
4. [Localization checks](../scripts/Test-Localization.ps1) compare keys, format arguments, reading direction and packaged strings in the PRI index. [Installer checks](../scripts/Test-InstallerLanguages.ps1) verify language registrations, messages and placeholders before compilation. Update the direction checks in both scripts for new right-to-left languages.

Of the 78 locales, 30 extend wizard translations bundled with Inno Setup. The other 48 files contain complete wizard translations. We reviewed 29 existing translations from [Inno Setup](https://github.com/jrsoftware/issrc/tree/bbdf899b351c6391a529595abbe72a8a954d0fbb/Files/Languages) and revised or rewrote them. We added another 19 based on the [English template](https://github.com/jrsoftware/issrc/blob/is-6_7_1/Files/Default.isl). See the [license](../installer/Languages/LICENSE.txt) and individual files for attribution.

## How it works

- Windows 11 does not allow pinning a folder to the taskbar directly and has no API for a "taskbar popup". Workaround: a shortcut to `FolderDock.exe --folder "<path>"` with `System.AppUserModel.ID` written into the shortcut's property store, unique per folder (SHA1 of the path). On start the process sets the same AUMID via `SetCurrentProcessExplicitAppUserModelID` — the taskbar matches the window to the right pinned icon. Launched without `--folder`, the process (and each window via `SHGetPropertyStoreForWindow`) uses the app's own AUMID instead.
- One background process: `AppInstance.FindOrRegisterForKey` + `RedirectActivationToAsync`. Incoming activations are buffered while the UI starts. If Windows rejects a dispatch attempt, an activation received during that attempt triggers another attempt for the queued requests. Login startup uses `--background` and the current-user `HKCU\Software\Microsoft\Windows\CurrentVersion\Run` entry; a repeated background launch neither opens the manager nor toggles an existing popup.
- The prepared process handles shortcut clicks without initializing WinUI again. Windows may delay login startup, so a click before preparation finishes can still require a cold start. Release publication uses ReadyToRun to reduce JIT work; exact opening times depend on the computer and need measurement on Windows.
- Open the app normally once after the first installation to configure startup. When an upgrade moves an installed copy, Setup runs a one-time migration as the original desktop user. It rewrites that user’s FolderDock startup command only when it still points to the previous copy. A saved disable choice and Windows Startup Apps restrictions are preserved. Moving a portable copy updates an existing registration to its new path. Uninstalling an installed copy removes its startup entry for the account running the uninstaller. Disable the setting in the original user’s manager before deleting a portable copy or uninstalling under a different administrator account.
- The popup is a WinUI 3 `Window` with `OverlappedPresenter.CreateForContextMenu()` (frameless), `IsAlwaysOnTop`, `WS_EX_TOOLWINDOW` (not in Alt-Tab), `DWMWA_WINDOW_CORNER_PREFERENCE=ROUND`. It stays aligned with the opening click along the selected monitor's taskbar and fits inside the work area during navigation and search.
- Both windows use `Window.SystemBackdrop` with `DesktopAcrylicBackdrop`; Windows manages blur, activation, and material fallbacks. WinUI `ThemeResource` brushes provide the current system accent and theme colors without a separate app color setting.
- FolderDock loads thumbnails after the popup opens. It asks Windows Shell for the actual icon of each `.lnk`, `.url`, or `.wsh` shortcut in grid and list views. For local-zone internet shortcuts with a local icon resource, it reads `IconFile` and `IconIndex`, falling back to the Shell icon. This lookup leaves the shortcut target unopened.

## Architecture

`FolderDock.Core` owns application rules and the interfaces needed to carry them out. These include preview preferences, popup pinning and dismissal, navigation and search state, cancellation and stale-result rejection, login-startup policy, settings fallback, filtering unavailable shortcut targets, scheduling automatic update checks, and choosing a release for the running version and architecture. The shared `LatestRequestSession` coordinates folder-load and search requests. Settings remain usable in the current session if persistence fails; update results contain data and error categories rather than UI text.

`FolderDock.Infrastructure` implements filesystem, registry, JSON settings, HTTP release, and installer adapters. It also parses launch arguments and buffers redirected activations. Concrete readers move blocking disk work onto background tasks, and settings writes replace the JSON file atomically. Windows Shell shortcuts and WinUI-specific adapters remain in the application project. `App` composes dependencies and injects them into windows; windows translate input, render results, localize errors, and manage presentation such as thumbnail timing.

The dependency direction is **WinUI app → Core**, **WinUI app → Infrastructure → Core**. Core has no dependency on either outer layer or on operating-system, network, or persistence adapters. See [Architecture and maintenance guide](architecture.md) for responsibilities, dependency rules, and validation guidance.

## Structure

| File | Purpose |
|---|---|
| `Program.cs` | Entry point: single-instance, activation redirect, process AUMID |
| `FolderDock.Infrastructure/CommandLine.cs` | Parsing `--folder` and `--background` |
| `FolderDock.Core/LoginStartupService.cs` | Background-startup policy and operation results |
| `FolderDock.Infrastructure/WindowsLoginStartupStore.cs` | Current-user Windows registry adapter |
| `App.xaml(.cs)` | Dependency composition and activation routing: popup or manager |
| `PopupWindow.xaml(.cs)` | Window lifetime, activation and input |
| [PopupActivation](../FolderDock.Core/PopupActivation.cs) | Resolve redirected clicks against the root shortcut after dismissal |
| [PopupWindow.Contents.cs](../PopupWindow.Contents.cs) and [PopupThumbnails](../PopupThumbnails.cs) | Render listings and search results and cancel deferred icon requests |
| [PopupWindow.Header.cs](../PopupWindow.Header.cs) | Place search and render sort, view and pin controls |
| [PopupArrowNavigation](../FolderDock.Core/PopupArrowNavigation.cs) | Choose the next action from the focus area, arrow direction, search state and layout |
| [PopupWindow.Keyboard.cs](../PopupWindow.Keyboard.cs) and [PopupHeaderNavigation](../PopupHeaderNavigation.cs) | Translate keyboard input, move focus between visible controls and synchronize item selection |
| `FolderDock.Core/` | Application rules, request sessions, contracts and results (`net8.0`) |
| `FolderDock.Infrastructure/` | Filesystem, registry, settings, update and activation adapters (`net8.0`) |
| `FolderDock.Infrastructure/FileSystemFolderSearch.cs` | Each search keeps its own stack of folders, skips inaccessible subfolders and checks for cancellation. It collects up to 500 matches across the tree, then sorts them. |
| `tests/FolderDock.Core.Tests/` | Application-rule tests and dependency guards |
| `tests/FolderDock.Infrastructure.Tests/` | Adapter integration tests and activation tests |
| `PopupChrome.cs` | Popup presenter, DWM attributes, monitor placement and size |
| `PopupLayout.cs` | Pure popup size math (constants tied to XAML templates) |
| `FolderEntry.cs` | Folder item model |
| `FolderContents.cs` | Read result: entries + access-failure flag |
| `FolderDock.Infrastructure/FileSystemFolderSnapshotReader.cs` | One-pass background directory reader |
| `FolderDock.Core/FolderLoadSession.cs` | Cancellation and rejection of stale folder loads |
| `FolderDock.Core/FolderSearchSession.cs` | Search debounce, cancellation and rejection of stale search results |
| `FolderDock.Core/LatestRequestSession.cs` | Shared request lifetime and completion tracking |
| `FolderDock.Core/FolderNavigation.cs` | Root folder, navigation history and search query state |
| `FolderDock.Core/PreviewIntegration.cs` | Selection, validation through the launcher's port, and shared preview requests |
| `ManagerWindow.Preview.cs` / `PopupWindow.Preview.cs` | Manager configuration and file picker, popup hit testing and Space handling |
| [BuiltInPlugins/](../BuiltInPlugins/) | C# preview plugins compiled into FolderDock.exe |
| `ShellIcon.cs` / `InternetShortcutIcon.cs` | Per-item Shell icons and local internet shortcut icon resources |
| `tests/FolderDock.Shell.Tests/` | Native Windows Shell data and drop-target tests |
| `ThumbnailWindow.cs` / `ThumbnailLoader.cs` | Prioritize visible rows and cancel obsolete Explorer thumbnail requests |
| `FileDragSource.cs` / `ShellDragDrop.cs` | Mouse gesture adapter and WinUI drag lifecycle |
| `ShellSelection.cs` / `ShellDataPackage.cs` | Native Shell file payload and Windows Runtime data bridge |
| `FolderRefreshController.cs` / `FolderRefreshDispatcher.cs` | Coalesce concurrent filesystem notifications into one UI callback per active subscription, then debounce the refresh. Switching folders discards pending callbacks from the old subscription. |
| `ShellContextMenu.cs` | Explorer shell context menu: IContextMenu/2/3, menu-message subclassing |
| `ManagerWindow.xaml(.cs)` | Manager window, preferences, dialogs and lifetime events |
| `ManagerWindow.Shortcuts.cs` | Folder picker, shortcut actions and background pin refresh. Overlapping refreshes are combined and superseded results are discarded. |
| `ManagerWindow.Updates.cs` | Manual update checks, release prompts and downloads |
| `PinInfo.cs` | Manager list row model |
| `AppInfo.cs` | Version, build timestamp, repository URL for the UI |
| `Localization.cs` | `Loc.Get`/`Loc.Format` — access to .resw strings |
| `Strings/language-<tag>/Resources.resw` | Localized UI strings |
| `FolderDock.Core/SettingsService.cs` | Active preferences and fallback after persistence failures |
| [FolderViewPolicy](../FolderDock.Core/FolderViewPolicy.cs) | Initial folder view, validation and switching between Grid and List |
| [FolderPreferences](../FolderDock.Core/FolderPreferences.cs) / [FolderPreferencesService](../FolderDock.Core/FolderPreferencesService.cs) | Per-folder choices, view switching and the default captured when opening a folder |
| `FolderDock.Infrastructure/JsonSettingsStore.cs` | Compatible JSON settings reads and atomic writes |
| [PreviewSettingsJson](../FolderDock.Infrastructure/PreviewSettingsJson.cs) and [PreviewExecutablePath](../FolderDock.Infrastructure/PreviewExecutablePath.cs) | Map preview settings and validate the viewer path |
| [FileSystemFolderEntry](../FolderDock.Infrastructure/FileSystemFolderEntry.cs) and [FolderSnapshot](../FolderDock.Core/FolderSnapshot.cs) | Shared visibility and ordering rules for browsing and search |
| [FolderViewJson](../FolderDock.Infrastructure/FolderViewJson.cs) | Shared JSON names for global and per-folder views |
| `FolderDock.Core/PinnedFolderService.cs` | Available shortcut targets and shortcut creation use case |
| `WindowsFolderShortcutStore.cs` | Windows shortcut directory adapter |
| `FolderDock.Core/UpdateCheckCoordinator.cs` | Share concurrent checks and cancel automatic downloads |
| [DailyUpdateSchedule](../FolderDock.Core/DailyUpdateSchedule.cs) and [UpdateCheckTimer](../UpdateCheckTimer.cs) | Core determines when a check is due. WinUI asks at startup and every five minutes |
| [ReleaseInfo](../FolderDock.Core/ReleaseInfo.cs) and [ReleaseAsset](../FolderDock.Core/ReleaseAsset.cs) | Shared version parsing and installer name matching |
| `FolderDock.Core/UpdateService.cs` | Release comparison and architecture-specific installer selection |
| `FolderDock.Infrastructure/JsonUpdateCheckStore.cs` | Persists the last automatic check attempt in UTC |
| `FolderDock.Infrastructure/GitHubReleaseSource.cs` | GitHub HTTP requests and release payload parsing |
| `FolderDock.Infrastructure/DownloadedUpdateInstaller.cs` | Installer downloads, cancellation and failed-download cleanup |
| `FolderDock.Infrastructure/ProcessUpdateInstallerLauncher.cs` | Starting the downloaded installer |
| `UpdateCheckMessages.cs` | Localized messages for update errors |
| `ShortcutFactory.cs` / `ShellFolderLink.cs` | Localized folder shortcuts. The Shell helper reads and writes `.lnk` files through COM, assigns the AUMID and publishes each completed link under an available name. |
| `FolderAumid.cs` | AppUserModelID from a folder path |
| `WindowAumid.cs` | Per-window AUMID via SHGetPropertyStoreForWindow |
| `PropertyStoreInterop.cs` | Shared COM types: IPropertyStore, PropertyKey, PropVariant |
| `Shell.cs` | Launching files (Photos URI / NeighboringFilesQuery) and Explorer |
| `FileAssociation.cs` | Default-app detection per extension (AssocQueryString) |
| `Native.cs` | Win32 interop for DWM, cursor position, DPI and window styles |
| `developer/architecture.md` | Layer responsibilities, dependency rules and validation guidance |
| `installer/FolderDock.iss` | Inno Setup script (install dir, Start Menu, MIT license, upgrade) |

## Limitations

- Pinning to the taskbar is manual via right-click (Windows does not allow programmatic pinning for third-party apps).
- The first launch starts the app process; later clicks are redirected to that instance while it remains running. Startup time depends on the system.
- Recursive search stops at 500 matches. Ordinary browsing has no fixed item limit. Search matches names, not file contents or the full relative path.
- A new taskbar shortcut uses the standard folder icon from imageres; you can change it in the shortcut properties.

## Code signing policy

New releases require code signing. Free code signing provided by [SignPath.io](https://about.signpath.io), certificate by [SignPath Foundation](https://signpath.org). Earlier releases through 1.2.0 carry no such guarantee.

1. After [project approval](https://signpath.org/apply), set up [GitHub build origin verification](https://docs.signpath.io/trusted-build-systems/github) for `zkelo/FolderDock` on `main`. In project `folderdock`, configure policy `release-signing` and import [zipped-exes](../.signpath/artifact-configurations/zipped-exes.xml) and [zipped-installers](../.signpath/artifact-configurations/zipped-installers.xml) under those slugs. Assign the CI user as submitter and the maintainer as approver.
2. Set the GitHub Actions secrets `SIGNPATH_ORG_ID` and `SIGNPATH_API_TOKEN` to the organization ID and CI token. The private key stays with SignPath. The [release workflow](../.github/workflows/release.yml) stops before tagging if either secret is missing.
3. [Foundation terms](https://signpath.org/terms) require manual approval. Approve one request for both `FolderDock.exe` files and then a second for both installers. Each request waits up to one hour. After a rejection or timeout, correct the cause and rerun the failed job.
4. [Signature checks](../scripts/signing/ReleaseSigning.ps1) require a valid embedded Authenticode signature from SignPath Foundation, a timestamp and matching product and version. Checks run before packaging and publication, including any installer retained from a partial upload. Run `./scripts/signing/Test-ReleaseSigning.ps1` in PowerShell on Windows to exercise the policy without credentials.

Repository and signing authority:

- Authors (commit access): [zkelo](https://github.com/zkelo)
- Reviewers: [zkelo](https://github.com/zkelo) — all external pull requests are reviewed by the maintainer before merge.
- Approvers: [zkelo](https://github.com/zkelo) — each signing request requires explicit approval by the maintainer.

### Privacy policy

The app has no telemetry. Every 24 hours the resident process asks `api.github.com` for release metadata and sends the application version in the User-Agent header. `%LOCALAPPDATA%\FolderDock\update-check.json` records the UTC time of the last attempt. With `autoInstallUpdates` enabled in `settings.json`, the app downloads a matching installer automatically. Otherwise it waits for confirmation. The old `autoCheckUpdates` preference is ignored and removed on the next save. Opening the repository link launches the default browser. Access to a selected network folder uses normal Windows filesystem operations. On a preview request, FolderDock passes the selected file path to the configured viewer on the PC. That viewer handles the contents. See [GitHub’s privacy statement](https://docs.github.com/en/site-policy/privacy-policies/github-general-privacy-statement).

## License

[MIT](../LICENSE)
