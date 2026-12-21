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
        $idle = Get-ItemAppearance $tile
        Send-VisualKeys '{RIGHT}'
        Wait-FolderSelection $window.View 'Bravo.txt'
        Assert-ItemAppearance $tile $idle
        Save-VisualFrame "Keyboard selection in the $Theme theme"
        Start-Sleep -Milliseconds 650
    } finally {
        $key.Dispose()
        Restore-RegistryValue $saved
        Send-AppThemeChange
    }
}

function Assert-LocalizedHeader($Popup, [xml] $Resources, [string] $Language) {
    $expectedLabels = @{
        EmptyText = 'Folder_Empty'
        SearchBox = 'Search_Placeholder'
        PinToggle = 'Tooltip_PinPopup'
        ViewToggle = 'Tooltip_ViewToggle'
        SortButton = 'Tooltip_SortBy'
        OpenExplorerButton = 'Tooltip_OpenInExplorer'
        CloseButton = 'Tooltip_ClosePopup'
    }
    foreach ($label in $expectedLabels.GetEnumerator()) {
        $expected = $Resources.SelectSingleNode("//data[@name='$($label.Value)']/value").InnerText
        $null = Wait-VisualCondition "$($label.Key) in $Language" {
            $control = Find-VisibleFolderControl $Popup -Id $label.Key
            if ($control -and $control.Current.Name -ceq $expected) { return $true }
            if ($control) { throw "Expected '$expected', found '$($control.Current.Name)'." }
        }
    }
}

function Assert-HeaderDirection($Popup, [bool] $Mirrored) {
    $pin = Wait-FolderControl $Popup -Id 'PinToggle'
    $close = Wait-FolderControl $Popup -Id 'CloseButton'
    if (($pin.Current.BoundingRectangle.Left -gt $close.Current.BoundingRectangle.Left) -ne $Mirrored) {
        throw 'Unexpected order of the Pin and Close buttons.'
    }
    if (!$Mirrored) { return }

    $null = Wait-VisualCondition 'the localized folder to receive keyboard input' {
        [DesktopProbe]::Owner([DesktopProbe]::GetForegroundWindow()) -eq $script:AppProcess.Id
    }
    Move-ToFolderAction $Popup 'PinToggle'
    Move-ToHeaderControl $Popup '{LEFT}' 'ViewToggle'
    Move-ToHeaderControl $Popup '{RIGHT}' 'PinToggle'
    Move-ToHeaderControl $Popup '{RIGHT}' 'SearchBox'
    $search = Wait-FolderControl $Popup -Id 'SearchBox'
    $value = $search.GetCurrentPattern([Windows.Automation.ValuePattern]::Pattern)
    Send-VisualKeys 'abc'
    $null = Wait-VisualCondition 'the Latin query to appear in the search box' {
        if ($value.Current.Value -ceq 'abc') { return $true }
        throw "The query is '$($value.Current.Value)'."
    }
    Move-ToHeaderControl $Popup '{LEFT}' 'SearchBox'
    Send-VisualKeys 'x'
    $null = Wait-VisualCondition 'editing a Latin query inside a mirrored header' {
        if ($value.Current.Value -ceq 'abxc') { return $true }
        throw "The edited query is '$($value.Current.Value)'."
    }
}

function Assert-LocalizedManager([xml] $Resources, [bool] $Mirrored) {
    $manager = Open-VisualManager
    $grid = Wait-FolderControl $manager -Id 'DefaultGridView'
    $list = Wait-FolderControl $manager -Id 'DefaultListView'
    if (($grid.Current.BoundingRectangle.Left -gt $list.Current.BoundingRectangle.Left) -ne $Mirrored) {
        throw 'Unexpected order of default view options.'
    }
    foreach ($id in 'DefaultGridView', 'DefaultListView', 'TestPreview') {
        $expected = $Resources.SelectSingleNode("//data[@name='$id.Content']/value").InnerText
        $button = Wait-FolderControl $manager -Id $id
        if ($button.Current.Name -cne $expected) { throw "Expected '$expected' on $id, got '$($button.Current.Name)'." }
    }
    foreach ($id in 'AddFolderButton', 'CheckUpdatesButton', 'AutoInstallCheck', 'StartAtLoginCheck') {
        $control = Wait-FolderControl $manager -Id $id
        $bounds = $control.Current.BoundingRectangle
        if (!$manager.Current.BoundingRectangle.Contains($bounds)) { throw "$id exceeds the manager bounds." }
    }
    Save-VisualFrame 'Localized settings and folder controls'
}

