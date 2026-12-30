param(
    [string] $Tag,
    [Parameter(Mandatory)] [string] $Destination
)

$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/../signing/ReleaseSigning.ps1"
$repository = 'zkelo/FolderDock'
$project = "https://github.com/$repository"

function Get-StableRelease {
    $endpoint = 'latest'
    if ($Tag) {
        if ($Tag -cnotmatch '^v\d+\.\d+\.\d+\z') { throw 'Expected a stable tag such as v1.2.1.' }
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
    return @{ Url = $url; Hash = $hash; File = $file }
}

$release = Get-StableRelease
$version = $release.tag_name.Substring(1)
$assetsByArch = [ordered]@{}
foreach ($architecture in 'x64', 'arm64') {
    $asset = Get-Installer $architecture
    Assert-ReleaseSignature $asset.File $version
    $assetsByArch[$architecture] = $asset
}

# Write nothing until both final files have passed all checks.
& "$PSScriptRoot/Write-WinGetManifests.ps1" -Version $version -AssetsByArch $assetsByArch -Destination $Destination
"version=$version" >> $env:GITHUB_OUTPUT
