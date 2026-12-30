$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/ReleaseSigning.ps1"

function Assert-Rejected([scriptblock] $Check, [string] $Expected) {
    try { & $Check }
    catch {
        if ($_.Exception.Message -like $Expected) { return }
        throw
    }
    throw "Signing policy accepted invalid input. Expected: $Expected"
}

# Only the boolean indicators are passed to preflight. This test never reads signing credentials.
$env:HAS_SIGNPATH_ORG = 'false'
$env:HAS_SIGNPATH_TOKEN = 'false'
Assert-Rejected { Assert-SigningConfiguration } '*SIGNPATH_ORG_ID, SIGNPATH_API_TOKEN*'
$env:HAS_SIGNPATH_TOKEN = 'true'
Assert-Rejected { Assert-SigningConfiguration } '*SIGNPATH_ORG_ID*'
$env:HAS_SIGNPATH_ORG = 'true'
Assert-SigningConfiguration
$env:HAS_SIGNPATH_TOKEN = 'false'
Assert-Rejected { Assert-SigningConfiguration } '*SIGNPATH_API_TOKEN*'

# Exercise the policy separately from Windows trust validation.
$valid = @{
    Name = 'FolderDock.exe'
    Status = 'Valid'
    Type = 'Authenticode'
    Publisher = 'SignPath Foundation'
    Timestamped = $true
    Product = 'FolderDock'
    Version = '1.2.3 '
}
Assert-SigningEvidence $valid '1.2.3'
foreach ($status in 'NotSigned', 'HashMismatch', 'NotTrusted', 'UnknownError') {
    $sample = $valid.Clone()
    $sample.Status = $status
    Assert-Rejected { Assert-SigningEvidence $sample '1.2.3' } "*($status)*"
}
$cases = @{
    Type = @('Catalog', 'Invalid Authenticode*')
    Publisher = @('Other publisher', 'Expected a timestamped*')
    Timestamped = @($false, 'Expected a timestamped*')
    Product = @('Another product', 'Expected FolderDock*')
    Version = @('1.2.2', 'Expected FolderDock*')
}
foreach ($field in $cases.Keys) {
    $sample = $valid.Clone()
    $sample[$field] = $cases[$field][0]
    Assert-Rejected { Assert-SigningEvidence $sample '1.2.3' } $cases[$field][1]
}

# A real, trusted Windows signature alone must not pass for a FolderDock release.
$shell = "$PSHOME/pwsh.exe"
$windowsSignature = Get-AuthenticodeSignature -LiteralPath $shell
if ($windowsSignature.Status -ne 'Valid') { throw 'The PowerShell test fixture must be trusted.' }
$expected = if ($windowsSignature.SignatureType -eq 'Authenticode') {
    'Expected a timestamped SignPath Foundation*'
} else {
    'Invalid Authenticode*'
}
Assert-Rejected { Assert-ReleaseSignature $shell '1.2.3' } $expected
Write-Host 'Verified release preflight, publisher, timestamp, product, version and signature policy.'
