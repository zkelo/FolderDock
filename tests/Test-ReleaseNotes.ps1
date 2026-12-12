#requires -Version 7.3
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/../scripts/Release.ps1"

if ((Get-BuildVersion) -ne '1.0.0') { throw 'Unexpected project version.' }
if ((Get-BuildVersion '0.15.16') -ne '1.0.0') { throw 'Expected the first stable release.' }
foreach ($next in '1.0.0', '1.0.1', '1.1.0', '2.0.0') {
    if ((Get-BuildVersion $next) -ne $next) { throw "Unexpected version for $next." }
}
Write-Host 'Version selection passed for the first stable release and subsequent automatic bumps.'

function Save-FixtureCommit([string] $Subject) {
    git add --all
    git commit --quiet --no-gpg-sign -m $Subject
    git rev-parse HEAD
}

if ($env:GIT_DIR -or $env:GIT_WORK_TREE -or $env:GIT_INDEX_FILE -or $env:GIT_COMMON_DIR) {
    throw 'Run this test without Git directory overrides.'
}
$fixture = [IO.Directory]::CreateTempSubdirectory('FolderDock-release-')
Push-Location -LiteralPath $fixture.FullName
try {
    $PSNativeCommandUseErrorActionPreference = $true
    git init --quiet
    git config --local user.name 'FolderDock Tests'
    git config --local user.email 'tests@example.invalid'
    git config --local core.autocrlf false
    git config --local tag.gpgSign false
    New-Item -ItemType Directory -Path developer/release-notes, tests | Out-Null

    Set-Content App.cs 'initial'
    Set-Content developer/release-notes/1.md "## What's new`n`n- Original feature."
    $initial = Save-FixtureCommit 'First release (#1)'
    if (!(Test-ReleaseChanges -Before ('0' * 40) -After $initial)) { throw 'First push was skipped.' }
    $first = Get-ReleaseNotes -Tag v0.15.15 -Repository 'zkelo/FolderDock'
    if (!$first.Contains('Original feature.') -or $first.Contains('/compare/')) { throw "Invalid first release: $first" }
    git tag v0.15.15

    Set-Content README.md 'usage'
    $null = Save-FixtureCommit 'Update documentation'
    Set-Content tests/Example.cs 'test'
    $tests = Save-FixtureCommit 'Extend tests'
    if (Test-ReleaseChanges -Before $initial -After $tests) { throw 'Documentation or tests triggered a release.' }

    Set-Content App.cs 'preview'
    Set-Content developer/release-notes/28.md @"
## What's new

- Preview files with Space.

## Fixes

- Keep the selected file.
"@
    $preview = Save-FixtureCommit 'Implement preview internals (#28)'
    if (!(Test-ReleaseChanges -Before $tests -After $preview)) { throw 'Application change was skipped.' }
    Set-Content App.cs 'preview and search'
    $null = Save-FixtureCommit 'Fix search results (#29)'

    $tag = 'v' + (Get-BuildVersion '0.15.16')
    $notes = Get-ReleaseNotes -Tag $tag -Repository 'zkelo/FolderDock'
    foreach ($expected in @("## What's new", 'Preview files with Space.', '## Fixes', 'Keep the selected file.',
            'search results', 'https://github.com/zkelo/FolderDock/compare/v0.15.15...v1.0.0')) {
        if (!$notes.Contains($expected)) { throw "Missing '$expected' in release notes: $notes" }
    }
    if ($notes -match 'Original feature|Update documentation|Extend tests|Implement preview internals') {
        throw "Unexpected release content: $notes"
    }
    git tag $tag
    $retry = Get-ReleaseNotes -Tag $tag -Repository 'zkelo/FolderDock'
    if ($retry -cne $notes) { throw 'Reusing the release tag changed the notes.' }
    Write-Host 'Release notes passed for first publication, mixed commits and retry.'
} finally {
    Pop-Location
    $path = (Resolve-Path -LiteralPath $fixture.FullName).Path
    if ($path -eq $fixture.FullName -and (Split-Path $path) -eq [IO.Path]::GetTempPath().TrimEnd('\', '/')) {
        Remove-Item -LiteralPath $path -Recurse -Force
    }
}
