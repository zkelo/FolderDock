[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Join-Path $PSScriptRoot '../installer'

function Find-DefaultMessages {
    # Chocolatey may put a launcher on PATH instead of the compiler itself.
    $directories = @(
        (Split-Path -Parent (Get-Command iscc.exe -ErrorAction Stop).Source)
        "${env:ProgramFiles(x86)}\Inno Setup 6"
        "$env:ProgramFiles\Inno Setup 6"
    )
    foreach ($directory in $directories) {
        $file = Join-Path $directory 'Default.isl'
        if (Test-Path -LiteralPath $file -PathType Leaf) { return $file }
    }
    throw 'Cannot find Default.isl in the Inno Setup installation.'
}

function Read-Messages([string] $File) {
    $values = @{}
    foreach ($line in [IO.File]::ReadAllLines($File)) {
        if ($line -match '^\s*(\w+)\s*=(.*)$') {
            $values.Add($Matches[1], $Matches[2].Trim())
        }
    }
    return $values
}

function Get-Variables([string] $Message) {
    return ([regex]::Matches($Message, '%[0-9]+|\[\w+(?:/\w+)?\]').Value | Sort-Object) -join ','
}

function Test-Messages([string] $Tag, $Reference, $Translation) {
    $errors = foreach ($key in $Reference.Keys) {
        $message = $Translation[$key]
        if ([string]::IsNullOrWhiteSpace($message)) {
            "$Tag is missing $key."
        } elseif ($message -cmatch '%(?!n)[a-zA-Z]' -or ($Reference[$key].Contains('%n') -and !$message.Contains('%n'))) {
            "$Tag has an invalid line break in $key."
        } elseif ((Get-Variables $Reference[$key]) -cne (Get-Variables $message)) {
            "$Tag has different placeholders for $key."
        }
    }
    return $errors
}

function Get-WizardMessages {
    $values = @{}
    $inMessages = $false
    foreach ($line in [IO.File]::ReadAllLines((Find-DefaultMessages))) {
        if ($line -match '^\[(\w+)\]') { $inMessages = $Matches[1] -eq 'Messages' }
        if ($line -match '^(\w+)=(.+)$' -and ($inMessages -or $Matches[1] -in 'LaunchProgram', 'UninstallProgram')) {
            $values.Add($Matches[1], $Matches[2])
        }
    }
    return $values
}

$setup = [IO.File]::ReadAllText("$root/FolderDock.iss")
$custom = Read-Messages "$root/Languages/en-US.isl"
$wizard = Get-WizardMessages
$languages = Get-ChildItem "$PSScriptRoot/../Strings/language-*" -Directory
$problems = foreach ($folder in $languages) {
    $tag = $folder.Name.Substring('language-'.Length)
    $path = "Languages\$tag.isl"
    if (!$setup.Contains($path + '"')) { "Setup does not register $tag." }
    $messages = Read-Messages "$root/$path"
    Test-Messages $tag $custom $messages
    if ($messages.ContainsKey('LanguageID')) {
        Test-Messages $tag $wizard $messages
        if (($tag -in 'fa', 'ps', 'ur') -ne ($messages['RightToLeft'] -eq 'yes')) {
            "$tag has the wrong reading direction."
        }
    }
}
if ($problems) { throw ($problems -join [Environment]::NewLine) }
Write-Host "Verified installer messages for $($languages.Count) locales."
