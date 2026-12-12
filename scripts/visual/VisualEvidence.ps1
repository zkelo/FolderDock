function Save-VisualFrame([string] $Caption) {
    $bounds = [Windows.Forms.SystemInformation]::VirtualScreen
    $bitmap = [Drawing.Bitmap]::new($bounds.Width, $bounds.Height)
    try {
        $graphics = [Drawing.Graphics]::FromImage($bitmap)
        try {
            $graphics.CopyFromScreen($bounds.Location, [Drawing.Point]::Empty, $bounds.Size)
        } finally { $graphics.Dispose() }
        if (!$SkipScreenshotReport) {
            $number = $script:Scenario.Frames.Count + 1
            $file = '{0}-{1:00}.png' -f $script:Scenario.Name, $number
            $bitmap.Save((Join-Path $OutputPath $file), [Drawing.Imaging.ImageFormat]::Png)
            $script:Scenario.Frames.Add([pscustomobject]@{ File = $file; Caption = $Caption })
        }
        if ($script:AppProcess -and !$script:AppProcess.HasExited -and
            [DesktopProbe]::VisibleAppWindow($script:AppProcess.Id) -ne [IntPtr]::Zero) {
            $hasPixels = $false
            $stride = [Math]::Max(1, [int]($bitmap.Width / 100))
            for ($y = 0; $y -lt $bitmap.Height -and !$hasPixels; $y += $stride) {
                for ($x = 0; $x -lt $bitmap.Width; $x += $stride) {
                    if (($bitmap.GetPixel($x, $y).ToArgb() -band 0xffffff) -ne 0) { $hasPixels = $true; break }
                }
            }
            if (!$hasPixels) { throw 'Desktop capture is black while FolderDock has a visible window.' }
        }
    } finally { $bitmap.Dispose() }
}

function Write-VisualFailureContext {
    try {
        $window = Get-VisualForegroundElement
        if (!$window) { return }
        Write-Host "Foreground window: $($window.Current.ClassName), $($window.Current.Name)"
        $elements = $window.FindAll([Windows.Automation.TreeScope]::Descendants, [Windows.Automation.Condition]::TrueCondition)
        $visible = 0
        foreach ($element in $elements) {
            $current = $element.Current
            if ($current.IsOffscreen -or (!$current.AutomationId -and !$current.Name)) { continue }
            $name = ($current.Name -replace '[\r\n]+', ' ')
            if ($name.Length -gt 100) { $name = $name.Substring(0, 100) }
            Write-Host "  UI $($current.ControlType.ProgrammaticName) id='$($current.AutomationId)' name='$name'"
            if (++$visible -ge 60) { break }
        }
    } catch { Write-Verbose "Window inspection unavailable: $($_.Exception.Message)" }
}

function Skip-VisualScenario([string] $Reason) {
    throw [OperationCanceledException]::new($Reason)
}

function Invoke-VisualScenario([ValidatePattern('^[a-z0-9-]+$')] [string] $Name, [scriptblock] $Action, [switch] $SetupFailure) {
    $script:Scenario = [pscustomobject]@{
        Name = $Name
        Status = 'Running'
        Video = $null
        Detail = ''
        Frames = [Collections.Generic.List[object]]::new()
    }
    $script:Results.Add($script:Scenario)
    Save-VisualScenarioCheckpoint
    Write-Host "$Name - Running"
    $recording = $null
    try {
        if ($SetupFailure) { & $Action }
        Save-VisualFrame 'Before'
        if (Get-Command Start-VisualRecording -CommandType Function -ErrorAction Ignore) {
            $recording = Start-VisualRecording -OutputPath (Join-Path $OutputPath "$Name.mp4")
        }
        & $Action | Out-Null
        Save-VisualFrame 'After'
        $script:Scenario.Status = 'Passed'
    } catch {
        $script:Scenario.Status = 'Failed'
        if ($_.Exception -is [OperationCanceledException]) { $script:Scenario.Status = 'Skipped' }
        $script:Scenario.Detail = @(
            $_.Exception.ToString()
            $_.InvocationInfo.PositionMessage
            $_.ScriptStackTrace
        ) -join [Environment]::NewLine
        Write-Host "$Name - $($script:Scenario.Status): $($script:Scenario.Detail)"
        Save-VisualScenarioCheckpoint
        if ($script:Scenario.Status -eq 'Failed' -and !$SetupFailure) { Write-VisualFailureContext }
        try { Save-VisualFrame $script:Scenario.Status }
        catch { $script:Scenario.Detail += " (Desktop capture failed: $($_.Exception.Message))" }
    } finally {
        if ($recording) {
            try { $script:Scenario.Video = Stop-VisualRecording $recording }
            catch { Write-Warning "Could not finalize recording for $Name. $($_.Exception.Message)" }
        }
        Save-VisualScenarioCheckpoint
        Write-Host "$Name - $($script:Scenario.Status) $($script:Scenario.Detail)"
    }
}

