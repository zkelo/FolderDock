function Invoke-PresentationScenario([string] $Name, [scriptblock] $RunChecks) {
    Invoke-VisualScenario $Name {
        $previousLog = $env:FOLDERDOCK_POPUP_LOG
        $log = Join-Path $script:WorkPath "$Name.log"
        try {
            $env:FOLDERDOCK_POPUP_LOG = $log
            & $RunChecks
        } catch {
            if ([IO.File]::Exists($log)) {
                Get-Content -LiteralPath $log | Select-String 'viewport|presentation|selection|focus' |
                    Select-Object -Last 25 | ForEach-Object { Write-Host $_.Line }
            }
            throw
        } finally { $env:FOLDERDOCK_POPUP_LOG = $previousLog }
    }
}

function Switch-PresentationView($Popup, [string] $Id) {
    Click-ExposedPreviewControl $Popup 'ViewToggle'
    Wait-FolderControl $Popup -Id $Id
}

function Assert-PresentationSelection($View, [string[]] $Selected, [string] $Caption) {
    foreach ($name in 'Documents', 'Alpha.txt', 'Bravo.txt') {
        Wait-FolderSelection $View $name ($Selected -contains $name)
    }
    Save-VisualFrame $Caption
}

function Test-PresentationSelection([switch] $Multiple) {
    $label = if ($Multiple) { 'Group selection' } else { 'Single selection' }
    $folder = [IO.Directory]::CreateDirectory((Join-Path $script:WorkPath $label)).FullName
    $directory = [IO.Directory]::CreateDirectory((Join-Path $folder 'Documents'))
    $directory.LastWriteTimeUtc = [DateTime]::new(2020, 1, 2)
    foreach ($file in 'Alpha', 'Bravo') {
        $path = Join-Path $folder "$file.txt"
        [IO.File]::WriteAllText($path, $file)
        $day = if ($file -eq 'Alpha') { 1 } else { 3 }
        [IO.File]::SetLastWriteTimeUtc($path, [DateTime]::new(2020, 1, $day))
    }

    $popup = Open-VisualPopup -Folder $folder
    $view = Wait-FolderControl $popup -Id 'ItemsGrid'
    Assert-FolderOpensOutsideSearch $popup 'Alpha.txt'
    Send-VisualKeys '{RIGHT}'
    Wait-FolderSelection $view 'Documents'
    if ($Multiple) {
        Send-VisualKeys '+{RIGHT}'
        $selected = @('Documents', 'Alpha.txt')
    } else {
        Send-VisualKeys '{RIGHT}'
        $selected = @('Alpha.txt')
    }
    Assert-PresentationSelection $view $selected 'Initial selection in tiles'
    $list = Switch-PresentationView $popup 'ItemsList'
    Assert-PresentationSelection $list $selected 'The same items are selected in the list'
    Set-FolderTestSort $popup 'SortByDateModified' 'Date modified'
    Wait-FolderRowOrder $popup 'Documents' 'Bravo.txt' 'Alpha.txt'
    Assert-PresentationSelection $list $selected 'Selection follows the files to their new rows'
    Set-FolderTestSort $popup 'FoldersFirstMenuItem' 'Folders first' -ExpectedToggleState On
    Wait-FolderRowOrder $popup 'Bravo.txt' 'Documents' 'Alpha.txt'
    Assert-PresentationSelection $list $selected 'Folders and files retain their selection after mixing them'
    $grid = Switch-PresentationView $popup 'ItemsGrid'
    Assert-PresentationSelection $grid $selected 'Switching back to tiles keeps the same items selected'

    $list = Switch-PresentationView $popup 'ItemsList'
    Wait-FolderRowOrder $popup 'Bravo.txt' 'Documents' 'Alpha.txt'
    if ($Multiple) {
        Send-VisualKeys '+{UP}'
        Assert-PresentationSelection $list @('Documents') 'Shift+Up shrinks the range back to its original anchor'
        Send-VisualKeys '+{UP}'
        Assert-PresentationSelection $list @('Documents', 'Bravo.txt') 'Shift+Up extends the same range in the new order'
    } else {
        Send-VisualKeys '{UP}'
        Assert-PresentationSelection $list @('Documents') 'Up continues from Alpha to its new neighbor'
    }
}

