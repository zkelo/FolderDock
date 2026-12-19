# Exercise the real WinUI controls in a temporary fixture folder.

. "$PSScriptRoot/Test-FolderFocus.ps1"
. "$PSScriptRoot/Test-FolderPresentation.ps1"

function Find-VisibleFolderControl {
    param($Root, [string]$Id, [string]$Name)

    if ($null -eq $Root) { return }
    $element = if ($Id) {
        Find-VisualElement $Root -Id $Id
    } else {
        Find-VisualElement $Root -Name $Name
    }
    if ($null -eq $element) { return }
    $bounds = $element.Current.BoundingRectangle
    if (-not $element.Current.IsOffscreen -and $bounds.Width -gt 0 -and $bounds.Height -gt 0) {
        $element
    }
}

function Wait-FolderControl {
    param($Root, [string]$Id, [string]$Name)

    Wait-VisualCondition "Visible folder control $Id $Name" {
        Find-VisibleFolderControl $Root -Id $Id -Name $Name
    }
}

function Set-FolderTestView {
    param($Popup, [ValidateSet('ItemsList', 'ItemsGrid')] [string]$Id)

    $button = Wait-FolderControl $Popup -Id 'ViewToggle'
    if (-not (Find-VisibleFolderControl $Popup -Id $Id)) {
        $invoke = $button.GetCurrentPattern([Windows.Automation.InvokePattern]::Pattern)
        $invoke.Invoke()
    }
    Wait-FolderControl $Popup -Id $Id
}

function Wait-FolderRowOrder {
    param($Popup, [string]$First, [string]$Second, [string]$Third)

    $null = Wait-VisualCondition "List order: $First, $Second, $Third" {
        $view = Find-VisibleFolderControl $Popup -Id 'ItemsList'
        $row1 = Find-VisibleFolderControl $view -Name $First
        $row2 = Find-VisibleFolderControl $view -Name $Second
        $row3 = Find-VisibleFolderControl $view -Name $Third
        $row1 -and $row2 -and $row3 -and
            $row1.Current.BoundingRectangle.Top -lt $row2.Current.BoundingRectangle.Top -and
            $row2.Current.BoundingRectangle.Top -lt $row3.Current.BoundingRectangle.Top
    }
}

function Click-FolderSortOption($Popup, [string] $MenuItemId, [string] $EnglishName) {
    # Give WinUI time to deliver focus changes between pointer down and up.
    Click-VisualElement (Wait-FolderControl $Popup -Id 'SortButton') -HoldMilliseconds 150

    $option = Wait-VisualMenuItem $MenuItemId $EnglishName
    Save-VisualFrame "sort-menu-$MenuItemId"
    Click-VisualElement $option
}

function Set-FolderTestSort {
    param($Popup, [string]$MenuItemId, [string]$EnglishName, [ValidateSet('On', 'Off')] [string]$ExpectedToggleState)

    $button = Wait-FolderControl $Popup -Id 'SortButton'
    $button.SetFocus()
    Send-VisualKeys ' '
    # Flyouts can be hosted outside the popup's UI Automation descendants.
    # Follow keyboard focus just as a user would, and inspect the focused item
    # before pressing Enter. The separator does not receive keyboard focus.
    $focused = Wait-VisualCondition 'keyboard focus within the sort menu' {
        $item = [Windows.Automation.AutomationElement]::FocusedElement
        if ($item -and $item.Current.ProcessId -eq $Popup.Current.ProcessId -and
            $item.Current.ControlType -eq [Windows.Automation.ControlType]::MenuItem) { $item }
    }
    for ($index = 0; $index -lt 4; $index++) {
        if ($focused.Current.AutomationId -eq $MenuItemId -or $focused.Current.Name -eq $EnglishName) {
            if ($ExpectedToggleState) {
                $toggle = $focused.GetCurrentPattern([Windows.Automation.TogglePattern]::Pattern)
                if ($toggle.Current.ToggleState.ToString() -ne $ExpectedToggleState) {
                    throw "Expected $MenuItemId to be $ExpectedToggleState before toggling."
                }
            }
            Save-VisualFrame "sort-menu-$MenuItemId"
            Send-VisualKeys '{ENTER}'
            $null = Wait-VisualCondition 'the sort menu to close after selecting an option' {
                $item = [Windows.Automation.AutomationElement]::FocusedElement
                $item -and $item.Current.ProcessId -eq $Popup.Current.ProcessId -and
                    $item.Current.ControlType -ne [Windows.Automation.ControlType]::MenuItem
            }
            return
        }
        if ($index -lt 3) {
            $previous = $focused
            Send-VisualKeys '{DOWN}'
            $focused = Wait-VisualCondition 'the next sort option to receive focus' {
                $item = [Windows.Automation.AutomationElement]::FocusedElement
                if ($item -and $item.Current.ProcessId -eq $Popup.Current.ProcessId -and
                    $item.Current.ControlType -eq [Windows.Automation.ControlType]::MenuItem -and
                    -not [Windows.Automation.Automation]::Compare($previous, $item)) { $item }
            }
        }
    }
    throw "The sort menu did not offer $MenuItemId ($EnglishName)."
}