function Save-VisualScenarioCheckpoint {
    $checkpoint = Join-Path $OutputPath 'scenarios.checkpoint.json'
    $temporary = $checkpoint + '.' + [guid]::NewGuid().ToString('N')
    try {
        $json = ConvertTo-Json -InputObject $script:Results.ToArray() -Depth 5
        [IO.File]::WriteAllText($temporary, $json)
        if ([IO.File]::Exists($checkpoint)) {
            [IO.File]::Replace($temporary, $checkpoint, [System.Management.Automation.Language.NullString]::Value)
        } else {
            [IO.File]::Move($temporary, $checkpoint)
        }
    } finally { [IO.File]::Delete($temporary) }
}

function Write-VisualReport {
    Copy-Item -LiteralPath (Join-Path $OutputPath 'scenarios.checkpoint.json') -Destination (Join-Path $OutputPath 'scenarios.json') -Force
    ConvertTo-Json -InputObject @($script:Topology) | Set-Content -LiteralPath (Join-Path $OutputPath 'displays.json') -Encoding UTF8
    if ($SkipScreenshotReport) { return }
    $path = Join-Path $OutputPath 'report.html'
    $writer = [IO.StreamWriter]::new($path, $false, [Text.UTF8Encoding]::new($false))
    try {
        $writer.WriteLine('<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Windows desktop UI tests | FolderDock</title>')
        $writer.WriteLine('<style>body{font:16px system-ui,sans-serif;margin:2em auto;max-width:94em;padding:0 1em}figure{display:inline-block;vertical-align:top;width:min(100%,36em);margin:.5em}img{max-width:100%;height:auto}figcaption{margin:.3em 0}summary{cursor:pointer}section{border-top:1px solid #aaa;padding-bottom:1em}pre{white-space:pre-wrap}</style>')
        $writer.WriteLine('<h1>Windows desktop UI tests</h1>')
        $writer.WriteLine('<p>' + [Net.WebUtility]::HtmlEncode(($script:Topology -join ' / ')) + '</p>')
        foreach ($result in $script:Results) {
            $writer.WriteLine('<section><h2>' + [Net.WebUtility]::HtmlEncode($result.Name + ' - ' + $result.Status) + '</h2>')
            if ($result.Detail) { $writer.WriteLine('<pre>' + [Net.WebUtility]::HtmlEncode($result.Detail) + '</pre>') }
            $writer.WriteLine('<details open><summary>Desktop screenshots</summary>')
            foreach ($frame in $result.Frames) {
                $data = [Convert]::ToBase64String([IO.File]::ReadAllBytes((Join-Path $OutputPath $frame.File)))
                $caption = [Net.WebUtility]::HtmlEncode($frame.Caption)
                $writer.WriteLine('<figure><figcaption>' + $caption + '</figcaption><img alt="' + $caption + '" src="data:image/png;base64,' + $data + '"></figure>')
            }
            $writer.WriteLine('</details></section>')
        }
        $writer.WriteLine('</html>')
    } finally { $writer.Dispose() }
}
