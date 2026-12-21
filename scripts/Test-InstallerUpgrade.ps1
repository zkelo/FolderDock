[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string] $Installer,
    [string] $ExpectedVersion
)

$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/InstallerTestSupport.ps1"
Assert-InstallerTestEnvironment

$runKey = 'Software\Microsoft\Windows\CurrentVersion\Run'
$approvalKey = 'Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run'
$preferencesKey = 'Software\FolderDock'
function Get-CurrentUserValue([string] $Key, [string] $Name) {
    [Microsoft.Win32.Registry]::GetValue("HKEY_CURRENT_USER\$Key", $Name, $null)
}

if ($null -ne (Get-CurrentUserValue $runKey 'FolderDock') -or
    $null -ne (Get-CurrentUserValue $approvalKey 'FolderDock') -or
    $null -ne (Get-CurrentUserValue $preferencesKey 'StartupConfigured')) {
    throw 'The installer upgrade check requires a clean Windows runner.'
}

$installerPath = (Resolve-Path -LiteralPath $Installer).Path
$root = Join-Path $env:ProgramFiles ("FolderDock-upgrade-test-" + [Guid]::NewGuid().ToString('N'))
$first = Join-Path $root 'original'
$second = Join-Path $root 'upgraded'

function Install-InDirectory([string] $directory, [string] $language) {
    Install-TestPackage $installerPath $directory $language
    $registeredLanguage = Get-ItemPropertyValue -LiteralPath "HKLM:\$folderDockUninstallKey" -Name 'Inno Setup: Language'
    if ($registeredLanguage -cne $language) {
        throw "Expected installer language '$language', found '$registeredLanguage'."
    }
    Write-Host "Verified installer language '$language'."
    if (!(Test-Path -LiteralPath (Join-Path $directory 'FolderDock.exe') -PathType Leaf)) {
        throw "FolderDock was not installed at $directory."
    }
    if ($ExpectedVersion) {
        $displayVersion = Get-ItemPropertyValue -LiteralPath "HKLM:\$folderDockUninstallKey" -Name 'DisplayVersion'
        if ($displayVersion -cne $ExpectedVersion) {
            throw "Expected installed version '$ExpectedVersion', found '$displayVersion'."
        }
    }
    $registered = (Get-ItemPropertyValue -LiteralPath "HKLM:\$folderDockUninstallKey" -Name 'UninstallString').Trim('"')
    if ([IO.Path]::GetDirectoryName($registered) -ne $directory) {
        throw "The installer registered a different installation directory: $registered."
    }
}

Install-InDirectory $first 'chinesesimplified'
$firstCommand = '"{0}\FolderDock.exe" --background' -f $first
$secondCommand = '"{0}\FolderDock.exe" --background' -f $second
# Simulate an existing login registration disabled in Windows Startup Apps.
[byte[]] $disabled = @(3, 0, 0, 0) + [BitConverter]::GetBytes([DateTime]::UtcNow.ToFileTimeUtc())
try {
    [Microsoft.Win32.Registry]::SetValue("HKEY_CURRENT_USER\$runKey", 'FolderDock', $firstCommand)
    [Microsoft.Win32.Registry]::SetValue("HKEY_CURRENT_USER\$preferencesKey", 'StartupConfigured', 1)
    [Microsoft.Win32.Registry]::SetValue("HKEY_CURRENT_USER\$approvalKey", 'FolderDock', $disabled)

    Install-InDirectory $second 'pashto'
    if (Test-Path -LiteralPath (Join-Path $first 'FolderDock.exe')) {
        throw 'The upgrade left the previous application installed.'
    }
    $command = Get-CurrentUserValue $runKey 'FolderDock'
    [byte[]] $approval = Get-CurrentUserValue $approvalKey 'FolderDock'
    if ($null -eq $approval) { throw 'The Windows startup choice was removed.' }
    if ($command -cne $secondCommand -or [Convert]::ToHexString($approval) -ne [Convert]::ToHexString($disabled)) {
        throw 'The upgrade did not migrate the login command while preserving the Windows startup choice.'
    }

    Remove-TestInstallation $second
    if ($null -ne (Get-CurrentUserValue $runKey 'FolderDock') -or
        $null -ne (Get-CurrentUserValue $preferencesKey 'StartupConfigured')) {
        throw 'Uninstall left the login startup registration in place.'
    }
} finally {
    # All three values were absent in preflight. Remove only data created by this smoke test.
    Remove-ItemProperty -LiteralPath "HKCU:\$approvalKey" -Name FolderDock -ErrorAction SilentlyContinue
    Remove-ItemProperty -LiteralPath "HKCU:\$runKey" -Name FolderDock -ErrorAction SilentlyContinue
    Remove-ItemProperty -LiteralPath "HKCU:\$preferencesKey" -Name StartupConfigured -ErrorAction SilentlyContinue
}
