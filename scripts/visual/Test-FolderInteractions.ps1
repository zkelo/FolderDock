# Exercise the real WinUI controls in a temporary fixture folder.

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

function Set-FolderTestSort {
    param($Popup, [string]$MenuItemId, [string]$EnglishName)

    $button = Wait-FolderControl $Popup -Id 'SortButton'
    $button.SetFocus()
    Send-VisualKeys ' '
    # Flyouts can be hosted outside the popup's UI Automation descendants.
    # Follow keyboard focus just as a user would, and inspect the focused item
    # before pressing Enter. WinUI cycles through the three radio menu items.
    $focused = Wait-VisualCondition 'keyboard focus within the sort menu' {
        $item = [Windows.Automation.AutomationElement]::FocusedElement
        if ($item -and $item.Current.ProcessId -eq $Popup.Current.ProcessId -and
            $item.Current.ControlType -eq [Windows.Automation.ControlType]::MenuItem) { $item }
    }
    for ($index = 0; $index -lt 3; $index++) {
        if ($focused.Current.AutomationId -eq $MenuItemId -or $focused.Current.Name -eq $EnglishName) {
            Save-VisualFrame "sort-menu-$MenuItemId"
            Send-VisualKeys '{ENTER}'
            $null = Wait-VisualCondition 'the sort menu to close after selecting an option' {
                $item = [Windows.Automation.AutomationElement]::FocusedElement
                $item -and $item.Current.ProcessId -eq $Popup.Current.ProcessId -and
                    $item.Current.ControlType -ne [Windows.Automation.ControlType]::MenuItem
            }
            return
        }
        if ($index -lt 2) {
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
        $title = Find-VisibleFolderControl $Popup -Name 'Header layout samples'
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

function Test-ShortcutIconPixels($View) {
    # The shortcut is the only item in this view. Its .ico fixture contains opaque pink (#E811A1).
    $bounds = $View.Current.BoundingRectangle
    $bitmap = [Drawing.Bitmap]::new([int]$bounds.Width, [int]$bounds.Height)
    try {
        $graphics = [Drawing.Graphics]::FromImage($bitmap)
        try {
            $graphics.CopyFromScreen([int]$bounds.Left, [int]$bounds.Top, 0, 0, $bitmap.Size)
        } finally { $graphics.Dispose() }

        $matchingSamples = 0
        for ($y = 0; $y -lt $bitmap.Height; $y += 2) {
            for ($x = 0; $x -lt $bitmap.Width; $x += 2) {
                $color = $bitmap.GetPixel($x, $y)
                if ([Math]::Abs($color.R - 232) -le 8 -and [Math]::Abs($color.G - 17) -le 8 -and
                    [Math]::Abs($color.B - 161) -le 8) {
                    if (++$matchingSamples -ge 8) { return $true }
                }
            }
        }
        return $false
    } finally { $bitmap.Dispose() }
}

function Invoke-FolderInteractions {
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
            $shortcut = (New-Object -ComObject WScript.Shell).CreateShortcut((Join-Path $folder 'Notepad.lnk'))
            $shortcut.TargetPath = Join-Path ([Environment]::SystemDirectory) 'notepad.exe'
            $iconPath = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot 'fixtures/shortcut-icon.ico')).Path
            $shortcut.IconLocation = "$iconPath,0"
            $shortcut.Save()

            $popup = Open-VisualPopup -Folder $folder
            $view = Set-FolderTestView $popup "Items$viewName"
            $null = Wait-FolderControl $view -Name 'Notepad.lnk'
            $null = Wait-VisualCondition "the custom Notepad shortcut icon in the $viewName view" {
                Test-ShortcutIconPixels $view
            }
            Save-VisualFrame "Notepad shortcut with its custom icon in the $viewName view"
        }
    }

    Invoke-VisualScenario 'folder-navigation' {
        $popup = Open-VisualPopup
        $list = Set-FolderTestView $popup 'ItemsList'
        $folder = Wait-FolderControl $list -Name 'Documents'
        Save-VisualFrame 'before-entering-documents'
        Click-VisualElement $folder

        $null = Wait-FolderControl $popup -Name 'Project notes.txt'
        $back = Wait-FolderControl $popup -Id 'BackButton'
        Save-VisualFrame 'inside-documents'
        Click-VisualElement $back

        $list = Wait-FolderControl $popup -Id 'ItemsList'
        $null = Wait-FolderControl $list -Name 'Documents'
        $null = Wait-FolderControl $list -Name 'Alpha.txt'
        $null = Wait-VisualCondition 'Back returned to the root folder' {
            -not (Find-VisibleFolderControl $popup -Id 'BackButton')
        }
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
        $popup = Open-VisualPopup
        $null = Set-FolderTestView $popup 'ItemsList'
        Wait-FolderRowOrder $popup 'Documents' 'Alpha.txt' 'Bravo.txt'
        Save-VisualFrame 'sorted-by-name'

        Set-FolderTestSort $popup 'SortByDateModified' 'Date modified'
        Wait-FolderRowOrder $popup 'Documents' 'Bravo.txt' 'Alpha.txt'
        Save-VisualFrame 'sorted-by-modified-time'

        $popup = Open-VisualPopup
        Wait-FolderRowOrder $popup 'Documents' 'Bravo.txt' 'Alpha.txt'
        Save-VisualFrame 'sort-after-reopening'
        Set-FolderTestSort $popup 'SortByName' 'Name'
        Wait-FolderRowOrder $popup 'Documents' 'Alpha.txt' 'Bravo.txt'
    }

    Invoke-VisualScenario 'pinned-popup' {
        $popup = Open-VisualPopup
        $button = Wait-FolderControl $popup -Id 'PinToggle'
        $toggle = $button.GetCurrentPattern([System.Windows.Automation.TogglePattern]::Pattern)
        if ($toggle.Current.ToggleState -ne [System.Windows.Automation.ToggleState]::Off) {
            throw 'A freshly opened popup should start unpinned.'
        }
        Click-VisualElement $button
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
        Click-VisualElement $button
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
        Click-VisualElement (Wait-FolderControl $popup -Id 'CloseButton')
        Wait-ClosedFolderPopup
        Save-VisualFrame 'closed-by-button'

        $popup = Open-VisualPopup
        $null = Wait-FolderControl $popup -Name 'Alpha.txt'
        Send-VisualKeys '^f'
        Save-VisualFrame 'empty-search-focused'
        Send-VisualKeys '{ESC}'
        Wait-ClosedFolderPopup
        Save-VisualFrame 'closed-by-escape'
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
    }

    Invoke-VisualScenario 'open-current-folder-in-explorer' {
        $folder = [IO.Directory]::CreateDirectory((Join-Path $script:WorkPath 'Reveal in Explorer')).FullName
        [IO.File]::WriteAllText((Join-Path $folder 'Explorer sample.txt'), 'Explorer sample.')
        $popup = Open-VisualPopup -Folder $folder
        $null = Wait-FolderControl $popup -Name 'Explorer sample.txt'
        $shell = New-Object -ComObject Shell.Application
        $previous = @($shell.Windows() | ForEach-Object { $_.HWND })
        $opened = $null
        try {
            Save-VisualFrame 'before-open-in-explorer'
            Click-VisualElement (Wait-FolderControl $popup -Id 'OpenExplorerButton')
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
}
