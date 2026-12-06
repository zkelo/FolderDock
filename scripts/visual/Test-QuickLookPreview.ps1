function Start-QuickLookTestReceiver([string] $Folder) {
    if (Get-Process -Name QuickLook -ErrorAction SilentlyContinue) {
        throw 'A separate QuickLook instance is running. Leave it untouched and use an isolated desktop for this check.'
    }
    $viewer = Join-Path $script:WorkPath 'QuickLook test receiver.exe'
    $source = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'fixtures/QuickLookReceiver.cs.template'))
    Add-Type -TypeDefinition $source -OutputType WindowsApplication -OutputAssembly $viewer `
        -ReferencedAssemblies 'System.dll', 'System.Core.dll', 'System.Drawing.dll', 'System.Windows.Forms.dll'
    Start-Process -FilePath $viewer -WorkingDirectory $Folder -PassThru
}

function Test-QuickLookPreview([string] $SettingsFile) {
    $folder = [IO.Directory]::CreateDirectory((Join-Path $script:WorkPath 'QuickLook samples')).FullName
    $name = 'QuickLook sample ' + [char]0x03a9 + '.txt'
    $sample = Join-Path $folder $name
    [IO.File]::WriteAllText($sample, 'FolderDock sent this file through the QuickLook pipe.')
    Stop-VisualApp
    $saved = [IO.File]::ReadAllBytes($SettingsFile)
    $listener = $null
    try {
        $listener = Start-QuickLookTestReceiver $folder
        $ready = Join-Path $script:WorkPath 'QuickLook test receiver.ready'
        $null = Wait-VisualCondition 'the test receiver to acquire the QuickLook pipe' {
            $listener.HasExited -or ([IO.File]::Exists($ready) -and [IO.File]::ReadAllText($ready) -eq [string]$listener.Id)
        }
        if ($listener.HasExited) { throw "The test receiver could not start (exit $($listener.ExitCode)). The QuickLook pipe may already be in use." }

        $manager = Open-VisualManager
        Select-ManagerPreviewOption $manager 'QuickLookOption'
        $null = Wait-VisualCondition 'the manager to save the selected QuickLook adapter' {
            ([IO.File]::ReadAllText($SettingsFile) | ConvertFrom-Json).preview.mode -ceq 'QuickLook'
        }
        $popup = Open-VisualPopup -Folder $folder
        $grid = Wait-FolderControl $popup -Id 'ItemsGrid'
        Test-HoveredFilePreview $popup $grid $name $sample $listener.Id
        if (!$listener.WaitForExit(5000) -or $listener.ExitCode -ne 0) { throw 'The QuickLook test receiver did not exit cleanly.' }
    } finally {
        try {
            if ($listener) {
                if (!$listener.HasExited) { $listener.Kill(); $listener.WaitForExit() }
                $listener.Dispose()
            }
        } finally {
            try { Stop-VisualApp } finally { [IO.File]::WriteAllBytes($SettingsFile, $saved) }
        }
    }
}
