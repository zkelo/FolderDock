param(
    [Parameter(Mandatory)] [string] $Version,
    [Parameter(Mandatory)] [string] $TargetFramework
)

$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/ProductVersion.ps1"
$root = Split-Path -Parent $PSScriptRoot
foreach ($platform in 'x64', 'ARM64') {
    $arch = $platform.ToLowerInvariant()
    $source = Join-Path $root "bin\$platform\Release\$TargetFramework\win-$arch\publish"
    Assert-ProductVersion (Join-Path $source 'FolderDock.exe') $Version
    iscc "$root\installer\FolderDock.iss" /DVersion=$Version /DArch=$arch /DSourceDir="$source"
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    Assert-ProductVersion (Join-Path $root "FolderDock-Setup-$Version-$arch.exe") $Version
}
