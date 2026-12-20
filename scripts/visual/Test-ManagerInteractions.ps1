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

function New-VisualManagerShortcut($Shell, [string]$Path, [string]$Target) {
    $shortcut = $Shell.CreateShortcut($Path)
    $shortcut.TargetPath = $AppPath
    $shortcut.Arguments = '--folder "{0}"' -f $Target
    $shortcut.Save()
}

function Select-ManagerPreviewOption($Window, [string]$OptionId, [string]$ExpectedName, [switch]$ByMouse) {
    $selector = Wait-ManagerControl $Window 'PreviewSelector'
    if ($ByMouse) {
        Click-VisualElement $selector -HoldMilliseconds 150
    } else {
        $selector.SetFocus()
        Send-VisualKeys ' '
    }
    $option = Wait-VisualMenuItem $OptionId
    if ($ExpectedName -and $option.Current.Name -cne $ExpectedName) {
        throw "Expected preview option '$ExpectedName', found '$($option.Current.Name)'."
    }
    Save-VisualFrame "Preview menu - $($option.Current.Name)"
    Click-VisualElement $option
}

function Invoke-WithSavedManagerSettings([string]$SettingsFile, [scriptblock]$Action) {
    Stop-VisualApp
    $savedSettings = Save-VisualFile $SettingsFile
    try {
        & $Action
    } catch {
        # Capture the folder or manager before restoring settings stops the process.
        Write-VisualFailureContext
        throw
    } finally {
        try { Stop-VisualApp } finally { Restore-VisualFile $savedSettings }
    }
}

function Select-ManagerDefaultView([ValidateSet('Grid', 'List')] [string]$View) {
    $window = Open-VisualManager
    $option = Wait-ManagerControl $window "Default${View}View"
    Click-VisualElement $option
    $null = Wait-VisualCondition "$View selected in the folder manager" {
        $selection = $option.GetCurrentPattern([Windows.Automation.SelectionItemPattern]::Pattern)
        $selection.Current.IsSelected
    }
    Save-VisualFrame "$View selected as the default folder view"
}

function Wait-FolderViewItem($Popup, [ValidateSet('Grid', 'List')] [string]$View, [string]$Name) {
    $container = Wait-FolderControl $Popup -Id "Items$View"
    Wait-FolderControl $container -Name $Name
}

function Open-GridSubfolder($Popup, [string]$Name) {
    $grid = Wait-FolderControl $Popup -Id 'ItemsGrid'
    $position = @{ Bounds = $null }
    $tile = Wait-VisualCondition "a stationary $Name tile in the active grid" {
        if ([DesktopProbe]::GetForegroundWindow() -ne [IntPtr]$Popup.Current.NativeWindowHandle) { return }
        $item = Find-FolderItemContainer $grid $Name
        if (!$item -or $item.Current.IsOffscreen) { return }

        # The popup can resize after the item label first becomes visible.
        $bounds = $item.Current.BoundingRectangle
        if ($bounds.Width -gt 0 -and $bounds.Height -gt 0 -and $bounds.Equals($position.Bounds)) { return $item }
        $position.Bounds = $bounds
    }
    Save-VisualFrame 'This folder remembers its own grid view'
    Click-VisualElement $tile -HoldMilliseconds 150
    $null = Wait-FolderControl $Popup -Id 'BackButton'
}

