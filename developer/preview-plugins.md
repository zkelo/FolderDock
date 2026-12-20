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

When loading settings, [PreviewSettingsJson](../FolderDock.Infrastructure/PreviewSettingsJson.cs) checks viewer IDs against the plugin catalog. For a standalone application, [PreviewExecutablePath](../FolderDock.Infrastructure/PreviewExecutablePath.cs) checks the format of the absolute `.exe` path. The file must exist when selected or launched. [Settings tests](../tests/FolderDock.Infrastructure.Tests/JsonSettingsStoreTests.cs) also cover temporarily unavailable paths.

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
| `Name` | Return the display name, such as `"QuickLook"`. FolderDock shows it exactly as provided in every UI language. You can change the name without changing the saved ID. |
| `ShowAsync(settings, file)` | Take the full path validated by the catalog and send a toggle message. QuickLook needs no additional per-viewer settings. |
| `IsViewerProcess(settings, processId)` | Compare the foreground PID and process start time with the server observed on connection. When a viewer forwards the request to an unidentified process, a plugin can return `null`. |
| `TogglesOnRepeat` | Return `true` because sending the same file again toggles the preview. Other plugins inherit `false` unless their protocol provides this behavior. |

The pipe name is `QuickLook.App.Pipe.` followed by the Windows user's SID. Its message is one UTF-8 line. For a file called `C:\My files\report.txt`, send `QuickLook.App.PipeMessages.Toggle|C:\My files\report.txt` followed by a newline. Keep the path unchanged, without surrounding quotes. See the [QuickLook pipe server source](https://github.com/QL-Win/QuickLook/blob/688478dc9beb38c1136510d2b1284454656718d4/QuickLook/PipeServerManager.cs) for the message format. A successful write means that FolderDock sent the request. It does not confirm that QuickLook can render that format.

## 4. Create the complete plugin

Open `BuiltInPlugins/QuickLook/QuickLookPlugin.cs` in your working copy. The exercise reproduces the existing example, so replace the contents of **that file** with the block below. Do not add another copy of the class or register the same ID twice. These PowerShell commands open the target file from the repository root.

```powershell
New-Item -ItemType Directory -Force .\BuiltInPlugins\QuickLook | Out-Null
notepad .\BuiltInPlugins\QuickLook\QuickLookPlugin.cs
```

```csharp
using System;
using System.IO;
using System.IO.Pipes;
using System.Runtime.InteropServices;
using System.Security.Principal;
using System.Text;
using System.Threading;
using System.Threading.Tasks;
using FolderDock.Core;
using FolderDock.Infrastructure;
using Microsoft.Win32.SafeHandles;

namespace FolderDock.BuiltInPlugins;

internal sealed class QuickLookPlugin : IBuiltInPreviewPlugin
{
    private const string QuickLookToggle = "QuickLook.App.PipeMessages.Toggle";
    private volatile ProcessIdentity? _server;

    public string Id => "QuickLook";
    public bool TogglesOnRepeat => true;
    public string Name => "QuickLook";
    public bool? IsViewerProcess(PreviewSettings settings, int processId) => _server?.Matches(processId) == true;

    public Task ShowAsync(PreviewSettings settings, string file)
    {
        using var identity = WindowsIdentity.GetCurrent();
        var sid = identity.User?.Value ?? throw new InvalidOperationException("The current Windows user has no SID.");
        return SendToggleAsync("QuickLook.App.Pipe." + sid, file);
    }

    internal async Task SendToggleAsync(string pipeName, string path)
    {
        try
        {
            using var pipe = new NamedPipeClientStream(".", pipeName, PipeDirection.Out,
                PipeOptions.Asynchronous | PipeOptions.CurrentUserOnly, TokenImpersonationLevel.Anonymous);
            await pipe.ConnectAsync(1000).ConfigureAwait(false);
            _server = GetNamedPipeServerProcessId(pipe.SafePipeHandle, out var processId)
                ? ProcessIdentity.Capture((int)processId) : null;
            await WriteToggleAsync(pipe, path).ConfigureAwait(false);
        }
        catch (Exception ex) when (ex is IOException or TimeoutException or UnauthorizedAccessException)
        {
            throw new ViewerUnavailableException(Name, ex);
        }
    }

    private static async Task WriteToggleAsync(Stream pipe, string path)
    {
        var message = Encoding.UTF8.GetBytes($"{QuickLookToggle}|{path}\n");
        using var writeDeadline = new CancellationTokenSource(TimeSpan.FromSeconds(3));
        try
        {
            await pipe.WriteAsync(message, writeDeadline.Token).ConfigureAwait(false);
        }
        catch (OperationCanceledException ex) when (writeDeadline.IsCancellationRequested)
        {
            throw new TimeoutException("QuickLook connected but did not read the preview request in time.", ex);
        }
    }

    [DllImport("kernel32.dll")]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static extern bool GetNamedPipeServerProcessId(SafePipeHandle pipe, out uint processId);
}
```

The plugin waits up to one second to connect and three seconds to write. It restricts the connection to the current user, requests anonymous impersonation and records the connected server’s PID and start time. Windows may reuse that PID after the server exits. If the pipe is unavailable, the plugin throws `ViewerUnavailableException` with its viewer name and the original error. The existing preview error dialog names the viewer and immediately displays the original error message, exception type and hexadecimal HRESULT. It uses the direct inner exception so an intentional connection or write-timeout message is preserved. A connection error does not necessarily mean the viewer is not running. The external program reads and displays the file.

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

