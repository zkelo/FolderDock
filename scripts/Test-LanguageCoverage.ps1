[CmdletBinding()]
param([switch] $PassThru)

$ErrorActionPreference = 'Stop'
$root = Join-Path $PSScriptRoot '..'
$metadata = Get-Content -Raw -LiteralPath "$PSScriptRoot/winget/locales.json" | ConvertFrom-Json -AsHashtable
$app = @(Get-ChildItem "$root/Strings/language-*/Resources.resw" -File | ForEach-Object {
    $_.Directory.Name.Substring('language-'.Length)
})
$setup = Get-Content -Raw -LiteralPath "$root/installer/FolderDock.iss"
# Each language ends with FolderDock's own message file, after any compiler translation.
$registrations = [regex]::Matches($setup, '(?m)^Name:.*MessagesFile:.*Languages\\([\w-]+)\.isl"')
$installer = @($registrations | ForEach-Object { $_.Groups[1].Value })
$files = @(Get-ChildItem "$root/installer/Languages/*.isl" -File | ForEach-Object BaseName)

function Compare-LocaleCoverage([string] $Label, [string[]] $Codes) {
    $count = @($Codes | ForEach-Object { $_.Split('-')[0] } | Sort-Object -Unique).Count
    Write-Host "$Label has $count languages and $($Codes.Count) locales."
    if ($Label -eq 'App') { return }
    $changes = Compare-Object -ReferenceObject $app -DifferenceObject $Codes -CaseSensitive
    foreach ($change in $changes) {
        $reason = if ($change.SideIndicator -eq '<=') { 'missing' } else { 'unexpected or repeated' }
        "$Label has $reason locale $($change.InputObject) compared with the app."
    }
}

$errors = @(
    Compare-LocaleCoverage 'App' $app
    Compare-LocaleCoverage 'Installer registrations' $installer
    Compare-LocaleCoverage 'Installer files' $files
    Compare-LocaleCoverage 'WinGet search metadata' @($metadata.Keys)
    foreach ($locale in $metadata.Keys) {
        $entry = $metadata[$locale]
        if ([string]::IsNullOrWhiteSpace($entry.summary) -or $entry.summary.Length -gt 256) {
            "Missing or invalid WinGet description for $locale."
        }
        if ($entry.tags -isnot [array] -or $entry.tags.Count -notin 1..16 -or
            @($entry.tags | Sort-Object -Unique).Count -ne $entry.tags.Count) {
            "Expected 1 to 16 distinct WinGet search tags for $locale."
        }
        foreach ($tag in $entry.tags) {
            if ($tag -isnot [string] -or [string]::IsNullOrWhiteSpace($tag) -or $tag.Length -gt 40) {
                "Invalid WinGet search tag for $locale."
            }
        }
    }
)
if ($errors.Count) { throw ($errors -join [Environment]::NewLine) }
if ($PassThru) { return $metadata }
