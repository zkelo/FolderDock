# Draw the monitor outlines in capture coordinates before scaling the recording.
function Get-DesktopVideoFilter([int]$Width, [int]$Height) {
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
    $filters.Add("scale=${Width}:${Height}:flags=lanczos")
    $filters.Add('setsar=1')
    return $filters -join ','
}

# Record the complete virtual desktop on the disposable visual-test machine.
function Start-VisualRecording {
    param([Parameter(Mandatory)][string]$OutputPath)

    $encoder = Get-Command ffmpeg.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if (!$encoder) { return }

    $destination = [IO.Path]::GetFullPath($OutputPath)
    $staging = Join-Path ([IO.Path]::GetDirectoryName($destination)) ([guid]::NewGuid().ToString() + '.mp4')
    # The title cards must use the same even dimensions as the scaled desktop.
    $desktop = [Windows.Forms.SystemInformation]::VirtualScreen
    $height = [Math]::Min(1080, $desktop.Height) -band -2
    $width = 2 * [Math]::Round($desktop.Width * $height / (2.0 * $desktop.Height), [MidpointRounding]::AwayFromZero)
    $startInfo = New-Object Diagnostics.ProcessStartInfo
    $startInfo.FileName = $encoder.Source
    $startInfo.Arguments = @(
        '-hide_banner -loglevel error -nostats -progress pipe:1 -abort_on empty_output'
        '-f gdigrab -framerate 10 -draw_mouse 1 -probesize 32 -i desktop'
        ('-an -vf "' + (Get-DesktopVideoFilter $width $height) + '"')
        '-c:v libx264 -preset veryfast -crf 19 -maxrate 5M -bufsize 10M'
        '-pix_fmt yuv420p -fps_mode cfr -g 20 -t 120 -movflags +faststart'
        ('"' + $staging + '"')
    ) -join ' '
    $startInfo.UseShellExecute = $false
    $startInfo.CreateNoWindow = $true
    $startInfo.RedirectStandardInput = $true
    $startInfo.RedirectStandardOutput = $true

    $encoderProcess = $null
    try {
        $encoderProcess = [Diagnostics.Process]::Start($startInfo)
        $progress = $encoderProcess.StandardOutput.ReadToEndAsync()
        $timer = [Diagnostics.Stopwatch]::StartNew()
        while (!$encoderProcess.HasExited -and ![IO.File]::Exists($staging) -and $timer.ElapsedMilliseconds -lt 2500) {
            Start-Sleep -Milliseconds 50
        }
        return [pscustomobject]@{
            Process = $encoderProcess
            Progress = $progress
            Staging = $staging
            Destination = $destination
            Width = [int]$width
            Height = $height
        }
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
        # Use the final frame count from the running encoder for the chapter timeline.
        $updates = $Recording.Progress.GetAwaiter().GetResult()
        $counts = [regex]::Matches($updates, '(?m)^frame=\s*(\d+)')
        if (!$counts.Count) { throw 'The recorder returned no frame count.' }
        Move-Item -LiteralPath $Recording.Staging -Destination $Recording.Destination -Force -ErrorAction Stop
        return [pscustomobject]@{
            Width = $Recording.Width
            Height = $Recording.Height
            Frames = [int]$counts[$counts.Count - 1].Groups[1].Value
        }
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