**Expected result.** In the manager, **Quick preview with Space** includes **QuickLook**. Choosing it, closing FolderDock and reopening it preserves that selection. If a saved viewer ID is no longer registered, the manager shows **Off**. See [saved settings](../FolderDock.Core/PreviewSettings.cs).

## Verify the change on Windows

To open a folder with the build you just published, run `& (Join-Path $out FolderDock.exe) --folder (Get-Location).Path` in the repository root. This opens the current checkout in the popup.

1. Start QuickLook. Select **QuickLook** in FolderDock. Click **Test with a file…** and choose a plain text file with a space or non-ASCII characters in its name. Does the displayed text come from the selected file?
2. Open a pinned folder. Point to the file and press **Space** in the grid, then repeat in the list. Close each preview and continue in the original folder. Repeat over a search result. Two files with identical names but different contents make it easy to spot a wrong path.
3. Send a second preview request for the same file and check that QuickLook closes its preview. Exit QuickLook and repeat **Test with a file…**. The same preview error dialog should identify QuickLook and show the original error message, exception type and hexadecimal HRESULT. Restart QuickLook and try again.
4. Check the pull request’s [Windows desktop recording](../.github/workflows/visual.yml). The tests use the real manager and popup. A selected test executable receives the file as an argument. A separate test process receives the production QuickLook plugin’s named-pipe request. On GitHub-hosted Windows, a separate scenario runs the official portable QuickLook release and verifies the displayed PNG pixels in its own window. Use the manual steps above to check a different build or format plugin.

## Contribute another viewer

First, test how the program accepts a file. If a single path is enough, users can already choose the installed executable in FolderDock. For a viewer that needs a special request, use this checklist to adapt the walkthrough.

| Step | What to change | How to check it |
| --- | --- | --- |
| 1. Source | Create `BuiltInPlugins/<Name>/<Name>Plugin.cs`, replacing both placeholders with your viewer’s name. Implement `IBuiltInPreviewPlugin` in the `FolderDock.BuiltInPlugins` namespace. | Give the class a distinct name, visible `Name` and stable `Id`. Keep existing IDs and the reserved settings values unchanged. |
| 2. Request | Replace the QuickLook pipe code in `ShowAsync` with the viewer’s documented file-open request. Locate the installed viewer through its documented installation path or API. | Try a known supported file with spaces. If no usable file-open or preview interface exists, FolderDock cannot guarantee a working integration. |
| 3. Focus | Implement `IsViewerProcess` using identity the viewer can actually establish. Leave `TogglesOnRepeat` at its default until repeated requests demonstrably toggle the preview. | Try an already running viewer as well as a fresh launch. Return `null` for an unidentified recipient after forwarding, `true` for a known viewer and `false` for a known unrelated process. |
| 4. Registration | Add `new <Name>Plugin()` beside `new QuickLookPlugin()` in the catalog. In [BuiltInPreviewPluginsTests.cs](../tests/FolderDock.Infrastructure.Tests/BuiltInPreviewPluginsTests.cs), update the expected list and the test name `OffersQuickLookAsTheOnlyBuiltInViewer` to reflect the new entry. | Rebuild, choose the viewer in the manager and restart FolderDock. Check that its choice and the **Off** setting both persist. |
| 5. Errors and tests | Test the exact path sent and an unavailable viewer. For a viewer that must already be running, throw `new ViewerUnavailableException(Name, cause)` when the expected connection fails. | Close the viewer, try a preview and check that the same dialog names the viewer and shows the original error message, exception type and hexadecimal HRESULT. Launch it and repeat. |

For a viewer that takes a flag followed by a path, add the following field and methods to the plugin. Import `System`, `System.IO`, `System.Threading.Tasks`, `FolderDock.Core` and `FolderDock.Infrastructure`. From `ShowAsync`, return `LaunchPreviewAsync(installedPath, previewFlag, file)`. Use the absolute executable path and the viewer’s documented flag, or `null` for a command without a flag. Follow the argument order required by that viewer.

```csharp
private volatile ProcessIdentity? _startedViewer;

public bool? IsViewerProcess(PreviewSettings settings, int processId) =>
    _startedViewer?.Matches(processId) == true ? true : null;

private Task LaunchPreviewAsync(string executable, string? previewFlag, string file)
{
    if (!Path.IsPathFullyQualified(executable) || !File.Exists(executable))
        throw new FileNotFoundException("Could not find the installed viewer.", executable);

    var start = new System.Diagnostics.ProcessStartInfo(executable) { UseShellExecute = false };
    if (!string.IsNullOrEmpty(previewFlag)) start.ArgumentList.Add(previewFlag);
    start.ArgumentList.Add(file);

    using var process = System.Diagnostics.Process.Start(start)
        ?? throw new InvalidOperationException("The viewer did not start.");
    _startedViewer = ProcessIdentity.Capture(process.Id);
    return Task.CompletedTask;
}
```

`ArgumentList` keeps a path containing spaces in one argument. FolderDock records the PID and start time immediately after launching the viewer. If it forwards the request to another process, identify the recipient through the viewer’s own interface or return `null`. The built-in executable launcher also checks the running executable’s path for existing viewer instances. [Installed-application launcher](../FolderDock.Infrastructure/InstalledApplicationPreview.cs)

Update both versions of this guide. Open a pull request for the repository owner’s review and describe the viewer version, supported actions and tests you ran. After the PR is merged, the plugin ships in a FolderDock build. External plugin files are not loaded at runtime.

[Developer guide](README.md) · [User guide](../README.md)
