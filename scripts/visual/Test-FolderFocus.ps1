function Open-KeyboardTestFolder([string] $Label, [string] $Layout) {
    $path = [IO.Directory]::CreateDirectory((Join-Path $script:WorkPath "$Label $Layout")).FullName
    foreach ($name in 'Alpha', 'Bravo', 'Charlie', 'Delta', 'Echo', 'Foxtrot') {
        [IO.File]::WriteAllText((Join-Path $path "$name.txt"), $name)
    }
    $popup = Open-VisualPopup -Folder $path
    if (!(Find-VisibleFolderControl $popup -Id "Items$Layout")) {
        $null = Set-FolderTestView $popup "Items$Layout"
        $popup = Open-VisualPopup -Folder $path
    }
    $view = Wait-FolderControl $popup -Id "Items$Layout"
    $null = Wait-FolderControl $view -Name 'Charlie.txt'
    $null = Wait-VisualCondition 'the folder to own the keyboard' {
        [DesktopProbe]::GetForegroundWindow() -eq [IntPtr]$popup.Current.NativeWindowHandle -and
            [Windows.Automation.AutomationElement]::FocusedElement.Current.ProcessId -eq $script:AppProcess.Id
    }
    [pscustomobject]@{ Popup = $popup; View = $view }
}

function Test-ClickOutsideSearch {
    $folder = Open-KeyboardTestFolder 'Search focus' 'Grid'
    $search = Click-FolderSearch $folder.Popup
    $query = $search.GetCurrentPattern([Windows.Automation.ValuePattern]::Pattern)
    $null = Wait-VisualCondition 'the empty search editor to have foreground keyboard input' {
        [DesktopProbe]::GetForegroundWindow() -eq [IntPtr]$folder.Popup.Current.NativeWindowHandle -and
            [Windows.Automation.AutomationElement]::FocusedElement.Current.AutomationId -ceq 'SearchBox' -and
            !$query.Current.IsReadOnly -and $query.Current.Value -ceq ''
    }
    Initialize-ShellGesture
    $expected = ''
    foreach ($character in 'Bravo'.ToCharArray()) {
        # Acknowledge native text input before sending the next character, including across popup resizes.
        [VisualShellGesture]::TypeCharacter($character)
        $expected += $character
        $null = Wait-VisualCondition "the focused search field to contain '$expected'" {
            $actual = $query.Current.Value
            if (!$search.Current.HasKeyboardFocus -or $actual -cne $expected) {
                throw "Search contains '$actual', keyboard focus=$($search.Current.HasKeyboardFocus)."
            }
            $true
        }
    }
    $listItem = [Windows.Automation.PropertyCondition]::new(
        [Windows.Automation.AutomationElement]::ControlTypeProperty, [Windows.Automation.ControlType]::ListItem)
    $null = Wait-VisualCondition 'Bravo.txt to be the only search result' {
        $folder.View.FindAll([Windows.Automation.TreeScope]::Descendants, $listItem).Count -eq 1 -and
            (Find-VisibleFolderControl $folder.View -Name 'Bravo.txt')
    }

    $tile = (Find-FolderItemContainer $folder.View 'Bravo.txt').Current.BoundingRectangle
    $bounds = $folder.View.Current.BoundingRectangle
    $x = ($tile.Right + $bounds.Right) / 2
    if ($x -le $tile.Right + 3) { throw 'No background area beside the only search result.' }
    Click-VisualPoint $x ($tile.Top + $tile.Height / 2)
    $null = Wait-VisualCondition 'a background click to release search focus' { !$search.Current.HasKeyboardFocus }
    Send-VisualKeys '{RIGHT}'
    Wait-FolderSelection $folder.View 'Bravo.txt'
    if ($query.Current.Value -cne 'Bravo') { throw 'Leaving search changed the query.' }
    Save-VisualFrame 'After clicking blank space, the arrow selects the result and the query is preserved'
    Start-Sleep -Milliseconds 750

    $null = Click-FolderSearch $folder.Popup
    Click-VisualElement (Wait-FolderControl $folder.Popup -Id 'TitleText')
    $null = Wait-VisualCondition 'a title click to release search focus' { !$search.Current.HasKeyboardFocus }
    Save-VisualFrame 'Clicking the folder title also removes the search caret'

    Wait-FolderSelection $folder.View 'Bravo.txt'
    Send-VisualKeys '^f'
    $null = Wait-VisualCondition 'Ctrl+F to select the current query in the search box' { $search.Current.HasKeyboardFocus }
    Send-VisualKeys '{BACKSPACE}'
    $null = Wait-VisualCondition 'clearing search to return to the original folder' {
        $query.Current.Value -ceq '' -and (Find-VisibleFolderControl $folder.View -Name 'Alpha.txt')
    }
    Wait-FolderSelection $folder.View 'Bravo.txt' $false
    Save-VisualFrame 'Clearing the query drops the selection from the previous search results'
}

