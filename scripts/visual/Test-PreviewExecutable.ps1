function Move-ToPreviewFile($View, [string] $ItemName) {
    $item = Wait-FolderControl $View -Name $ItemName
    $rect = $item.Current.BoundingRectangle
    if (![DesktopProbe]::SetCursorPos(($rect.Left + $rect.Width / 2), ($rect.Top + $rect.Height / 2))) {
        throw 'Could not move the pointer over the preview sample.'
    }
}

function Assert-PreviewOwnerVisible([IntPtr] $OwnerHandle, [string] $Stage) {
    $foreground = [DesktopProbe]::GetForegroundWindow()
    if ($OwnerHandle -eq [IntPtr]::Zero -or
        [DesktopProbe]::Owner($OwnerHandle) -ne $script:AppProcess.Id -or
        ![DesktopProbe]::IsWindowVisible($OwnerHandle)) {
        throw "$Stage. The FolderDock window ($OwnerHandle) is no longer visible. Foreground window: $foreground, process: $([DesktopProbe]::Owner($foreground))."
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
        if ([VisualShellGesture]::RootAt($x, $y) -ne $folderHandle) { return }

        # UI Automation bounds and the per-monitor-aware native hit test use screen pixels.
        # WinUI's element-from-point provider can expose the XAML host instead of its button.
        return [pscustomobject]@{ X = $x; Y = $y; Foreground = [DesktopProbe]::GetForegroundWindow() }
    }
    $target = [DesktopProbe]::DescribeWindow($folderHandle)
    Write-Host "Click $Id at ($($point.X),$($point.Y)), target=$target, foreground=$([DesktopProbe]::DescribeWindow($point.Foreground))"
    Click-VisualPoint $point.X $point.Y
    $null = Wait-VisualCondition "the original popup to have foreground input after clicking $Id" {
        [DesktopProbe]::GetForegroundWindow() -eq $folderHandle
    }
    if ($Id -eq 'SearchBox') {
        # Wait for the search field to take keyboard input before testing Space.
        $search = Wait-FolderControl $Popup -Id $Id
        $null = Wait-VisualCondition 'search focus before moving the preview pointer' { $search.Current.HasKeyboardFocus }
    }
}