function Wait-ClosedFolderPopup {
    $null = Wait-VisualCondition 'the folder popup to close' {
        !$script:AppProcess.HasExited -and [DesktopProbe]::VisibleAppWindow($script:AppProcess.Id) -eq [IntPtr]::Zero
    }
}

function Open-FolderInResidentProcess {
    param([string]$Folder = $script:FixturePath, [string]$ExpectedItem = 'Alpha.txt')

    Start-Process -FilePath $AppPath -ArgumentList ('--folder "{0}"' -f $Folder)
    Wait-VisualCondition "the resident FolderDock process to show $ExpectedItem in $Folder" {
        foreach ($window in Get-VisualAppWindows) {
            if (Find-VisibleFolderControl $window -Name $ExpectedItem) { return $window }
        }
    }
}

function Find-FolderItemContainer($View, [string] $Name) {
    $item = Find-VisibleFolderControl $View -Name $Name
    while ($item -and $item -ne $View) {
        if ($item.Current.ClassName -in 'ListViewItem', 'GridViewItem' -or
            $item.Current.ControlType -eq [Windows.Automation.ControlType]::ListItem) { return $item }
        $item = [Windows.Automation.TreeWalker]::ControlViewWalker.GetParent($item)
    }
}

function Wait-FolderSelection($View, [string] $Name, [bool] $Selected = $true) {
    try {
        $null = Wait-VisualCondition "selection on $Name to be $Selected" {
            $item = Find-FolderItemContainer $View $Name
            $item -and ([bool]$item.Current.ItemStatus -eq $Selected)
        }
    } catch {
        $focused = [Windows.Automation.AutomationElement]::FocusedElement
        Write-Host "Keyboard focus: $($focused.Current.ClassName) '$($focused.Current.Name)' [$($focused.Current.AutomationId)]"
        throw
    }
}

function Click-FolderSearch($Popup) {
    $search = Wait-FolderControl $Popup -Id 'SearchBox'
    Click-VisualElement $search
    $null = Wait-VisualCondition 'the search box to receive keyboard focus' { $search.Current.HasKeyboardFocus }
    return $search
}

function Assert-FolderOpensOutsideSearch($Popup, [string] $FileName) {
    $null = Wait-FolderControl $Popup -Name $FileName
    $search = Wait-FolderControl $Popup -Id 'SearchBox'
    $null = Wait-VisualCondition 'the folder to receive keyboard input' {
        [DesktopProbe]::GetForegroundWindow() -eq [IntPtr]$Popup.Current.NativeWindowHandle
    }
    if ($search.Current.HasKeyboardFocus) { throw 'Opening the folder focused its search box.' }
    Send-VisualKeys 'z'
    if ($search.GetCurrentPattern([Windows.Automation.ValuePattern]::Pattern).Current.Value -ne '') {
        throw 'Typing before choosing search changed the query.'
    }
}

function Wait-EmptyFolderMessage($Popup) {
    # Allow local runs to use any UI language shipped by the application.
    $resources = Join-Path $PSScriptRoot '../../Strings'
    $labels = foreach ($file in Get-ChildItem -Path $resources -Filter Resources.resw -Recurse) {
        $document = [xml][IO.File]::ReadAllText($file.FullName)
        $document.SelectSingleNode('//data[@name="Folder_Empty"]/value').InnerText
    }
    $null = Wait-VisualCondition 'the empty-folder message after loading' {
        $message = Find-VisibleFolderControl $Popup -Id 'EmptyText'
        $message -and $message.Current.Name -in $labels
    }
}

function Wait-FolderHeaderLayout($Popup, [bool]$Inline) {
    $null = Wait-VisualCondition "Search field and title inline = $Inline" {
        $title = Find-VisibleFolderControl $Popup -Id 'TitleText'
        $search = Find-VisibleFolderControl $Popup -Id 'SearchBox'
        if (!$title -or !$search) { return $false }
        $label = $title.Current.BoundingRectangle
        $field = $search.Current.BoundingRectangle
        if ($Inline) {
            return $label.Top -lt $field.Bottom -and $field.Top -lt $label.Bottom -and $label.Right -le $field.Left
        }
        return $label.Bottom -le $field.Top
    }
}

