function Assert-DisposableDesktop {
    if ($env:RUNNER_ENVIRONMENT -ne 'github-hosted') {
        Skip-VisualScenario 'Changing the Windows user profile requires a disposable GitHub-hosted desktop.'
    }
}

function Send-AppThemeChange {
    if (!('FolderDockVisual.ThemeNotification' -as [type])) {
        Add-Type -Namespace FolderDockVisual -Name ThemeNotification -MemberDefinition @'
        [DllImport("user32.dll", CharSet = CharSet.Unicode)]
        public static extern IntPtr SendMessageTimeout(IntPtr hwnd, uint message, UIntPtr wParam,
            string setting, uint flags, uint timeout, out UIntPtr result);
'@
    }
    $result = [UIntPtr]::Zero
    # Notify existing processes just as Windows Settings does; the application starts fresh afterwards.
    [void][FolderDockVisual.ThemeNotification]::SendMessageTimeout(
        [IntPtr]0xffff, 0x001a, [UIntPtr]::Zero, 'ImmersiveColorSet', 2, 200, [ref]$result)
}

function Test-TileAppearance($Sample, [bool] $Light) {
    $matching = 0
    for ($y = 0; $y -lt $Sample.Height; $y++) {
        for ($x = 0; $x -lt $Sample.Width; $x++) {
            $brightness = $Sample.GetPixel($x, $y).GetBrightness()
            if (($Light -and $brightness -gt 0.65) -or (!$Light -and $brightness -lt 0.35)) { $matching++ }
        }
    }
    return $matching -gt ($Sample.Width * $Sample.Height * 0.55)
}

function Test-FolderTheme([string] $Theme) {
    Assert-DisposableDesktop
    $light = $Theme -eq 'light'
    $path = 'Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'
    $name = 'AppsUseLightTheme'
    $saved = Save-RegistryValue $path $name
    $key = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey($path, $true)
    if (!$key) { Skip-VisualScenario 'Windows has no per-user app theme settings on this desktop.' }
    try {
        $key.SetValue($name, [int]$light, [Microsoft.Win32.RegistryValueKind]::DWord)
        Send-AppThemeChange
        $window = Open-KeyboardTestFolder "$Theme theme" 'Grid'
        $tile = Find-FolderItemContainer $window.View 'Bravo.txt'
        $rect = $tile.Current.BoundingRectangle
        $bounds = [Drawing.Rectangle]::new([int]$rect.X, [int]$rect.Y, [int]$rect.Width, [int]$rect.Height)
        $null = Wait-VisualCondition "a visible $Theme background on the unselected tile" {
            $sample = Get-IconSample $bounds
            try { Test-TileAppearance $sample $light } finally { $sample.Dispose() }
        }
        Send-VisualKeys '{RIGHT}'
        Wait-FolderSelection $window.View 'Alpha.txt'
        $idle = @(Get-ItemEdgePixels $tile)
        Send-VisualKeys '{RIGHT}'
        Wait-FolderSelection $window.View 'Bravo.txt'
        Assert-ItemEdge $tile $idle
        Save-VisualFrame "Keyboard selection in the $Theme theme"
        Start-Sleep -Milliseconds 650
    } finally {
        $key.Dispose()
        Restore-RegistryValue $saved
        Send-AppThemeChange
    }
}

function Test-FolderLanguage([string] $Language) {
    Assert-DisposableDesktop
    $original = Get-WinUserLanguageList
    $preferred = New-WinUserLanguageList $Language
    foreach ($entry in $original) {
        if ($entry.LanguageTag -ne $Language) { $preferred.Add($entry) }
    }
    try {
        Set-WinUserLanguageList -LanguageList $preferred -Force -ErrorAction Stop
        $folder = [IO.Directory]::CreateDirectory((Join-Path $script:WorkPath "$Language empty folder")).FullName
        $popup = Open-VisualPopup -Folder $folder
        $languageFolder = $Language.Split('-')[0]
        $resources = [xml][IO.File]::ReadAllText((Join-Path $PSScriptRoot "../../Strings/$languageFolder/Resources.resw"))
        foreach ($label in @{ EmptyText = 'Folder_Empty'; SearchBox = 'Search_Placeholder'; PinToggle = 'Tooltip_PinPopup' }.GetEnumerator()) {
            $expected = $resources.SelectSingleNode("//data[@name='$($label.Value)']/value").InnerText
            $null = Wait-VisualCondition "$($label.Key) in $Language" {
                $control = Find-VisibleFolderControl $popup -Id $label.Key
                if ($control -and $control.Current.Name -ceq $expected) { return $true }
                if ($control) { throw "Expected '$expected', found '$($control.Current.Name)'." }
            }
        }
        Save-VisualFrame "$Language search, pin control and empty folder"
        Start-Sleep -Milliseconds 650
    } finally {
        Set-WinUserLanguageList -LanguageList $original -Force -ErrorAction Stop
    }
}

function Invoke-SystemAppearanceChecks {
    foreach ($theme in 'light', 'dark') {
        Invoke-VisualScenario "popup-theme-$theme" { Test-FolderTheme $theme }
    }
    foreach ($language in 'ru-RU', 'uk-UA') {
        Invoke-VisualScenario "popup-language-$($language.Split('-')[0])" { Test-FolderLanguage $language }
    }
}
