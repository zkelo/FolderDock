[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string] $Installer,
    [string] $ExpectedVersion
)

$ErrorActionPreference = 'Stop'
if ($env:RUNNER_ENVIRONMENT -ne 'github-hosted') {
    throw 'Run this installation check on a disposable GitHub-hosted Windows runner.'
}
$key = 'SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\{7B7C2A4E-6F1D-4A0B-9E64-3C55D1A9F0DC}_is1'
$runKey = 'Software\Microsoft\Windows\CurrentVersion\Run'
$approvalKey = 'Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run'
$preferencesKey = 'Software\FolderDock'
function Get-CurrentUserValue([string] $Key, [string] $Name) {
    [Microsoft.Win32.Registry]::GetValue("HKEY_CURRENT_USER\$Key", $Name, $null)
}

if ((Test-Path "HKLM:\$key") -or (Test-Path "HKCU:\$key") -or
    (Get-Process FolderDock -ErrorAction SilentlyContinue) -or
    $null -ne (Get-CurrentUserValue $runKey 'FolderDock') -or
    $null -ne (Get-CurrentUserValue $approvalKey 'FolderDock') -or
    $null -ne (Get-CurrentUserValue $preferencesKey 'StartupConfigured')) {
    throw 'The installer upgrade check requires a clean Windows runner.'
}

function Invoke-InstallerProcess([string] $File, [string[]] $Arguments) {
    $log = Join-Path $env:RUNNER_TEMP ("FolderDock-setup-" + [Guid]::NewGuid().ToString('N') + '.log')
    $start = [Diagnostics.ProcessStartInfo]::new($File)
    $start.UseShellExecute = $false
    foreach ($argument in ($Arguments + "/LOG=$log")) { $start.ArgumentList.Add($argument) }
    $process = [Diagnostics.Process]::Start($start)
    try {
        if (!$process.WaitForExit(120000)) { throw "Timed out waiting for $File." }
        if ($process.ExitCode -ne 0) { throw "$File exited with code $($process.ExitCode)." }
    } catch {
        if (Test-Path -LiteralPath $log) { Get-Content -LiteralPath $log -Tail 30 | Out-Host }
        throw
    } finally { $process.Dispose() }
}

$installerPath = (Resolve-Path -LiteralPath $Installer).Path
$root = Join-Path $env:ProgramFiles ("FolderDock-upgrade-test-" + [Guid]::NewGuid().ToString('N'))
$first = Join-Path $root 'original'
$second = Join-Path $root 'upgraded'
$silent = @('/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART')
function Install-InDirectory([string] $directory) {
    Invoke-InstallerProcess $installerPath ($silent + @('/ALLUSERS', '/NOICONS', "/DIR=$directory"))
    if (!(Test-Path -LiteralPath (Join-Path $directory 'FolderDock.exe') -PathType Leaf)) {
        throw "FolderDock was not installed at $directory."
    }
    if ($ExpectedVersion) {
        $displayVersion = Get-ItemPropertyValue -LiteralPath "HKLM:\$key" -Name 'DisplayVersion'
        if ($displayVersion -cne $ExpectedVersion) {
            throw "Expected installed version '$ExpectedVersion', found '$displayVersion'."
        }
    }
    $registered = (Get-ItemPropertyValue -LiteralPath "HKLM:\$key" -Name 'UninstallString').Trim('"')
    if ([IO.Path]::GetDirectoryName($registered) -ne $directory) {
        throw "The installer registered a different installation directory: $registered."
    }
}

Install-InDirectory $first
$firstCommand = '"{0}\FolderDock.exe" --background' -f $first
$secondCommand = '"{0}\FolderDock.exe" --background' -f $second
# Simulate an existing login registration disabled in Windows Startup Apps.
[byte[]] $disabled = @(3, 0, 0, 0) + [BitConverter]::GetBytes([DateTime]::UtcNow.ToFileTimeUtc())
try {
    [Microsoft.Win32.Registry]::SetValue("HKEY_CURRENT_USER\$runKey", 'FolderDock', $firstCommand)
    [Microsoft.Win32.Registry]::SetValue("HKEY_CURRENT_USER\$preferencesKey", 'StartupConfigured', 1)
    [Microsoft.Win32.Registry]::SetValue("HKEY_CURRENT_USER\$approvalKey", 'FolderDock', $disabled)

    Install-InDirectory $second
    if (Test-Path -LiteralPath (Join-Path $first 'FolderDock.exe')) {
        throw 'The upgrade left the previous application installed.'
    }
    $command = Get-CurrentUserValue $runKey 'FolderDock'
    [byte[]] $approval = Get-CurrentUserValue $approvalKey 'FolderDock'
    if ($null -eq $approval) { throw 'The Windows startup choice was removed.' }
    if ($command -cne $secondCommand -or [Convert]::ToHexString($approval) -ne [Convert]::ToHexString($disabled)) {
        throw 'The upgrade did not migrate the login command while preserving the Windows startup choice.'
    }

    $uninstaller = Join-Path $second 'unins000.exe'
    Invoke-InstallerProcess $uninstaller $silent
    # Inno's uninstaller helper can finish removing its own executable after the launcher exits.
    $timer = [Diagnostics.Stopwatch]::StartNew()
    while ((Test-Path -LiteralPath $uninstaller) -and $timer.Elapsed.TotalSeconds -lt 30) {
        Start-Sleep -Milliseconds 250
    }
    if ((Test-Path "HKLM:\$key") -or (Test-Path -LiteralPath $uninstaller) -or
        (Test-Path -LiteralPath (Join-Path $second 'FolderDock.exe')) -or
        $null -ne (Get-CurrentUserValue $runKey 'FolderDock') -or
        $null -ne (Get-CurrentUserValue $preferencesKey 'StartupConfigured')) {
        throw 'Uninstall left the application files or registration in place.'
    }
} finally {
    # All three values were absent in preflight. Remove only data created by this smoke test.
    Remove-ItemProperty -LiteralPath "HKCU:\$approvalKey" -Name FolderDock -ErrorAction SilentlyContinue
    Remove-ItemProperty -LiteralPath "HKCU:\$runKey" -Name FolderDock -ErrorAction SilentlyContinue
    Remove-ItemProperty -LiteralPath "HKCU:\$preferencesKey" -Name StartupConfigured -ErrorAction SilentlyContinue
}