function Test-DefaultFolderView([string]$SettingsFile) {
    Invoke-WithSavedManagerSettings $SettingsFile {
        $parent = Join-Path $script:WorkPath 'Default view samples'
        $child = [IO.Directory]::CreateDirectory((Join-Path $parent 'Archive')).FullName
        [IO.File]::WriteAllText((Join-Path $child 'Notes.txt'), 'Notes')

        Select-ManagerDefaultView 'List'
        $popup = Open-FolderInResidentProcess -Folder $parent -ExpectedItem 'Archive'
        $null = Wait-FolderViewItem $popup 'List' 'Archive'
        Save-VisualFrame 'The running app uses the new default immediately'

        $popup = Open-VisualPopup -Folder $parent
        $null = Wait-FolderViewItem $popup 'List' 'Archive'
        Save-VisualFrame 'New folder opens as a list after restart'

        $null = Set-FolderTestView $popup 'ItemsGrid'
        $popup = Open-VisualPopup -Folder $parent
        Open-GridSubfolder $popup 'Archive'
        $null = Wait-FolderViewItem $popup 'List' 'Notes.txt'
        Save-VisualFrame 'The subfolder still uses the default list view'

        Select-ManagerDefaultView 'Grid'
        $popup = Open-VisualPopup -Folder $child
        $null = Wait-FolderViewItem $popup 'Grid' 'Notes.txt'
        Save-VisualFrame 'The subfolder follows the new grid default'
    }
}

function Test-ManagerPreviewPreference([string]$SettingsFile) {
    Invoke-WithSavedManagerSettings $SettingsFile {
        $window = Open-VisualManager
        $test = Wait-ManagerControl $window 'TestPreview'
        if ($test.Current.IsEnabled) { throw 'Preview should be off in the initial test settings.' }
        $selector = Wait-ManagerControl $window 'PreviewSelector'
        $null = Wait-VisualCondition 'preview to be off in the current UI language' {
            $selector.Current.ItemStatus -cin @('Off', 'Выключен', 'Вимкнено')
        }
        $pluginName = 'QuickLook'
        Select-ManagerPreviewOption $window 'QuickLookOption' -ExpectedName $pluginName -ByMouse
        $null = Wait-VisualCondition 'the manager to display and save the selected QuickLook plugin' {
            $settings = [IO.File]::ReadAllText($SettingsFile) | ConvertFrom-Json
            $settings.preview.mode -ceq 'QuickLook' -and $test.Current.IsEnabled -and
                $selector.Current.ItemStatus -ceq $pluginName
        }
        Save-VisualFrame 'QuickLook selected in the folder manager'

        $window = Open-VisualManager
        $test = Wait-ManagerControl $window 'TestPreview'
        $selector = Wait-ManagerControl $window 'PreviewSelector'
        $null = Wait-VisualCondition 'the restarted manager to show the same QuickLook plugin and enable testing' {
            $selector.Current.ItemStatus -ceq $pluginName -and $test.Current.IsEnabled
        }
        Save-VisualFrame 'QuickLook remains selected after restarting FolderDock'

        Select-ManagerPreviewOption $window 'PreviewOff'
        $null = Wait-VisualCondition 'turning preview off to clear the saved viewer and disable testing' {
            $settings = [IO.File]::ReadAllText($SettingsFile) | ConvertFrom-Json
            $null -eq $settings.preview -and !$test.Current.IsEnabled
        }
        Save-VisualFrame 'Quick preview turned off in the folder manager'
    }
}

