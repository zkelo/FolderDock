param(
    [string] $Tag,
    [Parameter(Mandatory)] [string] $Destination
)

$ErrorActionPreference = 'Stop'
$repository = 'zkelo/FolderDock'
$package = 'zkelo.FolderDock'
$project = "https://github.com/$repository"
$schemaVersion = '1.28.0'

function Get-StableRelease {
    $endpoint = 'latest'
    if ($Tag) {
        if ($Tag -cnotmatch '^v\d+\.\d+\.\d+\z') { throw 'Expected a stable tag such as v1.2.0.' }
        $endpoint = "tags/$Tag"
    }
    $release = gh api "repos/$repository/releases/$endpoint" | ConvertFrom-Json
    if ($LASTEXITCODE -or $release.draft -or $release.prerelease -or
        $release.tag_name -cnotmatch '^v\d+\.\d+\.\d+\z' -or ($Tag -and $Tag -cne $release.tag_name)) {
        throw 'Expected a published stable FolderDock release.'
    }
    return $release
}

function Get-Installer([string] $Architecture) {
    $name = "FolderDock-Setup-$version-$Architecture.exe"
    $url = "$project/releases/download/v$version/$name"
    $assets = @($release.assets | Where-Object name -CEQ $name)
    if ($assets.Count -ne 1 -or $assets[0].state -ne 'uploaded' -or
        $assets[0].browser_download_url -cne $url -or $assets[0].digest -notmatch '^sha256:[a-f0-9]{64}$') {
        throw "Missing or unexpected release asset: $name"
    }
    $file = Join-Path $env:RUNNER_TEMP $name
    Invoke-WebRequest -Uri $url -OutFile $file -MaximumRetryCount 3
    $hash = (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash
    if ("sha256:$hash" -ne $assets[0].digest) { throw "SHA256 mismatch for $name" }
    Write-Host "$name SHA256 $hash"
    return @{ Url = $url; Hash = $hash }
}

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

$release = Get-StableRelease
$version = $release.tag_name.Substring(1)
$schemaPrefix = '$schema=https://aka.ms/winget-manifest'
$installers = foreach ($architecture in 'x64', 'arm64') {
    $asset = Get-Installer $architecture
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
Write-Manifest 'defaultLocale' '.locale.en-US' @"
PackageLocale: en-US
Publisher: zkelo
PublisherUrl: https://github.com/zkelo
PublisherSupportUrl: $project/issues
PackageName: FolderDock
PackageUrl: $project
License: MIT
LicenseUrl: $project/blob/v$version/LICENSE
ShortDescription: Pin folders to the Windows 11 taskbar and browse files in a popup with one click.
Description: |-
  Give each folder its own taskbar button. Open a grid of thumbnails or a compact list,
  search subfolders, preview files with Space and drag items to other applications.
Moniker: folderdock
Tags:
- dock
- file-browser
- file-manager
- file-preview
- folder dock
- folder-dock
- folder-launcher
- folders
- pin-to-taskbar
- quick-access
- shortcuts
- taskbar
- taskbar-folders
ReleaseNotesUrl: $project/releases/tag/v$version
"@

# WinGet indexes tags from all locales. Keep natural phrases intact for quoted searches.
$locales = Get-Content -Raw -LiteralPath "$PSScriptRoot/locales.json" | ConvertFrom-Json -AsHashtable
foreach ($locale in $locales.Keys) {
    $metadata = $locales[$locale]
    $tags = $metadata.tags | ForEach-Object { "- $_" }
    Write-Manifest 'locale' ".locale.$locale" @"
PackageLocale: $locale
ShortDescription: $($metadata.summary)
Tags:
$($tags -join [Environment]::NewLine)
"@
}
"version=$version" >> $env:GITHUB_OUTPUT
