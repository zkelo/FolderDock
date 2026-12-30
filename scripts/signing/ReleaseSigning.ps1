function Assert-SigningConfiguration {
    $missing = @()
    if ($env:HAS_SIGNPATH_ORG -ne 'true') { $missing += 'SIGNPATH_ORG_ID' }
    if ($env:HAS_SIGNPATH_TOKEN -ne 'true') { $missing += 'SIGNPATH_API_TOKEN' }
    if ($missing.Count) {
        throw "Cannot sign this release. Configure the GitHub Actions secrets $($missing -join ', ') and rerun the failed job."
    }
}

function Assert-SigningEvidence($Evidence, [string] $Version) {
    $name = $Evidence.Name
    if ($Evidence.Status -ne 'Valid' -or $Evidence.Type -ne 'Authenticode') {
        throw "Invalid Authenticode signature on $name ($($Evidence.Status))."
    }
    if ($Evidence.Publisher -cne 'SignPath Foundation' -or !$Evidence.Timestamped) {
        throw "Expected a timestamped SignPath Foundation signature on $name."
    }
    if ($Evidence.Product.TrimEnd() -cne 'FolderDock' -or $Evidence.Version.TrimEnd() -cne $Version) {
        throw "Expected FolderDock $Version in the version resources of $name."
    }
}

function Assert-ReleaseSignature([string] $Path, [string] $Version) {
    $file = Get-Item -LiteralPath $Path -ErrorAction Stop
    $signature = Get-AuthenticodeSignature -LiteralPath $file.FullName -ErrorAction Stop
    $publisher = if ($signature.SignerCertificate) {
        $signature.SignerCertificate.GetNameInfo(
            [System.Security.Cryptography.X509Certificates.X509NameType]::SimpleName, $false)
    }
    $evidence = @{
        Name = $file.Name
        Status = $signature.Status
        Type = $signature.SignatureType
        Publisher = $publisher
        Timestamped = $null -ne $signature.TimeStamperCertificate
        Product = $file.VersionInfo.ProductName
        Version = $file.VersionInfo.ProductVersion
    }
    Assert-SigningEvidence $evidence $Version
    Write-Host "Verified $($file.Name) $Version signed by $publisher ($($signature.SignerCertificate.Thumbprint))."
}
