function New-VisualCloudRoot([string] $Name) {
    if (!('FolderDock.Testing.WindowsCfFixture' -as [type])) {
        $source = Join-Path $PSScriptRoot 'fixtures/WindowsCfFixture.cs.template'
        Add-Type -TypeDefinition ([IO.File]::ReadAllText($source))
    }
    [FolderDock.Testing.WindowsCfFixture]::Create($script:WorkPath, $Name)
}

function Get-StatusBadge($View, [string] $Name) {
    $item = Find-VisualElement $View -Name $Name
    while ($item -and ![Windows.Automation.Automation]::Compare($item, $View)) {
        if ($item.Current.ControlType -in @([Windows.Automation.ControlType]::ListItem,
            [Windows.Automation.ControlType]::DataItem)) {
            return Find-VisualElement $item -Id 'SyncStatusBadge'
        }
        $item = [Windows.Automation.TreeWalker]::RawViewWalker.GetParent($item)
    }
}

function Get-FileStatusLabels([string] $State) {
    foreach ($file in Get-ChildItem (Join-Path $PSScriptRoot '../../Strings') -Recurse -Filter Resources.resw) {
        $resources = [xml][IO.File]::ReadAllText($file.FullName)
        $resources.SelectSingleNode("//data[@name='FileStatus_$State']/value").InnerText
    }
}

function Test-YandexStatusView([string] $Layout) {
    $cloud = New-VisualCloudRoot 'Yandex Disk'
    try {
        # Windows supplies the real metadata. The test provider has no Yandex account or server.
        $null = $cloud.CreateOnlineOnly('Online report.txt', $false)
        $null = $cloud.CreateOnlineOnly('Online folder', $true)
        $null = $cloud.CreateLocal('Local notes.txt', $false, $false)
        $null = $cloud.CreateLocal('Pinned file.txt', $false, $true)
        $null = $cloud.CreateLocal('Pinned folder', $true, $true)
        $expected = [ordered]@{
            'Online report.txt' = 'OnlineOnly'
            'Online folder' = 'OnlineOnly'
            'Local notes.txt' = 'AvailableLocally'
            'Pinned file.txt' = 'AlwaysAvailable'
            'Pinned folder' = 'AlwaysAvailable'
        }
        $popup = Open-VisualPopup -Folder $cloud.RootPath
        $view = Set-FolderTestView $popup "Items$Layout"
        foreach ($name in $expected.Keys) {
            $labels = @(Get-FileStatusLabels $expected[$name])
            $null = Wait-VisualCondition "$name to show $($expected[$name]) in $Layout view" {
                $badge = Get-StatusBadge $view $name
                $badge -and $badge.Current.Name -in $labels
            }
        }
        Save-VisualFrame "Online, local and pinned entries from the Windows test provider in $Layout view"
    } finally { try { Stop-VisualApp } finally { $cloud.Dispose() } }
}

function Assert-NoFileStatuses([string] $Folder, [string] $Entry) {
    $popup = Open-VisualPopup -Folder $Folder
    foreach ($layout in 'Grid', 'List') {
        $view = Set-FolderTestView $popup "Items$layout"
        $null = Wait-FolderControl $view -Name $Entry
        # Observe beyond a normal four-second status refresh, including asynchronous reads.
        $timer = [Diagnostics.Stopwatch]::StartNew()
        $result = Wait-VisualCondition "$layout view to remain free of unrelated status badges" {
            $badge = Find-VisualElement $view -Id 'SyncStatusBadge'
            if ($badge) { return "Unexpected badge: $($badge.Current.Name)" }
            if ($timer.Elapsed.TotalSeconds -ge 5) { return 'Clear' }
        }
        if ($result -ne 'Clear') { throw $result }
        Save-VisualFrame "$Entry has no sync badge in $layout view"
    }
}

function Invoke-FileStatusChecks {
    foreach ($layout in 'Grid', 'List') {
        Invoke-VisualScenario "yandex-status-$($layout.ToLowerInvariant())" { Test-YandexStatusView $layout }
    }
    Invoke-VisualScenario 'unrelated-folders-no-status' {
        $ordinary = [IO.Directory]::CreateDirectory((Join-Path $script:WorkPath 'Yandex Disk')).FullName
        [IO.File]::WriteAllText((Join-Path $ordinary 'Ordinary file.txt'), 'Folder outside any sync root.')
        Assert-NoFileStatuses $ordinary 'Ordinary file.txt'

        $other = New-VisualCloudRoot 'FolderDock test provider'
        try {
            $null = $other.CreateOnlineOnly('Other provider file.txt', $false)
            Assert-NoFileStatuses $other.RootPath 'Other provider file.txt'
        } finally { try { Stop-VisualApp } finally { $other.Dispose() } }
    }
}