function Get-FolderIconBounds($View, [string]$Name, [string]$ViewName) {
    $label = Wait-FolderControl $View -Name $Name
    if ($label.Current.ControlType -ne [Windows.Automation.ControlType]::Text) {
        $imageType = [Windows.Automation.PropertyCondition]::new(
            [Windows.Automation.AutomationElement]::ControlTypeProperty, [Windows.Automation.ControlType]::Image)
        $image = $label.FindFirst([Windows.Automation.TreeScope]::Descendants, $imageType)
        if ($image -and !$image.Current.BoundingRectangle.IsEmpty) {
            $bounds = $image.Current.BoundingRectangle
            return [Drawing.Rectangle]::new($bounds.Left, $bounds.Top, $bounds.Width, $bounds.Height)
        }
        $textType = [Windows.Automation.PropertyCondition]::new(
            [Windows.Automation.AutomationElement]::ControlTypeProperty, [Windows.Automation.ControlType]::Text)
        $label = $label.FindFirst([Windows.Automation.TreeScope]::Descendants, $textType)
    }
    if (!$label) { throw "Could not locate the icon or label for $Name." }

    # Unnamed images may be omitted from UI Automation. Use the template's spacing from the label.
    $bounds = $label.Current.BoundingRectangle
    $scale = [DesktopProbe]::MonitorScale([int]$bounds.Left, [int]$bounds.Top) / 100.0
    if ($ViewName -eq 'Grid') {
        $size = 48 * $scale
        $left = $bounds.Left + ($bounds.Width - $size) / 2
        $top = $bounds.Top - 4 * $scale - $size
    } else {
        $size = 20 * $scale
        $left = $bounds.Left - 10 * $scale - $size
        $top = $bounds.Top + ($bounds.Height - $size) / 2
    }
    [Drawing.Rectangle]::new([int]$left, [int]$top, [int]$size, [int]$size)
}

function Get-IconSample([Drawing.Rectangle]$Bounds) {
    $bitmap = [Drawing.Bitmap]::new($Bounds.Width, $Bounds.Height)
    try {
        $graphics = [Drawing.Graphics]::FromImage($bitmap)
        try { $graphics.CopyFromScreen($Bounds.Location, [Drawing.Point]::Empty, $Bounds.Size) }
        finally { $graphics.Dispose() }
        [Drawing.Bitmap]::new($bitmap, 16, 16)
    } finally { $bitmap.Dispose() }
}

function Test-CustomIconPixels($Bounds) {
    $sample = Get-IconSample $Bounds
    try {
        $pink = 0
        for ($y = 0; $y -lt 16; $y++) {
            for ($x = 0; $x -lt 16; $x++) {
                $color = $sample.GetPixel($x, $y)
                if ([Math]::Abs($color.R - 232) -le 12 -and [Math]::Abs($color.G - 17) -le 12 -and
                    [Math]::Abs($color.B - 161) -le 12) { $pink++ }
            }
        }
        return $pink -ge 8
    } finally { $sample.Dispose() }
}

function Test-ColoredIconPixel([Drawing.Color]$Color) {
    $brightest = [Math]::Max($Color.R, [Math]::Max($Color.G, $Color.B))
    $darkest = [Math]::Min($Color.R, [Math]::Min($Color.G, $Color.B))
    return $brightest - $darkest -ge 38
}

function Test-DefaultIconPixels($TargetBounds, $ShortcutBounds) {
    $target = Get-IconSample $TargetBounds
    $shortcut = Get-IconSample $ShortcutBounds
    try {
        $colored = 0
        $matching = 0
        # Compare colored details on both icons. Skip the lower-left shortcut arrow and the background.
        for ($y = 1; $y -lt 15; $y++) {
            for ($x = 1; $x -lt 15; $x++) {
                if ($x -lt 8 -and $y -ge 8) { continue }
                $color = $target.GetPixel($x, $y)
                if (!(Test-ColoredIconPixel $color)) { continue }
                $colored++
                # Shell icon rasters can shift by a pixel after scaling to the view's size.
                :nearby for ($dy = -1; $dy -le 1; $dy++) {
                    for ($dx = -1; $dx -le 1; $dx++) {
                        $other = $shortcut.GetPixel(($x + $dx), ($y + $dy))
                        $distance = [Math]::Abs($other.R - $color.R) + [Math]::Abs($other.G - $color.G) +
                            [Math]::Abs($other.B - $color.B)
                        if ($distance -le 85 -and (Test-ColoredIconPixel $other)) { $matching++; break nearby }
                    }
                }
            }
        }
        return $colored -ge 6 -and $matching -ge 0.6 * $colored
    } finally { $target.Dispose(); $shortcut.Dispose() }
}

