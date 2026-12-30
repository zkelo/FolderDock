param(
    [Parameter(Mandatory)] [string] $Manifest,
    [Parameter(Mandatory)] [string] $Version
)

$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/../InstallerTestSupport.ps1"
. "$PSScriptRoot/../signing/ReleaseSigning.ps1"
Assert-InstallerTestEnvironment

$PSNativeCommandUseErrorActionPreference = $true
winget --version
winget validate --manifest $Manifest
winget settings --enable LocalManifestFiles

# Use WinGet's native architecture selection and hash verification. Running the
# downloaded installer separately avoids a local-manifest shell prompt in CI.
$download = Join-Path $env:RUNNER_TEMP 'FolderDock-download'
New-Item -ItemType Directory -Path $download | Out-Null
winget download --manifest $Manifest --scope machine --download-directory $download --disable-interactivity --accept-package-agreements --accept-source-agreements
$installers = @(Get-ChildItem -LiteralPath $download -Recurse -File -Filter '*.exe')
if ($installers.Count -ne 1) { throw 'Expected one native FolderDock installer.' }
Assert-ReleaseSignature $installers[0].FullName $Version
try {
    $null = Invoke-InstallerProcess $installers[0].FullName @('/SP-', '/ALLUSERS')
    $installed = Get-ItemProperty -LiteralPath "HKLM:\$folderDockUninstallKey"
    $exe = "$env:ProgramFiles\FolderDock\FolderDock.exe"
    if ($installed.DisplayName -ne 'FolderDock' -or $installed.DisplayVersion -ne $Version -or
        $installed.Publisher -ne 'zkelo' -or -not (Test-Path -LiteralPath $exe)) {
        throw "Expected FolderDock $Version in the machine uninstall registry and Program Files."
    }

    Assert-ReleaseSignature $exe $Version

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