function Test-FolderLanguage([string] $Language, [string] $ResourceFolder, [bool] $Mirrored) {
    Assert-DisposableDesktop
    $original = Get-WinUserLanguageList
    $preferred = New-WinUserLanguageList $Language
    if ($Mirrored) {
        # The test sends Ctrl+F and edits a Latin file name. Change the UI language
        # while keeping the US keyboard layout for both the test and the app.
        $languageId = [Globalization.CultureInfo]::GetCultureInfo($Language).LCID
        $preferred[0].InputMethodTips.Clear()
        $preferred[0].InputMethodTips.Add(('{0:X4}:00000409' -f $languageId))
    }
    foreach ($entry in $original) {
        if ($entry.LanguageTag -ne $Language) { $preferred.Add($entry) }
    }
    try {
        Set-WinUserLanguageList -LanguageList $preferred -Force -ErrorAction Stop
        $folder = [IO.Directory]::CreateDirectory((Join-Path $script:WorkPath "$Language empty folder")).FullName
        $popup = Open-VisualPopup -Folder $folder
        $directory = Join-Path $PSScriptRoot "../../Strings/language-$ResourceFolder"
        $resources = [xml][IO.File]::ReadAllText("$directory/Resources.resw")
        Assert-LocalizedHeader $popup $resources $Language
        if ($env:FOLDERDOCK_PR_NUMBER) {
            $labels = [xml][IO.File]::ReadAllText("$directory/PullRequest.resw")
            $template = $labels.SelectSingleNode('//data[@name="Build_TestPullRequest"]/value').InnerText
            $label = Wait-FolderControl $popup -Id 'TestBuildLabel'
            if ($label.Current.Name -cne ($template -f $env:FOLDERDOCK_PR_NUMBER)) {
                throw "Incorrect $Language PR label: $($label.Current.Name)"
            }
        }
        Save-VisualFrame "$Language header controls and empty folder"
        Start-Sleep -Milliseconds 650
        Assert-HeaderDirection $popup $Mirrored
        Assert-LocalizedManager $resources $Mirrored
    } finally {
        Set-WinUserLanguageList -LanguageList $original -Force -ErrorAction Stop
    }
}

