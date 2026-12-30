# Run in Windows PowerShell for the native Appx module on the hosted runner.
$ErrorActionPreference = 'Stop'
$baseUrl = 'https://github.com/microsoft/winget-cli/releases/download/v1.30.320'

function Get-VerifiedFile([string] $Name, [string] $Sha256) {
    $path = Join-Path $env:RUNNER_TEMP $Name
    curl.exe --fail --silent --show-error --location --retry 3 "$baseUrl/$Name" --output $path
    if ($LASTEXITCODE -or (Get-FileHash -LiteralPath $path).Hash -ne $Sha256) {
        throw "Failed to verify $Name."
    }
    return $path
}

if ((Get-Command winget.exe -ErrorAction SilentlyContinue) -and
    [version]((winget --version).TrimStart('v')) -ge [version]'1.28.0') { return }

$bundle = Get-VerifiedFile 'Microsoft.DesktopAppInstaller_8wekyb3d8bbwe.msixbundle' 'b2e5161a4e767b18965712a709ddb1b9c01e277a315deb0e125637fa2e627a3c'
$archive = Get-VerifiedFile 'DesktopAppInstaller_Dependencies.zip' '30201a7a84d2204ec2f22729794f86f726cde5c6f33437d1e54a2bc113b500a0'
$directory = Join-Path $env:RUNNER_TEMP 'WinGetDependencies'
Expand-Archive -LiteralPath $archive -DestinationPath $directory
$dependencies = Get-ChildItem "$directory\$env:RUNNER_ARCH\*" -Include *.appx, *.msix -File
Add-AppxPackage -Path $bundle -DependencyPath $dependencies.FullName -ForceApplicationShutdown
(Get-AppxPackage Microsoft.DesktopAppInstaller).InstallLocation | Out-File -FilePath $env:GITHUB_PATH -Encoding utf8 -Append