function Get-TopPresentationItem($View) {
    $viewport = $View.Current.BoundingRectangle
    $type = [Windows.Automation.PropertyCondition]::new(
        [Windows.Automation.AutomationElement]::ControlTypeProperty, [Windows.Automation.ControlType]::ListItem)
    $onscreen = [Windows.Automation.PropertyCondition]::new(
        [Windows.Automation.AutomationElement]::IsOffscreenProperty, $false)
    $items = $View.FindAll([Windows.Automation.TreeScope]::Descendants, [Windows.Automation.AndCondition]::new($type, $onscreen))
    # The grid can show several items at the same height. Its first visible column is the reading anchor.
    $visible = foreach ($item in $items) {
        $bounds = $item.Current.BoundingRectangle
        if ($bounds.IsEmpty -or $bounds.Bottom -le $viewport.Top -or $bounds.Top -ge $viewport.Bottom) { continue }
        [pscustomobject]@{ Item = $item; Top = $bounds.Top; Left = $bounds.Left }
    }
    $first = $visible | Sort-Object Top, Left | Select-Object -First 1
    if (!$first) { return }
    $text = [Windows.Automation.PropertyCondition]::new(
        [Windows.Automation.AutomationElement]::ControlTypeProperty, [Windows.Automation.ControlType]::Text)
    $label = $first.Item.FindFirst([Windows.Automation.TreeScope]::Descendants, $text)
    if ($label) { return $label.Current.Name }
}

function Assert-PresentationScroll($View, [string] $Name, [double] $PreviousOffset = 0) {
    $null = Wait-VisualCondition "the previously visible $Name to stay at its reading position" {
        $item = Find-FolderItemContainer $View $Name
        if (!$item) { return }
        $bounds = $item.Current.BoundingRectangle
        $top = $View.Current.BoundingRectangle.Top
        $bounds.Bottom -gt $top -and $bounds.Top -lt $View.Current.BoundingRectangle.Bottom -and
            [Math]::Abs($bounds.Top - $top - $PreviousOffset) -le $bounds.Height
    }
    Save-VisualFrame "The reading position stays at $Name"
}

function Test-ItemContent($Frame, $ItemBounds, $Region, [Drawing.Color] $Fill) {
    $left = [int]($Region.Left - $ItemBounds.Left)
    $top = [int]($Region.Top - $ItemBounds.Top)
    $width = [int]$Region.Width
    $height = [int]$Region.Height
    if ($left -lt 0 -or $top -lt 0 -or $left + $width -gt $Frame.Width + 1 -or
        $top + $height -gt $Frame.Height + 1) { return $false }

    # Look for foreground strokes inside the content, away from rounded edges and the focus stripe.
    $pixels = 0
    $rows = 0
    for ($y = $top + 1; $y -lt $top + $height - 1; $y += 2) {
        $before = $pixels
        for ($x = $left + 1; $x -lt $left + $width - 1; $x += 2) {
            $color = $Frame.GetPixel($x, $y)
            if ([Math]::Abs($color.R - $Fill.R) + [Math]::Abs($color.G - $Fill.G) +
                [Math]::Abs($color.B - $Fill.B) -ge 75) { $pixels++ }
        }
        if ($pixels -gt $before) { $rows++ }
        if ($pixels -ge 8 -and $rows -ge 3) { return $true }
    }
    return $false
}

function Test-CompleteFolderItem($View, [string] $Layout, [string] $Name, [string] $Neighbor) {
    $item = Find-FolderItemContainer $View $Name
    if (!$item -or !$item.Current.ItemStatus) { return $false }
    $bounds = $item.Current.BoundingRectangle
    $viewport = $View.Current.BoundingRectangle
    if ($bounds.IsEmpty -or $bounds.Top -lt $viewport.Top -or $bounds.Bottom -gt $viewport.Bottom + 1) { return $false }
    $text = [Windows.Automation.PropertyCondition]::new(
        [Windows.Automation.AutomationElement]::ControlTypeProperty, [Windows.Automation.ControlType]::Text)
    $label = $item.FindFirst([Windows.Automation.TreeScope]::Descendants, $text)
    if (!$label -or $label.Current.Name -cne $Name -or $label.Current.IsOffscreen) { return $false }

    $other = Find-FolderItemContainer $View $Neighbor
    if (!$other -or $other.Current.ItemStatus) { return $false }
    $idle = Get-ItemAppearance $other
    $image = Get-FolderIconBounds $View $Name $Layout

    # Require the label, image and selection fill to coexist in a single captured row or tile.
    $frame = [Drawing.Bitmap]::new([int]$bounds.Width, [int]$bounds.Height)
    try {
        $graphics = [Drawing.Graphics]::FromImage($frame)
        try { $graphics.CopyFromScreen([int]$bounds.Left, [int]$bounds.Top, 0, 0, $frame.Size) }
        finally { $graphics.Dispose() }
        $fill = $frame.GetPixel([int](0.81 * $frame.Width), [int]($frame.Height / 2))
        if ((Get-PixelDifference $idle.Body $fill) -lt 12) { return $false }
        return (Test-ItemContent $frame $bounds $label.Current.BoundingRectangle $fill) -and
            (Test-ItemContent $frame $bounds $image $fill)
    } finally { $frame.Dispose() }
}

