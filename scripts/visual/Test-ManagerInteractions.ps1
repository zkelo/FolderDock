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
    Initialize-PickerInterop
    $dialogHandle = [IntPtr]$picker.Current.NativeWindowHandle
    $edit = [VisualFolderPicker]::GetDlgItem($dialogHandle, 1152)
    $button = [VisualFolderPicker]::GetDlgItem($dialogHandle, 1)
    if ($edit -eq [IntPtr]::Zero) {
        $edit = [IntPtr](Find-VisualElement $picker -Id '1152').Current.NativeWindowHandle
    }
    if ($button -eq [IntPtr]::Zero) {
        $button = [IntPtr](Find-VisualElement $picker -Id '1').Current.NativeWindowHandle
    }
    if ($edit -eq [IntPtr]::Zero -or $button -eq [IntPtr]::Zero) { throw 'Missing native folder picker controls.' }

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

function Test-ExplorerSelection([string]$ShortcutPath) {
    $baseName = [IO.Path]::GetFileNameWithoutExtension($ShortcutPath)
    $fileName = [IO.Path]::GetFileName($ShortcutPath)
    $window = Get-VisualForegroundElement
    if ($window.Current.ClassName -notin @('CabinetWClass', 'ExploreWClass')) { return $false }
    $entry = Find-VisualElement $window -Name $baseName
    if (-not $entry) { $entry = Find-VisualElement $window -Name $fileName }
    if (-not $entry) { return $false }
    $selection = $null
    if ($entry.TryGetCurrentPattern([System.Windows.Automation.SelectionItemPattern]::Pattern, [ref]$selection) -and
        $selection.Current.IsSelected) { return $true }
    $legacyType = 'System.Windows.Automation.LegacyIAccessiblePattern' -as [type]
    $legacy = $null
    if ($legacyType -and $entry.TryGetCurrentPattern($legacyType::Pattern, [ref]$legacy) -and
        ($legacy.Current.State -band 2)) { return $true }
    Send-VisualKeys '^c'
    return ([Windows.Forms.Clipboard]::GetFileDropList()) -contains $ShortcutPath
}

function Test-ExplorerSelectCapability([string]$FixturePath, [string]$ShortcutPath) {
    $controlFolder = Join-Path $FixturePath ('Explorer control ' + [guid]::NewGuid().ToString('N').Substring(0,8))
    $null = New-Item -Path $controlFolder -ItemType Directory
    $reference = Join-Path $controlFolder 'Expected selection.lnk'
    $other = Join-Path $controlFolder 'Another shortcut.lnk'
    try {
        Copy-Item -LiteralPath $ShortcutPath -Destination $reference
        Copy-Item -LiteralPath $ShortcutPath -Destination $other
        [Windows.Forms.Clipboard]::Clear()
        $null = Start-Process -FilePath (Join-Path $env:windir 'explorer.exe') -ArgumentList ('/select,"{0}"' -f $reference)
        try {
            $null = Wait-VisualCondition 'reference Explorer /select operation' { Test-ExplorerSelection $reference } 12
            Save-VisualFrame 'Reference Explorer command selected its shortcut'
            return $true
        } catch {
            if ($_.Exception.Message.Trim() -ne 'Timed out waiting for reference Explorer /select operation.') { throw }
            Write-Host "Shell reference: $($_.Exception.Message)"
            Save-VisualFrame 'Reference Explorer command could not demonstrate shortcut selection'
            return $false
        }
    } finally {
        [IO.File]::Delete($reference)
        [IO.File]::Delete($other)
        [IO.Directory]::Delete($controlFolder)
    }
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
            [Windows.Forms.Clipboard]::Clear()
            Click-VisualElement $reveal
            try {
                $null = Wait-VisualCondition 'Explorer selected the application shortcut' { Test-ExplorerSelection $shortcutPath } 15
                Save-VisualFrame 'Explorer selected the application shortcut'
            } catch {
                Save-VisualFrame 'Explorer result after Show shortcut'
                $reason = $_.Exception.Message
                if (Test-ExplorerSelectCapability $FixturePath $shortcutPath) { throw $reason }
                Skip-VisualScenario 'Selection unavailable on this desktop: an independent Explorer /select invocation also failed for a known shortcut.'
            }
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
