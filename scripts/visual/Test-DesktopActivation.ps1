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
        Start-Sleep -Milliseconds 750 # Record the selection before closing Explorer.
    } finally {
        if ($opened -and $opened.HWND -notin $previous -and $opened.Document.Folder.Self.Path -eq $shortcutDirectory) {
            $opened.Quit()
        }
        [IO.File]::Delete($link)
    }
}

function Invoke-DesktopActivationChecks {
    Invoke-VisualScenario 'open-document-in-default-app' { Test-AssociatedDocument }
    Invoke-VisualScenario 'toggle-with-folder-shortcut' { Test-ShortcutReactivation }
    Invoke-VisualScenario 'reveal-shortcut-in-explorer' { Test-RevealManagerShortcut }
}
