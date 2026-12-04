function Get-ShortcutIconBackground($Bounds) {
    # Sample the same row of the same item, just outside the image, for its local background.
    Get-IconSample ([Drawing.Rectangle]::new($Bounds.Left - 3, $Bounds.Top, 2, $Bounds.Height))
}

function Test-VisibleShortcutIcon($Bounds) {
    $icon = Get-IconSample $Bounds
    try {
        $background = Get-ShortcutIconBackground $Bounds
        try {
            $pixels = 0
            $rows = 0
            $left = 16
            $right = -1
            for ($y = 1; $y -lt 14; $y++) {
                $rowPixels = 0
                $behind = $background.GetPixel(8, $y)
                for ($x = 1; $x -lt 15; $x++) {
                    # At 16x16 the lower-left quadrant can be occupied by the Shell shortcut arrow.
                    if ($y -ge 7 -and $x -lt 10) { continue }
                    $color = $icon.GetPixel($x, $y)
                    $contrast = [Math]::Abs($color.R - $behind.R) + [Math]::Abs($color.G - $behind.G) +
                        [Math]::Abs($color.B - $behind.B)
                    if ($contrast -ge 75) {
                        $rowPixels++
                        $left = [Math]::Min($left, $x)
                        $right = [Math]::Max($right, $x)
                    }
                }
                if ($rowPixels) { $rows++; $pixels += $rowPixels }
            }
            return $pixels -ge 8 -and $rows -ge 3 -and $right - $left -ge 2
        } finally { $background.Dispose() }
    } finally { $icon.Dispose() }
}

function Get-IconColorDistance([Drawing.Color]$First, [Drawing.Color]$Second) {
    [Math]::Abs($First.R - $Second.R) + [Math]::Abs($First.G - $Second.G) + [Math]::Abs($First.B - $Second.B)
}

function Test-IconForegroundMatch($Source, $Candidate, $Background, $CandidateBackground = $Background) {
    $features = 0
    $matching = 0
    for ($y = 1; $y -lt 15; $y++) {
        $behind = $Background.GetPixel(8, $y)
        for ($x = 1; $x -lt 15; $x++) {
            if ($y -ge 7 -and $x -lt 10) { continue }
            $pixel = $Source.GetPixel($x, $y)
            if ((Get-IconColorDistance $pixel $behind) -lt 84) { continue }
            $features++
            # Permit one pixel of rasterization drift. Neutral outlines are also part of a Windows icon.
            :nearby for ($dy = -1; $dy -le 1; $dy++) {
                for ($dx = -1; $dx -le 1; $dx++) {
                    $nx = $x + $dx; $ny = $y + $dy
                    if ($ny -ge 7 -and $nx -lt 10) { continue }
                    $other = $Candidate.GetPixel($nx, $ny)
                    if ((Get-IconColorDistance $pixel $other) -le 88 -and
                        (Get-IconColorDistance $other ($CandidateBackground.GetPixel(8, $ny))) -ge 60) {
                        $matching++
                        break nearby
                    }
                }
            }
        }
    }
    return $features -ge 6 -and $matching -ge 0.72 * $features
}

function Get-ShellReferenceName([string]$Folder, $Case) {
    Initialize-ShortcutIconInterop
    $relative = [VisualShortcutFixtures]::GetShellIconIndex((Join-Path $Folder $Case.Name))
    $target = [VisualShortcutFixtures]::GetShellIconIndex((Join-Path $Folder 'Notepad.exe'))
    $control = [VisualShortcutFixtures]::GetShellIconIndex((Join-Path $Folder $Case.Reference))
    $reference = if ($relative -eq $target) { 'Notepad.exe' } elseif ($relative -eq $control) { $Case.Reference }
    $description = if ($reference) { $reference } else { 'native Shell drawing' }
    Write-Host "SHGetFileInfoW (List): $($Case.Name)=$relative, Notepad.exe=$target, $($Case.Reference)=$control; reference: $description"
    $reference
}