function Start-BackgroundUpdateProbe([string] $AppPath, [string] $StateFile, [string] $PreviousState) {
    $started = [DateTimeOffset]::UtcNow
    $script:AppProcess = [Diagnostics.Process]::Start($AppPath, '--background')
    $timer = [Diagnostics.Stopwatch]::StartNew()
    $idleSince = $null
    while ($timer.Elapsed.TotalSeconds -lt 25) {
        if ($script:AppProcess.HasExited) { throw "The background process exited with code $($script:AppProcess.ExitCode)." }
        if ([DesktopProbe]::HasWinUIWindow($script:AppProcess.Id, $true)) {
            throw 'FolderDock showed a window during background startup.'
        }
        $ready = [DesktopProbe]::HasWinUIWindow($script:AppProcess.Id, $false)
        if ($PreviousState) {
            if (![IO.File]::Exists($StateFile) -or [IO.File]::ReadAllText($StateFile) -cne $PreviousState) {
                throw 'Restarting FolderDock changed the timestamp of a recent update check.'
            }
            # The scheduler runs on the dispatcher after launch. Observe the resident process after it goes idle.
            if ($ready -and $script:AppProcess.WaitForInputIdle(0)) {
                if ($null -eq $idleSince) { $idleSince = $timer.Elapsed }
                if (($timer.Elapsed - $idleSince).TotalSeconds -ge 2) { return }
            }
        } elseif ($ready -and [IO.File]::Exists($StateFile)) {
            $state = [IO.File]::ReadAllText($StateFile)
            $timestamp = [DateTimeOffset](($state | ConvertFrom-Json).lastCheckUtc)
            if ($timestamp -lt $started -or $timestamp -gt [DateTimeOffset]::UtcNow) {
                throw "The saved update-check timestamp is outside this launch: $timestamp"
            }
            return $state
        }
        Start-Sleep -Milliseconds 100
    }
    throw 'Background startup did not reach the expected update-check state.'
}

function Test-BackgroundUpdateSchedule([string] $AppPath, [string] $SettingsFile) {
    Stop-VisualApp
    $stateFile = Join-Path ([IO.Path]::GetDirectoryName($SettingsFile)) 'update-check.json'
    $settings = Save-VisualFile $SettingsFile
    $schedule = Save-VisualFile $stateFile
    try {
        [IO.File]::WriteAllText($SettingsFile, '{}')
        [IO.File]::Delete($stateFile)
        $firstState = Start-BackgroundUpdateProbe $AppPath $stateFile
        Save-VisualFrame 'FolderDock recorded an update check with the manager closed'
        Stop-VisualApp
        Start-BackgroundUpdateProbe $AppPath $stateFile $firstState
        Save-VisualFrame 'The restarted background process kept the same update-check timestamp'
    } finally {
        try { Stop-VisualApp } finally {
            try { Restore-VisualFile $settings } finally { Restore-VisualFile $schedule }
        }
    }
}

function Get-SavedPreference([string]$Id) {
    if ($Id -eq 'AutoInstallCheck') {
        $settingsPath = Join-Path $env:LOCALAPPDATA 'FolderDock/settings.json'
        return (Get-Content -LiteralPath $settingsPath -Raw | ConvertFrom-Json).autoInstallUpdates
    }
    $runKey = 'HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Run'
    return [bool]([Microsoft.Win32.Registry]::GetValue($runKey, 'FolderDock', $null))
}