function Test-OpenInExplorer([ValidateSet('Mouse', 'Keyboard')] [string] $Mode) {
    $folder = [IO.Directory]::CreateDirectory((Join-Path $script:WorkPath "Reveal in Explorer $Mode")).FullName
    [IO.File]::WriteAllText((Join-Path $folder 'Explorer sample.txt'), 'Explorer sample.')
    $popup = Open-VisualPopup -Folder $folder
    $null = Wait-FolderControl $popup -Name 'Explorer sample.txt'
    $shell = New-Object -ComObject Shell.Application
    $previous = @($shell.Windows() | ForEach-Object { $_.HWND })
    $opened = $null
    try {
        Save-VisualFrame 'before-open-in-explorer'
        if ($Mode -eq 'Keyboard') {
            Move-ToFolderAction $popup 'OpenExplorerButton'
            Send-VisualKeys '{ENTER}'
        } else {
            $null = Click-FolderSearch $popup
            Click-VisualElement (Wait-FolderControl $popup -Id 'OpenExplorerButton') -HoldMilliseconds 150
        }
        $opened = Wait-VisualCondition 'Explorer at the exact requested folder' {
            foreach ($window in $shell.Windows()) {
                if ($window.Document.Folder.Self.Path -eq $folder) { return $window }
            }
        }
        Wait-ClosedFolderPopup
        $null = Wait-VisualCondition 'Explorer window with the fixture in the foreground' {
            [DesktopProbe]::GetForegroundWindow() -eq [IntPtr]$opened.HWND
        }
        Save-VisualFrame 'explorer-showing-requested-folder'
    } finally {
        if ($opened -and $opened.HWND -notin $previous -and $opened.Document.Folder.Self.Path -eq $folder) {
            $opened.Quit()
        }
    }
}