function Test-WindowsShellIconPixels([string]$Path, $Bounds, $ControlBounds = $null) {
    if (!(Test-VisibleShortcutIcon $Bounds)) { return $false }
    if ($ControlBounds -and !(Test-VisibleShortcutIcon $ControlBounds)) { return $false }
    $actual = Get-IconSample $Bounds
    $background = $null
    $reference = $null
    $controlBackground = $null
    try {
        $background = Get-ShortcutIconBackground $Bounds
        if ($ControlBounds) {
            $reference = Get-IconSample $ControlBounds
            $controlBackground = Get-ShortcutIconBackground $ControlBounds
            $referenceBackground = $controlBackground
        } else {
            $reference = [Drawing.Bitmap]::new($background)
            Draw-WindowsShellIcon $Path $reference
            $referenceBackground = $background
        }
        return (Test-IconForegroundMatch $actual $reference $background $referenceBackground) -and
            (Test-IconForegroundMatch $reference $actual $referenceBackground $background)
    } finally {
        if ($controlBackground) { $controlBackground.Dispose() }
        if ($reference) { $reference.Dispose() }
        if ($background) { $background.Dispose() }
        $actual.Dispose()
    }
}

function Write-IconSamplePng($Bitmap, [string]$Details) {
    $stream = [IO.MemoryStream]::new()
    try {
        $Bitmap.Save($stream, [Drawing.Imaging.ImageFormat]::Png)
        Write-Host "$Details PNG=$([Convert]::ToBase64String($stream.ToArray()))"
    } finally { $stream.Dispose() }
}

function Write-ShellMismatchEvidence([string]$Folder, $Names, $Bounds) {
    if (!$Bounds) { Write-Host 'No fully visible bounds were found for the Shell comparison.'; return }
    for ($i = 0; $i -lt $Bounds.Count; $i++) {
        $sample = Get-IconSample $Bounds[$i]
        try {
            $visible = Test-VisibleShortcutIcon $Bounds[$i]
            Write-IconSamplePng $sample "$($Names[$i]) bounds=$($Bounds[$i]) visible=$visible"
        } finally { $sample.Dispose() }
    }
    if ($Bounds.Count -eq 1) {
        $native = Get-ShortcutIconBackground $Bounds[0]
        try {
            Draw-WindowsShellIcon (Join-Path $Folder $Names[0]) $native
            Write-IconSamplePng $native 'Windows Shell reference (16x16)'
        } finally { $native.Dispose() }
    }
}

function Find-ShortcutIconBounds($View, [string[]]$Names, [string]$ViewName) {
    $rectangles = @()
    $viewport = $View.Current.BoundingRectangle
    foreach ($name in $Names) {
        if (!(Find-VisibleFolderControl $View -Name $name)) { break }
        $icon = Get-FolderIconBounds $View $name $ViewName
        if (!$viewport.Contains($icon.Left, $icon.Top) -or !$viewport.Contains(($icon.Right - 1), ($icon.Bottom - 1))) { break }
        $rectangles += $icon
    }
    if ($rectangles.Count -eq $Names.Count) { return $rectangles }

    # A small desktop may virtualize items. Inspect successive rows and wrap to the top.
    $scroll = $null
    if ($View.TryGetCurrentPattern([Windows.Automation.ScrollPattern]::Pattern, [ref]$scroll) -and
        $scroll.Current.VerticallyScrollable) {
        if ($scroll.Current.VerticalScrollPercent -ge 100) { $scroll.SetScrollPercent(-1, 0) }
        else { $scroll.Scroll([Windows.Automation.ScrollAmount]::NoAmount, [Windows.Automation.ScrollAmount]::SmallIncrement) }
    }
}

