function Start-QuickLookTestReceiver([string] $Folder) {
    if (Get-Process -Name QuickLook -ErrorAction SilentlyContinue) {
        throw 'A separate QuickLook instance is running. Leave it untouched and use an isolated desktop for this check.'
    }
    $viewer = Join-Path $script:WorkPath 'QuickLook test receiver.exe'
    $source = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'fixtures/QuickLookReceiver.cs.template'))
    Add-Type -TypeDefinition $source -OutputType WindowsApplication -OutputAssembly $viewer `
        -ReferencedAssemblies 'System.dll', 'System.Core.dll', 'System.Drawing.dll', 'System.Windows.Forms.dll'
    $start = [Diagnostics.ProcessStartInfo]::new($viewer)
    $start.WorkingDirectory = $Folder
    $start.UseShellExecute = $false
    $start.RedirectStandardOutput = $true
    [Diagnostics.Process]::Start($start)
}

function Stop-QuickLookTestReceiver([Diagnostics.Process] $Listener) {
    try {
        if (!$Listener.HasExited) {
            $Listener.Kill()
            if (!$Listener.WaitForExit(5000)) { throw 'Could not stop the QuickLook test receiver.' }
        }
        Write-Host ($Listener.StandardOutput.ReadToEnd())
        Write-Host "QuickLook test receiver exit code: $($Listener.ExitCode)"
    } finally { $Listener.Dispose() }
}

function Test-QuickLookPreview([string] $SettingsFile) {
    Initialize-ShellGesture
    $folder = [IO.Directory]::CreateDirectory((Join-Path $script:WorkPath 'QuickLook samples')).FullName
    $name = 'QuickLook sample ' + [char]0x03a9 + '.txt'
    $sample = Join-Path $folder $name
    [IO.File]::WriteAllText($sample, 'FolderDock sent this file through the QuickLook pipe.')
    $secondName = 'Second preview.txt'
    $second = Join-Path $folder $secondName
    [IO.File]::WriteAllText($second, 'The same QuickLook process received a second file.')
    Stop-VisualApp
    $saved = [IO.File]::ReadAllBytes($SettingsFile)
    $listener = $null
    try {
        $listener = Start-QuickLookTestReceiver $folder
        $ready = Join-Path $script:WorkPath 'QuickLook test receiver.ready'
        $null = Wait-VisualCondition 'the test receiver to acquire the QuickLook pipe' {
            $listener.HasExited -or ([IO.File]::Exists($ready) -and [IO.File]::ReadAllText($ready) -eq [string]$listener.Id)
        }
        if ($listener.HasExited) { throw "The QuickLook test receiver exited before it was ready (exit $($listener.ExitCode))." }

        $manager = Open-VisualManager
        Select-ManagerPreviewOption $manager 'QuickLookOption'
        $null = Wait-VisualCondition 'the manager to save the selected QuickLook adapter' {
            ([IO.File]::ReadAllText($SettingsFile) | ConvertFrom-Json).preview.mode -ceq 'QuickLook'
        }
        $popup = Open-VisualPopup -Folder $folder
        $grid = Wait-FolderControl $popup -Id 'ItemsGrid'
        Test-HoveredFilePreview $popup $grid $name $sample $listener.Id
        Click-ExposedPreviewControl $popup 'ViewToggle'
        $list = Wait-FolderControl $popup -Id 'ItemsList'
        Test-HoveredFilePreview $popup $list $secondName $second $listener.Id
        if (!$listener.WaitForExit(5000) -or $listener.ExitCode -ne 0) { throw 'The QuickLook test receiver did not exit cleanly.' }
    } catch {
        Write-VisualFailureContext
        throw
    } finally {
        try {
            if ($listener) { Stop-QuickLookTestReceiver $listener }
        } finally {
            try { Stop-VisualApp } finally { [IO.File]::WriteAllBytes($SettingsFile, $saved) }
        }
    }
}
