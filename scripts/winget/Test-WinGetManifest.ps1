param(
    [Parameter(Mandatory)] [string] $Manifest,
    [Parameter(Mandatory)] [string] $Version
)

$ErrorActionPreference = 'Stop'
if (-not (Get-Command winget.exe -ErrorAction SilentlyContinue) -or
    [version]((winget --version).TrimStart('v')) -lt [version]'1.28.0') {
    Install-Module Microsoft.WinGet.Client -Repository PSGallery -Scope CurrentUser -Force
    Repair-WinGetPackageManager -AllUsers -Latest
}
$PSNativeCommandUseErrorActionPreference = $true
winget --version
winget validate --manifest $Manifest
winget settings --enable LocalManifestFiles
winget install --manifest $Manifest --scope machine --architecture x64 --silent --disable-interactivity --accept-package-agreements --accept-source-agreements
$key = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\{7B7C2A4E-6F1D-4A0B-9E64-3C55D1A9F0DC}_is1'
$installed = Get-ItemProperty -LiteralPath $key
if ($installed.DisplayName -ne 'FolderDock' -or $installed.DisplayVersion -ne $Version -or
    $installed.Publisher -ne 'zkelo' -or -not (Test-Path -LiteralPath "$env:ProgramFiles\FolderDock\FolderDock.exe")) {
    throw "Expected FolderDock $Version in the machine uninstall registry and Program Files."
}
