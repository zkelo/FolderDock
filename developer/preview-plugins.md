# Build a FolderDock preview plugin from scratch

**English** · [Русский](preview-plugins.ru.md)

This walkthrough builds the [QuickLook plugin](../BuiltInPlugins/QuickLook/QuickLookPlugin.cs), the one program-specific plugin included in FolderDock. By the end, pressing **Space** over a file in FolderDock will open that exact file in the running QuickLook application. QuickLook reads the file, decides which formats it supports and owns the preview window.

## 1. Decide whether the viewer needs a plugin

Does the program already open the right file when launched with a single path? Try **Quick preview with Space → Choose an installed application…** and then **Test with a file…**. If that works, users can select it today. [FolderDock’s executable launcher](../FolderDock.Infrastructure/InstalledApplicationPreview.cs) supplies the full path as one argument, including spaces.

QuickLook illustrates when a plugin helps. Its running process listens for a toggle command on a Windows named pipe. The same file can be previewed and then closed through that command.

```mermaid
flowchart TD
    Hover["Space over a file"] --> Choice{"Saved choice?"}
    Test["Test with a file"] --> Choice
    Choice -->|Off| Stop["No preview"]
    Choice -->|QuickLook| Toggle["Send path through named pipe"]
    Choice -->|Selected program| Launch["Launch with file path"]
    Toggle --> Display["Viewer shows the file"]
    Launch --> Display
    Toggle -->|Unavailable| Error["FolderDock reports the error"]
```

## 2. Prepare a Windows checkout

