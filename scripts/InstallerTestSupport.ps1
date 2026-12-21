$folderDockUninstallKey = 'SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\{7B7C2A4E-6F1D-4A0B-9E64-3C55D1A9F0DC}_is1'

function Assert-InstallerTestEnvironment {
    if ($env:RUNNER_ENVIRONMENT -ne 'github-hosted' -or !$IsWindows) {
        throw 'Installer tests require a disposable GitHub-hosted Windows runner.'
    }
    if ((Test-Path "HKLM:\$folderDockUninstallKey") -or (Test-Path "HKCU:\$folderDockUninstallKey") -or
        (Get-Process FolderDock -ErrorAction SilentlyContinue)) {
        throw 'Installer tests require a clean runner.'
    }
}

function Invoke-InstallerProcess([string] $File, [string[]] $Arguments = @()) {
    $log = Join-Path $env:RUNNER_TEMP ("FolderDock-setup-" + [Guid]::NewGuid().ToString('N') + '.log')
    $silent = @('/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART')
    $start = [Diagnostics.ProcessStartInfo]::new($File)
    $start.UseShellExecute = $false
    foreach ($arg in ($silent + $Arguments + "/LOG=$log")) { $start.ArgumentList.Add($arg) }
    $process = [Diagnostics.Process]::Start($start)
    try {
        if (!$process.WaitForExit(120000)) {
            $process.Kill($true)
            throw "Timed out waiting for $File."
        }
        if ($process.ExitCode) { throw "$File exited with code $($process.ExitCode)." }
    } catch {
        if (Test-Path -LiteralPath $log) { Get-Content -LiteralPath $log -Tail 30 | Out-Host }
        throw
    } finally { $process.Dispose() }
    return $log
}

function Install-TestPackage([string] $File, [string] $Directory, [string] $Language) {
    $options = @('/ALLUSERS', '/NOICONS', "/DIR=$Directory")
    if ($Language) { $options += "/LANG=$Language" }
    $null = Invoke-InstallerProcess $File $options
}

function Remove-TestInstallation([string] $Directory) {
    $app = Join-Path $Directory 'FolderDock.exe'
    $uninstaller = Join-Path $Directory 'unins000.exe'
    $log = Invoke-InstallerProcess $uninstaller

    # Inno's temporary helper outlives unins000.exe and keeps its log open.
    $timer = [Diagnostics.Stopwatch]::StartNew()
    do {
        Start-Sleep -Milliseconds 250
        if ((Test-Path -LiteralPath $uninstaller) -or (Test-Path -LiteralPath $app) -or
            (Test-Path "HKLM:\$folderDockUninstallKey")) { continue }
        try {
            [IO.File]::Delete($log)
            return
        } catch [IO.IOException] {
            Write-Verbose "Waiting for Inno Setup to close its log. $($_.Exception.Message)"
        }
    } while ($timer.Elapsed.TotalSeconds -lt 30)
    throw 'The test uninstaller did not finish cleanup within 30 seconds.'
}
