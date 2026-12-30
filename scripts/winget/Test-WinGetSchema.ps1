# Use isolated fixture metadata on pull requests. No release files or credentials are needed.
$ErrorActionPreference = 'Stop'
$destination = Join-Path $env:RUNNER_TEMP 'FolderDock-schema-test'
$version = '0.0.1'
$fixtures = @{}
foreach ($arch in 'x64', 'arm64') {
    $name = "FolderDock-Setup-$version-$arch.exe"
    $bytes = [Text.Encoding]::UTF8.GetBytes($name)
    $fixtures[$arch] = @{
        Url = "https://example.com/$name"
        Hash = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($bytes))
    }
}
& "$PSScriptRoot/Write-WinGetManifests.ps1" -Version $version -AssetsByArch $fixtures -Destination $destination
winget validate --manifest $destination
if ($LASTEXITCODE) { throw 'WinGet rejected the fixture manifests.' }

$installer = Get-Content -LiteralPath "$destination/zkelo.FolderDock.installer.yaml" -Raw
foreach ($arch in 'x64', 'arm64') {
    $hash = $fixtures[$arch].Hash
    if ([regex]::Matches($installer, "InstallerSha256: $hash").Count -ne 2) {
        throw "Expected the $arch installer digest for both user and machine scopes."
    }
}
