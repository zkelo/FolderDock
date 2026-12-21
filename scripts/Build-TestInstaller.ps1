[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string] $Version,
    [Parameter(Mandatory)] [ValidateSet('x64', 'arm64')] [string] $Arch,
    [Parameter(Mandatory)] [string] $SourceDir,
    [ValidatePattern('^([1-9][0-9]*)?$')] [string] $PullRequestNumber = ''
)

$ErrorActionPreference = 'Stop'

function Assert-ProductVersion([string] $Path, [string] $Expected) {
    # Inno Setup pads the version resource with spaces.
    $actual = (Get-Item -LiteralPath $Path).VersionInfo.ProductVersion.TrimEnd(' ')
    if ($actual -cne $Expected) { throw "Expected $Path to report '$Expected', found '$actual'." }
    Write-Host "$Path product version: $actual"
}

$productVersion = $Version
$displayVersion = $Version
$fileVersion = $Version
if ($PullRequestNumber) {
    $productVersion = "$Version+PR.$PullRequestNumber"
    $displayVersion = "$Version (PR #$PullRequestNumber)"
    $fileVersion = "$Version-PR-$PullRequestNumber"
}

Assert-ProductVersion (Join-Path $SourceDir 'FolderDock.exe') $productVersion
Assert-ProductVersion (Join-Path $SourceDir 'FolderDock.dll') $productVersion

$name = "FolderDock-Setup-$fileVersion-$Arch"
& "$PSScriptRoot/Test-InstallerLanguages.ps1"
iscc "$PSScriptRoot/../installer/FolderDock.iss" "/DVersion=$Version" "/DArch=$Arch" `
    "/DDisplayVersion=$displayVersion" "/DSourceDir=$SourceDir" "/F$name"
if ($LASTEXITCODE) { exit $LASTEXITCODE }

Assert-ProductVersion "$PSScriptRoot/../$name.exe" $displayVersion
"installer=$name.exe" >> $env:GITHUB_OUTPUT
"display_version=$displayVersion" >> $env:GITHUB_OUTPUT
