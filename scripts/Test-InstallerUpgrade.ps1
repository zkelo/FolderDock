[CmdletBinding()]
param([Parameter(Mandatory)] [string] $Installer)

$ErrorActionPreference = 'Stop'
if ($env:RUNNER_ENVIRONMENT -ne 'github-hosted') {
    throw 'Run this installation check on a disposable GitHub-hosted Windows runner.'
}
$key = 'SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\{7B7C2A4E-6F1D-4A0B-9E64-3C55D1A9F0DC}_is1'
if ((Test-Path "HKLM:\$key") -or (Test-Path "HKCU:\$key") -or
    (Get-Process FolderDock -ErrorAction SilentlyContinue)) {
    throw 'The installer upgrade check requires a clean Windows runner.'
}

function Invoke-InstallerProcess([string] $File, [string[]] $Arguments) {
    $start = [Diagnostics.ProcessStartInfo]::new($File)
    $start.UseShellExecute = $false
    foreach ($argument in $Arguments) { $start.ArgumentList.Add($argument) }
    $process = [Diagnostics.Process]::Start($start)
    try {
        if (!$process.WaitForExit(120000)) { throw "Timed out waiting for $File." }
        if ($process.ExitCode -ne 0) { throw "$File exited with code $($process.ExitCode)." }
    } finally { $process.Dispose() }
}

$installerPath = (Resolve-Path -LiteralPath $Installer).Path
$root = Join-Path $env:ProgramFiles ("FolderDock-upgrade-test-" + [Guid]::NewGuid().ToString('N'))
$first = Join-Path $root 'original'
$second = Join-Path $root 'upgraded'
$silent = @('/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART')
foreach ($directory in $first, $second) {
    Invoke-InstallerProcess $installerPath ($silent + @('/ALLUSERS', '/NOICONS', "/DIR=$directory"))
    if (!(Test-Path -LiteralPath (Join-Path $directory 'FolderDock.exe') -PathType Leaf)) {
        throw "FolderDock was not installed at $directory."
    }
    $registered = (Get-ItemPropertyValue -LiteralPath "HKLM:\$key" -Name 'UninstallString').Trim('"')
    if ([IO.Path]::GetDirectoryName($registered) -ne $directory) {
        throw "The installer registered a different installation directory: $registered."
    }
}
if (Test-Path -LiteralPath (Join-Path $first 'FolderDock.exe')) {
    throw 'The upgrade left the previous application installed.'
}

$uninstaller = Join-Path $second 'unins000.exe'
Invoke-InstallerProcess $uninstaller $silent
# Inno's uninstaller helper can finish removing its own executable after the launcher exits.
$timer = [Diagnostics.Stopwatch]::StartNew()
while ((Test-Path -LiteralPath $uninstaller) -and $timer.Elapsed.TotalSeconds -lt 30) {
    Start-Sleep -Milliseconds 250
}
if ((Test-Path "HKLM:\$key") -or (Test-Path -LiteralPath $uninstaller) -or
    (Test-Path -LiteralPath (Join-Path $second 'FolderDock.exe'))) {
    throw 'Uninstall left the registration or application files in place.'
}