function Test-ShortcutIconGroup($Popup, [string]$ViewName, $Cases, [string]$Folder) {
    $view = Set-FolderTestView $Popup "Items$ViewName"
    $screen = [Windows.Forms.Screen]::FromHandle([IntPtr]$Popup.Current.NativeWindowHandle)
    $null = [DesktopProbe]::SetCursorPos(($screen.WorkingArea.Left + 1), ($screen.WorkingArea.Top + 1))
    $checked = @()
    $skipped = @()
    $failed = @()
    foreach ($case in $Cases) {
        $name = $case.Name
        if ($case.Kind -eq 'Skipped') {
            $skipped += "$name ($($case.Reason))"
            continue
        }
        $diagnostic = @{}
        try {
            $comparison = $case.Kind
            $reference = $case.Reference
            # Grid uses the native drawing directly. Match small list icons at their actual rendered size.
            if ($comparison -eq 'Shell' -and $ViewName -eq 'List') {
                $reference = Get-ShellReferenceName $Folder $case
                if ($reference) {
                    $comparison = if ($reference -eq 'Notepad.exe') { 'Matches' } else { 'Control' }
                }
            }
            [string[]]$names = if ($comparison -in 'Matches', 'Control') { $reference, $name } else { $name }
            $expectation = switch ($comparison) {
                'Visible' { 'show an icon' }
                'Custom' { 'show the pink custom icon' }
                'Shell' { 'match the Windows Shell icon for this shortcut' }
                'Control' { "match the Shell-selected control $reference" }
                'Matches' { "match the icon of $reference" }
                default { throw "Unknown shortcut icon expectation '$($case.Kind)' for $name." }
            }
            $null = Wait-VisualCondition "$name to $expectation in $ViewName view" {
                $bounds = @(Find-ShortcutIconBounds $view $names $ViewName)
                if ($bounds.Count -ne $names.Count) { return $false }
                if ($case.Kind -eq 'Shell') { $diagnostic.Bounds = $bounds }
                switch ($comparison) {
                    'Visible' { Test-VisibleShortcutIcon $bounds[0] }
                    'Custom' { Test-CustomIconPixels $bounds[0] }
                    'Shell' { Test-WindowsShellIconPixels (Join-Path $Folder $name) $bounds[0] }
                    'Control' { Test-WindowsShellIconPixels (Join-Path $Folder $name) $bounds[1] $bounds[0] }
                    'Matches' { Test-DefaultIconPixels $bounds[0] $bounds[1] }
                }
            } 12
            $checked += $name
            $scroll = $null
            if ($view.TryGetCurrentPattern([Windows.Automation.ScrollPattern]::Pattern, [ref]$scroll) -and
                $scroll.Current.VerticallyScrollable) { Save-VisualFrame "$ViewName view - $name" }
        } catch {
            $failed += $_.Exception.Message
            if ($case.Kind -eq 'Shell') {
                try { Write-ShellMismatchEvidence $Folder $names $diagnostic.Bounds }
                catch { Write-Host "Shell comparison diagnostics unavailable: $($_.Exception.Message)" }
            }
            Save-VisualFrame "$ViewName view - $name failed"
        }
    }
    $details = @()
    if ($checked.Count) { $details += 'Rendered: ' + ($checked -join ', ') }
    if ($skipped.Count) { $details += 'Unavailable: ' + ($skipped -join ', ') }
    if ($failed.Count) { $details += $failed; throw ($details -join '. ') }
    if (!$checked.Count) { Skip-VisualScenario ($details -join '. ') }
    $script:Scenario.Detail = $details -join '. '
    Save-VisualFrame "$ViewName view - $($checked -join ', ')"
}

function Invoke-ShortcutIconChecks {
    $groups = [ordered]@{
        targets = 'File and folder targets'
        missing = 'Missing and remote targets'
        namespace = 'Windows Shell targets'
        internet = 'Internet shortcut protocols'
        'web-icons' = 'Website and custom Internet icons'
        legacy = 'Legacy and installer shortcuts'
        filesystem = 'NTFS links'
    }
    foreach ($group in $groups.Keys) {
        foreach ($viewName in 'Grid', 'List') {
            $folder = Join-Path $script:WorkPath "$($groups[$group]) - $viewName"
            try {
                Invoke-VisualScenario "shortcut-icons-$group-$($viewName.ToLowerInvariant())" {
                    $null = [IO.Directory]::CreateDirectory($folder)
                    $cases = @(New-ShortcutIconCases -Group $group -Folder $folder)
                    if (!$cases.Count) { throw "No shortcut cases were provided for $group." }
                    $popup = Open-VisualPopup -Folder $folder
                    Test-ShortcutIconGroup $popup $viewName $cases $folder
                }
            } finally {
                if ($group -eq 'filesystem' -and [IO.Directory]::Exists($folder)) {
                    Remove-ShortcutIconReparsePoints -Folder $folder
                }
            }
        }
    }
}