function Test-PinArrowSelection([string] $Layout, [string] $Arrow) {
    $folder = Open-KeyboardTestFolder 'Pinned keyboard' $Layout
    $button = Wait-FolderControl $folder.Popup -Id 'PinToggle'
    $toggle = $button.GetCurrentPattern([Windows.Automation.TogglePattern]::Pattern)
    Click-VisualElement $button
    $null = Wait-VisualCondition 'a real click to pin the popup' { $toggle.Current.ToggleState -eq 'On' }
    Send-VisualKeys $Arrow
    Wait-FolderSelection $folder.View 'Alpha.txt'
    Send-VisualKeys $Arrow
    Wait-FolderSelection $folder.View 'Bravo.txt'
    Save-VisualFrame 'Arrows move between files immediately after a mouse click on Pin'
    Start-Sleep -Milliseconds 750

    Click-VisualElement $button
    $null = Wait-VisualCondition 'a real click to unpin the popup' { $toggle.Current.ToggleState -eq 'Off' }
    Send-VisualKeys $Arrow
    Wait-FolderSelection $folder.View 'Charlie.txt'
    Wait-FolderSelection $folder.View 'Bravo.txt' $false
    Save-VisualFrame 'Unpinning preserves the starting point for the next arrow'
    Start-Sleep -Milliseconds 750
}

function Get-ItemEdgePixels($Item) {
    $bounds = $Item.Current.BoundingRectangle
    $scale = [DesktopProbe]::MonitorScale([int]$bounds.Left, [int]$bounds.Top) / 100.0
    # Use a blank column away from the icon and label, crossing the upper edge into the fill.
    $x = [int]($bounds.Left + 0.81 * $bounds.Width)
    $y = [int][Math]::Floor($bounds.Top - 3 * $scale)
    $height = [int]($bounds.Top + $bounds.Height / 2 - $y)
    $bitmap = [Drawing.Bitmap]::new(1, $height)
    try {
        $graphics = [Drawing.Graphics]::FromImage($bitmap)
        try { $graphics.CopyFromScreen($x, $y, 0, 0, $bitmap.Size) }
        finally { $graphics.Dispose() }
        for ($row = 0; $row -lt $height; $row++) { $bitmap.GetPixel(0, $row) }
    } finally { $bitmap.Dispose() }
}

function Get-PixelDifference([Drawing.Color]$First, [Drawing.Color]$Second) {
    [Math]::Max([Math]::Abs($First.R - $Second.R),
        [Math]::Max([Math]::Abs($First.G - $Second.G), [Math]::Abs($First.B - $Second.B)))
}

