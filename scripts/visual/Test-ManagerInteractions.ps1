function Wait-ManagerControl($Window, [string]$Id) {
    Wait-VisualCondition "manager control $Id" { Find-VisualElement $Window -Id $Id }
}

function Get-AddFolderControl($Window) {
    # This button has localized text inside a StackPanel with an icon.
    $condition = [System.Windows.Automation.PropertyCondition]::new(
        [System.Windows.Automation.AutomationElement]::ControlTypeProperty,
        [System.Windows.Automation.ControlType]::Button)
    foreach ($button in $Window.FindAll([System.Windows.Automation.TreeScope]::Descendants, $condition)) {
        if ($button.Current.Name -match 'Add folder|Добавить папку|Додати папку') { return $button }
        foreach ($label in @('Add folder', 'Добавить папку', 'Додати папку')) {
            if (Find-VisualElement $button -Name $label) { return $button }
        }
    }
}

function Get-CheckboxState($Checkbox) {
    $pattern = $Checkbox.GetCurrentPattern([System.Windows.Automation.TogglePattern]::Pattern)
    return $pattern.Current.ToggleState
}

function Get-SavedPreference([string]$Id) {
    if ($Id -eq 'AutoUpdateCheck') {
        $settingsPath = Join-Path $env:LOCALAPPDATA 'FolderDock/settings.json'
        return (Get-Content -LiteralPath $settingsPath -Raw | ConvertFrom-Json).autoCheckUpdates
    }
    $runKey = 'HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Run'
    return [bool]([Microsoft.Win32.Registry]::GetValue($runKey, 'FolderDock', $null))
}

function Test-ManagerPreference([string]$Id, [string]$Caption) {
    $window = Open-VisualManager
    $checkbox = Wait-ManagerControl $window $Id
    $initial = Get-CheckboxState $checkbox
    $opposite = if ($initial -eq 'On') { 'Off' } else { 'On' }
    Save-VisualFrame "$Caption - initial setting"
    try {
        Click-VisualElement $checkbox
        $null = Wait-VisualCondition "$Caption toggled" {
            (Get-CheckboxState $checkbox) -eq $opposite -and (Get-SavedPreference $Id) -eq ($opposite -eq 'On')
        }
        Save-VisualFrame "$Caption - changed to $opposite"
    }
    finally {
        if ((Get-CheckboxState $checkbox) -ne $initial) { Click-VisualElement $checkbox }
    }
    $null = Wait-VisualCondition "$Caption restored" {
        (Get-CheckboxState $checkbox) -eq $initial -and (Get-SavedPreference $Id) -eq ($initial -eq 'On')
    }
}

function Write-ShellControls($Window) {
    $all = $Window.FindAll([System.Windows.Automation.TreeScope]::Descendants,
        [System.Windows.Automation.Condition]::TrueCondition)
    Write-Host ('Shell window: {0} [{1}]' -f $Window.Current.Name, $Window.Current.ClassName)
    foreach ($control in $all | Select-Object -First 110) {
        $state = $control.Current
        Write-Host ('  {0} | {1} | {2} | {3}' -f $state.ControlType.ProgrammaticName, $state.AutomationId, $state.ClassName, $state.Name)
    }
}

function Select-VisualFolder($Window, [string]$FolderPath, [bool]$Elevated) {
    $add = Wait-VisualCondition 'Add folder button' { Get-AddFolderControl $Window }
    Click-VisualElement $add
    $picker = Wait-VisualCondition 'Windows folder picker' {
        $candidate = Get-VisualForegroundElement
        if ($Elevated -and (Find-VisualElement $Window -Name 'OK')) { return 'app-dialog' }
        if ($candidate -and $candidate.Current.ClassName -eq '#32770' -and
            (Find-VisualElement $candidate -Id '1')) { $candidate }
    }
    if ($picker -eq 'app-dialog') {
        # Windows.Storage.Pickers can report E_ACCESSDENIED to an elevated app.
        $elements = $Window.FindAll([System.Windows.Automation.TreeScope]::Descendants,
            [System.Windows.Automation.Condition]::TrueCondition)
        $text = ($elements | ForEach-Object { $_.Current.Name }) -join ' '
        if ($text -notmatch '0x80070005|access (is )?denied|отказано в доступе|відмовлено в доступі') {
            throw "Folder picker failed for an unexpected reason: $text"
        }
        Save-VisualFrame 'Windows denied elevated folder selection'
        Click-VisualElement (Find-VisualElement $Window -Name 'OK')
        Skip-VisualScenario 'Windows denied folder selection to the elevated app. Use a standard-user desktop for the successful selection scenario.'
    }
    Save-VisualFrame 'Windows folder picker'
    Write-ShellControls $picker
    # Use the Shell's folder-name entry, independent of the specific address bar implementation.
    Send-VisualKeys '%n'
    $editType = [System.Windows.Automation.ControlType]::Edit
    $edit = Wait-VisualCondition 'editable folder or file name' {
        $focused = [System.Windows.Automation.AutomationElement]::FocusedElement
        if ($focused.Current.ControlType -eq $editType -and
            $focused.Current.Name -notmatch 'Search|Поиск|Пошук|address|адрес') { return $focused }
        $condition = [System.Windows.Automation.PropertyCondition]::new(
            [System.Windows.Automation.AutomationElement]::ControlTypeProperty, $editType)
        foreach ($field in $picker.FindAll([System.Windows.Automation.TreeScope]::Descendants, $condition)) {
            if (!$field.Current.IsOffscreen -and $field.Current.Name -match 'folder|file name|папк|имя файла') { return $field }
        }
    }
    $edit.SetFocus()
    [Windows.Forms.Clipboard]::SetText($FolderPath)
    Send-VisualKeys '^a'
    Send-VisualKeys '^v'
    $null = Wait-VisualCondition 'exact folder path in picker' {
        $value = $edit.GetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern)
        $value.Current.Value -eq $FolderPath
    }
    Save-VisualFrame 'Selected test folder in the picker'
    Click-VisualElement (Find-VisualElement $picker -Id '1')
}

