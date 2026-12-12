function New-VisualDocumentViewer([string] $Name) {
    $compiled = Join-Path $script:WorkPath 'Compiled document viewer.exe'
    if (![IO.File]::Exists($compiled)) {
        $source = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'fixtures/PreviewViewer.cs.template'))
        Add-Type -TypeDefinition $source -OutputType WindowsApplication -OutputAssembly $compiled `
            -ReferencedAssemblies 'System.dll', 'System.Drawing.dll', 'System.Windows.Forms.dll'
    }
    # Keep the application copy movable even if the compiler holds its output open.
    $viewer = Join-Path $script:WorkPath $Name
    [IO.File]::Copy($compiled, $viewer)
    return $viewer
}

function Test-AssociatedDocument {
    $folder = [IO.Directory]::CreateDirectory((Join-Path $script:WorkPath 'Associated document')).FullName
    $suffix = [guid]::NewGuid().ToString('N').Substring(0, 12)
    $extension = '.fd' + $suffix
    $fileType = 'FolderDock.VisualDocument.' + $suffix
    $fileName = 'Open this document' + $extension
    $file = Join-Path $folder $fileName
    $message = 'This document opened in its registered Windows application.'
    [IO.File]::WriteAllText($file, $message)
    $viewer = New-VisualDocumentViewer 'Document viewer.exe'

    if (!('VisualDocumentAssociation' -as [type])) {
        Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
using System.Text;
public static class VisualDocumentAssociation {
    [DllImport("shell32.dll")]
    public static extern void SHChangeNotify(int change, uint flags, IntPtr first, IntPtr second);
    [DllImport("shlwapi.dll", CharSet = CharSet.Unicode)]
    public static extern int AssocQueryString(uint flags, int query, string extension, string verb, StringBuilder value, ref uint count);
}
'@
    }
    $classes = [Microsoft.Win32.Registry]::CurrentUser.CreateSubKey('Software\Classes')
    $document = $null
    $launchLog = Join-Path $script:WorkPath 'document-launch.log'
    try {
        # Both keys are unique to this run. Existing file types and user choices are untouched.
        [Microsoft.Win32.Registry]::SetValue("$($classes.Name)\$fileType", '', 'FolderDock test document')
        [Microsoft.Win32.Registry]::SetValue("$($classes.Name)\$fileType\shell\open\command", '', ('"{0}" "%1"' -f $viewer))
        [Microsoft.Win32.Registry]::SetValue("$($classes.Name)\$extension", '', $fileType)
        [VisualDocumentAssociation]::SHChangeNotify(0x08000000, 0, [IntPtr]::Zero, [IntPtr]::Zero)
        $null = Wait-VisualCondition 'Windows to resolve the test extension to its registered viewer' {
            $resolved = [Text.StringBuilder]::new(32768)
            [uint32]$capacity = $resolved.Capacity
            # ASSOCSTR_EXECUTABLE for the open verb uses the effective shell association.
            $result = [VisualDocumentAssociation]::AssocQueryString(0, 2, $extension, 'open', $resolved, [ref]$capacity)
            if ($result -ne 0 -or $resolved.ToString() -ine $viewer) {
                throw "Association query returned $result and '$resolved'."
            }
            $true
        }
        Initialize-ShellGesture
        $popup = Open-ShellTransferPopup $folder $launchLog
        $handle = [IntPtr]$popup.Current.NativeWindowHandle
        $null = Wait-FolderControl $popup -Name $fileName
        Save-VisualFrame 'The document to open in the unpinned folder'
        $point = Wait-VisualCondition 'the document tile to finish layout under the pointer' {
            $tile = Find-FolderItemContainer $popup $fileName
            if (!$tile) { return }
            $center = Get-ShellElementCenter $tile
            [VisualShellGesture]::Move($center.X, $center.Y)
            Start-Sleep -Milliseconds 250
            $tile = Find-FolderItemContainer $popup $fileName
            if (!$tile -or (Get-ShellElementCenter $tile) -ne $center) { return }
            $foreground = [DesktopProbe]::GetForegroundWindow()
            $target = [VisualShellGesture]::RootAt($center.X, $center.Y)
            if ($handle -ne $target -or $handle -ne $foreground) {
                throw "Point=$center, popup=$handle, foreground=$foreground, hit window=$target."
            }
            return $center
        }
        Write-Host "Open '$fileName' at $point in $([DesktopProbe]::DescribeWindow($handle)); registered program='$viewer'."
        try {
            [VisualShellGesture]::Press($true, $true)
            Start-Sleep -Milliseconds 90
        } finally { [VisualShellGesture]::Press($true, $false) }
        Wait-ClosedFolderPopup
        $title = [Windows.Automation.PropertyCondition]::new(
            [Windows.Automation.AutomationElement]::NameProperty, "$fileName - $file")
        $document = Wait-VisualCondition 'the application registered for this file type to show the document' {
            [Windows.Automation.AutomationElement]::RootElement.FindFirst([Windows.Automation.TreeScope]::Children, $title)
        }
        $null = Wait-FolderControl $document -Name $message
        Save-VisualFrame 'The default application displays the clicked file and the unpinned folder is closed'
        Start-Sleep -Milliseconds 750 # Keep the opened document readable in the recording.
    } catch {
        if ([IO.File]::Exists($launchLog)) { Get-Content -LiteralPath $launchLog -Tail 16 | Write-Host }
        throw
    } finally {
        if ($document) { $null = [DesktopProbe]::RequestClose([IntPtr]$document.Current.NativeWindowHandle) }
        try {
            $classes.DeleteSubKeyTree($extension, $false)
            $classes.DeleteSubKeyTree($fileType, $false)
            [VisualDocumentAssociation]::SHChangeNotify(0x08000000, 0, [IntPtr]::Zero, [IntPtr]::Zero)
        } finally { $classes.Dispose() }
    }
}

function Test-ShortcutReactivation {
    $test = Open-KeyboardTestFolder 'Same shortcut activation' 'Grid'
    $popup = $test.Popup
    $pin = Wait-FolderControl $popup -Id 'PinToggle'
    $toggle = $pin.GetCurrentPattern([Windows.Automation.TogglePattern]::Pattern)
    Click-ExposedPreviewControl $popup 'PinToggle'
    $null = Wait-VisualCondition 'the popup to be pinned before launching its shortcut again' {
        $toggle.Current.ToggleState -eq [Windows.Automation.ToggleState]::On
    }
    $shortcut = Join-Path $script:WorkPath 'Open sample folder.lnk'
    Start-Process -FilePath $shortcut
    Wait-ClosedFolderPopup
    Save-VisualFrame 'Activating the shortcut again closes even a pinned folder'
    # Show the closed desktop in the video and allow the intentional taskbar debounce to expire.
    Start-Sleep -Seconds 1
    Start-Process -FilePath $shortcut
    $popup = Wait-VisualCondition 'the same resident process to reopen its folder' { Get-PopupElement }
    $null = Wait-FolderControl $popup -Name 'Charlie.txt'
    $pin = Wait-FolderControl $popup -Id 'PinToggle'
    if ((Get-CheckboxState $pin) -ne [Windows.Automation.ToggleState]::Off) {
        throw 'A reopened folder kept the pin state of its previous session.'
    }
    Save-VisualFrame 'The same folder shortcut opens again with a fresh pin state'
}

function Test-RevealManagerShortcut {
    $shortcutDirectory = [IO.Directory]::CreateDirectory((Join-Path $env:LOCALAPPDATA 'FolderDock\Shortcuts')).FullName
    $folder = [IO.Directory]::CreateDirectory((Join-Path $script:WorkPath 'Show this shortcut')).FullName
    $link = Join-Path $shortcutDirectory ('Reveal ' + [guid]::NewGuid().ToString('N') + '.lnk')
    $newName = 'Renamed ' + [guid]::NewGuid().ToString('N')
    $renamedLink = Join-Path $shortcutDirectory ($newName + '.lnk')
    $shell = New-Object -ComObject Shell.Application
    $previous = @($shell.Windows() | ForEach-Object { $_.HWND })
    $opened = $null
    try {
        New-VisualManagerShortcut (New-Object -ComObject WScript.Shell) $link $folder
        $manager = Open-VisualManager
        $label = Wait-FolderControl $manager -Name $folder
        $row = $label
        while ($row -and $row.Current.ControlType -ne [Windows.Automation.ControlType]::ListItem) {
            $row = [Windows.Automation.TreeWalker]::ControlViewWalker.GetParent($row)
        }
        if (!$row) { throw 'The target folder must be in a shortcut row.' }
        $button = [Windows.Automation.PropertyCondition]::new(
            [Windows.Automation.AutomationElement]::ControlTypeProperty, [Windows.Automation.ControlType]::Button)
        $reveal = $row.FindFirst([Windows.Automation.TreeScope]::Descendants, $button)
        Click-VisualElement $reveal
        $opened = Wait-VisualCondition 'Explorer to select the exact shortcut from the clicked manager row' {
            $observed = 'No matching Explorer window.'
            foreach ($window in $shell.Windows()) {
                if ($window.Document.Folder.Self.Path -ne $shortcutDirectory) { continue }
                $selected = $window.Document.SelectedItems()
                if ($selected.Count -eq 1 -and $selected.Item(0).Path -eq $link) { return $window }
                $observed = "Selected $($selected.Count) in $shortcutDirectory. Expected $link."
                if ($selected.Count) { $observed += " First selected file: $($selected.Item(0).Path)." }
            }
            throw $observed
        }
        Save-VisualFrame 'Show shortcut selects the matching .lnk file in File Explorer'
        Start-Sleep -Milliseconds 750 # Record the selection before entering rename mode.
        $null = Wait-VisualCondition 'Explorer to own the keyboard with only the test shortcut selected' {
            $selected = $opened.Document.SelectedItems()
            [DesktopProbe]::GetForegroundWindow() -eq [IntPtr]$opened.HWND -and
                $selected.Count -eq 1 -and $selected.Item(0).Path -eq $link
        }
        Send-VisualKeys '{F2}'
        Save-VisualFrame 'File Explorer opens the inline filename editor'
        if ([DesktopProbe]::GetForegroundWindow() -ne [IntPtr]$opened.HWND) {
            throw 'The target Explorer window lost focus before typing the new shortcut name.'
        }
        # F2 selects the base name, including when Explorer shows extensions. Type just like a user.
        Send-VisualKeys $newName
        Save-VisualFrame 'Type the new name into the selected shortcut'
        if ([DesktopProbe]::GetForegroundWindow() -ne [IntPtr]$opened.HWND) {
            throw 'The target Explorer window lost focus before confirming the rename.'
        }
        Send-VisualKeys '{ENTER}'
        $null = Wait-VisualCondition 'Explorer to rename just that shortcut' {
            [IO.File]::Exists($renamedLink) -and ![IO.File]::Exists($link)
        }
        $manager = Open-VisualManager
        $null = Wait-FolderControl $manager -Name $newName
        $null = Wait-FolderControl $manager -Name $folder
        Save-VisualFrame 'The manager lists the new shortcut name and the original folder'
    } finally {
        if ($opened -and $opened.HWND -notin $previous -and $opened.Document.Folder.Self.Path -eq $shortcutDirectory) {
            $opened.Quit()
        }
        [IO.File]::Delete($link)
        [IO.File]::Delete($renamedLink)
    }
}

function Get-ShortcutDeletePoint([IntPtr] $MenuWindow) {
    if (!('FolderDockVisual.ShortcutMenu' -as [type])) {
        Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
using System.Text;
namespace FolderDockVisual {
    public static class ShortcutMenu {
        [StructLayout(LayoutKind.Sequential)] public struct Bounds { public int Left, Top, Right, Bottom; }
        [DllImport("user32.dll")] static extern IntPtr SendMessage(IntPtr hwnd, uint message, IntPtr wParam, IntPtr lParam);
        [DllImport("user32.dll")] static extern int GetMenuItemCount(IntPtr menu);
        [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetMenuString(IntPtr menu, uint index, StringBuilder label, int size, uint flags);
        [DllImport("user32.dll")] static extern bool GetMenuItemRect(IntPtr window, IntPtr menu, uint index, out Bounds bounds);

        public static Bounds FindCommand(IntPtr window, string[] captions) {
            const uint MN_GETHMENU = 0x01E1, MF_BYPOSITION = 0x400;
            IntPtr menu = SendMessage(window, MN_GETHMENU, IntPtr.Zero, IntPtr.Zero);
            int count = GetMenuItemCount(menu);
            var labels = new StringBuilder();
            for (uint index = 0; index < count; index++) {
                var name = new StringBuilder(256);
                GetMenuString(menu, index, name, name.Capacity, MF_BYPOSITION);
                string text = name.ToString().Replace("&", "").Split('\t')[0].Trim();
                if (text.Length != 0) labels.Append(text).Append(" | ");
                Bounds bounds;
                if (Array.IndexOf(captions, text) >= 0 && GetMenuItemRect(IntPtr.Zero, menu, index, out bounds))
                    return bounds;
            }
            throw new InvalidOperationException("Native shortcut menu contains: " + labels);
        }
    }
}
'@
    }
    $bounds = [FolderDockVisual.ShortcutMenu]::FindCommand($MenuWindow, [string[]]@('Delete', 'Удалить', 'Видалити'))
    $point = [Windows.Point]::new([int](($bounds.Left + $bounds.Right) / 2), [int](($bounds.Top + $bounds.Bottom) / 2))
    if ([VisualShellGesture]::WindowAt($point.X, $point.Y) -ne $MenuWindow) { throw 'The Delete command is obscured.' }
    return $point
}

function Test-DeleteManagerShortcut {
    $directory = [IO.Directory]::CreateDirectory((Join-Path $env:LOCALAPPDATA 'FolderDock\Shortcuts')).FullName
    $folder = [IO.Directory]::CreateDirectory((Join-Path $script:WorkPath 'Keep this target folder')).FullName
    $name = 'Delete only this shortcut ' + [guid]::NewGuid().ToString('N')
    $link = Join-Path $directory ($name + '.lnk')
    $marker = Join-Path $folder 'Keep.txt'
    [IO.File]::WriteAllText($marker, $name)
    $linkBytes = $null
    try {
        New-VisualManagerShortcut (New-Object -ComObject WScript.Shell) $link $folder
        $linkBytes = [Convert]::ToBase64String([IO.File]::ReadAllBytes($link))
        $manager = Open-VisualManager
        $label = Wait-FolderControl $manager -Name $folder
        $point = Get-ShellElementCenter $label
        Click-VisualPoint $point.X $point.Y -Right
        $menu = Wait-VisualCondition 'the shortcut context menu owned by the manager' {
            $handle = [VisualShellGesture]::ActiveMenu($manager.Current.ProcessId)
            if ($handle -ne [IntPtr]::Zero) { return $handle }
        }
        $delete = Wait-VisualCondition 'the Delete command for the test shortcut' {
            Get-ShortcutDeletePoint $menu
        }
        Save-VisualFrame 'Windows offers Delete for the disposable manager shortcut'
        Click-VisualPoint $delete.X $delete.Y
        $null = Wait-VisualCondition 'removing the shortcut through its own Delete command' {
            if (![IO.File]::Exists($link)) { return $true }
            # Some desktops confirm the recycle operation. Confirm only a dialog naming this fixture.
            $dialog = Get-VisualForegroundElement
            if ($dialog.Current.ClassName -ne '#32770') { return }
            $labels = $dialog.FindAll([Windows.Automation.TreeScope]::Descendants, [Windows.Automation.Condition]::TrueCondition)
            if (!($labels | Where-Object { $_.Current.Name -like "*$name*" })) { return }
            $yes = Find-VisualElement $dialog -Id '6'
            if ($yes) { Click-VisualElement $yes }
        }
        if ([IO.File]::ReadAllText($marker) -cne $name) { throw 'Deleting a shortcut affected its target folder.' }
        $null = Wait-VisualCondition 'the open manager to remove the row for the deleted shortcut' {
            -not (Find-VisibleFolderControl $manager -Name $folder)
        }
        Save-VisualFrame 'The shortcut was removed and its target file still exists'
    } finally {
        $shell = New-Object -ComObject Shell.Application
        $recycled = Find-RecycledFixture ($shell.NameSpace(10)) $directory ($name + '.lnk')
        if ($linkBytes -and $recycled -and ![IO.File]::Exists($link)) {
            Restore-RecycledFixture $link $linkBytes
        }
        if ($linkBytes -and (Test-RestoredFixture $link $linkBytes)) { [IO.File]::Delete($link) }
    }
}

function Invoke-DesktopActivationChecks {
    Invoke-VisualScenario 'open-document-in-default-app' { Test-AssociatedDocument }
    Invoke-VisualScenario 'toggle-with-folder-shortcut' { Test-ShortcutReactivation }
    Invoke-VisualScenario 'reveal-shortcut-in-explorer' { Test-RevealManagerShortcut }
    Invoke-VisualScenario 'delete-manager-shortcut' { Test-DeleteManagerShortcut }
}
