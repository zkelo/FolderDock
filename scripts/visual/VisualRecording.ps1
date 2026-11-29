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
        '-an -vf "scale=w=-2:h=''max(2,trunc(min(ih,900)/2)*2)'',setsar=1"'
        '-c:v libx264 -preset ultrafast -crf 25 -maxrate 450k -bufsize 900k'
        '-pix_fmt yuv420p -g 20 -t 120 -movflags +faststart'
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

function Join-VisualRecordings {
    param([string[]]$Paths, [Parameter(Mandatory)][string]$OutputPath)

    $clips = @(
        foreach ($clip in $Paths) {
            if ($clip -and (Test-Path -LiteralPath $clip -PathType Leaf)) {
                $file = Get-Item -LiteralPath $clip
                if ($file.Length -gt 0) { $file }
            }
        }
    )
    if (!$clips.Count) { return }

    $destination = [IO.Path]::GetFullPath($OutputPath)
    $folder = [IO.Path]::GetDirectoryName($destination)
    $prefix = Join-Path $folder ([guid]::NewGuid().ToString())
    $manifest = "$prefix.ffconcat"
    $metadata = "$prefix.ffmeta"
    $staging = "$prefix.mp4"
    $utf8 = [Text.UTF8Encoding]::new($false)
    try {
        $fileLines = foreach ($clip in $clips) {
            $name = $clip.FullName.Replace('\', '/').Replace("'", "'\''")
            "file 'file:$name'"
        }
        [IO.File]::WriteAllLines($manifest, [string[]]$fileLines, $utf8)

        $metadataArgs = @()
        $probe = Get-Command ffprobe.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($probe) {
            $chapters = [Collections.Generic.List[string]]::new()
            $chapters.Add(';FFMETADATA1')
            $start = 0L
            foreach ($clip in $clips) {
                $duration = & $probe.Source -v error -show_entries format=duration -of default=nw=1:nk=1 $clip.FullName
                if ($LASTEXITCODE -ne 0) { throw "Could not read the duration of $($clip.Name)." }
                $seconds = [double]::Parse($duration, [Globalization.CultureInfo]::InvariantCulture)
                $end = $start + [long][Math]::Round($seconds * 1000)
                $title = $clip.BaseName -replace '([\\=;#])', '\$1'
                $chapters.AddRange([string[]]@('[CHAPTER]', 'TIMEBASE=1/1000', "START=$start", "END=$end", "title=$title"))
                $start = $end
            }
            [IO.File]::WriteAllLines($metadata, $chapters, $utf8)
            $metadataArgs = @('-f', 'ffmetadata', '-i', $metadata, '-map_metadata', '1', '-map_chapters', '1')
        }
        & ffmpeg.exe -hide_banner -loglevel error -nostdin -f concat -safe 0 -i $manifest @metadataArgs -map 0:v:0 -c copy -movflags +faststart $staging
        if ($LASTEXITCODE -ne 0) { throw "FFmpeg exited with $LASTEXITCODE." }
        Move-Item -LiteralPath $staging -Destination $destination -Force -ErrorAction Stop
    }
    catch {
        Write-Warning "Could not combine the scenario recordings. $($_.Exception.Message)"
    }
    finally {
        foreach ($temporaryFile in @($metadata, $manifest, $staging)) {
            if (Test-Path -LiteralPath $temporaryFile) {
                Remove-Item -LiteralPath $temporaryFile -ErrorAction SilentlyContinue
            }
        }
    }
}
