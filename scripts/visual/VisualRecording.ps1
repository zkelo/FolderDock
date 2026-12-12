# Draw the monitor outlines in capture coordinates before scaling the recording.
function Get-DesktopVideoFilter {
    $filters = [Collections.Generic.List[string]]::new()
    $screens = [Windows.Forms.Screen]::AllScreens
    if ($screens.Count -gt 1) {
        $desktop = [Windows.Forms.SystemInformation]::VirtualScreen
        foreach ($screen in $screens) {
            $bounds = $screen.Bounds
            $left = $bounds.Left - $desktop.Left
            $top = $bounds.Top - $desktop.Top
            $box = "x=${left}:y=${top}:w=$($bounds.Width):h=$($bounds.Height)"
            $filters.Add("drawbox=${box}:color=black:t=3")
            $filters.Add("drawbox=${box}:color=white:t=1")
        }
    }
    $filters.Add("scale=w=-2:h='max(2,trunc(min(ih,1080)/2)*2)':flags=lanczos")
    $filters.Add('setsar=1')
    return $filters -join ','
}

# Capture and title cards share the same stream parameters for lossless concatenation.
$script:VideoEncoding = (Get-Content -LiteralPath "$PSScriptRoot/hevc.args") -join ' '

# Record the complete virtual desktop on the disposable visual-test machine.
function Start-VisualRecording {
    param([Parameter(Mandatory)][string]$OutputPath)

    $encoder = Get-Command ffmpeg.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if (!$encoder) { return }

    $destination = [IO.Path]::GetFullPath($OutputPath)
    $staging = Join-Path ([IO.Path]::GetDirectoryName($destination)) ([guid]::NewGuid().ToString() + '.mp4')
    $startInfo = New-Object Diagnostics.ProcessStartInfo
    $startInfo.FileName = $encoder.Source
    $startInfo.Arguments = @(
        '-hide_banner -loglevel error -nostats -abort_on empty_output'
        '-f gdigrab -framerate 10 -draw_mouse 1 -probesize 32 -i desktop'
        ('-an -vf "' + (Get-DesktopVideoFilter) + '"')
        $script:VideoEncoding
        '-t 120 -movflags +faststart'
        ('"' + $staging + '"')
    ) -join ' '
    $startInfo.UseShellExecute = $false
    $startInfo.CreateNoWindow = $true
    $startInfo.RedirectStandardInput = $true

    $encoderProcess = $null
    try {
        $encoderProcess = [Diagnostics.Process]::Start($startInfo)
        $timer = [Diagnostics.Stopwatch]::StartNew()
        while (!$encoderProcess.HasExited -and ![IO.File]::Exists($staging) -and $timer.ElapsedMilliseconds -lt 2500) {
            Start-Sleep -Milliseconds 50
        }
        return [pscustomobject]@{ Process = $encoderProcess; Staging = $staging; Destination = $destination }
    }
    catch {
        Write-Warning "Could not start the desktop recording. $($_.Exception.Message)"
        if ($encoderProcess) {
            try {
                if (!$encoderProcess.HasExited) { $encoderProcess.Kill() }
            } finally { $encoderProcess.Dispose() }
        }
        if (Test-Path -LiteralPath $staging) { Remove-Item -LiteralPath $staging -ErrorAction SilentlyContinue }
    }
}

function Stop-VisualRecording {
    param($Recording)
    if (!$Recording) { return }

    $encoderProcess = $Recording.Process
    try {
        if (!$encoderProcess.HasExited) {
            $encoderProcess.StandardInput.WriteLine('q')
            $encoderProcess.StandardInput.Flush()
        }
        if (!$encoderProcess.WaitForExit(10000)) {
            throw 'The recorder took too long to finalize the MP4.'
        }
        if ($encoderProcess.ExitCode -ne 0 -or !(Test-Path -LiteralPath $Recording.Staging -PathType Leaf)) {
            throw "Recorder exit code $($encoderProcess.ExitCode)."
        }
        Move-Item -LiteralPath $Recording.Staging -Destination $Recording.Destination -Force -ErrorAction Stop
    }
    catch {
        Write-Warning "Could not save the desktop recording. $($_.Exception.Message)"
    }
    finally {
        if (!$encoderProcess.HasExited) {
            try {
                $encoderProcess.Kill()
                $null = $encoderProcess.WaitForExit(3000)
            } catch { Write-Warning "Could not stop the recorder. $($_.Exception.Message)" }
        }
        $encoderProcess.Dispose()
        if (Test-Path -LiteralPath $Recording.Staging) {
            Remove-Item -LiteralPath $Recording.Staging -ErrorAction SilentlyContinue
        }
    }
}
