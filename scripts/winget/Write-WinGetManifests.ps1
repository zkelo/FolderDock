param(
    [Parameter(Mandatory)] [string] $Version,
    [Parameter(Mandatory)] [System.Collections.IDictionary] $AssetsByArch,
    [Parameter(Mandatory)] [string] $Destination
)

$ErrorActionPreference = 'Stop'
$project = 'https://github.com/zkelo/FolderDock'
$package = 'zkelo.FolderDock'
$schemaVersion = '1.28.0'
$schemaPrefix = '$schema=https://aka.ms/winget-manifest'

function Write-Manifest([string] $Type, [string] $Suffix, [string] $Body) {
    $header = "# yaml-language-server: $schemaPrefix.$Type.$schemaVersion.schema.json"
    @"
$header

PackageIdentifier: $package
PackageVersion: $version
$Body
ManifestType: $Type
ManifestVersion: $schemaVersion
"@ | Set-Content -LiteralPath (Join-Path $Destination "$package$Suffix.yaml") -Encoding utf8NoBOM
}

$locales = & "$PSScriptRoot/../Test-LanguageCoverage.ps1" -PassThru
$installers = foreach ($architecture in 'x64', 'arm64') {
    $asset = $AssetsByArch[$architecture]
    if (!$asset.Url -or $asset.Hash -notmatch '^[0-9a-f]{64}$') { throw "Missing installer data for $architecture." }
    foreach ($scope in 'machine', 'user') {
        $mode = if ($scope -eq 'machine') { '/ALLUSERS' } else { '/CURRENTUSER' }
        @"
- Architecture: $architecture
  Scope: $scope
  InstallerUrl: $($asset.Url)
  InstallerSha256: $($asset.Hash)
  InstallerSwitches:
    Custom: $mode
"@
    }
}

New-Item -ItemType Directory -Path $Destination -ErrorAction Stop | Out-Null
Write-Manifest 'version' '' 'DefaultLocale: en-US'
Write-Manifest 'installer' '.installer' @"
InstallerType: inno
UpgradeBehavior: install
ProductCode: '{7B7C2A4E-6F1D-4A0B-9E64-3C55D1A9F0DC}_is1'
Installers:
$($installers -join [Environment]::NewLine)
"@

# WinGet indexes tags from all locales. Quote the strings to preserve literal YAML values.
foreach ($locale in $locales.Keys) {
    $metadata = $locales[$locale]
    $tags = $metadata.tags | ForEach-Object { "- $(ConvertTo-Json -InputObject $_ -Compress)" }
    $body = @"
PackageLocale: $locale
ShortDescription: $(ConvertTo-Json -InputObject $metadata.summary -Compress)
Tags:
$($tags -join [Environment]::NewLine)
"@
    if ($locale -ne 'en-US') {
        Write-Manifest 'locale' ".locale.$locale" $body
        continue
    }

    Write-Manifest 'defaultLocale' '.locale.en-US' @"
$body
Publisher: zkelo
PublisherUrl: https://github.com/zkelo
PublisherSupportUrl: $project/issues
PackageName: FolderDock
PackageUrl: $project
License: MIT
LicenseUrl: $project/blob/v$version/LICENSE
Description: |-
  Give each folder its own taskbar button. Open a grid of thumbnails or a compact list,
  search subfolders, preview files with Space and drag items to other applications.
Moniker: folderdock
ReleaseNotesUrl: $project/releases/tag/v$version
"@
}
