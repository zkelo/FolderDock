function Move-ToPreviewFile($View, [string] $ItemName) {
    $item = Wait-FolderControl $View -Name $ItemName
    $rect = $item.Current.BoundingRectangle
    if (![DesktopProbe]::SetCursorPos(($rect.Left + $rect.Width / 2), ($rect.Top + $rect.Height / 2))) {
        throw 'Could not move the pointer over the preview sample.'
    }
}

function Assert-PreviewFolderVisible([IntPtr] $FolderHandle, [string] $Stage) {
    $foreground = [DesktopProbe]::GetForegroundWindow()
    if ($FolderHandle -eq [IntPtr]::Zero -or
        [DesktopProbe]::Owner($FolderHandle) -ne $script:AppProcess.Id -or
        ![DesktopProbe]::IsWindowVisible($FolderHandle)) {
        throw "$Stage. The folder window ($FolderHandle) is no longer visible. Foreground window: $foreground, process: $([DesktopProbe]::Owner($foreground))."
    }
}

function Click-ExposedPreviewControl($Popup, [string] $Id) {
    $folderHandle = [IntPtr]$Popup.Current.NativeWindowHandle
    $point = Wait-VisualCondition "the exposed $Id control in the original folder window" {
        $control = Find-VisibleFolderControl $Popup -Id $Id
        if (!$control -or !$control.Current.IsEnabled) { return }
        $bounds = $control.Current.BoundingRectangle
        $x = [int]($bounds.Left + $bounds.Width / 2)
        $y = [int]($bounds.Top + $bounds.Height / 2)
        if (![DesktopProbe]::SetCursorPos($x, $y)) { throw 'Could not position the cursor.' }
        if ([DesktopProbe]::RootWindowAt($x, $y) -ne $folderHandle) { return }

        # A visible, inactive FolderDock can receive a mouse click while the terminal owns focus.
        $foreground = [DesktopProbe]::GetForegroundWindow()
        if ($foreground -eq [IntPtr]::Zero) { return }
        $hit = [Windows.Automation.AutomationElement]::FromPoint([Windows.Point]::new($x, $y))
        while ($hit -and $hit.Current.ProcessId -eq $Popup.Current.ProcessId) {
            if ([Windows.Automation.Automation]::Compare($hit, $control)) {
                return [pscustomobject]@{ X = $x; Y = $y; Foreground = $foreground }
            }
            $hit = [Windows.Automation.TreeWalker]::RawViewWalker.GetParent($hit)
        }
    }
    $target = [DesktopProbe]::DescribeWindow($folderHandle)
    Write-Host "Click $Id at ($($point.X),$($point.Y)), target=$target, foreground=$([DesktopProbe]::DescribeWindow($point.Foreground))"
    Click-VisualPoint $point.X $point.Y
    $null = Wait-VisualCondition "the original popup to have foreground input after clicking $Id" {
        [DesktopProbe]::GetForegroundWindow() -eq $folderHandle
    }
}

function Write-PreviewPopupState($Popup) {
    $cursor = [Windows.Forms.Cursor]::Position
    $atCursor = [DesktopProbe]::DescribeWindow([DesktopProbe]::RootWindowAt($cursor.X, $cursor.Y))
    Write-Host "Popup=$([DesktopProbe]::DescribeWindow([IntPtr]$Popup.Current.NativeWindowHandle)), pointer=($($cursor.X),$($cursor.Y)) over $atCursor"
    Write-Host "Foreground=$([DesktopProbe]::DescribeWindow([DesktopProbe]::GetForegroundWindow()))"
    $focused = [Windows.Automation.AutomationElement]::FocusedElement
    if ($focused) { Write-Host "Keyboard focus: PID $($focused.Current.ProcessId), $($focused.Current.AutomationId), $($focused.Current.Name)" }
    foreach ($id in 'ViewToggle', 'ItemsGrid', 'ItemsList') {
        $condition = [Windows.Automation.PropertyCondition]::new([Windows.Automation.AutomationElement]::AutomationIdProperty, $id)
        $control = $Popup.FindFirst([Windows.Automation.TreeScope]::Descendants, $condition)
        if (!$control) { Write-Host "$id is absent from the automation tree"; continue }
        $state = $control.Current
        Write-Host "$id enabled=$($state.IsEnabled), offscreen=$($state.IsOffscreen), bounds=$($state.BoundingRectangle)"
    }
}

function Test-HoveredFilePreview($Popup, $View, [string] $ItemName, [string] $Sample) {
    $folderHandle = [IntPtr]$Popup.Current.NativeWindowHandle
    Assert-PreviewFolderVisible $folderHandle "Before previewing $ItemName"
    Move-ToPreviewFile $View $ItemName
    Save-VisualFrame "Pointer over $ItemName before pressing Space"
    Send-VisualKeys ' '

    $title = [Windows.Automation.PropertyCondition]::new([Windows.Automation.AutomationElement]::NameProperty, $Sample)
    $dialog = Wait-VisualCondition "the external preview for $ItemName" {
        [Windows.Automation.AutomationElement]::RootElement.FindFirst([Windows.Automation.TreeScope]::Children, $title)
    }
    try {
        $viewerHandle = [IntPtr]$dialog.Current.NativeWindowHandle
        $viewerProcessId = $dialog.Current.ProcessId
        $contents = [IO.File]::ReadAllText($Sample)
        $null = Wait-VisualCondition "the adapter to display the contents of $ItemName" {
            Find-VisualElement $dialog -Name $contents
        }
        if ($viewerProcessId -eq $script:AppProcess.Id) { throw 'Expected a separate viewer process.' }
        Assert-PreviewFolderVisible $folderHandle "While previewing $ItemName"
        Save-VisualFrame "External adapter displaying $ItemName"
    } finally { $dialog.GetCurrentPattern([Windows.Automation.WindowPattern]::Pattern).Close() }

    $null = Wait-VisualCondition 'the external preview to close and release foreground input' {
        $foreground = [DesktopProbe]::GetForegroundWindow()
        ![DesktopProbe]::IsWindowVisible($viewerHandle) -and $foreground -ne [IntPtr]::Zero -and
            [DesktopProbe]::Owner($foreground) -ne $viewerProcessId
    }
    Assert-PreviewFolderVisible $folderHandle "After closing the preview for $ItemName"
}

