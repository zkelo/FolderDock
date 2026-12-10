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

    $classes = [Microsoft.Win32.Registry]::CurrentUser.CreateSubKey('Software\Classes')
    $document = $null
    try {
        # Both keys are unique to this run. Existing file types and user choices are untouched.
        [Microsoft.Win32.Registry]::SetValue("$($classes.Name)\$fileType", '', 'FolderDock test document')
        [Microsoft.Win32.Registry]::SetValue("$($classes.Name)\$fileType\shell\open\command", '', ('"{0}" "%1"' -f $viewer))
        [Microsoft.Win32.Registry]::SetValue("$($classes.Name)\$extension", '', $fileType)
        $popup = Open-VisualPopup -Folder $folder
        $item = Wait-FolderControl $popup -Name $fileName
        Click-VisualElement $item
        $title = [Windows.Automation.PropertyCondition]::new(
            [Windows.Automation.AutomationElement]::NameProperty, "$fileName - $file")
        $document = Wait-VisualCondition 'the application registered for this file type to show the document' {
            [Windows.Automation.AutomationElement]::RootElement.FindFirst([Windows.Automation.TreeScope]::Children, $title)
        }
        $null = Wait-FolderControl $document -Name $message
        Wait-ClosedFolderPopup
        Save-VisualFrame 'The default application displays the clicked file and the unpinned folder is closed'
        Start-Sleep -Milliseconds 750 # Keep the opened document readable in the recording.
    } finally {
        if ($document) { $null = [DesktopProbe]::RequestClose([IntPtr]$document.Current.NativeWindowHandle) }
        try {
            $classes.DeleteSubKeyTree($extension, $false)
            $classes.DeleteSubKeyTree($fileType, $false)
        } finally { $classes.Dispose() }
    }
}

function Test-ShortcutReactivation {
    $popup = Open-VisualPopup
    $null = Wait-FolderControl $popup -Name 'Alpha.txt'
    $pin = Wait-FolderControl $popup -Id 'PinToggle'
    Click-VisualElement $pin
    $null = Wait-VisualCondition 'the popup to be pinned before launching its shortcut again' {
        (Get-CheckboxState $pin) -eq [Windows.Automation.ToggleState]::On
    }
    $shortcut = Join-Path $script:WorkPath 'Open sample folder.lnk'
    Start-Process -FilePath $shortcut
    Wait-ClosedFolderPopup
    Save-VisualFrame 'Activating the shortcut again closes even a pinned folder'
    # Show the closed desktop in the video and allow the intentional taskbar debounce to expire.
    Start-Sleep -Seconds 1
    Start-Process -FilePath $shortcut
    $popup = Wait-VisualCondition 'the same resident process to reopen its folder' { Get-PopupElement }
    $null = Wait-FolderControl $popup -Name 'Alpha.txt'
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
            foreach ($window in $shell.Windows()) {
                if ($window.Document.Folder.Self.Path -ne $shortcutDirectory) { continue }
                $selected = $window.Document.SelectedItems()
                if ($selected.Count -eq 1 -and $selected.Item(0).Path -eq $link) { return $window }
            }
        }
        Save-VisualFrame 'Show shortcut selects the matching .lnk file in File Explorer'
        Start-Sleep -Milliseconds 750 # Record the selection before entering rename mode.
        $null = Wait-VisualCondition 'Explorer to own the keyboard with only the test shortcut selected' {
            $selected = $opened.Document.SelectedItems()
            [DesktopProbe]::GetForegroundWindow() -eq [IntPtr]$opened.HWND -and
                $selected.Count -eq 1 -and $selected.Item(0).Path -eq $link
        }
        Send-VisualKeys '{F2}'
        $edit = Wait-VisualCondition 'the temporary shortcut name editor' {
            $focused = [Windows.Automation.AutomationElement]::FocusedElement
            if ($focused.Current.ControlType -ne [Windows.Automation.ControlType]::Edit -or
                $focused.Current.ProcessId -ne [DesktopProbe]::Owner([IntPtr]$opened.HWND)) { return }
            $pattern = $focused.GetCurrentPattern([Windows.Automation.ValuePattern]::Pattern)
            if ($pattern.Current.Value -in @([IO.Path]::GetFileNameWithoutExtension($link), [IO.Path]::GetFileName($link))) {
                return $pattern
            }
        }
        $name = if ($edit.Current.Value.EndsWith('.lnk')) { $newName + '.lnk' } else { $newName }
        $edit.SetValue($name)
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

function Test-DeleteManagerShortcut {
    $directory = [IO.Directory]::CreateDirectory((Join-Path $env:LOCALAPPDATA 'FolderDock\Shortcuts')).FullName
    $folder = [IO.Directory]::CreateDirectory((Join-Path $script:WorkPath 'Keep this target folder')).FullName
    $name = 'Delete only this shortcut ' + [guid]::NewGuid().ToString('N')
    $link = Join-Path $directory ($name + '.lnk')
    $marker = Join-Path $folder 'Keep.txt'
    [IO.File]::WriteAllText($marker, $name)
    try {
        New-VisualManagerShortcut (New-Object -ComObject WScript.Shell) $link $folder
        $manager = Open-VisualManager
        $label = Wait-FolderControl $manager -Name $folder
        $point = Get-ShellElementCenter $label
        Click-VisualPoint $point.X $point.Y -Right
        $menu = Wait-VisualCondition 'the shortcut context menu owned by the manager' {
            $handle = [VisualShellGesture]::ActiveMenu($manager.Current.ProcessId)
            if ($handle -ne [IntPtr]::Zero) { [Windows.Automation.AutomationElement]::FromHandle($handle) }
        }
        $delete = Wait-VisualCondition 'the Delete command for the test shortcut' {
            foreach ($caption in 'Delete', 'Удалить', 'Видалити') {
                $item = Find-VisualElement $menu -Name $caption
                if ($item) { return $item }
            }
        }
        Save-VisualFrame 'Windows offers Delete for the disposable manager shortcut'
        Click-VisualElement $delete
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
        if ($recycled -and ![IO.File]::Exists($link)) {
            $recycled.InvokeVerb('undelete')
            $null = Wait-VisualCondition 'restoring the disposable shortcut for cleanup' { [IO.File]::Exists($link) }
        }
        [IO.File]::Delete($link)
    }
}

function Invoke-DesktopActivationChecks {
    Invoke-VisualScenario 'open-document-in-default-app' { Test-AssociatedDocument }
    Invoke-VisualScenario 'toggle-with-folder-shortcut' { Test-ShortcutReactivation }
    Invoke-VisualScenario 'reveal-shortcut-in-explorer' { Test-RevealManagerShortcut }
    Invoke-VisualScenario 'delete-manager-shortcut' { Test-DeleteManagerShortcut }
}