function Measure-ScrolledFolderItem($View, [string] $Layout) {
    $scroll = $View.GetCurrentPattern([Windows.Automation.ScrollPattern]::Pattern)
    $times = foreach ($pass in 1..3) {
        $scroll.SetScrollPercent(-1, 0)
        $null = Wait-VisualCondition 'the selected row to leave the screen before the next scroll' {
            $scroll.Current.VerticalScrollPercent -lt 1 -and (Find-VisibleFolderControl $View -Name 'File 1200.txt')
        }
        foreach ($position in 20, 40, 60, 80) {
            $scroll.SetScrollPercent(-1, $position)
            Start-Sleep -Milliseconds 25
        }

        $timer = [Diagnostics.Stopwatch]::StartNew()
        $scroll.SetScrollPercent(-1, 100)
        $null = Wait-VisualCondition "a fully drawn selected item at the end of the $Layout" {
            $scroll.Current.VerticalScrollPercent -ge 99 -and
                (Test-CompleteFolderItem $View $Layout 'File 0001.txt' 'File 0002.txt')
        } -PollMilliseconds 16
        $timer.ElapsedMilliseconds
    }
    $median = ($times | Sort-Object)[1]
    Write-Host "Large folder, complete selected item in $Layout after final scroll (ms): $($times -join ', '), median $median"
    Save-VisualFrame "The selected file is fully drawn after fast scrolling in $Layout"
}

