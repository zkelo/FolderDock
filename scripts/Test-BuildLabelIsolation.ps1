[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string] $SourceDir,
    [switch] $ExpectPullRequest
)

$ErrorActionPreference = 'Stop'

function Assert-LabelMarker([string] $Name, [bool] $Present) {
    if ($Present -ne $ExpectPullRequest.IsPresent) {
        throw "Unexpected build label marker '$Name' in $SourceDir. Present: $Present, expected: $($ExpectPullRequest.IsPresent)."
    }
}

function Get-AppMethods([string] $AssemblyPath) {
    # Read the method table without executing the application, including ARM64 binaries.
    $stream = [IO.File]::OpenRead($AssemblyPath)
    try {
        $pe = [System.Reflection.PortableExecutable.PEReader]::new($stream)
        try {
            $metadata = [System.Reflection.Metadata.PEReaderExtensions]::GetMetadataReader($pe)
            foreach ($handle in $metadata.MethodDefinitions) {
                $metadata.GetString($metadata.GetMethodDefinition($handle).Name)
            }
        } finally { $pe.Dispose() }
    } finally { $stream.Dispose() }
}

function Get-ResourceIndex([string] $Directory) {
    $makePri = Get-ChildItem "${env:ProgramFiles(x86)}/Windows Kits/10/bin/10.*/x64/makepri.exe" |
        Sort-Object FullName -Descending | Select-Object -First 1
    if (!$makePri) { throw 'Cannot find MakePri in the Windows SDK.' }

    $index = Join-Path $Directory 'FolderDock.pri'
    $dump = Join-Path $env:RUNNER_TEMP ("FolderDock-" + [guid]::NewGuid() + ".xml")
    try {
        & $makePri.FullName dump /if $index /of $dump /dt detailed /o | Out-Host
        if ($LASTEXITCODE) { throw "Cannot inspect $index." }
        return [IO.File]::ReadAllText($dump)
    } finally {
        if (Test-Path -LiteralPath $dump) { Remove-Item -LiteralPath $dump }
    }
}

$methods = Get-AppMethods (Join-Path $SourceDir 'FolderDock.dll')
if ($methods -cnotcontains 'ApplyAppInfo') { throw 'Missing manager code in FolderDock.dll.' }
if ($methods -ccontains 'ConfigureUpdateTransport') {
    throw 'The test release source must never ship in a distributable build.'
}
foreach ($method in 'get_PullRequestNumber', 'ApplyBuildTitle', 'InitializeBuildLabel', 'AddBuildLabelHeight') {
    Assert-LabelMarker $method ($methods -ccontains $method)
}

$resources = Get-ResourceIndex $SourceDir
if (!$resources.Contains('Search_Placeholder')) { throw 'Missing application strings in FolderDock.pri.' }
Assert-LabelMarker 'Build_TestPullRequest' ($resources.Contains('Build_TestPullRequest'))
Write-Host "Verified FolderDock.dll and FolderDock.pri in $SourceDir. PR label included: $($ExpectPullRequest.IsPresent)."
& "$PSScriptRoot/Test-Localization.ps1" -ResourceIndex ([xml]$resources) -ExpectPullRequest:$ExpectPullRequest
