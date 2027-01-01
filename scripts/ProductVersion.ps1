function Assert-ProductVersion([string] $Path, [string] $Expected) {
    # Inno Setup pads the version resources with spaces.
    $info = (Get-Item -LiteralPath $Path -ErrorAction Stop).VersionInfo
    $product = $info.ProductName.TrimEnd()
    $version = $info.ProductVersion.TrimEnd()
    if ($product -cne 'FolderDock' -or $version -cne $Expected) {
        throw "Expected FolderDock $Expected in $Path, found '$product $version'."
    }
    Write-Host "Verified $product $version in $Path."
}