function Test-ManagerPreference([string]$Id, [string]$Caption, [switch]$Restart) {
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
        if ($Restart) {
            Stop-VisualApp
            $window = Open-VisualManager
            $checkbox = Wait-ManagerControl $window $Id
            $null = Wait-VisualCondition "$Caption restored after restarting FolderDock" {
                (Get-CheckboxState $checkbox) -eq $opposite
            }
            Save-VisualFrame "$Caption - still $opposite after restart"
        }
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

function Initialize-PickerInterop {
    if ('VisualFolderPicker' -as [type]) { return }
    Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
using System.Text;
public static class VisualFolderPicker {
    [DllImport("user32.dll")] public static extern IntPtr GetDlgItem(IntPtr dialog, int id);
    [DllImport("user32.dll", CharSet=CharSet.Unicode, EntryPoint="SendMessageW")]
    private static extern IntPtr SetText(IntPtr control, uint message, IntPtr size, string text);
    [DllImport("user32.dll", CharSet=CharSet.Unicode, EntryPoint="SendMessageW")]
    private static extern IntPtr ReadText(IntPtr control, uint message, int size, StringBuilder text);
    [DllImport("user32.dll")] private static extern bool PostMessage(IntPtr control, uint message, IntPtr wParam, IntPtr lParam);
    public static string GetFolder(IntPtr edit) {
        var text = new StringBuilder(32768);
        ReadText(edit, 0x000D, text.Capacity, text);
        return text.ToString();
    }
    public static void SetFolder(IntPtr edit, string folder) {
        if (SetText(edit, 0x000C, IntPtr.Zero, folder) == IntPtr.Zero)
            throw new InvalidOperationException("The folder-name field rejected the path.");
    }
    public static void Confirm(IntPtr button) {
        if (!PostMessage(button, 0x00F5, IntPtr.Zero, IntPtr.Zero))
            throw new InvalidOperationException("Could not click Select Folder.");
    }
}
'@
}

function Get-VisualPickerHandles($Picker) {
    Initialize-PickerInterop
    $dialog = [IntPtr]$Picker.Current.NativeWindowHandle
    $edit = [VisualFolderPicker]::GetDlgItem($dialog, 1152)
    if ($edit -eq [IntPtr]::Zero) {
        $editElement = Find-VisualElement $Picker -Id '1152'
        if ($editElement) { $edit = [IntPtr]$editElement.Current.NativeWindowHandle }
    }
    if ($edit -eq [IntPtr]::Zero) {
        $combo = Find-VisualElement $Picker -Id '1148'
        if ($combo) {
            $editClass = [Windows.Automation.PropertyCondition]::new(
                [Windows.Automation.AutomationElement]::ClassNameProperty, 'Edit')
            $editElement = if ($combo.Current.ClassName -eq 'Edit') { $combo }
                else { $combo.FindFirst([Windows.Automation.TreeScope]::Descendants, $editClass) }
            if ($editElement) { $edit = [IntPtr]$editElement.Current.NativeWindowHandle }
        }
    }
    $button = [VisualFolderPicker]::GetDlgItem($dialog, 1)
    if ($button -eq [IntPtr]::Zero) {
        $defaultButton = Find-VisualElement $Picker -Id '1'
        if ($defaultButton) { $button = [IntPtr]$defaultButton.Current.NativeWindowHandle }
    }
    if ($edit -eq [IntPtr]::Zero -or $button -eq [IntPtr]::Zero) { throw 'Missing native picker controls.' }
    [pscustomobject]@{ Dialog = $dialog; Edit = $edit; Button = $button }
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
    $handles = Get-VisualPickerHandles $picker
    $dialogHandle = $handles.Dialog
    $edit = $handles.Edit
    $button = $handles.Button

    $itemName = [IO.Path]::GetFileName($FolderPath)
    $item = Find-VisualElement $picker -Name $itemName
    $pattern = $null
    if ($item -and $item.TryGetCurrentPattern([System.Windows.Automation.SelectionItemPattern]::Pattern, [ref]$pattern)) {
        $pattern.Select()
    }
    if ([VisualFolderPicker]::GetFolder($edit) -notin @($itemName, $FolderPath)) {
        [VisualFolderPicker]::SetFolder($edit, $FolderPath)
    }
    $selectedName = [VisualFolderPicker]::GetFolder($edit)
    if ($selectedName -notin @($itemName, $FolderPath)) { throw "Picker has an unexpected selection: $selectedName" }
    Save-VisualFrame 'Selected test folder in the picker'
    [VisualFolderPicker]::Confirm($button)
    $outcome = Wait-VisualCondition 'picker dismissal or navigation into the selected folder' {
        if (-not [DesktopProbe]::IsWindowVisible($dialogHandle)) { return 'closed' }
        $address = Find-VisualElement $picker -Id '1001'
        if ($address -and $address.Current.Name.EndsWith($itemName, [StringComparison]::OrdinalIgnoreCase)) { return 'navigated' }
    }
    if ($outcome -eq 'navigated') {
        Save-VisualFrame 'Picker navigated into the requested folder'
        [VisualFolderPicker]::SetFolder($edit, '')
        [VisualFolderPicker]::Confirm($button)
        $null = Wait-VisualCondition 'final folder picker dismissal' { -not [DesktopProbe]::IsWindowVisible($dialogHandle) }
    }
}

function Invoke-ManagerInteractions([string]$AppPath, [string]$FixturePath, [string]$SettingsFile) {
    Invoke-VisualScenario -Name 'manager-window' -Action {
        $window = Open-VisualManager
        $null = Wait-ManagerControl $window 'StartAtLoginCheck'
        $null = Wait-ManagerControl $window 'AutoInstallCheck'
        $null = Wait-ManagerControl $window 'CheckUpdatesButton'
        $null = Wait-VisualCondition 'Add folder button' { Get-AddFolderControl $window }
        if ($env:FOLDERDOCK_PR_NUMBER) {
            $marker = "(PR #$env:FOLDERDOCK_PR_NUMBER)"
            $version = Wait-ManagerControl $window 'VersionText'
            if (!$version.Current.Name.EndsWith($marker) -or !$window.Current.Name.EndsWith($marker)) {
                throw "Expected $marker in the manager title and version. Found '$($window.Current.Name)' and '$($version.Current.Name)'."
            }
        }
        Save-VisualFrame 'Folder manager and settings'
    }

    Invoke-VisualScenario -Name 'background-update-schedule' -Action {
        Test-BackgroundUpdateSchedule $AppPath $SettingsFile
    }

    Invoke-VisualScenario -Name 'automatic-update-preference' -Action {
        Invoke-WithSavedManagerSettings $SettingsFile {
            Test-ManagerPreference 'AutoInstallCheck' 'Automatic installation' -Restart
        }
    }

    Invoke-VisualScenario -Name 'sign-in-startup-preference' -Action {
        Test-ManagerPreference 'StartAtLoginCheck' 'Background startup'
    }

    Invoke-VisualScenario -Name 'default-folder-view' -Action {
        Test-DefaultFolderView $SettingsFile
    }

    Invoke-VisualScenario -Name 'preview-viewer-preference' -Action {
        Test-ManagerPreviewPreference $SettingsFile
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
        $documents = [Environment]::GetFolderPath([Environment+SpecialFolder]::MyDocuments)
        $folder = Join-Path $documents $name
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
    $controlPath = Join-Path $FixturePath 'Manager persistent target'
    $controlShortcut = Join-Path $shortcutDirectory ('Visual control ' + [guid]::NewGuid().ToString('N') + '.lnk')
    $null = New-Item -Path $targetPath -ItemType Directory
    try {
        $null = New-Item -Path $controlPath -ItemType Directory
        $null = [IO.Directory]::CreateDirectory($shortcutDirectory)
        $shell = New-Object -ComObject WScript.Shell
        New-VisualManagerShortcut $shell $shortcutPath $targetPath
        New-VisualManagerShortcut $shell $controlShortcut $controlPath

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

        Invoke-VisualScenario -Name 'filter-a-missing-shortcut-target' -Action {
            $window = Open-VisualManager
            $null = Wait-VisualCondition 'existing target listed' { Find-VisualElement $window -Name $targetPath }
            Save-VisualFrame 'Existing shortcut target'
            [IO.Directory]::Delete($targetPath)
            $window = Open-VisualManager
            $null = Wait-VisualCondition 'completed listing contains the remaining shortcut' {
                Find-VisualElement $window -Name $controlPath
            }
            if (Find-VisualElement $window -Name $targetPath) { throw 'The deleted target is still listed.' }
            Save-VisualFrame 'Missing target removed from list'
        }
    }
    finally {
        if (Test-Path -LiteralPath $shortcutPath) { Remove-Item -LiteralPath $shortcutPath }
        if (Test-Path -LiteralPath $controlShortcut) { Remove-Item -LiteralPath $controlShortcut }
        if ([IO.Directory]::Exists($targetPath)) { [IO.Directory]::Delete($targetPath) }
        if ([IO.Directory]::Exists($controlPath)) { [IO.Directory]::Delete($controlPath) }
    }
}
