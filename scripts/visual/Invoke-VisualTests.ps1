[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string] $AppPath,
    [Parameter(Mandatory)] [string] $OutputPath,
    [switch] $PlacementOnly,
    [switch] $RequireTwoMonitors,
    [switch] $SkipScreenshotReport
)

$ErrorActionPreference = 'Stop'
$OutputPath = [IO.Directory]::CreateDirectory($OutputPath).FullName
$script:Results = [Collections.Generic.List[object]]::new()
$script:Topology = @()
$script:AppProcess = $null

. "$PSScriptRoot/VisualEvidence.ps1"

function Save-VisualFile([string] $Path) {
    $bytes = $null
    if ([IO.File]::Exists($Path)) { $bytes = [IO.File]::ReadAllBytes($Path) }
    [pscustomobject]@{ Path = $Path; Bytes = $bytes }
}

function Restore-VisualFile($Snapshot) {
    if (!$Snapshot) { return }
    if ($null -eq $Snapshot.Bytes) { [IO.File]::Delete($Snapshot.Path) }
    else { [IO.File]::WriteAllBytes($Snapshot.Path, $Snapshot.Bytes) }
}

function Save-RegistryValue([string] $KeyPath, [string] $Name) {
    $key = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey($KeyPath)
    $entry = [pscustomobject]@{ KeyPath = $KeyPath; Name = $Name; Existed = $false; Kind = $null; Value = $null }
    if ($key) {
        try {
            if ($key.GetValueNames() -contains $Name) {
                $entry.Existed = $true
                $entry.Kind = $key.GetValueKind($Name)
                $entry.Value = $key.GetValue($Name, $null, [Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
            }
        } finally { $key.Dispose() }
    }
    $entry
}

function Restore-RegistryValue($Entry) {
    $key = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey($Entry.KeyPath, $true)
    if (!$key -and $Entry.Existed) { $key = [Microsoft.Win32.Registry]::CurrentUser.CreateSubKey($Entry.KeyPath) }
    if (!$key) { return }
    try {
        if ($Entry.Existed) { $key.SetValue($Entry.Name, $Entry.Value, $Entry.Kind) }
        else { $key.DeleteValue($Entry.Name, $false) }
    } finally { $key.Dispose() }
}

function Remove-VisualFixture {
    if (!$script:WorkPath -or !(Test-Path -LiteralPath $script:WorkPath)) { return }
    $directory = Get-Item -LiteralPath $script:WorkPath
    $tempRoot = [IO.Path]::GetFullPath([IO.Path]::GetTempPath()).TrimEnd('\')
    if ($directory.Parent.FullName.TrimEnd('\') -ne $tempRoot -or $directory.Name -notmatch '^FolderDock-visual-[0-9a-f]{32}$') {
        throw "Unexpected fixture path: $($directory.FullName)"
    }
    if ($directory.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw 'Refusing recursive cleanup of a linked fixture.' }
    if ($OutputPath -eq $directory.FullName -or $OutputPath.StartsWith($directory.FullName + '\', [StringComparison]::OrdinalIgnoreCase)) {
        throw 'Evidence directory must be outside the temporary fixture.'
    }
    Remove-Item -LiteralPath $directory.FullName -Recurse -Force
}

function Get-MonitorScale($Display) {
    [DesktopProbe]::MonitorScale($Display.Bounds.Left + 1, $Display.Bounds.Top + 1)
}

function Test-PopupPlacement($Display) {
    $root = Open-VisualPopup -Display $Display
    $null = Wait-VisualCondition 'the sample folder contents to load' {
        # Inspect the tree directly. An off-screen item can still identify the loaded folder.
        $name = [Windows.Automation.PropertyCondition]::new([Windows.Automation.AutomationElement]::NameProperty, 'Alpha.txt')
        $root.FindFirst([Windows.Automation.TreeScope]::Descendants, $name)
    }
    $hwnd = [IntPtr]$root.Current.NativeWindowHandle
    $rect = [DesktopProbe+Rect]::new()
    if (![DesktopProbe]::GetWindowRect($hwnd, [ref]$rect)) { throw 'Could not read popup bounds.' }
    $bounds = [Drawing.Rectangle]::FromLTRB($rect.Left, $rect.Top, $rect.Right, $rect.Bottom)
    $message = "Popup $bounds, target $($Display.DeviceName) work area $($Display.WorkingArea)"
    Save-VisualFrame $message
    # Leave the observed desktop visible in the recording before the result card.
    Start-Sleep -Seconds 1
    if ($bounds.Width -le 0 -or $bounds.Height -le 0 -or !$Display.WorkingArea.Contains($bounds)) { throw $message }
}

function Invoke-PlacementChecks {
    $primary = [Windows.Forms.Screen]::PrimaryScreen
    $others = @([Windows.Forms.Screen]::AllScreens | Where-Object { !$_.Primary })
    if (!$others.Count) {
        Invoke-VisualScenario 'secondary-popup-placement' {
            $reason = 'The placement test needs two active monitors in extended mode.'
            if ($RequireTwoMonitors) { throw $reason }
            Skip-VisualScenario $reason
        }
    }

    $index = 0
    foreach ($display in $others) {
        $index++
        $name = if ($others.Count -eq 1) { 'secondary-popup-placement' } else { "secondary-popup-placement-$index" }
        Invoke-VisualScenario $name {
            if ($primary.Bounds.IntersectsWith($display.Bounds)) {
                throw "Expected separate desktop areas for $($primary.DeviceName) and $($display.DeviceName)."
            }
            Test-PopupPlacement $display
        }
    }
    Invoke-VisualScenario 'primary-popup-placement' { Test-PopupPlacement $primary }
}

try {
    . "$PSScriptRoot/VisualDesktop.ps1"
    . "$PSScriptRoot/VisualRecording.ps1"
    if ([DesktopProbe]::SetThreadDpiAwarenessContext([IntPtr]::new(-4)) -eq [IntPtr]::Zero) {
        throw 'Cannot enable per-monitor DPI awareness for physical desktop coordinates.'
    }
    $AppPath = (Resolve-Path -LiteralPath $AppPath).Path
    if (Get-Process -Name FolderDock -ErrorAction SilentlyContinue) { throw 'A separate FolderDock instance is already running.' }
    foreach ($display in [Windows.Forms.Screen]::AllScreens) {
        $script:Topology += "$($display.DeviceName) $($display.Bounds) at $(Get-MonitorScale $display)%"
    }

    $script:WorkPath = Join-Path ([IO.Path]::GetTempPath()) ('FolderDock-visual-' + [guid]::NewGuid().ToString('N'))
    $script:FixturePath = Join-Path $script:WorkPath 'Visual samples'
    [IO.Directory]::CreateDirectory((Join-Path $script:FixturePath 'Documents')) | Out-Null
    foreach ($file in @('Alpha.txt','Bravo.txt','Documents\Project notes.txt')) {
        [IO.File]::WriteAllText((Join-Path $script:FixturePath $file), $file)
    }

    $settingsFolder = Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) 'FolderDock'
    $settingsFile = Join-Path $settingsFolder 'settings.json'
    [IO.Directory]::CreateDirectory($settingsFolder) | Out-Null
    $updateCheckFile = Join-Path $settingsFolder 'update-check.json'
    $savedSettings = Save-VisualFile $settingsFile
    $savedUpdateCheck = Save-VisualFile $updateCheckFile
    [IO.File]::WriteAllText($settingsFile, '{"autoInstallUpdates":false}')
    # Keep automatic checks out of the UI tests, especially when testing the installation preference.
    $recentCheck = @{ lastCheckUtc = [DateTimeOffset]::UtcNow.ToString('O') } | ConvertTo-Json -Compress
    [IO.File]::WriteAllText($updateCheckFile, $recentCheck)
    $startupValues = @(
        Save-RegistryValue 'Software\Microsoft\Windows\CurrentVersion\Run' 'FolderDock'
        Save-RegistryValue 'Software\FolderDock' 'StartupConfigured'
    )

    Invoke-PlacementChecks
    if (!$PlacementOnly) {
        Invoke-VisualScenario 'outside-click-dismisses-popup' {
            $popup = Open-VisualPopup
            $null = Wait-VisualCondition 'visible folder contents' { Find-VisualElement $popup -Name 'Alpha.txt' }
            $null = Wait-VisualCondition 'the popup to own the foreground' {
                [DesktopProbe]::Owner([DesktopProbe]::GetForegroundWindow()) -eq $script:AppProcess.Id
            }
            # PopupSession intentionally ignores deactivation for 300 ms immediately after showing.
            Start-Sleep -Milliseconds 350
            Save-VisualFrame 'Folder visible before clicking outside'
            Click-OutsidePopup
            $null = Wait-VisualCondition 'the unpinned popup to disappear' {
                !$script:AppProcess.HasExited -and [DesktopProbe]::VisibleAppWindow($script:AppProcess.Id) -eq [IntPtr]::Zero
            }
        }
        . "$PSScriptRoot/Test-FolderInteractions.ps1"
        . "$PSScriptRoot/Test-PreviewExecutable.ps1"
        . "$PSScriptRoot/Test-QuickLookPreview.ps1"
        . "$PSScriptRoot/Test-QuickLookApplication.ps1"
        . "$PSScriptRoot/ShortcutIconFixtures.ps1"
        . "$PSScriptRoot/Test-ShortcutIcons.ps1"
        . "$PSScriptRoot/Test-ShellInteractions.ps1"
        . "$PSScriptRoot/Test-ManagerInteractions.ps1"
        . "$PSScriptRoot/Test-DesktopActivation.ps1"
        Invoke-VisualScenario 'preview-executable' { Test-PreviewExecutable $settingsFile }
        Invoke-VisualScenario 'quicklook-preview-plugin' { Test-QuickLookPreview $settingsFile }
        Invoke-VisualScenario 'quicklook-application' {
            if (!$env:FOLDERDOCK_TEST_QUICKLOOK) {
                if ($env:REQUIRE_TEST_QUICKLOOK -eq 'true') { throw 'The verified portable QuickLook release was not prepared.' }
                Skip-VisualScenario 'Set FOLDERDOCK_TEST_QUICKLOOK to a portable QuickLook executable on an isolated desktop.'
            }
            Test-QuickLookApplication $settingsFile $env:FOLDERDOCK_TEST_QUICKLOOK
        }
        Invoke-FolderInteractions
        . "$PSScriptRoot/Test-SystemAppearance.ps1"
        Invoke-SystemAppearanceChecks
        Invoke-ShellInteractions
        Invoke-ManagerInteractions -AppPath $AppPath -FixturePath $script:FixturePath -SettingsFile $settingsFile
        Invoke-DesktopActivationChecks
    }
} catch {
    $setupError = $_.Exception.Message
    Invoke-VisualScenario 'test-environment' { throw $setupError } -SetupFailure
} finally {
    try {
        try {
            if ($script:AppProcess) { Stop-VisualApp }
            foreach ($entry in $startupValues) { Restore-RegistryValue $entry }
        } finally {
            try { Restore-VisualFile $savedSettings } finally { Restore-VisualFile $savedUpdateCheck }
        }
        Remove-VisualFixture
    } catch {
        $cleanupError = $_.Exception.Message
        Invoke-VisualScenario 'cleanup' { throw $cleanupError } -SetupFailure
    } finally {
        Write-VisualReport
        if (Get-Command ffmpeg.exe -CommandType Application -ErrorAction SilentlyContinue) {
            & python "$PSScriptRoot/recordings.py" $OutputPath
            if ($LASTEXITCODE -ne 0) { throw 'Could not assemble the scenario recordings and timeline.' }
        }
        [IO.File]::Delete((Join-Path $OutputPath 'scenarios.checkpoint.json'))
    }
}

if ($script:Results.Where({ $_.Status -eq 'Failed' }).Count -gt 0) { exit 1 }
exit 0