function Invoke-FolderInteractions {
    Invoke-FolderFocusChecks
    Invoke-PresentationScenario 'keep-single-selection' { Test-PresentationSelection }
    Invoke-PresentationScenario 'keep-group-selection' { Test-PresentationSelection -Multiple }
    Invoke-PresentationScenario 'keep-scroll-position' { Test-PresentationScroll }
    Invoke-VisualScenario 'grid-list' {
        $popup = Open-VisualPopup
        $grid = Set-FolderTestView $popup 'ItemsGrid'
        $null = Wait-FolderControl $grid -Name 'Alpha.txt'
        Save-VisualFrame 'grid'

        Click-VisualElement (Wait-FolderControl $popup -Id 'ViewToggle')
        $list = Wait-FolderControl $popup -Id 'ItemsList'
        $null = Wait-FolderControl $list -Name 'Alpha.txt'
        Save-VisualFrame 'list'

        $popup = Open-VisualPopup
        $list = Wait-FolderControl $popup -Id 'ItemsList'
        $null = Wait-FolderControl $list -Name 'Alpha.txt'
        Save-VisualFrame 'list-after-reopening'
        $grid = Set-FolderTestView $popup 'ItemsGrid'
        $null = Wait-FolderControl $grid -Name 'Alpha.txt'
    }

    foreach ($viewName in 'Grid', 'List') {
        Invoke-VisualScenario "shortcut-icon-$($viewName.ToLowerInvariant())" {
            $folder = [IO.Directory]::CreateDirectory((Join-Path $script:WorkPath 'Shortcut icons')).FullName
            $target = Join-Path $folder 'Notepad.exe'
            [IO.File]::Copy((Join-Path ([Environment]::SystemDirectory) 'notepad.exe'), $target, $true)
            $shell = New-Object -ComObject WScript.Shell
            $shortcut = $shell.CreateShortcut((Join-Path $folder 'Notepad.lnk'))
            $shortcut.TargetPath = $target
            $shortcut.Save()
            $custom = $shell.CreateShortcut((Join-Path $folder 'Custom.lnk'))
            $custom.TargetPath = $target
            $iconPath = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot 'fixtures/shortcut-icon.ico')).Path
            $custom.IconLocation = "$iconPath,0"
            $custom.Save()

            $popup = Open-VisualPopup -Folder $folder
            $view = Set-FolderTestView $popup "Items$viewName"
            $targetBounds = Get-FolderIconBounds $view 'Notepad.exe' $viewName
            $shortcutBounds = Get-FolderIconBounds $view 'Notepad.lnk' $viewName
            $customBounds = Get-FolderIconBounds $view 'Custom.lnk' $viewName
            $null = Wait-VisualCondition "the executable and its default shortcut to show the Notepad icon in $viewName view" {
                Test-DefaultIconPixels $targetBounds $shortcutBounds
            }
            $null = Wait-VisualCondition "the custom shortcut to show its pink icon in $viewName view" {
                Test-CustomIconPixels $customBounds
            }
            Save-VisualFrame "Notepad executable, default shortcut and custom shortcut in $viewName view"
        }
    }

    Invoke-ShortcutIconChecks

    Invoke-VisualScenario 'folder-navigation' {
        $popup = Open-VisualPopup
        $list = Set-FolderTestView $popup 'ItemsList'
        $folder = Wait-FolderControl $list -Name 'Documents'
        Save-VisualFrame 'before-entering-documents'
        Click-VisualElement $folder

        $null = Wait-FolderControl $popup -Name 'Project notes.txt'
        $back = Wait-FolderControl $popup -Id 'BackButton'
        Save-VisualFrame 'inside-documents'
        $null = Click-FolderSearch $popup
        Click-VisualElement $back -HoldMilliseconds 150

        $list = Wait-FolderControl $popup -Id 'ItemsList'
        $null = Wait-FolderControl $list -Name 'Documents'
        $null = Wait-FolderControl $list -Name 'Alpha.txt'
        $null = Wait-VisualCondition 'Back returned to the root folder' {
            -not (Find-VisibleFolderControl $popup -Id 'BackButton')
        }
    }

    Invoke-VisualScenario 'folder-search-focus' {
        $popup = Open-VisualPopup -Folder (Join-Path $script:FixturePath 'Documents')
        Assert-FolderOpensOutsideSearch $popup 'Project notes.txt'
        Save-VisualFrame 'Folder opens without a search caret'

        $search = Click-FolderSearch $popup
        Send-VisualKeys 'Project notes'
        $null = Wait-VisualCondition 'clicking search allows typing a multiword query' {
            $search.Current.HasKeyboardFocus -and
                $search.GetCurrentPattern([Windows.Automation.ValuePattern]::Pattern).Current.Value -ceq 'Project notes'
        }
        Save-VisualFrame 'Search takes focus after a click'
        Send-VisualKeys '{ESC}'
        $null = Wait-VisualCondition 'Esc to clear the query' {
            $search.GetCurrentPattern([Windows.Automation.ValuePattern]::Pattern).Current.Value -eq ''
        }
        Send-VisualKeys '{ESC}'
        Wait-ClosedFolderPopup

        $popup = Open-FolderInResidentProcess
        Assert-FolderOpensOutsideSearch $popup 'Alpha.txt'
        Save-VisualFrame 'Reopening the resident window clears the previous search focus'
    }

    Invoke-VisualScenario 'keyboard-folder-selection' {
        $folder = [IO.Directory]::CreateDirectory((Join-Path $script:WorkPath 'Keyboard selection samples')).FullName
        $names = 1..12 | ForEach-Object { 'Folder {0:D2}' -f $_ }
        foreach ($name in $names) {
            $child = [IO.Directory]::CreateDirectory((Join-Path $folder $name)).FullName
            [IO.File]::WriteAllText((Join-Path $child "$name marker.txt"), 'Opened using Enter.')
        }
        $popup = Open-VisualPopup -Folder $folder
        $grid = Wait-FolderControl $popup -Id 'ItemsGrid'
        $first = (Wait-FolderControl $grid -Name $names[0]).Current.BoundingRectangle
        $below = $names | Where-Object {
            $bounds = (Wait-FolderControl $grid -Name $_).Current.BoundingRectangle
            [Math]::Abs($bounds.Left - $first.Left) -lt 3 -and $bounds.Top -gt ($first.Top + 3)
        } | Select-Object -First 1
        if (!$below) { throw 'The fixture needs a second row in the grid.' }

        $null = Wait-VisualCondition 'the keyboard to target the new folder window' {
            [DesktopProbe]::GetForegroundWindow() -eq [IntPtr]$popup.Current.NativeWindowHandle -and
                [Windows.Automation.AutomationElement]::FocusedElement.Current.ProcessId -eq $script:AppProcess.Id
        }
        Send-VisualKeys '{RIGHT}'
        Wait-FolderSelection $grid $names[0]
        Send-VisualKeys '{DOWN}'
        Wait-FolderSelection $grid $below
        Wait-FolderSelection $grid $names[0] $false
        Send-VisualKeys '{UP}{RIGHT}'
        Wait-FolderSelection $grid $names[1]
        Save-VisualFrame 'Arrow keys select a tile in each direction'
        Start-Sleep -Milliseconds 650 # Keep the selected tile visible in the recording.

        $null = Set-FolderTestView $popup 'ItemsList'
        $popup = Open-VisualPopup -Folder $folder
        $list = Wait-FolderControl $popup -Id 'ItemsList'
        $null = Wait-FolderControl $list -Name $names[0]
        Send-VisualKeys '{DOWN}{DOWN}'
        Wait-FolderSelection $list $names[1]
        Send-VisualKeys '+{DOWN}'
        Wait-FolderSelection $list $names[1]
        Wait-FolderSelection $list $names[2]
        Save-VisualFrame 'Shift and Down select two adjacent rows'
        Start-Sleep -Milliseconds 650 # Show the range before the next key shrinks it.
        Send-VisualKeys '+{UP}'
        Wait-FolderSelection $list $names[2] $false
        Send-VisualKeys '{ENTER}'
        $null = Wait-FolderControl $popup -Name "$($names[1]) marker.txt"
        Save-VisualFrame 'Enter opens the folder selected by keyboard'

        $search = Click-FolderSearch $popup
        $query = $search.GetCurrentPattern([Windows.Automation.ValuePattern]::Pattern)
        Send-VisualKeys 'marker'
        $null = Wait-VisualCondition 'the complete search query' {
            if ($query.Current.Value -cne 'marker') { throw "Search contains '$($query.Current.Value)'." }
            $true
        }
        $null = Wait-FolderControl $popup -Name "$($names[1]) marker.txt"
        Send-VisualKeys '{LEFT}'
        Send-VisualKeys 'x'
        $null = Wait-VisualCondition 'Left to let the user insert a character before the final letter' {
            if ($query.Current.Value -cne 'markexr') { throw "Search contains '$($query.Current.Value)'." }
            $true
        }
        Save-VisualFrame 'Left moves the caret within the search query'
    }

    Invoke-VisualScenario 'recursive-search' {
        $popup = Open-VisualPopup
        $list = Set-FolderTestView $popup 'ItemsList'
        $null = Wait-FolderControl $list -Name 'Alpha.txt'
        Send-VisualKeys '^f'
        Send-VisualKeys 'Project notes'
        $null = Wait-FolderControl $list -Name 'Project notes.txt'
        $null = Wait-FolderControl $list -Name 'Documents\Project notes.txt'
        if (Find-VisibleFolderControl $list -Name 'Alpha.txt') {
            throw 'The recursive result still includes an unrelated root file.'
        }
        Save-VisualFrame 'nested-search-result'

        Send-VisualKeys '{ESC}'
        $null = Wait-FolderControl $list -Name 'Alpha.txt'
        $null = Wait-FolderControl $list -Name 'Documents'
        $null = Wait-VisualCondition 'Esc removed the nested search result' {
            -not (Find-VisibleFolderControl $list -Name 'Project notes.txt')
        }
        Save-VisualFrame 'search-cleared'

        Send-VisualKeys '^f'
        Send-VisualKeys 'folderdock-no-matching-entry'
        $null = Wait-FolderControl $popup -Id 'EmptyText'
        if (Find-VisibleFolderControl $list -Name 'Alpha.txt') {
            throw 'The empty-search state still shows a file.'
        }
        Save-VisualFrame 'no-search-results'
        Send-VisualKeys '{ESC}'
        $null = Wait-FolderControl $list -Name 'Alpha.txt'
    }

    Invoke-VisualScenario 'sort-order' {
        # Explicit timestamps make name and date order visibly different on every runner.
        [IO.File]::SetLastWriteTimeUtc((Join-Path $script:FixturePath 'Alpha.txt'), [DateTime]::new(2020, 1, 1))
        [IO.File]::SetLastWriteTimeUtc((Join-Path $script:FixturePath 'Bravo.txt'), [DateTime]::new(2021, 1, 1))
        [IO.Directory]::SetLastWriteTimeUtc((Join-Path $script:FixturePath 'Documents'), [DateTime]::new(2020, 6, 1))
        $popup = Open-VisualPopup
        $null = Set-FolderTestView $popup 'ItemsList'
        Wait-FolderRowOrder $popup 'Documents' 'Alpha.txt' 'Bravo.txt'
        Save-VisualFrame 'sorted-by-name'

        Click-FolderSortOption $popup 'SortByDateModified' 'Date modified'
        Wait-FolderRowOrder $popup 'Documents' 'Bravo.txt' 'Alpha.txt'
        Save-VisualFrame 'sorted-by-modified-time'

        Set-FolderTestSort $popup 'FoldersFirstMenuItem' 'Folders first' -ExpectedToggleState On
        Wait-FolderRowOrder $popup 'Bravo.txt' 'Documents' 'Alpha.txt'
        Save-VisualFrame 'files-and-folders-by-modified-time'

        $popup = Open-VisualPopup
        Wait-FolderRowOrder $popup 'Bravo.txt' 'Documents' 'Alpha.txt'
        Save-VisualFrame 'sort-after-reopening'
        Set-FolderTestSort $popup 'SortByName' 'Name'
        Wait-FolderRowOrder $popup 'Alpha.txt' 'Bravo.txt' 'Documents'
        Set-FolderTestSort $popup 'FoldersFirstMenuItem' 'Folders first' -ExpectedToggleState Off
        Wait-FolderRowOrder $popup 'Documents' 'Alpha.txt' 'Bravo.txt'
        Save-VisualFrame 'folders-first-restored'
    }

    Invoke-VisualScenario 'pinned-popup' {
        $popup = Open-VisualPopup
        $null = Wait-FolderControl $popup -Name 'Alpha.txt'
        Initialize-ShellGesture
        $button = Wait-FolderControl $popup -Id 'PinToggle'
        $toggle = $button.GetCurrentPattern([System.Windows.Automation.TogglePattern]::Pattern)
        if ($toggle.Current.ToggleState -ne [System.Windows.Automation.ToggleState]::Off) {
            throw 'A freshly opened popup should start unpinned.'
        }
        Click-ExposedPreviewControl $popup 'PinToggle'
        $null = Wait-VisualCondition 'Popup is pinned' {
            $toggle.Current.ToggleState -eq [System.Windows.Automation.ToggleState]::On
        }
        Save-VisualFrame 'pinned'
        Click-OutsidePopup
        $popup = Get-PopupElement
        $button = Wait-FolderControl $popup -Id 'PinToggle'
        $toggle = $button.GetCurrentPattern([System.Windows.Automation.TogglePattern]::Pattern)
        if ($toggle.Current.ToggleState -ne [System.Windows.Automation.ToggleState]::On) {
            throw 'Pin state was lost when the popup lost focus.'
        }
        Save-VisualFrame 'pinned-after-click-outside'
        Click-ExposedPreviewControl $popup 'PinToggle'
        $null = Wait-VisualCondition 'Popup is unpinned' {
            $toggle.Current.ToggleState -eq [System.Windows.Automation.ToggleState]::Off
        }
    }

    Invoke-VisualScenario 'live-folder-refresh' {
        $folder = [IO.Directory]::CreateDirectory((Join-Path $script:WorkPath 'Live refresh')).FullName
        $popup = Open-VisualPopup -Folder $folder
        Wait-EmptyFolderMessage $popup
        Save-VisualFrame 'empty-folder'
        $initial = Join-Path $folder 'New arrival.txt'
        $renamed = Join-Path $folder 'Renamed arrival.txt'
        [IO.File]::WriteAllText($initial, 'Folder watcher sample.')
        $null = Wait-FolderControl $popup -Name 'New arrival.txt'
        Save-VisualFrame 'created-file-appeared'
        [IO.File]::Move($initial, $renamed)
        $null = Wait-FolderControl $popup -Name 'Renamed arrival.txt'
        $null = Wait-VisualCondition 'old file name to disappear after the rename' {
            -not (Find-VisibleFolderControl $popup -Name 'New arrival.txt')
        }
        Save-VisualFrame 'renamed-file-appeared'
        [IO.File]::Delete($renamed)
        Wait-EmptyFolderMessage $popup
        if (Find-VisibleFolderControl $popup -Name 'Renamed arrival.txt') { throw 'The deleted file is still visible.' }
        Save-VisualFrame 'empty-after-deletion'
    }

    Invoke-VisualScenario 'close-button-and-escape' {
        $popup = Open-VisualPopup
        $null = Wait-FolderControl $popup -Name 'Alpha.txt'
        Save-VisualFrame 'before-close-button'
        $null = Click-FolderSearch $popup
        Click-VisualElement (Wait-FolderControl $popup -Id 'CloseButton') -HoldMilliseconds 150
        Wait-ClosedFolderPopup
        Save-VisualFrame 'closed-by-button'

        $popup = Open-VisualPopup
        $null = Wait-FolderControl $popup -Name 'Alpha.txt'
        Send-VisualKeys '^f'
        Save-VisualFrame 'empty-search-focused'
        Send-VisualKeys '{ESC}'
        Wait-ClosedFolderPopup
        Save-VisualFrame 'closed-by-escape'

        $popup = Open-VisualPopup
        $null = Wait-FolderControl $popup -Name 'Alpha.txt'
        Move-ToFolderAction $popup 'CloseButton'
        Send-VisualKeys '{ENTER}'
        Wait-ClosedFolderPopup
        Save-VisualFrame 'Enter on Close dismisses the folder'
    }

    Invoke-VisualScenario 'reopen-after-window-close' {
        $manager = Open-VisualManager
        $null = Wait-FolderControl $manager -Id 'StartAtLoginCheck'
        $popup = Open-FolderInResidentProcess
        $handle = [IntPtr]$popup.Current.NativeWindowHandle
        Save-VisualFrame 'folder-before-native-close'
        if (![DesktopProbe]::RequestClose($handle)) { throw 'Windows rejected the folder window close request.' }
        $null = Wait-VisualCondition 'Windows to destroy the folder window while the manager stays open' {
            ![DesktopProbe]::IsWindow($handle) -and
                (Find-VisibleFolderControl $manager -Id 'StartAtLoginCheck')
        }
        Save-VisualFrame 'manager-after-native-close'
        $null = Open-FolderInResidentProcess
        Save-VisualFrame 'folder-reopened-in-the-same-process'
    }

    Invoke-VisualScenario 'adaptive-search-header' {
        $folder = [IO.Directory]::CreateDirectory((Join-Path $script:WorkPath 'Header layout samples')).FullName
        foreach ($index in 1..28) {
            [IO.File]::WriteAllText((Join-Path $folder ('Sample-{0:D2}.txt' -f $index)), 'Layout sample.')
        }
        $popup = Open-VisualPopup -Folder $folder
        $grid = Set-FolderTestView $popup 'ItemsGrid'
        $null = Wait-FolderControl $grid -Name 'Sample-01.txt'
        Wait-FolderHeaderLayout $popup $true
        Save-VisualFrame 'wide-grid-inline-search'
        Move-ToHeaderControl $popup '^f' 'SearchBox'
        Move-ToHeaderControl $popup '{UP}' 'PinToggle'
        Move-ToFolderItem $grid '{DOWN}' 'Sample-01.txt'
        $list = Set-FolderTestView $popup 'ItemsList'
        $null = Wait-FolderControl $list -Name 'Sample-01.txt'
        Wait-FolderHeaderLayout $popup $false
        Save-VisualFrame 'narrow-list-second-row-search'
    }

    Invoke-VisualScenario 'sort-by-date-added' {
        $folder = [IO.Directory]::CreateDirectory((Join-Path $script:WorkPath 'Creation dates')).FullName
        # Creation order is C, A, B; modification order is B, C, A.
        $created = @{ 'A.txt' = 2; 'B.txt' = 1; 'C.txt' = 3 }
        $modified = @{ 'A.txt' = 1; 'B.txt' = 3; 'C.txt' = 2 }
        foreach ($name in $created.Keys) {
            $path = Join-Path $folder $name
            [IO.File]::WriteAllText($path, 'Creation-time sample.')
            [IO.File]::SetCreationTimeUtc($path, [DateTime]::new(2020, 4, $created[$name]))
            [IO.File]::SetLastWriteTimeUtc($path, [DateTime]::new(2021, 7, $modified[$name]))
        }
        $popup = Open-VisualPopup -Folder $folder
        $null = Set-FolderTestView $popup 'ItemsList'
        Wait-FolderRowOrder $popup 'A.txt' 'B.txt' 'C.txt'
        Save-VisualFrame 'creation-fixture-sorted-by-name'
        Set-FolderTestSort $popup 'SortByDateAdded' 'Date added'
        Wait-FolderRowOrder $popup 'C.txt' 'A.txt' 'B.txt'
        Save-VisualFrame 'sorted-by-creation-time'

        $grid = Set-FolderTestView $popup 'ItemsGrid'
        $null = Wait-FolderControl $grid -Name 'C.txt'
        $null = Click-FolderSearch $popup
        Move-ToFolderItem $grid '{DOWN}' 'C.txt'
        Click-FolderSortOption $popup 'SortByName' 'Name'
        $null = Wait-VisualCondition 'A.txt to be the first tile after sorting by name' {
            (Get-TopPresentationItem $grid) -eq 'A.txt'
        }
        Wait-FolderSelection $grid 'C.txt'
        Save-VisualFrame 'Grid sorted by name with C.txt still selected'
    }

    Invoke-VisualScenario 'open-current-folder-in-explorer' { Test-OpenInExplorer 'Mouse' }
    Invoke-VisualScenario 'keyboard-open-in-explorer' { Test-OpenInExplorer 'Keyboard' }
}