function Assert-ItemEdge($Item, $IdlePixels, [switch] $FocusOnly) {
    $bounds = $Item.Current.BoundingRectangle
    $scale = [DesktopProbe]::MonitorScale([int]$bounds.Left, [int]$bounds.Top) / 100.0
    # One device-independent pixel can straddle two physical pixels between DPI boundaries.
    $maxStroke = [Math]::Ceiling($scale) + 1
    $null = Wait-VisualCondition 'one thin outline at the edge of the item' {
        $pixels = @(Get-ItemEdgePixels $Item)
        if ($pixels.Count -ne $IdlePixels.Count) { throw 'Item bounds changed while measuring the outline.' }
        $changed = @(for ($i = 0; $i -lt $pixels.Count; $i++) {
            if ((Get-PixelDifference $IdlePixels[$i] $pixels[$i]) -ge 12) { $i }
        })
        if ($changed.Count -eq 0) { throw 'No visible focus or selection pixels.' }
        $first = $changed[0]
        if ($FocusOnly) {
            if ($changed[-1] - $first + 1 -gt $maxStroke) { throw 'The unselected focus marker contains a second outline or fill.' }
        } else {
            $fill = $pixels[-1]
            if ((Get-PixelDifference $IdlePixels[-1] $fill) -lt 12) { throw 'Selection fill is missing from the item.' }
            $edges = @(for ($i = $first; $i -lt $pixels.Count; $i++) {
                if ((Get-PixelDifference $fill $pixels[$i]) -gt 24) { $i }
            })
            if (!$edges.Count) { throw 'There is a fill but no visible selection outline.' }
            $depth = $edges[-1] - $first + 1
            if ($depth -gt $maxStroke) { throw "Outline spans $depth pixels before the fill (maximum $maxStroke)." }
        }
        $true
    }
}

function Test-KeyboardOutline([string] $Layout, [string] $Arrow) {
    $folder = Open-KeyboardTestFolder 'Keyboard outline' $Layout
    Send-VisualKeys $Arrow
    Wait-FolderSelection $folder.View 'Alpha.txt'
    $second = Find-FolderItemContainer $folder.View 'Bravo.txt'
    $third = Find-FolderItemContainer $folder.View 'Charlie.txt'
    $secondIdle = @(Get-ItemEdgePixels $second)
    $thirdIdle = @(Get-ItemEdgePixels $third)

    Send-VisualKeys $Arrow
    Wait-FolderSelection $folder.View 'Bravo.txt'
    Assert-ItemEdge $second $secondIdle
    Save-VisualFrame 'One thin outline meets the fill of the keyboard-selected item'
    Start-Sleep -Milliseconds 750

    Send-VisualKeys "^$Arrow"
    $null = Wait-VisualCondition 'Ctrl+arrow to move focus without selecting the next item' {
        $third.Current.HasKeyboardFocus -and !$third.Current.ItemStatus -and $second.Current.ItemStatus
    }
    Assert-ItemEdge $third $thirdIdle -FocusOnly
    Save-VisualFrame 'Ctrl+arrow separates the visible focus marker from the selected file'
    Start-Sleep -Milliseconds 750
}

function Move-ToHeaderControl($Popup, [string] $Keys, [string] $Id) {
    Send-VisualKeys $Keys
    $control = Wait-FolderControl $Popup -Id $Id
    $null = Wait-VisualCondition "keyboard focus on $Id after $Keys" { $control.Current.HasKeyboardFocus }
}

function Move-ToFolderItem($View, [string] $Keys, [string] $Name) {
    Send-VisualKeys $Keys
    $null = Wait-VisualCondition "keyboard focus and selection on $Name after $Keys" {
        $item = Find-FolderItemContainer $View $Name
        $item -and $item.Current.HasKeyboardFocus -and $item.Current.ItemStatus
    }
}

