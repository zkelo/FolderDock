function Test-QuickLookImagePixels([int] $ViewerId) {
    $handle = [DesktopProbe]::VisibleAppWindow($ViewerId)
    $rect = [DesktopProbe+Rect]::new()
    if ($handle -eq [IntPtr]::Zero -or ![DesktopProbe]::GetWindowRect($handle, [ref]$rect)) { return $false }
    $x = [int](($rect.Left + $rect.Right) / 2) - 48
    $y = [int](($rect.Top + $rect.Bottom) / 2)
    if ([VisualShellGesture]::RootAt($x, $y) -ne $handle -or [VisualShellGesture]::RootAt($x + 96, $y) -ne $handle) {
        return $false
    }
    $row = [Drawing.Bitmap]::new(97, 1)
    try {
        $graphics = [Drawing.Graphics]::FromImage($row)
        try { $graphics.CopyFromScreen($x, $y, 0, 0, $row.Size) } finally { $graphics.Dispose() }
        $left = $row.GetPixel(0, 0)
        $right = $row.GetPixel(96, 0)
        # Distinguish the two colored halves of the fixture inside QuickLook's own window.
        return $left.B -gt 190 -and $left.R -lt 75 -and $left.G -gt 100 -and $left.G -lt 165 -and
            $right.R -gt 215 -and $right.G -gt 145 -and $right.G -lt 205 -and $right.B -lt 45
    } finally { $row.Dispose() }
}

function Test-QuickLookApplication([string] $SettingsFile, [string] $Executable) {
    if (Get-Process -Name QuickLook -ErrorAction SilentlyContinue) {
        throw 'An existing QuickLook process is running. This scenario requires an isolated desktop.'
    }
    Initialize-ShellGesture
    $folder = [IO.Directory]::CreateDirectory((Join-Path $script:WorkPath 'Real QuickLook samples')).FullName
    $name = 'FolderDock preview.png'
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'fixtures/preview-colors.png') -Destination (Join-Path $folder $name)
    Stop-VisualApp
    $saved = [IO.File]::ReadAllBytes($SettingsFile)
    $viewer = $null
    try {
        $manager = Open-VisualManager
        Select-ManagerPreviewOption $manager 'QuickLookOption'
        $null = Wait-VisualCondition 'the QuickLook preference to be saved' {
            ([IO.File]::ReadAllText($SettingsFile) | ConvertFrom-Json).preview.mode -ceq 'QuickLook'
        }
        $viewer = Start-Process -FilePath $Executable -ArgumentList '/autorun' -WorkingDirectory (Split-Path $Executable) -PassThru
        $sid = [Security.Principal.WindowsIdentity]::GetCurrent().User.Value
        # Enumerating the pipe leaves the viewer's first connection available to FolderDock.
        $null = Wait-VisualCondition 'the portable QuickLook viewer to start listening' {
            if ($viewer.HasExited) { throw "QuickLook exited with code $($viewer.ExitCode)." }
            [IO.Directory]::GetFiles('\\.\pipe\') -contains "\\.\pipe\QuickLook.App.Pipe.$sid"
        } 30
        $popup = Open-VisualPopup -Folder $folder
        $grid = Wait-FolderControl $popup -Id 'ItemsGrid'
        Move-ToPreviewFile $grid $name
        $hwnd = [IntPtr]$popup.Current.NativeWindowHandle
        $null = Wait-VisualCondition 'the original folder to receive Space' { [DesktopProbe]::GetForegroundWindow() -eq $hwnd }
        Send-VisualKeys ' '
        $null = Wait-VisualCondition 'QuickLook to render the blue and amber image from FolderDock' {
            Test-QuickLookImagePixels $viewer.Id
        } 25
        Assert-PreviewFolderVisible $hwnd 'While the real QuickLook image is visible'
        Save-VisualFrame 'The QuickLook image plugin displays the selected image'
        Start-Sleep -Seconds 1 # Make the verified image readable in the recording.
        $previewHandle = [DesktopProbe]::VisibleAppWindow($viewer.Id)
        Send-VisualKeys ' '
        $null = Wait-VisualCondition 'a second Space to close the same QuickLook preview' {
            ![DesktopProbe]::IsWindowVisible($previewHandle)
        }
        Assert-PreviewFolderVisible $hwnd 'After closing the real QuickLook preview'
        Save-VisualFrame 'The second Space returns to the original folder'
    } catch {
        Write-VisualFailureContext
        throw
    } finally {
        try {
            if ($viewer) {
                try {
                    if (!$viewer.HasExited) { $viewer.Kill(); $null = $viewer.WaitForExit(5000) }
                } finally { $viewer.Dispose() }
            }
        } finally {
            try { Stop-VisualApp } finally { [IO.File]::WriteAllBytes($SettingsFile, $saved) }
        }
    }
}