function Invoke-ManagerInteractions([string]$AppPath, [string]$FixturePath) {
    Invoke-VisualScenario -Name 'manager-window' -Action {
        $window = Open-VisualManager
        $null = Wait-ManagerControl $window 'StartAtLoginCheck'
        $null = Wait-ManagerControl $window 'AutoUpdateCheck'
        $null = Wait-ManagerControl $window 'CheckUpdatesButton'
        $null = Wait-VisualCondition 'Add folder button' { Get-AddFolderControl $window }
        Save-VisualFrame 'Folder manager and settings'
    }

    Invoke-VisualScenario -Name 'automatic-update-preference' -Action {
        Test-ManagerPreference 'AutoUpdateCheck' 'Automatic update checks'
    }

    Invoke-VisualScenario -Name 'sign-in-startup-preference' -Action {
        Test-ManagerPreference 'StartAtLoginCheck' 'Background startup'
    }

    Invoke-VisualScenario -Name 'manual-update-check' -Action {
        $window = Open-VisualManager
        $check = Wait-ManagerControl $window 'CheckUpdatesButton'
        Click-VisualElement $check
        $dismiss = Wait-VisualCondition 'update result dialog' {
            foreach ($caption in @('OK', 'Later', 'Позже', 'Пізніше')) {
                $button = Find-VisualElement $window -Name $caption
                if ($button) { return $button }
            }
        } -TimeoutSeconds 45
        Save-VisualFrame 'Update result or network error'
        Click-VisualElement $dismiss
    }

    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    try {
        $principal = [Security.Principal.WindowsPrincipal]::new($identity)
        $elevated = $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    }
    finally { $identity.Dispose() }
    $pickerName = if ($elevated) { 'folder-picker-elevated' } else { 'create-folder-shortcut' }
    Invoke-VisualScenario -Name $pickerName -Action {
        $name = 'Added folder ' + [guid]::NewGuid().ToString('N').Substring(0, 8)
        $folder = Join-Path $FixturePath $name
        $linkPath = Join-Path $env:LOCALAPPDATA "FolderDock/Shortcuts/$name.lnk"
        if (Test-Path -LiteralPath $linkPath) { throw 'Test shortcut name is already in use.' }
        $null = New-Item -Path $folder -ItemType Directory
        try {
            $window = Open-VisualManager
            Select-VisualFolder $window $folder $elevated
            $confirm = Wait-VisualCondition 'Shortcut created confirmation' { Find-VisualElement $window -Name 'OK' }
            Save-VisualFrame 'Folder selection result'
            Click-VisualElement $confirm
            $null = Wait-VisualCondition 'new shortcut on disk and in the list' {
                (Test-Path -LiteralPath $linkPath -PathType Leaf) -and (Find-VisualElement $window -Name $folder)
            }
            Save-VisualFrame 'Shortcut listed in the manager'
        }
        finally {
            if (Test-Path -LiteralPath $linkPath) { Remove-Item -LiteralPath $linkPath }
            [IO.Directory]::Delete($folder)
        }
    }

    # Seed a separate shortcut so the Shell scenarios also run on elevated desktops.
    $targetPath = Join-Path $FixturePath 'Manager shortcut target'
    $shortcutDirectory = Join-Path $env:LOCALAPPDATA 'FolderDock/Shortcuts'
    $shortcutPath = Join-Path $shortcutDirectory ('Visual shortcut ' + [guid]::NewGuid().ToString('N') + '.lnk')
    $null = New-Item -Path $targetPath -ItemType Directory
    try {
        $null = [IO.Directory]::CreateDirectory($shortcutDirectory)
        $shell = New-Object -ComObject WScript.Shell
        $shortcut = $shell.CreateShortcut($shortcutPath)
        $shortcut.TargetPath = $AppPath
        $shortcut.Arguments = '--folder "{0}"' -f $targetPath
        $shortcut.Save()

        Invoke-VisualScenario -Name 'shortcut-context-menu' -Action {
            $window = Open-VisualManager
            $row = Wait-VisualCondition 'persisted shortcut row' { Find-VisualElement $window -Name $targetPath }
            $bounds = $row.Current.BoundingRectangle
            Click-VisualPoint ([int]($bounds.Left + $bounds.Width / 2)) ([int]($bounds.Top + $bounds.Height / 2)) -Right
            $desktop = [System.Windows.Automation.AutomationElement]::RootElement
            $menuCondition = [System.Windows.Automation.PropertyCondition]::new(
                [System.Windows.Automation.AutomationElement]::ClassNameProperty, '#32768')
            $null = Wait-VisualCondition 'native Explorer shortcut menu' {
                $desktop.FindFirst([System.Windows.Automation.TreeScope]::Children, $menuCondition)
            }
            Save-VisualFrame 'Native shortcut context menu'
            Send-VisualKeys '{ESC}'
        }

        Invoke-VisualScenario -Name 'reveal-shortcut-in-explorer' -Action {
            $window = Open-VisualManager
            $pathLabel = Wait-VisualCondition 'shortcut path' { Find-VisualElement $window -Name $targetPath }
            $row = $pathLabel
            $walker = [System.Windows.Automation.TreeWalker]::ControlViewWalker
            while ($row -and $row.Current.ControlType -ne [System.Windows.Automation.ControlType]::ListItem) {
                $row = $walker.GetParent($row)
            }
            if (-not $row) { throw 'Could not identify the manager shortcut row.' }
            $reveal = Wait-VisualCondition 'Show shortcut button' {
                foreach ($label in @('Show shortcut', 'Показать ярлык', 'Показати ярлик')) {
                    $button = Find-VisualElement $row -Name $label
                    if ($button) { return $button }
                }
            }
            $fileName = [IO.Path]::GetFileName($shortcutPath)
            Click-VisualElement $reveal
            $explorerWindow = Wait-VisualCondition 'Explorer window for the revealed shortcut' {
                $candidate = Get-VisualForegroundElement
                if ($candidate.Current.ClassName -in @('CabinetWClass', 'ExploreWClass')) { $candidate }
            } -TimeoutSeconds 25
            Write-ShellControls $explorerWindow
            # Explorer exposes selected filesystem items through CF_HDROP even if UIA wraps their display names.
            [Windows.Forms.Clipboard]::Clear()
            $null = Wait-VisualCondition "Explorer copied the selected shortcut $fileName" {
                if (([Windows.Forms.Clipboard]::GetFileDropList()) -contains $shortcutPath) { return $true }
                if ((Get-VisualForegroundElement).Current.NativeWindowHandle -eq $explorerWindow.Current.NativeWindowHandle) {
                    Send-VisualKeys '^c'
                }
                $actual = [Windows.Forms.Clipboard]::GetFileDropList()
                if ($actual.Count -gt 0 -and $actual -notcontains $shortcutPath) {
                    throw ('Actual selected paths: ' + ($actual -join ', '))
                }
                $actual -contains $shortcutPath
            } -TimeoutSeconds 20
            Save-VisualFrame 'Explorer selection'
        }

        Invoke-VisualScenario -Name 'filter-a-missing-shortcut-target' -Action {
            $window = Open-VisualManager
            $null = Wait-VisualCondition 'existing target listed' { Find-VisualElement $window -Name $targetPath }
            Save-VisualFrame 'Existing shortcut target'
            [IO.Directory]::Delete($targetPath)
            $window = Open-VisualManager
            $null = Wait-ManagerControl $window 'PinsList'
            $null = Wait-VisualCondition 'missing target filtered' { -not (Find-VisualElement $window -Name $targetPath) }
            Save-VisualFrame 'Missing target removed from list'
        }
    }
    finally {
        if (Test-Path -LiteralPath $shortcutPath) { Remove-Item -LiteralPath $shortcutPath }
        if ([IO.Directory]::Exists($targetPath)) { [IO.Directory]::Delete($targetPath) }
    }
}