function Test-PresentationScroll {
    $folder = [IO.Directory]::CreateDirectory((Join-Path $script:WorkPath 'Keep the reading position')).FullName
    $count = 1200
    foreach ($number in 1..$count) {
        $path = Join-Path $folder ('File {0:D4}.txt' -f $number)
        [IO.File]::WriteAllText($path, [string]$number)
        [IO.File]::SetLastWriteTimeUtc($path, [DateTime]::new(2020, 1, 1).AddMinutes($number))
    }

    # These are end-to-end observations including UI Automation polling, not timing assertions.
    $elapsed = [Diagnostics.Stopwatch]::StartNew()
    $popup = Open-VisualPopup -Folder $folder
    $grid = Wait-FolderControl $popup -Id 'ItemsGrid'
    Assert-FolderOpensOutsideSearch $popup 'File 0001.txt'
    Write-Host "Large folder ($count files), launch to keyboard input: $($elapsed.ElapsedMilliseconds) ms"
    Send-VisualKeys '{RIGHT}'
    $scroll = $grid.GetCurrentPattern([Windows.Automation.ScrollPattern]::Pattern)
    # WinUI may still bring the first keyboard selection into view after updating ItemStatus.
    $null = Wait-VisualCondition 'the first tile to have focus, selection and a completed layout' {
        $first = Find-FolderItemContainer $grid 'File 0001.txt'
        $first -and $first.Current.HasKeyboardFocus -and $scroll.Current.VerticallyScrollable -and
            (Test-CompleteFolderItem $grid 'Grid' 'File 0001.txt' 'File 0002.txt')
    }
    $elapsed.Restart()
    $scroll.SetScrollPercent(-1, 65)
    $anchor = Wait-VisualCondition 'a grid row beyond the first 500 files' {
        $name = Get-TopPresentationItem $grid
        if ($name -match '^File (\d{4})\.txt$' -and [int]$Matches[1] -gt 500) { $name }
    }
    Write-Host "Large folder, scroll to $anchor in grid: $($elapsed.ElapsedMilliseconds) ms"
    $null = Wait-VisualCondition 'the selected first file to leave the viewport' {
        $first = Find-FolderItemContainer $grid 'File 0001.txt'
        !$first -or $first.Current.BoundingRectangle.Bottom -le $grid.Current.BoundingRectangle.Top
    }
    Save-VisualFrame "Scroll away from the selected first file to $anchor"
    $list = Switch-PresentationView $popup 'ItemsList'
    Assert-PresentationScroll $list $anchor
    $anchor = Get-TopPresentationItem $list
    Set-FolderTestSort $popup 'SortByDateModified' 'Date modified'
    $null = Wait-VisualCondition 'the file names to appear in reverse order after sorting by date' {
        $position = [int]([regex]::Match($anchor, '\d{4}').Value)
        $previousName = 'File {0:D4}.txt' -f ($position - 1)
        $a = Find-FolderItemContainer $list $anchor
        $b = Find-FolderItemContainer $list $previousName
        $a -and $b -and $b.Current.BoundingRectangle.Top -gt $a.Current.BoundingRectangle.Top
    }
    Assert-PresentationScroll $list $anchor
    $anchor = Get-TopPresentationItem $list
    $grid = Switch-PresentationView $popup 'ItemsGrid'
    Assert-PresentationScroll $grid $anchor

    # Reverse date order puts the still-selected File 0001 at the end of the grid.
    Measure-ScrolledFolderItem $grid 'Grid'
    $list = Switch-PresentationView $popup 'ItemsList'
    Wait-FolderSelection $list 'File 0001.txt'
    $listScroll = $list.GetCurrentPattern([Windows.Automation.ScrollPattern]::Pattern)
    # Selection is visible before the next rendering frame restores the viewport and keyboard focus.
    $null = Wait-VisualCondition 'the reversed list to restore focus to its selected last row' {
        $last = Find-FolderItemContainer $list 'File 0001.txt'
        $last -and $last.Current.HasKeyboardFocus -and $listScroll.Current.VerticalScrollPercent -ge 99
    }
    Measure-ScrolledFolderItem $list 'List'
    $elapsed.Restart()
    $listScroll.SetScrollPercent(-1, 28)
    $anchor = Wait-VisualCondition 'a visible row deep in the reversed list' {
        $name = Get-TopPresentationItem $list
        if ($name -match '^File (\d{4})\.txt$' -and [int]$Matches[1] -gt 600 -and [int]$Matches[1] -lt 1100) { $name }
    }
    Write-Host "Large folder, scroll to $anchor in list: $($elapsed.ElapsedMilliseconds) ms"
    $number = [int]([regex]::Match($anchor, '\d{4}').Value) - 3
    $selected = 'File {0:D4}.txt' -f $number
    $label = Wait-FolderControl $list -Name $selected
    Initialize-ShellGesture
    Select-ShellGroup $popup $label $label
    Wait-FolderSelection $list $selected
    $entry = Find-FolderItemContainer $list $selected
    $offset = $entry.Current.BoundingRectangle.Top - $list.Current.BoundingRectangle.Top
    $elapsed.Restart()
    Set-FolderTestSort $popup 'SortByName' 'Name'
    $next = 'File {0:D4}.txt' -f ($number + 1)
    $null = Wait-VisualCondition 'the next numbered file to be below the selected file' {
        $a = Find-FolderItemContainer $list $selected
        $b = Find-FolderItemContainer $list $next
        $a -and $b -and $b.Current.BoundingRectangle.Top -gt $a.Current.BoundingRectangle.Top
    }
    Wait-FolderSelection $list $selected
    Write-Host "Large folder, sort by name including menu and selection check: $($elapsed.ElapsedMilliseconds) ms"
    Assert-PresentationScroll $list $selected $offset

    Send-VisualKeys '^f'
    $elapsed.Restart()
    Send-VisualKeys "$count"
    $null = Wait-FolderControl $list -Name "File $count.txt"
    Write-Host "Large folder, search for the last file including typing delay: $($elapsed.ElapsedMilliseconds) ms"
    if (Find-VisibleFolderControl $list -Name $selected) { throw 'The search still shows the previous selection.' }
    Save-VisualFrame 'Search finds the last file in a large folder'
}
