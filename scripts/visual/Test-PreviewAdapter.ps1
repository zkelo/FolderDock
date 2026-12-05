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
        $contents = [IO.File]::ReadAllText($Sample)
        $null = Wait-VisualCondition "the adapter to display the contents of $ItemName" {
            Find-VisualElement $dialog -Name $contents
        }
        if ($dialog.Current.ProcessId -eq $script:AppProcess.Id) { throw 'Expected a separate viewer process.' }
        Assert-PreviewFolderVisible $folderHandle "While previewing $ItemName"
        Save-VisualFrame "External adapter displaying $ItemName"
    } finally { $dialog.GetCurrentPattern([Windows.Automation.WindowPattern]::Pattern).Close() }

    $null = Wait-VisualCondition 'the external preview to close' { ![DesktopProbe]::IsWindowVisible($viewerHandle) }
    Assert-PreviewFolderVisible $folderHandle "After closing the preview for $ItemName"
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

    $manifestPath = Join-Path $script:WorkPath 'preview-adapter.json'
    $name = 'Visual preview'
    $manifest = @{
        version = 1; name = $name; program = (Get-Command powershell.exe -CommandType Application).Source
        arguments = @('-NoProfile', '-WindowStyle', 'Hidden', '-ExecutionPolicy', 'RemoteSigned',
            '-File', (Join-Path $PSScriptRoot 'fixtures/Show-PreviewSample.ps1'), '{file}')
    }
    [IO.File]::WriteAllText($manifestPath, ($manifest | ConvertTo-Json))

    Stop-VisualApp
    $savedSettings = [IO.File]::ReadAllBytes($SettingsFile)
    try {
        $settings = @{ autoCheckUpdates = $false; preview = @{ mode = 'Manifest'; path = $manifestPath; name = $name } }
        [IO.File]::WriteAllText($SettingsFile, ($settings | ConvertTo-Json))

        # Exercise hover with the default keyboard focus, without clicking the file.
        $popup = Open-VisualPopup -Folder $folder
        $grid = Wait-FolderControl $popup -Id 'ItemsGrid'
        Test-HoveredFilePreview $popup $grid $fileName $sample

        # Continue in the same popup so reopening it cannot hide a focus regression.
        Click-VisualElement (Wait-FolderControl $popup -Id 'ViewToggle')
        $list = Wait-FolderControl $popup -Id 'ItemsList'
        Test-HoveredFilePreview $popup $list 'Meeting notes.txt' $notes

        $search = Wait-FolderControl $popup -Id 'SearchBox'
        Click-VisualElement $search
        Move-ToPreviewFile $list $fileName
        Send-VisualKeys '^f'
        Send-VisualKeys 'Weekly report'
        $null = Wait-VisualCondition 'the search box to retain the space in the query' {
            $search.GetCurrentPattern([Windows.Automation.ValuePattern]::Pattern).Current.Value -ceq 'Weekly report'
        }
        Save-VisualFrame 'A space is preserved when typing a search query'
        $relativePath = Join-Path 'Archive' $fileName
        $null = Wait-FolderControl $list -Name $relativePath
        Click-VisualElement $search
        Test-HoveredFilePreview $popup $list $relativePath $archivedReport
        $null = Wait-FolderControl $list -Name $relativePath
        Save-VisualFrame 'The original search results remain visible after preview closes'
    } finally {
        try { Stop-VisualApp } finally { [IO.File]::WriteAllBytes($SettingsFile, $savedSettings) }
    }
}