function Write-PreviewPopupState($Popup) {
    $cursor = [Windows.Forms.Cursor]::Position
    $atCursor = [DesktopProbe]::DescribeWindow([VisualShellGesture]::RootAt($cursor.X, $cursor.Y))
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

function Test-FilePreview($Popup, $View, [string] $ItemName, [string] $Sample, [int] $ExpectedViewerPid = 0, [switch] $FromKeyboard) {
    $folderHandle = [IntPtr]$Popup.Current.NativeWindowHandle
    Assert-PreviewOwnerVisible $folderHandle "Before previewing $ItemName"
    if ($FromKeyboard) {
        Save-VisualFrame "Keyboard selection on $ItemName before pressing Space"
    } else {
        Move-ToPreviewFile $View $ItemName
        Save-VisualFrame "Pointer over $ItemName before pressing Space"
    }
    $null = Wait-VisualCondition 'the original folder to receive the Space key' {
        [DesktopProbe]::GetForegroundWindow() -eq $folderHandle
    }
    Send-VisualKeys ' '
    Assert-ExternalFilePreview $folderHandle $Sample $ExpectedViewerPid
}

function Assert-ExternalFilePreview([IntPtr] $OwnerHandle, [string] $Sample, [int] $ExpectedViewerPid = 0) {
    $itemName = [IO.Path]::GetFileName($Sample)
    # Keep the file name readable in the recording and still match the complete path.
    $expectedTitle = [IO.Path]::GetFileName($Sample) + ' - ' + $Sample
    $title = [Windows.Automation.PropertyCondition]::new([Windows.Automation.AutomationElement]::NameProperty, $expectedTitle)
    $dialog = Wait-VisualCondition "the external preview for $ItemName" {
        $candidate = [Windows.Automation.AutomationElement]::RootElement.FindFirst([Windows.Automation.TreeScope]::Children, $title)
        if ($candidate -and (!$ExpectedViewerPid -or $candidate.Current.ProcessId -eq $ExpectedViewerPid)) { $candidate }
    }
    try {
        $viewerHandle = [IntPtr]$dialog.Current.NativeWindowHandle
        $viewerProcessId = $dialog.Current.ProcessId
        $contents = [IO.File]::ReadAllText($Sample)
        $null = Wait-VisualCondition "the viewer to display the contents of $ItemName" {
            Find-VisualElement $dialog -Name $contents
        }
        if ($viewerProcessId -eq $script:AppProcess.Id) { throw 'Expected a separate viewer process.' }
        Write-Host "Preview $ItemName in $([DesktopProbe]::DescribeWindow($viewerHandle)), foreground=$([DesktopProbe]::DescribeWindow([DesktopProbe]::GetForegroundWindow()))"
        # Keep the verified contents on screen long enough to read in the video.
        Start-Sleep -Seconds 1
        Assert-PreviewOwnerVisible $OwnerHandle "While previewing $ItemName"
        Save-VisualFrame "Viewer displaying $ItemName"
    } finally { $dialog.GetCurrentPattern([Windows.Automation.WindowPattern]::Pattern).Close() }

    $null = Wait-VisualCondition 'the external preview to close and release foreground input' {
        $foreground = [DesktopProbe]::GetForegroundWindow()
        ![DesktopProbe]::IsWindowVisible($viewerHandle) -and
            ($foreground -eq [IntPtr]::Zero -or [DesktopProbe]::Owner($foreground) -ne $viewerProcessId)
    }
    Assert-PreviewOwnerVisible $OwnerHandle "After closing the preview for $ItemName"
}

function Submit-PreviewPicker([string] $Path, [string] $Caption) {
    $picker = Wait-VisualCondition "the file picker for $Caption" {
        $window = Get-VisualForegroundElement
        if ($window -and $window.Current.ClassName -eq '#32770' -and (Find-VisualElement $window -Id '1')) { $window }
    }
    $handles = Get-VisualPickerHandles $picker
    [VisualFolderPicker]::SetFolder($handles.Edit, $Path)
    if ([VisualFolderPicker]::GetFolder($handles.Edit) -cne $Path) { throw "The picker rejected '$Path'." }
    Save-VisualFrame $Caption
    [VisualFolderPicker]::Confirm($handles.Button)
}

function Test-ManagerPreviewWithExecutable([string] $SettingsFile, [string] $Sample) {
    $viewer = New-VisualDocumentViewer 'Visual preview viewer.exe'
    $manager = Open-VisualManager
    Select-ManagerPreviewOption $manager 'PreviewExecutable'
    Submit-PreviewPicker $viewer 'Choose the external viewer executable'
    $null = Wait-VisualCondition 'the manager to select and save the exact external viewer' {
        $selection = ([IO.File]::ReadAllText($SettingsFile) | ConvertFrom-Json).preview
        $label = Find-VisualElement $manager -Id 'PreviewPath'
        $selection.mode -ceq 'Executable' -and $selection.path -eq $viewer -and $label -and $label.Current.Name -eq $viewer
    }
    Save-VisualFrame 'External viewer selected in the folder manager'
    $test = Wait-ManagerControl $manager 'TestPreview'
    $null = Wait-VisualCondition 'the manager to enable Test with a file' { $test.Current.IsEnabled }
    Click-VisualElement $test -HoldMilliseconds 150
    Submit-PreviewPicker $Sample 'Choose a document using Test with a file'
    Assert-ExternalFilePreview ([IntPtr]$manager.Current.NativeWindowHandle) $Sample
}

function Find-PreviewErrorDialog {
    foreach ($window in Get-VisualAppWindows) {
        if ($window.Current.AutomationId -eq 'PreviewErrorDialog' -and !$window.Current.IsOffscreen) { return $window }
        $dialog = Find-VisibleFolderControl $window -Id 'PreviewErrorDialog'
        if ($dialog) { return $dialog }
    }
}

function Show-MissingViewerError($Popup, $View, [string] $FileName) {
    Move-ToPreviewFile $View $FileName
    $null = Wait-VisualCondition 'the folder to receive the Space key' {
        [DesktopProbe]::GetForegroundWindow() -eq [IntPtr]$Popup.Current.NativeWindowHandle
    }
    Send-VisualKeys ' '
    Wait-VisualCondition "the missing viewer error for $FileName" { Find-PreviewErrorDialog }
}

function Test-PreviewErrorOnFolderSwitch([string] $SettingsFile, [string] $FirstFolder, [string] $NextFolder) {
    $viewer = ([IO.File]::ReadAllText($SettingsFile) | ConvertFrom-Json).preview.path
    $uninstalled = "$viewer.unavailable"
    $popup = Open-VisualPopup -Folder $FirstFolder
    $firstView = Set-FolderTestView $popup 'ItemsGrid'
    $viewerName = [IO.Path]::GetFileNameWithoutExtension($viewer)
    $null = Wait-VisualCondition 'the previous viewer to exit before moving its executable' {
        -not (Get-Process -Name $viewerName -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $viewer })
    }
    [IO.File]::Move($viewer, $uninstalled)
    try {
        $null = Show-MissingViewerError $popup $firstView 'Weekly report.txt'
        Save-VisualFrame 'Preview error before switching to another pinned folder'

        # A second launch redirects to the resident window while its error dialog is open.
        Start-Process -FilePath $AppPath -ArgumentList ('--folder "{0}"' -f $NextFolder)
        $null = Wait-FolderControl $popup -Name 'Meeting notes.txt'
        $null = Wait-VisualCondition 'the old preview error to leave the reused folder window' {
            -not (Find-PreviewErrorDialog)
        }
        Save-VisualFrame 'Second folder visible without the first folder error'

        $nextView = Set-FolderTestView $popup 'ItemsList'
        $dialog = Show-MissingViewerError $popup $nextView 'Meeting notes.txt'
        Click-VisualElement (Wait-FolderControl $dialog -Name 'OK')
        $null = Wait-VisualCondition 'the user to dismiss the second folder error' { -not (Find-PreviewErrorDialog) }
    } finally { [IO.File]::Move($uninstalled, $viewer) }

    Click-ExposedPreviewControl $popup 'SearchBox'
    Test-FilePreview $popup $nextView 'Meeting notes.txt' (Join-Path $NextFolder 'Meeting notes.txt')
}