Use Windows 11, Git, the [.NET 8 SDK](https://dotnet.microsoft.com/download/dotnet/8.0) and [QuickLook for Windows](https://github.com/QL-Win/QuickLook). Open PowerShell in a directory for this exercise. The following commands create a fresh working copy and leave your original files alone.

```powershell
git clone https://github.com/zkelo/FolderDock.git FolderDock-lab
Set-Location FolderDock-lab
git switch -c learn-quicklook
```

If `Test-Path .\BuiltInPlugins\IBuiltInPreviewPlugin.cs` prints `False`, the checkout predates the plugin feature. While [PR #28](https://github.com/zkelo/FolderDock/pull/28) is open, run `git fetch origin pull/28/head` followed by `git switch -c learn-quicklook-pr FETCH_HEAD` in this fresh clone.

## 3. Define the request and the identity

Open [IBuiltInPreviewPlugin](../BuiltInPlugins/IBuiltInPreviewPlugin.cs) and its base interface [IPreviewTarget](../FolderDock.Core/IPreviewTarget.cs). The reference plugin makes five decisions.

| Member | What QuickLook needs |
| --- | --- |
| `Id` | Save `"QuickLook"` as a stable, case-sensitive identifier in `preview.mode`. A new plugin needs a unique ID. `Disabled` and `Executable` are reserved. Unregistered IDs turn preview off. |
| `Name` | Return the viewer name `"QuickLook"`. The manager formats it as **QuickLook plugin** in English. You can change the name independently of the saved ID. |
| `ShowAsync(settings, file)` | Take the full path validated by the catalog and send a toggle message. QuickLook needs no additional per-viewer settings. |
| `IsViewerProcess(settings, processId)` | Compare the foreground process ID with the server PID recorded on connection. Other plugins can return `null` when a viewer may forward the request to an unidentified process. |
| `TogglesOnRepeat` | Return `true` because sending the same file again toggles the preview. Other plugins inherit `false` unless their protocol provides this behavior. |

The pipe name is `QuickLook.App.Pipe.` followed by the Windows user's SID. Its message is one UTF-8 line. For a file called `C:\My files\report.txt`, send `QuickLook.App.PipeMessages.Toggle|C:\My files\report.txt` followed by a newline. Keep the path unchanged, without surrounding quotes. See the [QuickLook pipe server source](https://github.com/QL-Win/QuickLook/blob/688478dc9beb38c1136510d2b1284454656718d4/QuickLook/PipeServerManager.cs) for the message format. A successful write means that FolderDock sent the request. It does not confirm that QuickLook can render that format.

## 4. Create the complete plugin

Open `BuiltInPlugins/QuickLook/QuickLookPlugin.cs` in your working copy. The exercise reproduces the existing example, so replace the contents of **that file** with the block below. Do not add another copy of the class or register the same ID twice. These PowerShell commands open the target file from the repository root.

```powershell
New-Item -ItemType Directory -Force .\BuiltInPlugins\QuickLook | Out-Null
notepad .\BuiltInPlugins\QuickLook\QuickLookPlugin.cs
```

```csharp
using System.IO.Pipes;
using System.IO;
using System.Runtime.InteropServices;
using System.Runtime.Versioning;
using System.Security.Principal;
using System.Text;
using System.Threading.Tasks;
using System.Threading;
using System;
using FolderDock.Core;
using Microsoft.Win32.SafeHandles;

namespace FolderDock.BuiltInPlugins;

internal sealed class QuickLookPlugin : IBuiltInPreviewPlugin
{
    private const string QuickLookToggle = "QuickLook.App.PipeMessages.Toggle";

    private volatile uint _serverProcessId;

    public string Id => "QuickLook";
    public bool TogglesOnRepeat => true;
    public string Name => "QuickLook";
    public bool? IsViewerProcess(PreviewSettings settings, int processId) =>
        processId > 0 && (uint)processId == _serverProcessId;

    public async Task ShowAsync(PreviewSettings settings, string file)
    {
        if (!OperatingSystem.IsWindows()) throw new PlatformNotSupportedException();
        try
        {
            await SendToCurrentUserAsync(file, pid => _serverProcessId = pid).ConfigureAwait(false);
        }
        catch (Exception ex) when (ex is IOException or TimeoutException or UnauthorizedAccessException)
        {
            throw new PreviewException(PreviewFailure.QuickLookUnavailable, ex);
        }
    }

    [SupportedOSPlatform("windows")]
    private static async Task SendToCurrentUserAsync(string path, Action<uint> connected)
    {
        using var identity = WindowsIdentity.GetCurrent();
        var sid = identity.User?.Value ?? throw new InvalidOperationException("The current Windows user has no SID.");
        await SendToggleAsync("QuickLook.App.Pipe." + sid, path, connected).ConfigureAwait(false);
    }

    internal static async Task SendToggleAsync(string pipeName, string path, Action<uint>? connected = null)
    {
        using var pipe = new NamedPipeClientStream(".", pipeName, PipeDirection.Out,
            PipeOptions.Asynchronous | PipeOptions.CurrentUserOnly, TokenImpersonationLevel.Anonymous);
        await pipe.ConnectAsync(1000).ConfigureAwait(false);
        if (connected is not null && OperatingSystem.IsWindows() &&
            GetNamedPipeServerProcessId(pipe.SafePipeHandle, out var processId))
            connected(processId);

        var message = Encoding.UTF8.GetBytes($"{QuickLookToggle}|{path}\n");
        using var writeDeadline = new CancellationTokenSource(TimeSpan.FromSeconds(3));
        try
        {
            await pipe.WriteAsync(message, writeDeadline.Token).ConfigureAwait(false);
        }
        catch (OperationCanceledException) when (writeDeadline.IsCancellationRequested)
        {
            throw new TimeoutException("QuickLook connected but did not read the preview request in time.");
        }
    }

    [DllImport("kernel32.dll")]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static extern bool GetNamedPipeServerProcessId(SafePipeHandle pipe, out uint processId);
}
```

The reader on the other end may be absent or unresponsive. This implementation limits connection time to one second and write time to three seconds. It restricts the connection to the current user, requests anonymous impersonation, and obtains the server PID from the connected pipe. If opening or writing the pipe fails with an expected error, the plugin reports `QuickLookUnavailable`. [PreviewErrors](../PreviewErrors.cs) supplies the localized message. The external program opens the file itself. FolderDock does not render or copy its contents.

## 5. Register the plugin

In [BuiltInPlugins/BuiltInPreviewCatalog.cs](../BuiltInPlugins/BuiltInPreviewCatalog.cs), find the parameterless constructor. The constructor registers QuickLook in a single line.

```csharp
public BuiltInPreviewCatalog() : this([new QuickLookPlugin()]) { }
```

This line is already present in the exercise checkout. Keep a single entry. For an actual contribution, add the new plugin instance to this list next to QuickLook. The manager builds its program-specific menu entries from the catalog. You do not have to edit its XAML to add one. FolderDock also offers **Off** and **Choose an installed application…** separately. The [main project](../FolderDock.csproj) compiles the source directly into `FolderDock.exe`.

## 6. Build, test and run

From the repository root in PowerShell, choose the architecture of the Windows machine that will run FolderDock. Use the first assignment on an x64 PC or the commented pair on an ARM64 PC.

```powershell
$platform, $rid = 'x64', 'win-x64'
# $platform, $rid = 'ARM64', 'win-arm64'
$out = Join-Path $env:TEMP "FolderDock-plugin-lab-$rid"
dotnet restore .\FolderDock.csproj -r $rid -p:Platform=$platform -p:Configuration=Release
dotnet build .\FolderDock.csproj -c Release -r $rid -p:Platform=$platform --no-restore
dotnet test .\tests\FolderDock.Core.Tests\FolderDock.Core.Tests.csproj -c Release
dotnet test .\tests\FolderDock.Infrastructure.Tests\FolderDock.Infrastructure.Tests.csproj -c Release
dotnet publish .\FolderDock.csproj -c Release -r $rid -p:Platform=$platform --no-restore -o $out
```

After the tests pass, finish any active FolderDock operation and close the installed copy. You can find a remaining background instance with `Get-Process FolderDock -ErrorAction SilentlyContinue | Select-Object Id, Path`. If needed, end just that old FolderDock process in Task Manager. Launch the file in the publish directory. FolderDock redirects requests to an already running instance, so an old instance could otherwise handle this test.

```powershell
& (Join-Path $out FolderDock.exe)
```

**Expected result.** In the manager, **Quick preview with Space** includes **QuickLook plugin**. Choosing it, closing FolderDock and reopening it preserves that selection. If a saved viewer ID is no longer registered, the manager shows **Off**. See [saved settings](../FolderDock.Core/PreviewSettings.cs).

## Verify the change on Windows

To open a folder with the build you just published, run `& (Join-Path $out FolderDock.exe) --folder (Get-Location).Path` in the repository root. This opens the current checkout in the popup.

1. Start QuickLook. Select **QuickLook plugin** in FolderDock. Click **Test with a file…** and choose a plain text file with a space or non-ASCII characters in its name. Does the displayed text come from the selected file?
2. Open a pinned folder. Point to the file and press **Space** in the grid, then repeat in the list. Close each preview and continue in the original folder. Repeat over a search result. Two files with identical names but different contents make it easy to spot a wrong path.
3. Send a second preview request for the same file and check that QuickLook closes its preview. Exit QuickLook and repeat **Test with a file…**. FolderDock should explain that QuickLook needs to be running. Restart QuickLook and try again.
4. Check the pull request’s [Windows desktop recording](../.github/workflows/visual.yml). The tests use the real manager and popup. A selected test executable receives the file as an argument. A separate test process receives the production QuickLook plugin’s named-pipe request. The genuine QuickLook application and its format plugins still need the manual check above.

## Contribute another viewer

First, test how the program accepts a file. If a single path is enough, users can already choose the installed executable in FolderDock. For a viewer that needs a special request, use this checklist to adapt the walkthrough.

| Step | What to change | How to check it |
| --- | --- | --- |
| 1. Source | Create `BuiltInPlugins/<Name>/<Name>Plugin.cs`, replacing both placeholders with your viewer’s name. Implement `IBuiltInPreviewPlugin` in the `FolderDock.BuiltInPlugins` namespace. | Give the class a distinct name, visible `Name` and stable `Id`. Keep existing IDs and the reserved settings values unchanged. |
| 2. Request | Replace the QuickLook pipe code in `ShowAsync` with the viewer’s documented file-open request. Locate the installed viewer through its documented installation path or API. | Try a known supported file with spaces. If no usable file-open or preview interface exists, FolderDock cannot guarantee a working integration. |
| 3. Focus | Implement `IsViewerProcess` using identity the viewer can actually establish. Leave `TogglesOnRepeat` at its default until repeated requests demonstrably toggle the preview. | Try an already running viewer as well as a fresh launch. Return `null` for an unidentified recipient after forwarding, `true` for a known viewer and `false` for a known unrelated process. |
| 4. Registration | Add `new <Name>Plugin()` beside `new QuickLookPlugin()` in the catalog. In [BuiltInPreviewPluginsTests.cs](../tests/FolderDock.Infrastructure.Tests/BuiltInPreviewPluginsTests.cs), update the expected list and the test name `OffersQuickLookAsTheOnlyBuiltInViewer` to reflect the new entry. | Rebuild, choose the viewer in the manager and restart FolderDock. Check that its choice and the **Off** setting both persist. |
| 5. Errors and tests | Add protocol tests for the exact transmitted path and unavailable or unresponsive viewer. For a viewer-specific user message, add a reason in [PreviewException.cs](../FolderDock.Core/PreviewException.cs), map it in [PreviewErrors.cs](../PreviewErrors.cs) and provide translations under [Strings/](../Strings/). | An unavailable viewer should give the user a useful next step. `QuickLookUnavailable` specifically tells the user to start QuickLook. Test Space in the popup and check that focus can return. |

For a viewer whose documented command takes a flag followed by a path, you can use this method inside your plugin. It needs `System`, `System.IO` and `System.Threading.Tasks`. From `ShowAsync`, return `LaunchPreviewAsync(installedPath, previewFlag, file, pid => _startedPid = pid)`, where `_startedPid` is a `private volatile int` field. Supply the absolute executable path and the exact flag that the viewer documents, or `null` for a command without a flag. If the command expects a different argument order, follow its specification.

```csharp
private static Task LaunchPreviewAsync(string executable, string? previewFlag,
    string file, Action<int> rememberStartedProcess)
{
    if (!Path.IsPathFullyQualified(executable) || !File.Exists(executable))
        throw new FileNotFoundException("Could not find the installed viewer.", executable);

    var start = new System.Diagnostics.ProcessStartInfo(executable) { UseShellExecute = false };
    if (!string.IsNullOrEmpty(previewFlag)) start.ArgumentList.Add(previewFlag);
    start.ArgumentList.Add(file);

    using var process = System.Diagnostics.Process.Start(start)
        ?? throw new InvalidOperationException("The viewer did not start.");
    rememberStartedProcess(process.Id);
    return Task.CompletedTask;
}
```

`ArgumentList` preserves the whole path as one argument, even when it contains spaces. Disposing the process handle leaves the viewer running. Its PID identifies the process that was launched. If it delegates to an existing process, identify that process through the viewer’s own interface or leave its identity unknown. For later focus checks, verify the process still belongs to the viewer before claiming a match. See the [installed-application launcher](../FolderDock.Infrastructure/InstalledApplicationPreview.cs) for FolderDock’s process checks.

Update both versions of this guide. Open a pull request for the repository owner’s review and describe the viewer version, supported actions and tests you ran. After the PR is merged, the plugin ships in a FolderDock build. External plugin files are not loaded at runtime.

[Developer guide](README.md) · [User guide](../README.md)