function Test-FilteredResultArrows($Popup, $View, $Search) {
    Send-VisualKeys 'b'
    $null = Wait-VisualCondition 'only the matching file to remain' {
        (Find-VisibleFolderControl $View -Name 'Bravo.txt') -and
            !(Find-VisibleFolderControl $View -Name 'Alpha.txt')
    }
    Move-ToFolderItem $View '{DOWN}' 'Bravo.txt'
    Move-ToHeaderControl $Popup '{UP}' 'SearchBox'
    if ($Search.GetCurrentPattern([Windows.Automation.ValuePattern]::Pattern).Current.Value -ne 'b') {
        throw 'Keyboard navigation changed the search query.'
    }
    Save-VisualFrame 'Up returns from the first result without clearing search'

    # Ctrl+F selects the query. Right collapses the selection before leaving the editor.
    Move-ToHeaderControl $Popup '^f' 'SearchBox'
    Move-ToHeaderControl $Popup '{RIGHT}' 'SearchBox'
    Move-ToHeaderControl $Popup '{RIGHT}' 'PinToggle'
}

function Test-FolderArrows([string] $Layout) {
    $folder = Open-KeyboardTestFolder 'Folder arrows' $Layout
    $popup = $folder.Popup
    $search = Click-FolderSearch $popup
    Move-ToFolderItem $folder.View '{DOWN}' 'Alpha.txt'
    if ($Layout -eq 'Grid') {
        Move-ToFolderItem $folder.View '{RIGHT}' 'Bravo.txt'
    }
    Move-ToHeaderControl $popup '{UP}' 'SearchBox'
    foreach ($id in 'PinToggle', 'ViewToggle', 'SortButton', 'OpenExplorerButton', 'CloseButton') {
        Move-ToHeaderControl $popup '{RIGHT}' $id
    }
    Save-VisualFrame 'Right reaches every header action without activating it'
    Move-ToHeaderControl $popup '{LEFT}' 'OpenExplorerButton'
    Move-ToHeaderControl $popup '{DOWN}' 'SearchBox'
    Move-ToFolderItem $folder.View '{DOWN}' 'Alpha.txt'
    Wait-FolderSelection $folder.View 'Bravo.txt' $false
    Move-ToHeaderControl $popup '{UP}' 'SearchBox'
    Test-FilteredResultArrows $popup $folder.View $search
}

function Test-EmptyFolderArrows {
    $path = Join-Path $script:WorkPath 'Keyboard navigation'
    [IO.Directory]::CreateDirectory((Join-Path $path 'Empty')) | Out-Null
    $popup = Open-VisualPopup -Folder $path
    $grid = Wait-FolderControl $popup -Id 'ItemsGrid'
    Assert-FolderOpensOutsideSearch $popup 'Empty'
    Move-ToFolderItem $grid '{DOWN}' 'Empty'
    Send-VisualKeys '{ENTER}'
    Wait-EmptyFolderMessage $popup

    Move-ToHeaderControl $popup '{UP}' 'SearchBox'
    Move-ToHeaderControl $popup '{DOWN}' 'SearchBox'
    Move-ToHeaderControl $popup '{UP}' 'PinToggle'
    Move-ToHeaderControl $popup '{LEFT}' 'SearchBox'
    Move-ToHeaderControl $popup '{LEFT}' 'BackButton'
    Save-VisualFrame 'Back is reachable even in an empty subfolder'
    Send-VisualKeys '{ENTER}'
    $null = Wait-FolderControl $grid -Name 'Empty'
    $null = Wait-VisualCondition 'Back to disappear at the root' {
        !(Find-VisibleFolderControl $popup -Id 'BackButton')
    }
}

function Invoke-FolderFocusChecks {
    Invoke-VisualScenario 'folder-arrows-empty' { Test-EmptyFolderArrows }
    Invoke-VisualScenario 'search-click-outside' { Test-ClickOutsideSearch }
    foreach ($layout in 'Grid', 'List') {
        $arrow = if ($layout -eq 'Grid') { '{RIGHT}' } else { '{DOWN}' }
        Invoke-VisualScenario "folder-arrows-$($layout.ToLowerInvariant())" { Test-FolderArrows $layout }
        Invoke-VisualScenario "pinned-arrow-$($layout.ToLowerInvariant())" { Test-PinArrowSelection $layout $arrow }
        Invoke-VisualScenario "keyboard-outline-$($layout.ToLowerInvariant())" { Test-KeyboardOutline $layout $arrow }
    }
}
