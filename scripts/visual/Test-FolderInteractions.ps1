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
        Click-VisualElement $button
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

    Click-VisualElement (Wait-FolderControl $Popup -Id 'SortButton')
    $menuItem = Wait-VisualCondition "Sort menu item $MenuItemId" {
        # A WinUI flyout can have its own top-level window. Only inspect windows
        # owned by FolderDock, so an unrelated menu cannot satisfy this check.
        $processCondition = [System.Windows.Automation.PropertyCondition]::new(
            [System.Windows.Automation.AutomationElement]::ProcessIdProperty,
            [int]$Popup.Current.ProcessId)
        $windows = [System.Windows.Automation.AutomationElement]::RootElement.FindAll(
            [System.Windows.Automation.TreeScope]::Children, $processCondition)
        foreach ($window in $windows) {
            $item = Find-VisibleFolderControl $window -Id $MenuItemId
            if (-not $item) { $item = Find-VisibleFolderControl $window -Name $EnglishName }
            if ($item) { return $item }
        }
    }
    Click-VisualElement $menuItem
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
        Set-FolderTestSort $popup 'SortByName' 'Name'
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
}
