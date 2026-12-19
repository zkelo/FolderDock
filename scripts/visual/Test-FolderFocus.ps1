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

function Wait-OnlyFolderItem($View, [string] $Name) {
    $listItem = [Windows.Automation.PropertyCondition]::new(
        [Windows.Automation.AutomationElement]::ControlTypeProperty, [Windows.Automation.ControlType]::ListItem)
    Wait-VisualCondition "a single visible result for $Name" {
        if ($View.FindAll([Windows.Automation.TreeScope]::Descendants, $listItem).Count -ne 1) { return }
        $item = Find-FolderItemContainer $View $Name
        if (!$item -or $item.Current.IsOffscreen) { return }
        $bounds = $item.Current.BoundingRectangle
        if ($bounds.Width -gt 0 -and $bounds.Height -gt 0) { return $item }
    }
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
    $tile = (Wait-OnlyFolderItem $folder.View 'Bravo.txt').Current.BoundingRectangle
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

function Get-ItemAppearance($Item) {
    $bounds = $Item.Current.BoundingRectangle
    $scale = [DesktopProbe]::MonitorScale([int]$bounds.Left, [int]$bounds.Top) / 100.0
    $bitmap = [Drawing.Bitmap]::new([int]$bounds.Width, [int]$bounds.Height)
    try {
        $graphics = [Drawing.Graphics]::FromImage($bitmap)
        try { $graphics.CopyFromScreen([int]$bounds.Left, [int]$bounds.Top, 0, 0, $bitmap.Size) }
        finally { $graphics.Dispose() }

        # The left gutter is clear of icons and text in both templates.
        $mid = [int]($bitmap.Height / 2)
        $near = [int](5 * $scale)
        $far = [int](14 * $scale)
        $gutter = for ($x = 0; $x -lt [int](11 * $scale); $x++) {
            [pscustomobject]@{
                Center = $bitmap.GetPixel($x, $mid)
                Upper = $bitmap.GetPixel($x, $mid - $near)
                Lower = $bitmap.GetPixel($x, $mid + $near)
                Above = $bitmap.GetPixel($x, $mid - $far)
                Below = $bitmap.GetPixel($x, $mid + $far)
            }
        }
        # Check the area beside the icon and the former list padding above the text.
        $blank = [int](0.81 * $bitmap.Width)
        [pscustomobject]@{
            Gutter = $gutter
            Body = $bitmap.GetPixel($blank, $mid)
            Top = $bitmap.GetPixel($blank, [int](6 * $scale))
            End = $bitmap.GetPixel($bitmap.Width - [int](10 * $scale), $mid)
        }
    } finally { $bitmap.Dispose() }
}

function Get-PixelDifference([Drawing.Color]$First, [Drawing.Color]$Second) {
    [Math]::Max([Math]::Abs($First.R - $Second.R),
        [Math]::Max([Math]::Abs($First.G - $Second.G), [Math]::Abs($First.B - $Second.B)))
}

function Find-FocusStripe($Appearance) {
    foreach ($column in $Appearance.Gutter) {
        $center = $column.Center
        if ((Get-PixelDifference $center $Appearance.Body) -lt 24) { continue }
        if ((Get-PixelDifference $center $column.Upper) -le 16 -and
            (Get-PixelDifference $center $column.Lower) -le 16 -and
            (Get-PixelDifference $center $column.Above) -ge 24 -and
            (Get-PixelDifference $center $column.Below) -ge 24) { return $center }
    }
}

function Assert-ItemAppearance($Item, $Idle, [ValidateSet('Focused', 'Selected', 'Both')] $State = 'Both') {
    $expectFill = $State -in 'Selected', 'Both'
    $expectStripe = $State -in 'Focused', 'Both'
    $null = Wait-VisualCondition "left focus stripe and selection fill ($State)" {
        $current = Get-ItemAppearance $Item
        foreach ($point in 'Body', 'Top', 'End') {
            $difference = Get-PixelDifference $Idle.$point $current.$point
            if (($difference -ge 12) -ne $expectFill) {
                throw "Unexpected fill at $point for $State (pixel difference $difference)."
            }
        }
        $stripe = Find-FocusStripe $current
        if (($null -ne $stripe) -ne $expectStripe) {
            throw "Unexpected focus stripe for $State."
        }
        $true
    }
}

function Test-KeyboardIndicator([string] $Layout, [string] $Arrow) {
    $folder = Open-KeyboardTestFolder 'Keyboard indicator' $Layout
    Send-VisualKeys $Arrow
    Wait-FolderSelection $folder.View 'Alpha.txt'
    $second = Find-FolderItemContainer $folder.View 'Bravo.txt'
    $third = Find-FolderItemContainer $folder.View 'Charlie.txt'
    $secondIdle = Get-ItemAppearance $second
    $thirdIdle = Get-ItemAppearance $third

    Send-VisualKeys $Arrow
    Wait-FolderSelection $folder.View 'Bravo.txt'
    Assert-ItemAppearance $second $secondIdle
    Save-VisualFrame 'The focused item has a short left stripe and a soft selection fill'
    Start-Sleep -Milliseconds 750

    Send-VisualKeys "^$Arrow"
    $null = Wait-VisualCondition 'Ctrl+arrow to move focus without selecting the next item' {
        $third.Current.HasKeyboardFocus -and !$third.Current.ItemStatus -and $second.Current.ItemStatus
    }
    Assert-ItemAppearance $third $thirdIdle -State Focused
    Assert-ItemAppearance $second $secondIdle -State Selected
    Save-VisualFrame 'Ctrl+arrow separates the visible focus marker from the selected file'
    Start-Sleep -Milliseconds 750

    Send-VisualKeys '^ '
    Wait-FolderSelection $folder.View 'Charlie.txt'
    Wait-FolderSelection $folder.View 'Bravo.txt'
    Assert-ItemAppearance $second $secondIdle -State Selected
    Assert-ItemAppearance $third $thirdIdle
    Save-VisualFrame 'Only the focused item has a stripe in a multi-selection'
}

function Move-ToHeaderControl($Popup, [string] $Keys, [string] $Id) {
    Send-VisualKeys $Keys
    $control = Wait-FolderControl $Popup -Id $Id
    $null = Wait-VisualCondition "keyboard focus on $Id after $Keys" { $control.Current.HasKeyboardFocus }
    if ([string]::IsNullOrWhiteSpace($control.Current.Name)) { throw "$Id has no accessible name." }
}

function Move-ToFolderAction($Popup, [string] $Id) {
    Move-ToHeaderControl $Popup '^f' 'SearchBox'
    Move-ToHeaderControl $Popup '{UP}' 'PinToggle'
    if ($Id -eq 'PinToggle') { return }
    foreach ($action in 'ViewToggle', 'SortButton', 'OpenExplorerButton', 'CloseButton') {
        Move-ToHeaderControl $Popup '{RIGHT}' $action
        if ($action -eq $Id) { return }
    }
    throw "Unknown folder action: $Id"
}

function Test-PinButtonInput {
    $folder = Open-KeyboardTestFolder 'Pin input' 'Grid'
    $popup = $folder.Popup
    $pin = Wait-FolderControl $popup -Id 'PinToggle'
    Move-ToFolderAction $popup 'PinToggle'
    Send-VisualKeys ' '
    $null = Wait-VisualCondition 'Space to pin the folder' { (Get-CheckboxState $pin) -eq 'On' }
    Move-ToFolderAction $popup 'PinToggle'
    Save-VisualFrame 'Pin is checked and has keyboard focus'
    Click-VisualElement $pin -HoldMilliseconds 150
    $null = Wait-VisualCondition 'a mouse click on the focused pin to unpin the folder' {
        (Get-CheckboxState $pin) -eq 'Off'
    }
    Move-ToFolderItem $folder.View '{RIGHT}' 'Alpha.txt'
}

function Test-ViewButtonInput {
    $popup = (Open-KeyboardTestFolder 'View input' 'Grid').Popup
    Move-ToFolderAction $popup 'ViewToggle'
    Save-VisualFrame 'The view button has keyboard focus'
    Click-VisualElement (Wait-FolderControl $popup -Id 'ViewToggle') -HoldMilliseconds 150
    $list = Wait-FolderControl $popup -Id 'ItemsList'
    $null = Wait-FolderControl $list -Name 'Alpha.txt'
    Move-ToFolderItem $list '{DOWN}' 'Alpha.txt'
    Move-ToFolderAction $popup 'ViewToggle'
    Send-VisualKeys ' '
    $grid = Wait-FolderControl $popup -Id 'ItemsGrid'
    Wait-FolderSelection $grid 'Alpha.txt'
}

function Move-ToFolderItem($View, [string] $Keys, [string] $Name) {
    Send-VisualKeys $Keys
    $null = Wait-VisualCondition "keyboard focus and selection on $Name after $Keys" {
        $item = Find-FolderItemContainer $View $Name
        $item -and $item.Current.HasKeyboardFocus -and $item.Current.ItemStatus
    }
}

function Assert-PopupBuildLabel($Popup, $View) {
    if (!$env:FOLDERDOCK_PR_NUMBER) { return }
    $label = Wait-FolderControl $Popup -Id 'TestBuildLabel'
    $null = Wait-VisualCondition 'the PR label below the folder contents' {
        $bounds = $label.Current.BoundingRectangle
        $label.Current.Name.EndsWith("PR #$env:FOLDERDOCK_PR_NUMBER") -and
            $bounds.Top -ge $View.Current.BoundingRectangle.Bottom -and
            $bounds.Bottom -le $Popup.Current.BoundingRectangle.Bottom
    }
}

function Test-FilteredResultArrows($Popup, $View, $Search) {
    Send-VisualKeys 'b'
    # The unfiltered view also contains Bravo until WinUI replaces its containers.
    $result = Wait-OnlyFolderItem $View 'Bravo.txt'
    Assert-PopupBuildLabel $Popup $View
    $idle = Get-ItemAppearance $result
    Move-ToFolderItem $View '{DOWN}' 'Bravo.txt'
    Assert-ItemAppearance $result $idle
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
    Assert-PopupBuildLabel $popup $folder.View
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
    Assert-PopupBuildLabel $popup $grid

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
    Invoke-VisualScenario 'pin-button-input' { Test-PinButtonInput }
    Invoke-VisualScenario 'view-button-input' { Test-ViewButtonInput }
    Invoke-VisualScenario 'folder-arrows-empty' { Test-EmptyFolderArrows }
    Invoke-VisualScenario 'search-click-outside' { Test-ClickOutsideSearch }
    foreach ($layout in 'Grid', 'List') {
        $arrow = if ($layout -eq 'Grid') { '{RIGHT}' } else { '{DOWN}' }
        Invoke-VisualScenario "folder-arrows-$($layout.ToLowerInvariant())" { Test-FolderArrows $layout }
        Invoke-VisualScenario "pinned-arrow-$($layout.ToLowerInvariant())" { Test-PinArrowSelection $layout $arrow }
        Invoke-VisualScenario "keyboard-indicator-$($layout.ToLowerInvariant())" { Test-KeyboardIndicator $layout $arrow }
    }
}