function Test-ArrowAfterPointerPreview {
    $folder = Open-KeyboardTestFolder 'Pointer preview' 'Grid'
    Move-ToFolderItem $folder.View '{RIGHT}' 'Alpha.txt'
    Send-VisualKeys '^ '
    Wait-FolderSelection $folder.View 'Alpha.txt' $false

    # Space over the title has no preview target. The keyboard still owns Alpha.
    $title = (Wait-FolderControl $folder.Popup -Id 'TitleText').Current.BoundingRectangle
    if (![DesktopProbe]::SetCursorPos(($title.Left + $title.Width / 2), ($title.Top + $title.Height / 2))) {
        throw 'Could not move the pointer over the folder title.'
    }
    Send-VisualKeys ' '
    Move-ToFolderItem $folder.View '{RIGHT}' 'Bravo.txt'
    Wait-FolderSelection $folder.View 'Alpha.txt' $false
    Save-VisualFrame 'The next arrow advances from the focused file even after pointer movement and Space'

    Move-ToPreviewFile $folder.View 'Alpha.txt'
    Move-ToFolderAction $folder.Popup 'SortButton'
    Send-VisualKeys ' '
    $null = Wait-VisualMenuItem 'SortByName' 'Name'
    Save-VisualFrame 'Space opens the focused sort menu while the pointer is over a file'
    Send-VisualKeys '{ESC}'
    $null = Wait-VisualCondition 'Esc to return focus to Sort without closing the folder' {
        (Find-VisibleFolderControl $folder.Popup -Id 'SortButton').Current.HasKeyboardFocus
    }
    Wait-FolderSelection $folder.View 'Bravo.txt'
}

function Test-PreviewExecutable([string] $SettingsFile) {
    Initialize-ShellGesture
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
    $previousLog = [Environment]::GetEnvironmentVariable('FOLDERDOCK_POPUP_LOG', 'Process')
    $previewLog = Join-Path $OutputPath 'preview-executable.log'
    $popup = $null
    try {
        [Environment]::SetEnvironmentVariable('FOLDERDOCK_POPUP_LOG', $previewLog, 'Process')
        Test-ManagerPreviewWithExecutable $SettingsFile $sample
        Test-ArrowAfterPointerPreview

        # Exercise hover with the default keyboard focus, without clicking the file.
        $popup = Open-VisualPopup -Folder $folder
        $grid = Wait-FolderControl $popup -Id 'ItemsGrid'
        Test-FilePreview $popup $grid $fileName $sample

        # Keep the pointer over Weekly report while selecting Meeting notes with the keyboard.
        Send-VisualKeys '{RIGHT}{RIGHT}'
        Wait-FolderSelection $grid 'Meeting notes.txt'
        Test-FilePreview $popup $grid 'Meeting notes.txt' $notes -FromKeyboard

        # Continue in the same popup so reopening it cannot hide a focus regression.
        Click-ExposedPreviewControl $popup 'ViewToggle'
        $list = Wait-FolderControl $popup -Id 'ItemsList'
        Test-FilePreview $popup $list 'Meeting notes.txt' $notes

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
        # Leave the editor first so the click must cause an observable focus transition.
        Move-ToHeaderControl $popup '{UP}' 'PinToggle'
        Click-ExposedPreviewControl $popup 'SearchBox'
        Test-FilePreview $popup $list $relativePath $archivedReport
        if ($search.GetCurrentPattern([Windows.Automation.ValuePattern]::Pattern).Current.Value -cne 'Weekly report') {
            throw 'Previewing the search result changed the query.'
        }
        $null = Wait-FolderControl $list -Name $relativePath
        Save-VisualFrame 'The original search results remain visible after preview closes'
        Test-PreviewErrorOnFolderSwitch $SettingsFile $archive $folder
    } catch {
        if (Test-Path -LiteralPath $previewLog) {
            try {
                Write-Host 'Recent FolderDock popup events:'
                Get-Content -LiteralPath $previewLog -Tail 100 | ForEach-Object { Write-Host $_ }
            } catch { Write-Warning "Could not read the popup log: $($_.Exception.Message)" }
        } else { Write-Warning 'The FolderDock child process did not write a popup log.' }
        if ($popup) {
            try { Write-PreviewPopupState (Get-PopupElement) } catch { Write-Warning "Could not inspect popup: $($_.Exception.Message)" }
            try { Save-VisualFrame 'Preview scenario failure before cleanup' } catch { Write-Warning "Could not capture popup: $($_.Exception.Message)" }
        }
        throw
    } finally {
        try { Stop-VisualApp } finally {
            [Environment]::SetEnvironmentVariable('FOLDERDOCK_POPUP_LOG', $previousLog, 'Process')
            [IO.File]::WriteAllBytes($SettingsFile, $savedSettings)
        }
    }
}
