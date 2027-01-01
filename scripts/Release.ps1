param([ValidateSet('CheckInputs', 'SelectVersion', 'CheckRetained')] [string] $Action)

# The installer uses the ICO. The PNG is only used in the READMEs.
$releaseInputs = @(
    '*.cs', '*.xaml', '*.csproj', '*.resx', '*.resw', '*.props', '*.targets',
    'app.manifest', 'Assets/', 'Strings/', 'installer/', 'LICENSE',
    'global.json', ':(icase)NuGet.Config', 'packages.lock.json', '*/packages.lock.json',
    ':(exclude)tests/', ':(exclude)scripts/', ':(exclude).github/', ':(exclude)developer/',
    ':(exclude,glob)**/*.md', ':(exclude)Assets/FolderDock.png'
)

function Test-ReleaseChanges([string] $Before, [string] $After) {
    $PSNativeCommandUseErrorActionPreference = $false
    if ($Before -match '^0+$') {
        $Before = @() | git mktree
        if ($LASTEXITCODE) { throw 'Cannot create an empty tree for the first push.' }
    } else {
        git cat-file -e "$Before^{commit}" 2>$null
        if ($LASTEXITCODE) {
            git fetch --no-tags --depth=1 origin $Before
            if ($LASTEXITCODE) { throw 'Cannot fetch the previous revision.' }
        }
    }

    $files = git diff --name-only --no-renames $Before $After -- @releaseInputs
    if ($LASTEXITCODE) { throw 'Cannot compare release inputs.' }
    return [bool]$files
}

function Get-BuildVersion([string] $Proposed) {
    $project = [xml](Get-Content -LiteralPath "$PSScriptRoot/../FolderDock.csproj" -Raw)
    $baseline = $project.SelectSingleNode('/Project/PropertyGroup/VersionPrefix').InnerText
    if ($baseline -notmatch '^\d+\.\d+\.\d+$' -or ($Proposed -and $Proposed -notmatch '^\d+\.\d+\.\d+$')) {
        throw 'Expected a stable three-part version.'
    }
    if ($Proposed -and [version]$Proposed -gt [version]$baseline) { return $Proposed }
    return $baseline
}

switch ($Action) {
    'CheckInputs' {
        $changed = Test-ReleaseChanges -Before $env:BEFORE -After $env:AFTER
        "changed=$($changed.ToString().ToLowerInvariant())" >> $env:GITHUB_OUTPUT
    }
    'SelectVersion' {
        $version = Get-BuildVersion $env:PROPOSED_VERSION
        Write-Host "FolderDock build version: $version"
        "version=$version" >> $env:GITHUB_OUTPUT
    }
    'CheckRetained' {
        $ErrorActionPreference = 'Stop'
        . "$PSScriptRoot/ProductVersion.ps1"
        foreach ($name in $env:RETAINED -split '\r?\n') {
            gh release download "v$env:RELEASE_VERSION" --pattern $name --dir "$env:RUNNER_TEMP"
            if ($LASTEXITCODE) { throw "Could not download $name." }
            Assert-ProductVersion (Join-Path $env:RUNNER_TEMP $name) $env:RELEASE_VERSION
        }
    }
}
