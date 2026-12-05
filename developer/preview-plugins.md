# File preview plugins

**English** · [Русский](preview-plugins.ru.md)

A preview plugin connects FolderDock to a viewer installed on the user's PC. When the user points to a file and presses **Space**, FolderDock passes its full path to the selected viewer. The viewer reads the file, chooses how to display it, and owns the preview window.

```mermaid
flowchart TD
    FD["FolderDock finds the file under the pointer"]
    FD -->|"Local Windows pipe"| QL["QuickLook"]
    FD -->|"File path as an argument"| EXE["PowerToys Peek or a selected viewer"]
    FD -->|"Arguments from adapter.json"| Helper["Adapter program or script"]
    Helper -->|"Viewer-specific request"| Viewer["External viewer"]
```

An adapter can also display the file itself, as the text preview script below does.

## Choose an integration

| Viewer | Setup in the FolderDock manager |
| --- | --- |
| QuickLook | Start [QuickLook](https://github.com/QL-Win/QuickLook) and select it as the viewer. FolderDock sends the path to the running copy through its local Windows pipe. |
| PowerToys Peek | Install [Microsoft PowerToys](https://learn.microsoft.com/en-us/windows/powertoys/peek) 0.96 or later with Peek and select it as the viewer. FolderDock invokes Peek with the file path. |
| A viewer that takes one file path | Select its installed `.exe`. FolderDock starts the executable with one argument, the file's full path. The working directory is the folder containing the executable. |
| A viewer that needs switches or a helper | Import an adapter manifest as described below. |

Each press requests the file once. QuickLook toggles its preview when it receives the same path again. A custom viewer controls how it handles repeated requests and closes its window. In version 1 FolderDock sends the file path on each request and leaves the viewer process running.

FolderDock recognizes the QuickLook process on its pipe and the installed Peek executable when you interact with their windows. For a custom adapter that forwards to a different process, FolderDock can associate an immediate foreground window with the request. If the viewer first takes focus much later, an unpinned folder may close. Pin the folder to keep it available in that case.

## Write an adapter

Create a UTF-8 JSON file such as `adapter.json`. Use the lowercase field names listed below. Unknown fields cause validation to fail. This example is for a viewer whose command line expects `--preview` followed by a path. Put that viewer in the `bin` folder next to the manifest.

```json
{
  "version": 1,
  "name": "Example image viewer",
  "program": "bin\\ImageViewer.exe",
  "arguments": ["--preview", "{file}"]
}
```

| Field | Meaning |
| --- | --- |
| `version` | Required integer. Use `1`. |
| `name` | Required, nonempty display name. |
| `program` | Required path to an existing `.exe`. Use a full path or a path inside the manifest's directory. FolderDock resolves relative paths against that directory. |
| `arguments` | Optional array of strings. The default is `["{file}"]`. Include exactly one separate `"{file}"` entry. Each other entry is one fixed argument to the viewer. |

For a file named `C:\Images\Summer Trip.jpg`, the two arguments passed to the viewer are `--preview` and `C:\Images\Summer Trip.jpg`. Leave out extra quotation marks around `{file}`. FolderDock preserves spaces and punctuation inside the file path and launches the program directly. Program paths are literal. FolderDock resolves the executable from the path supplied in the manifest, without searching `PATH` or expanding environment variables. Keep a portable helper beside the manifest for easy distribution.

### Using a script

Specify the interpreter's executable in `program` and give the script name as a separate argument. FolderDock runs the program with the manifest's directory as its working directory. For a working example, copy the [text preview script used by the desktop tests](../scripts/visual/fixtures/Show-PreviewSample.ps1) into a folder alongside the following `adapter.json`. This example uses Windows PowerShell under `C:\Windows`. Adjust the executable path if Windows is installed elsewhere.

```json
{
  "version": 1,
  "name": "Text preview sample",
  "program": "C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe",
  "arguments": ["-NoProfile", "-File", "Show-PreviewSample.ps1", "{file}"]
}
```

With a small text file, the sample shows its contents in a dialog and displays the full path in the title. The script runs under the current user's permissions and local PowerShell execution policy. Only import adapters from sources you trust. When writing a script that starts another program, pass the file path as a separate argument there as well.

## Import and test

1. Keep the manifest, helper, and any companion files in a stable location. In the FolderDock manager, open **Quick preview with Space** and choose **Import adapter.json…**. FolderDock validates the manifest and remembers its original location. It reads the manifest again on each preview. Import it again if you move it.
2. Select **Test with a file…** and choose an existing file supported by the viewer. Choose a filename with spaces to check the argument handling. The viewer should display that file.
3. Open a pinned folder, point to the file, and press **Space**. Try the same in list view and search results. The preview should show the file under the pointer.

If the test does not open a preview, first check whether the viewer can preview that file directly and whether the paths in the manifest still exist. The viewer determines which formats it can display.

[Developer guide](README.md) · [User guide](../README.md)
