function New-VisualCloudRoot([string] $Name) {
    if (!('FolderDock.Testing.WindowsCfFixture' -as [type])) {
        $source = Join-Path $PSScriptRoot 'fixtures/WindowsCfFixture.cs.template'
        Add-Type -TypeDefinition ([IO.File]::ReadAllText($source))
    }
    [FolderDock.Testing.WindowsCfFixture]::Create($script:WorkPath, $Name)
}

function Get-StatusRow($View, [string] $Name) {
    # Keep off-screen matches: their row can scroll itself into view.
    $byName = [Windows.Automation.PropertyCondition]::new([Windows.Automation.AutomationElement]::NameProperty, $Name)
    $byText = [Windows.Automation.PropertyCondition]::new([Windows.Automation.AutomationElement]::ControlTypeProperty,
        [Windows.Automation.ControlType]::Text)
    $label = $View.FindFirst([Windows.Automation.TreeScope]::Descendants, [Windows.Automation.AndCondition]::new($byName, $byText))
    $item = $label
    while ($item -and ![Windows.Automation.Automation]::Compare($item, $View)) {
        if ($item.Current.ControlType -in @([Windows.Automation.ControlType]::ListItem,
            [Windows.Automation.ControlType]::DataItem)) {
            return [pscustomobject]@{ Row = $item; Label = $label }
        }
        $item = [Windows.Automation.TreeWalker]::RawViewWalker.GetParent($item)
    }
}

function Test-StatusElementVisible($View, $Element) {
    if (!$Element -or $Element.Current.IsOffscreen) { return $false }
    $bounds = $Element.Current.BoundingRectangle
    return !$bounds.IsEmpty -and $View.Current.BoundingRectangle.Contains($bounds)
}

function Show-StatusRow($View, [string] $Name) {
    $entry = Wait-VisualCondition "the row for $Name" { Get-StatusRow $View $Name }
    if (!(Test-StatusElementVisible $View $entry.Row) -or !(Test-StatusElementVisible $View $entry.Label)) {
        $scroll = $entry.Row.GetCurrentPattern([Windows.Automation.ScrollItemPattern]::Pattern)
        $scroll.ScrollIntoView()
    }
}

function Get-StatusBadge($View, [string] $Name) {
    $entry = Get-StatusRow $View $Name
    if ($entry) { return Find-VisualElement $entry.Row -Id 'SyncStatusBadge' }
}

function Get-FileStatusLabels([string] $State) {
    foreach ($file in Get-ChildItem (Join-Path $PSScriptRoot '../../Strings') -Recurse -Filter Resources.resw) {
        $resources = [xml][IO.File]::ReadAllText($file.FullName)
        $resources.SelectSingleNode("//data[@name='FileStatus_$State']/value").InnerText
    }
}

function Assert-FileStatusRows($View, $Expected) {
    try {
        foreach ($name in $Expected.Keys) {
            Show-StatusRow $View $name
            $labels = @(Get-FileStatusLabels $Expected[$name])
            $null = Wait-VisualCondition "$name to show $($Expected[$name])" {
                $badge = Get-StatusBadge $View $name
                (Test-StatusElementVisible $View $badge) -and $badge.Current.Name -in $labels
            }
        }
    } catch {
        foreach ($name in $Expected.Keys) {
            try {
                $badge = Get-StatusBadge $View $name
                $actual = if ($badge) { $badge.Current.Name } else { '(no visible badge)' }
                Write-Host "$name - expected $($Expected[$name]), actual $actual"
            } catch { Write-Host "$name - could not inspect the row: $($_.Exception.Message)" }
        }
        throw
    }
}

function Show-FileAvailabilityExamples($View) {
    # Filtering also expands the popup for search results, so the three file names fit in one frame.
    Send-VisualKeys '^f'
    Send-VisualKeys '.txt'
    $examples = [ordered]@{
        'Online report.txt' = 'OnlineOnly'
        'Local notes.txt' = 'AvailableLocally'
        'Pinned file.txt' = 'AlwaysAvailable'
    }
    $null = Wait-VisualCondition 'the file filter to remove folders' { !(Get-StatusRow $View 'Online folder') }
    Assert-FileStatusRows $View $examples
    $null = Wait-VisualCondition 'all three file names and status badges to be visible together' {
        foreach ($name in $examples.Keys) {
            $entry = Get-StatusRow $View $name
            if (!$entry -or !(Test-StatusElementVisible $View $entry.Label) -or
                !(Test-StatusElementVisible $View (Find-VisualElement $entry.Row -Id 'SyncStatusBadge'))) { return $false }
        }
        return $true
    }
    Save-VisualFrame 'Cloud-only, locally available and always available files side by side'
}

function Test-YandexStatusSubfolder($Cloud) {
    $workspaceName = 'Team workspace'
    $workspace = $Cloud.CreateLocal($workspaceName, $true, $false)
    $null = $Cloud.CreateOnlineOnly("$workspaceName\Online brief.txt", $false)
    $null = $Cloud.CreateLocal("$workspaceName\Pinned documents", $true, $true)

    $null = $Cloud.CreateLocal("$workspaceName\Archive", $true, $false)
    $null = [IO.Directory]::CreateDirectory((Join-Path $workspace 'Inbox'))
    $null = $Cloud.CreateLocal("$workspaceName\Archive\Weekly report.txt", $false, $true)
    $null = $Cloud.CreateOnlineOnly("$workspaceName\Inbox\Weekly report.txt", $false)

    # Open a shortcut to the child itself. Navigating into it from the sync root would test a different pinned root.
    $popup = Open-VisualPopup -Folder $workspace
    $list = Set-FolderTestView $popup 'ItemsList'
    $title = Wait-FolderControl $popup -Id 'TitleText'
    if ($title.Current.Name -ne $workspaceName) { throw "Expected $workspaceName as the popup root." }
    Assert-FileStatusRows $list ([ordered]@{
        'Online brief.txt' = 'OnlineOnly'
        'Pinned documents' = 'AlwaysAvailable'
    })
    Save-VisualFrame 'File and folder badges in the directly pinned Team workspace subfolder'

    Send-VisualKeys '^f'
    Send-VisualKeys 'Weekly report'
    # Both files have the same name. The relative-path label identifies which row owns each badge.
    Assert-FileStatusRows $list ([ordered]@{
        'Archive\Weekly report.txt' = 'AlwaysAvailable'
        'Inbox\Weekly report.txt' = 'OnlineOnly'
    })
    Save-VisualFrame 'Recursive search distinguishes the pinned and online-only copies of Weekly report'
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
        Assert-FileStatusRows $view $expected
        Save-VisualFrame "Online, local and pinned entries from the Windows test provider in $Layout view"
        Show-FileAvailabilityExamples $view
        if ($Layout -eq 'List') { Test-YandexStatusSubfolder $cloud }
    } catch {
        Write-VisualFailureContext
        try { Save-VisualFrame "Status check failed in $Layout view before fixture cleanup" }
        catch { Write-Warning "Could not capture the status failure: $($_.Exception.Message)" }
        throw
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