function Initialize-ContrastInterop {
    if ('FolderDockVisual.ContrastScheme' -as [type]) { return }
    Add-Type -Namespace FolderDockVisual -Name ContrastScheme -MemberDefinition @'
    [StructLayout(LayoutKind.Sequential)]
    public struct Settings { public uint Size, Flags; public IntPtr Scheme; }

    [DllImport("user32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
    private static extern bool SystemParametersInfo(uint action, uint size, ref Settings data, uint options);
    [DllImport("kernel32.dll")] public static extern IntPtr LocalFree(IntPtr buffer);
    [DllImport("user32.dll")] public static extern int GetSysColor(int index);

    public static Settings Read() {
        var data = new Settings { Size = (uint)Marshal.SizeOf(typeof(Settings)) };
        if (!SystemParametersInfo(0x0042, data.Size, ref data, 0))
            throw new System.ComponentModel.Win32Exception(Marshal.GetLastWin32Error());
        return data;
    }

    public static void Apply(Settings data, bool enable) {
        if (enable) data.Flags |= 1; // HCF_HIGHCONTRASTON; preserve the user's default scheme.
        if (!SystemParametersInfo(0x0043, data.Size, ref data, 2)) // Notify the session, without persisting the change.
            throw new System.ComponentModel.Win32Exception(Marshal.GetLastWin32Error());
    }
'@
}

function Get-RelativeLuminance([Drawing.Color] $Color) {
    $linear = foreach ($byte in $Color.R, $Color.G, $Color.B) {
        $v = $byte / 255.0
        if ($v -le 0.04045) { $v / 12.92 } else { [Math]::Pow(($v + 0.055) / 1.055, 2.4) }
    }
    return 0.2126 * $linear[0] + 0.7152 * $linear[1] + 0.0722 * $linear[2]
}

function Get-ContrastRatio([double] $First, [double] $Second) {
    return ([Math]::Max($First, $Second) + 0.05) / ([Math]::Min($First, $Second) + 0.05)
}

function Test-VisibleFocusContrast($Item) {
    $current = Get-ItemAppearance $Item
    $stripe = Find-FocusStripe $current
    if ($null -eq $stripe) { return $false }
    $ratio = Get-ContrastRatio (Get-RelativeLuminance $stripe) (Get-RelativeLuminance $current.Body)
    if ($ratio -lt 3) { throw "Contrast ratio $ratio for stripe $stripe against $($current.Body)." }
    return $true
}

function Test-FolderHighContrast {
    Assert-DisposableDesktop
    Initialize-ContrastInterop
    $saved = [FolderDockVisual.ContrastScheme]::Read()
    try {
        [FolderDockVisual.ContrastScheme]::Apply($saved, $true)
        $null = Wait-VisualCondition 'Windows to activate its contrast theme' { [Windows.Forms.SystemInformation]::HighContrast }
        $window = Open-KeyboardTestFolder 'Windows contrast theme' 'Grid'
        Send-VisualKeys '{RIGHT}'
        Wait-FolderSelection $window.View 'Alpha.txt'
        $second = Find-FolderItemContainer $window.View 'Bravo.txt'
        $third = Find-FolderItemContainer $window.View 'Charlie.txt'
        $secondIdle = Get-ItemAppearance $second
        $thirdIdle = Get-ItemAppearance $third
        $palette = foreach ($index in 5, 15) { # COLOR_WINDOW, COLOR_BTNFACE
            [Drawing.ColorTranslator]::FromWin32([FolderDockVisual.ContrastScheme]::GetSysColor($index))
        }
        if (!($palette | Where-Object { (Get-PixelDifference $_ $secondIdle.Body) -le 12 })) {
            throw 'The folder surface does not use a Windows contrast-theme background color.'
        }
        Send-VisualKeys '{RIGHT}'
        Wait-FolderSelection $window.View 'Bravo.txt'
        Assert-ItemAppearance $second $secondIdle
        $null = Wait-VisualCondition 'focus to contrast with the selected tile by at least 3:1' {
            Test-VisibleFocusContrast $second
        }
        Send-VisualKeys '^{RIGHT}'
        $null = Wait-VisualCondition 'Ctrl+Right to focus Charlie and preserve the selection on Bravo' {
            $third.Current.HasKeyboardFocus -and !$third.Current.ItemStatus -and $second.Current.ItemStatus
        }
        Assert-ItemAppearance $second $secondIdle -State Selected
        Assert-ItemAppearance $third $thirdIdle -State Focused
        $null = Wait-VisualCondition 'focus to contrast with the unselected tile by at least 3:1' {
            Test-VisibleFocusContrast $third
        }
        Save-VisualFrame 'Windows contrast theme with separate selection and keyboard focus'
        Start-Sleep -Milliseconds 650
    } finally {
        try { [FolderDockVisual.ContrastScheme]::Apply($saved, $false) }
        finally { [void][FolderDockVisual.ContrastScheme]::LocalFree($saved.Scheme) }
    }
}

function Invoke-SystemAppearanceChecks {
    foreach ($theme in 'light', 'dark') {
        Invoke-VisualScenario "popup-theme-$theme" { Test-FolderTheme $theme }
    }
    $languages = [ordered]@{
        'ru' = 'ru-RU'
        'uk' = 'uk-UA'
        'ar' = 'ar-SA'
        'de' = 'de-DE'
        'es' = 'es-MX'
        'hi' = 'hi-IN'
        'zh-Hans' = 'zh-CN'
        'zh-Hant' = 'zh-TW'
        'pt-BR' = 'pt-BR'
        'pt-PT' = 'pt-PT'
        'sr-Latn' = 'sr-Latn-RS'
        'sr-Cyrl' = 'sr-Cyrl-RS'
    }
    foreach ($language in $languages.GetEnumerator()) {
        $slug = $language.Key.ToLowerInvariant()
        Invoke-VisualScenario "popup-language-$slug" {
            Test-FolderLanguage $language.Value $language.Key ($language.Key -eq 'ar')
        }
    }
    Invoke-VisualScenario 'popup-high-contrast' { Test-FolderHighContrast }
}
