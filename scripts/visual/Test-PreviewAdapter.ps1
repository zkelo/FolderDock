function Move-ToPreviewFile($Popup, [string] $FileName) {
    $item = Wait-FolderControl $Popup -Name $FileName
    $rect = $item.Current.BoundingRectangle
    if (![DesktopProbe]::SetCursorPos(($rect.Left + $rect.Width / 2), ($rect.Top + $rect.Height / 2))) {
        throw 'Could not move the pointer over the preview sample.'
    }
}

function Test-PreviewAdapter([string] $SettingsFile) {
    $folder = [IO.Directory]::CreateDirectory((Join-Path $script:WorkPath 'Preview samples')).FullName
    $fileName = 'Weekly report.txt'
    $sample = Join-Path $folder $fileName
    $contents = 'This weekly report is displayed by the external preview adapter.'
    [IO.File]::WriteAllText($sample, $contents)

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
    $dialog = $null
    try {
        $settings = @{ autoCheckUpdates = $false; preview = @{ mode = 'Manifest'; path = $manifestPath; name = $name } }
        [IO.File]::WriteAllText($SettingsFile, ($settings | ConvertTo-Json))

        # Exercise hover with the default keyboard focus, without clicking the file.
        $popup = Open-VisualPopup -Folder $folder
        Move-ToPreviewFile $popup $fileName
        Save-VisualFrame 'Pointer over the report before pressing Space'
        Send-VisualKeys ' '
        $title = [Windows.Automation.PropertyCondition]::new([Windows.Automation.AutomationElement]::NameProperty, $sample)
        $dialog = Wait-VisualCondition 'an external preview window titled with the full file path' {
            [Windows.Automation.AutomationElement]::RootElement.FindFirst([Windows.Automation.TreeScope]::Children, $title)
        }
        $null = Wait-VisualCondition 'the external viewer to display the sample contents' {
            Find-VisualElement $dialog -Name $contents
        }
        if ($dialog.Current.ProcessId -eq $script:AppProcess.Id) { throw 'Expected a separate viewer process.' }
        Save-VisualFrame 'External adapter displaying the hovered file'
        $dialog.GetCurrentPattern([Windows.Automation.WindowPattern]::Pattern).Close()
        $dialog = $null

        $popup = Open-VisualPopup -Folder $folder
        Move-ToPreviewFile $popup $fileName
        Send-VisualKeys '^f'
        Send-VisualKeys 'Weekly report'
        $null = Wait-VisualCondition 'the search box to retain the space in the query' {
            $box = Find-VisualElement $popup -Id 'SearchBox'
            $box.GetCurrentPattern([Windows.Automation.ValuePattern]::Pattern).Current.Value -ceq 'Weekly report'
        }
        Save-VisualFrame 'A space is preserved when typing a search query'
    } finally {
        try {
            if ($dialog) { $dialog.GetCurrentPattern([Windows.Automation.WindowPattern]::Pattern).Close() }
            Stop-VisualApp
        } finally { [IO.File]::WriteAllBytes($SettingsFile, $savedSettings) }
    }
}
