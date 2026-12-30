param(
    [Parameter(Mandatory)] [string] $Manifest,
    [Parameter(Mandatory)] [string] $Version
)

$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/../InstallerTestSupport.ps1"
Assert-InstallerTestEnvironment

function Show-InstallDiagnostics {
    Get-Process -Name 'winget', 'FolderDock*', 'smartscreen', 'consent', 'AppInstaller' -ErrorAction SilentlyContinue |
        Format-Table Name, Id, MainWindowTitle | Out-Host
    if (Test-Path -LiteralPath $setupLog) { Get-Content -LiteralPath $setupLog -Tail 20 | Out-Host }
    $dir = "$env:LOCALAPPDATA\Packages\Microsoft.DesktopAppInstaller_8wekyb3d8bbwe\LocalState\DiagOutputDir"
    Get-ChildItem "$dir\*.log" -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending |
        Select-Object -First 1 | Get-Content -Tail 25 | Out-Host
}

function Invoke-WinGet([string[]] $Arguments) {
    Write-Host "winget $Arguments"
    $start = [Diagnostics.ProcessStartInfo]::new((Get-Command winget.exe).Source)
    $start.UseShellExecute = $false
    foreach ($value in $Arguments) { $start.ArgumentList.Add($value) }
    $process = [Diagnostics.Process]::Start($start)
    try {
        if (!$process.WaitForExit(90000)) {
            Show-InstallDiagnostics
            $process.Kill($true)
            throw "Timed out waiting for winget $Arguments"
        }
        if ($process.ExitCode) { throw "WinGet exited with code $($process.ExitCode)." }
    } finally { $process.Dispose() }
}

$setupLog = Join-Path $env:RUNNER_TEMP 'FolderDock-install.log'
Invoke-WinGet @('--version')
Invoke-WinGet @('validate', '--manifest', $Manifest)
Invoke-WinGet @('settings', '--enable', 'LocalManifestFiles')
try {
    Invoke-WinGet @('install', '--manifest', $Manifest, '--scope', 'machine', '--silent', '--log', $setupLog,
        '--disable-interactivity', '--accept-package-agreements', '--accept-source-agreements')

    $installed = Get-ItemProperty -LiteralPath "HKLM:\$folderDockUninstallKey"
    $exe = "$env:ProgramFiles\FolderDock\FolderDock.exe"
    if ($installed.DisplayName -ne 'FolderDock' -or $installed.DisplayVersion -ne $Version -or
        $installed.Publisher -ne 'zkelo' -or -not (Test-Path -LiteralPath $exe)) {
        throw "Expected FolderDock $Version in the machine uninstall registry and Program Files."
    }

    # Let WinGet choose the installer, then check the PE machine field of the installed app host.
    $stream = [IO.BinaryReader]::new([IO.File]::OpenRead($exe))
    try {
        $stream.BaseStream.Position = 0x3c
        $peStart = $stream.ReadInt32()
        $stream.BaseStream.Position = $peStart + 4
        $machine = $stream.ReadUInt16()
        $expected = @{ X64 = 0x8664; ARM64 = 0xaa64 }[$env:RUNNER_ARCH]
        if ($machine -ne $expected) { throw "Wrong machine type $machine for $env:RUNNER_ARCH." }
    } finally { $stream.Dispose() }
    Write-Host "Verified FolderDock $Version on $env:RUNNER_ARCH."
} finally {
    # Silent setup starts a resident process. Shut it down before leaving the runner.
    Get-Process FolderDock -ErrorAction SilentlyContinue | Stop-Process -Force
}
