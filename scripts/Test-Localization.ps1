[CmdletBinding()]
param(
    [Parameter(Mandatory)] [xml] $ResourceIndex,
    [switch] $ExpectPullRequest
)

$ErrorActionPreference = 'Stop'
$root = Join-Path $PSScriptRoot '../Strings'

function Read-Translations([string] $File) {
    $document = [xml][IO.File]::ReadAllText($File)
    $strings = [Collections.Generic.Dictionary[string,string]]::new([StringComparer]::Ordinal)
    foreach ($entry in $document.root.data) {
        $key = $entry.GetAttribute('name')
        $value = $entry.SelectSingleNode('value').InnerText
        if (!$key -or [string]::IsNullOrWhiteSpace($value)) { throw "$File has an empty key or value at '$key'." }
        if (!$strings.TryAdd($key, $value)) { throw "$File repeats '$key'." }
    }
    if (!$strings.Count) { throw "No translations in $File." }
    return $strings
}

function Get-Arguments([string] $Value) {
    # Translators may change the order, but must keep every format argument.
    $null = [Text.CompositeFormat]::Parse($Value)
    return ([regex]::Matches($Value, '\{[0-9]+\}').Value | Sort-Object) -join ','
}

function Assert-Translations($Source, $Translation, [string] $File) {
    if ($Source.Count -ne $Translation.Count) { throw "Wrong number of keys in $File." }
    foreach ($key in $Source.Keys) {
        if (!$Translation.ContainsKey($key)) { throw "Missing $key in $File." }
        if ((Get-Arguments $Source[$key]) -cne (Get-Arguments $Translation[$key])) {
            throw "Incorrect format arguments for $key in $File."
        }
    }
}

function Get-IndexedStrings([string] $Key) {
    $values = @{}
    foreach ($candidate in $ResourceIndex.SelectNodes("//NamedResource[@name='$Key']/Candidate")) {
        $language = $candidate.SelectSingleNode("QualifierSet/Qualifier[@name='Language']").GetAttribute('value')
        $values.Add($language, $candidate.SelectSingleNode('Value').InnerText)
    }
    return $values
}

function Assert-Language([string] $Tag, $Strings) {
    $direction = if ($Tag -in 'ar', 'fa', 'he', 'ps', 'ur') { 'RightToLeft' } else { 'LeftToRight' }
    if ($Strings['WindowContent.FlowDirection'] -cne $direction) { throw "Incorrect layout direction for $Tag." }
    foreach ($key in 'ManagerIntro.Text', 'AutoInstall_Help', 'Preview_Help') {
        if ($Tag -ne 'en-US' -and $Strings[$key] -ceq $english[$key]) { throw "Untranslated $key in $Tag." }
    }
    $find = if ($Tag -eq 'de') { 'Strg+F' } else { 'Ctrl+F' }
    $close = if ($Tag -eq 'fr') { 'Échap' } else { 'Esc' }
    if (!$Strings['Search_ResultLimit'].Contains('500') -or
        !$Strings['Search_Placeholder'].Contains($find) -or
        !$Strings['Tooltip_ClosePopup'].Contains($close)) { throw "Wrong limit or shortcut in $Tag." }
    if ($indexedSearch[$Tag] -cne $Strings['Search_Placeholder']) { throw "Wrong search text for $Tag in FolderDock.pri." }
}

$english = Read-Translations "$root/language-en-US/Resources.resw"
$englishLabels = Read-Translations "$root/language-en-US/PullRequest.resw"
$indexedSearch = Get-IndexedStrings 'Search_Placeholder'
$indexedLabels = Get-IndexedStrings 'Build_TestPullRequest'
$folders = Get-ChildItem -LiteralPath $root -Directory
foreach ($folder in $folders) {
    $tag = $folder.Name -replace '^language-', ''
    $strings = Read-Translations "$root/language-$tag/Resources.resw"
    $labels = Read-Translations "$root/language-$tag/PullRequest.resw"
    Assert-Translations $english $strings "$tag/Resources.resw"
    Assert-Translations $englishLabels $labels "$tag/PullRequest.resw"
    Assert-Language $tag $strings
    if ($ExpectPullRequest -and $indexedLabels[$tag] -cne $labels['Build_TestPullRequest']) {
        throw "Wrong test build label for $tag in FolderDock.pri."
    }
}
Write-Host "Verified $($folders.Count) locales, each with $($english.Count) app strings and $($englishLabels.Count) PR label(s)."
