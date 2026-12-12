# Install the optional desktop recorder on the ephemeral CI runner.
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
if ((Get-Command ffmpeg.exe -CommandType Application -ErrorAction SilentlyContinue) -and
    (Get-Command ffprobe.exe -CommandType Application -ErrorAction SilentlyContinue)) {
    $encoders = & ffmpeg.exe -hide_banner -encoders
    if ($LASTEXITCODE -eq 0 -and $encoders -match '\blibx265\b') { return }
}

# Digest published in microsoft/winget-pkgs for Gyan.FFmpeg.Essentials 8.1.1.
$version = '8.1.1'
$expectedHash = '6F58CE889F59C311410F7D2B18895B33C03456463486F3B1EBC93D97A0F54541'
$package = "ffmpeg-$version-essentials_build"
$url = "https://github.com/GyanD/codexffmpeg/releases/download/$version/$package.zip"
$folder = Join-Path $env:RUNNER_TEMP ("FolderDock-recorder-" + [guid]::NewGuid())
$archive = Join-Path $folder 'recorder.zip'
try {
    $null = New-Item -ItemType Directory -Path $folder
    Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $archive -TimeoutSec 90
    if ((Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash -ne $expectedHash) {
        throw 'Downloaded recorder failed SHA-256 verification.'
    }
    Expand-Archive -LiteralPath $archive -DestinationPath $folder
    $bin = Join-Path $folder "$package/bin"
    foreach ($tool in 'ffmpeg.exe', 'ffprobe.exe') {
        if (!(Test-Path -LiteralPath (Join-Path $bin $tool) -PathType Leaf)) {
            throw "$tool is missing from the verified package."
        }
    }
    $bin | Out-File -LiteralPath $env:GITHUB_PATH -Encoding utf8 -Append
}
catch {
    Write-Warning "Video recorder unavailable. Scenarios will still save screenshots. $($_.Exception.Message)"
}
finally {
    if (Test-Path -LiteralPath $archive) { Remove-Item -LiteralPath $archive }
}