function Select-VisualPreviewProgram([string] $SettingsFile) {
    $viewer = Join-Path $script:WorkPath 'Visual preview viewer.exe'
    $source = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'fixtures/PreviewViewer.cs.template'))
    Add-Type -TypeDefinition $source -OutputType WindowsApplication -OutputAssembly $viewer `
        -ReferencedAssemblies 'System.dll', 'System.Drawing.dll', 'System.Windows.Forms.dll'

    $manager = Open-VisualManager
    Select-ManagerPreviewOption $manager 'PreviewExecutable'
    $picker = Wait-VisualCondition 'the executable file picker' {
        $window = Get-VisualForegroundElement
        if ($window -and $window.Current.ClassName -eq '#32770' -and (Find-VisualElement $window -Id '1')) { $window }
    }
    $handles = Get-VisualPickerHandles $picker
    [VisualFolderPicker]::SetFolder($handles.Edit, $viewer)
    if ([VisualFolderPicker]::GetFolder($handles.Edit) -cne $viewer) { throw 'The viewer picker rejected the test executable path.' }
    Save-VisualFrame 'Choose the external viewer executable'
    [VisualFolderPicker]::Confirm($handles.Button)
    $null = Wait-VisualCondition 'the manager to select and save the exact external viewer' {
        $selection = ([IO.File]::ReadAllText($SettingsFile) | ConvertFrom-Json).preview
        $label = Find-VisualElement $manager -Id 'PreviewPath'
        $selection.mode -ceq 'Executable' -and $selection.path -eq $viewer -and $label -and $label.Current.Name -eq $viewer
    }
    Save-VisualFrame 'External viewer selected in the folder manager'
}

function Test-PreviewAdapter([string] $SettingsFile) {
    $folder = [IO.Directory]::CreateDirectory((Join-Path $script:WorkPath 'Preview samples')).FullName
    $fileName = 'Weekly report.txt'
    $sample = Join-Path $folder $fileName
    $archive = [IO.Directory]::CreateDirectory((Join-Path $folder 'Archive')).FullName
    $archivedReport = Join-Path $archive $fileName
    $notes = Join-Path $folder 'Meeting notes.txt'
    [IO.File]::WriteAllText($sample, 'This is the current weekly report.')
    [IO.File]::WriteAllText($archivedReport, 'This is the archived weekly report.')
    [IO.File]::WriteAllText($notes, 'These are the meeting notes opened from the list.')

    Stop-VisualApp
    $savedSettings = [IO.File]::ReadAllBytes($SettingsFile)
    $popup = $null
    try {
        Select-VisualPreviewProgram $SettingsFile

        # Exercise hover with the default keyboard focus, without clicking the file.
        $popup = Open-VisualPopup -Folder $folder
        $grid = Wait-FolderControl $popup -Id 'ItemsGrid'
        Test-HoveredFilePreview $popup $grid $fileName $sample

        # Continue in the same popup so reopening it cannot hide a focus regression.
        Click-ExposedPreviewControl $popup 'ViewToggle'
        $list = Wait-FolderControl $popup -Id 'ItemsList'
        Test-HoveredFilePreview $popup $list 'Meeting notes.txt' $notes

        $search = Wait-FolderControl $popup -Id 'SearchBox'
        Click-ExposedPreviewControl $popup 'SearchBox'
        Move-ToPreviewFile $list $fileName
        Send-VisualKeys '^f'
        Send-VisualKeys 'Weekly report'
        $null = Wait-VisualCondition 'the search box to retain the space in the query' {
            $search.GetCurrentPattern([Windows.Automation.ValuePattern]::Pattern).Current.Value -ceq 'Weekly report'
        }
        Save-VisualFrame 'A space is preserved when typing a search query'
        $relativePath = Join-Path 'Archive' $fileName
        $null = Wait-FolderControl $list -Name $relativePath
        Click-ExposedPreviewControl $popup 'SearchBox'
        Test-HoveredFilePreview $popup $list $relativePath $archivedReport
        $null = Wait-FolderControl $list -Name $relativePath
        Save-VisualFrame 'The original search results remain visible after preview closes'
    } catch {
        if ($popup) {
            try { Write-PreviewPopupState $popup } catch { Write-Warning "Could not inspect popup: $($_.Exception.Message)" }
            try { Save-VisualFrame 'Preview scenario failure before cleanup' } catch { Write-Warning "Could not capture popup: $($_.Exception.Message)" }
        }
        throw
    } finally {
        try { Stop-VisualApp } finally { [IO.File]::WriteAllBytes($SettingsFile, $savedSettings) }
    }
}
