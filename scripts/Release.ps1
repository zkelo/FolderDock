param([ValidateSet('CheckInputs', 'SelectVersion', 'WriteNotes')] [string] $Action)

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

function Read-ReleaseBullets([string] $Commit) {
    # Each squash merge can contribute several changes without exposing its internal commits.
    $files = git show --first-parent --format= --name-only --no-renames --diff-filter=A $Commit -- 'developer/release-notes/*.md'
    foreach ($file in $files) {
        $section = $null
        foreach ($line in (git show "${Commit}:$file")) {
            if ($line -match "^## (What's new|Fixes)$") { $section = $Matches[1] }
            elseif ($section -and $line -match '^- \S') {
                [pscustomobject]@{ Section = $section; Text = $line.TrimEnd() }
            }
        }
    }
}

function Get-ReleaseNotes([string] $Tag, [string] $Repository) {
    $ErrorActionPreference = 'Stop'
    $PSNativeCommandUseErrorActionPreference = $true
    # Ignore the tag already on HEAD when resuming an interrupted publication.
    $previous = git describe --tags --first-parent --match 'v[0-9]*' --exclude $Tag --abbrev=0 --always HEAD
    $hasPrevious = $previous -match '^v[0-9]'
    $range = if ($hasPrevious) { "$previous..HEAD" } else { 'HEAD' }
    $sections = [ordered]@{
        "What's new" = [Collections.Generic.List[string]]::new()
        'Fixes' = [Collections.Generic.List[string]]::new()
        'Other changes' = [Collections.Generic.List[string]]::new()
    }
    $commits = git log --first-parent --reverse '--format=%H%x09%s' $range -- @releaseInputs
    foreach ($entry in $commits) {
        $commit, $title = $entry -split "`t", 2
        $bullets = @(Read-ReleaseBullets $commit)
        if ($bullets.Count) {
            foreach ($bullet in $bullets) { $sections[$bullet.Section].Add($bullet.Text) }
        } else {
            $section = switch -Regex ($title) {
                '^fix(es|ed)?\b' { 'Fixes'; break }
                '^(feat|add|introduce|support)\b' { "What's new"; break }
                default { 'Other changes' }
            }
            $summary = $title -replace '^(feat|fix)(\([^)]+\))?!?:\s*', ''
            $sections[$section].Add("- $summary")
        }
    }

    $blocks = foreach ($section in $sections.Keys) {
        if ($sections[$section].Count) {
            "## $section`n`n" + ($sections[$section] -join "`n")
        }
    }
    if ($hasPrevious) {
        $blocks = @($blocks) + "[Full changelog](https://github.com/$Repository/compare/$previous...$Tag)"
    }
    return $blocks -join "`n`n"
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
    'WriteNotes' {
        $notes = Get-ReleaseNotes -Tag $env:RELEASE_TAG -Repository $env:GITHUB_REPOSITORY
        $notes | Set-Content -LiteralPath "$env:RUNNER_TEMP/release-notes.md" -Encoding utf8NoBOM
    }
}
