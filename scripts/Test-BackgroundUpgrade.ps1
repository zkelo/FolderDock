[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string] $Installer,
    [Parameter(Mandatory)] [version] $Version,
    [Parameter(Mandatory)] [string] $ExpectedVersion
)

$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/InstallerTestSupport.ps1"
Assert-InstallerTestEnvironment

. "$PSScriptRoot/visual/VisualDesktop.ps1"
$installerPath = (Resolve-Path -LiteralPath $Installer).Path
$id = [Guid]::NewGuid().ToString('N')
$build = Join-Path $env:RUNNER_TEMP "FolderDock-source-$id"
$installDir = Join-Path $env:ProgramFiles "FolderDock background upgrade $id"
$app = Join-Path $installDir 'FolderDock.exe'
$data = Join-Path $env:LOCALAPPDATA 'FolderDock'
$fixture = Join-Path $data 'BackgroundUpgrade'
$requests = Join-Path $fixture 'requests.txt'
$asset = "FolderDock-Setup-$Version-x64.exe"
$download = "https://github.com/zkelo/FolderDock/releases/download/v$Version/$asset"

function Build-SourceInstaller {
    $publish = Join-Path $build 'app'
    dotnet publish "$PSScriptRoot/../FolderDock.csproj" -c Release -r win-x64 `
        -p:RuntimeIdentifiers=win-x64 -p:Platform=x64 -p:Version=0.0.1 `
        -p:FolderDockUpdateFixture=true -p:PublishReadyToRun=false --output $publish
    if ($LASTEXITCODE) { throw 'Could not publish the source version.' }

    $assembly = [Text.Encoding]::ASCII.GetString([IO.File]::ReadAllBytes("$publish/FolderDock.dll"))
    if (!$assembly.Contains('ConfigureUpdateTransport')) { throw 'Missing test transport in the source app.' }

    iscc "$PSScriptRoot/../installer/FolderDock.iss" /DVersion=0.0.1 /DArch=x64 `
        "/DSourceDir=$publish" "/O$build" /Fsource
    if ($LASTEXITCODE) { throw 'Could not build the source installer.' }
}

function Publish-TestRelease {
    $digest = (Get-FileHash -LiteralPath $installerPath -Algorithm SHA256).Hash.ToLowerInvariant()
    $release = @{
        tag_name = "v$Version"
        assets = @(@{ name = $asset; browser_download_url = $download; digest = "sha256:$digest" })
    } | ConvertTo-Json -Depth 4
    [IO.File]::WriteAllText("$fixture/download-url.txt", $download)
    [IO.File]::WriteAllText("$fixture/latest.tmp", $release)
    [IO.File]::Move("$fixture/latest.tmp", "$fixture/latest.json")
}

function Wait-BackgroundApp([string] $DisplayVersion, [int] $PreviousId = 0) {
    $timer = [Diagnostics.Stopwatch]::StartNew()
    do {
        Start-Sleep -Milliseconds 150
        $process = Get-Process FolderDock -ErrorAction SilentlyContinue
        if (!$process) { continue }
        if ([DesktopProbe]::HasWinUIWindow($process.Id, $true)) {
            throw 'FolderDock opened a visible window during an unattended upgrade.'
        }
        if ($process.Id -eq $PreviousId -or ![DesktopProbe]::HasWinUIWindow($process.Id, $false)) { continue }
        $command = (Get-CimInstance Win32_Process -Filter "ProcessId=$($process.Id)").CommandLine
        if ($process.Path -ne $app -or $command -notmatch '\s--background\s*$') {
            throw "Unexpected FolderDock launch: $command"
        }
        $installed = Get-ItemPropertyValue -LiteralPath "HKLM:\$folderDockUninstallKey" -Name DisplayVersion
        if ($installed -cne $DisplayVersion) { throw "Expected $DisplayVersion, found $installed." }
        Write-Host "Running $installed in the background (PID $($process.Id)) at $app"
        return $process.Id
    } while ($timer.Elapsed.TotalSeconds -lt 120)
    throw "Timed out waiting for FolderDock $DisplayVersion to start in the background."
}

Build-SourceInstaller
# The preceding installer smoke test can leave a recent daily check in the user profile.
if (Test-Path -LiteralPath $data) { Move-Item -LiteralPath $data -Destination "$data-$id" }
try {
    [IO.Directory]::CreateDirectory($fixture) | Out-Null
    # The obsolete check preference must not block daily checks on upgraded profiles.
    [IO.File]::WriteAllText("$data/settings.json", '{"autoCheckUpdates":false,"autoInstallUpdates":true}')
    Copy-Item -LiteralPath $installerPath -Destination "$fixture/installer.exe"

    # Setup starts the source app. Only the app can download and launch the target installer.
    Install-TestPackage "$build/source.exe" $installDir
    $original = Wait-BackgroundApp '0.0.1'
    Publish-TestRelease
    $null = Wait-BackgroundApp $ExpectedVersion $original

    $expected = @(
        "$original https://api.github.com/repos/zkelo/FolderDock/releases/latest"
        "$original $download"
    )
    if (((Get-Content -LiteralPath $requests) -join '|') -cne ($expected -join '|')) {
        throw 'Expected exactly one release query and one matching installer download from the source process.'
    }
    $product = (Get-Item -LiteralPath $app).VersionInfo.ProductVersion.Split('+')[0]
    if ($product -cne $Version.ToString()) { throw "Expected application $Version, found $product." }
    Write-Host "Background update to $ExpectedVersion completed without opening the manager."
} finally {
    if (Test-Path -LiteralPath $requests) { Get-Content -LiteralPath $requests -ErrorAction Continue | Out-Host }
    try {
        if (Test-Path -LiteralPath (Join-Path $installDir 'unins000.exe')) {
            Remove-TestInstallation $installDir
        }
    } finally {
        if (Test-Path -LiteralPath $data) { Remove-Item -LiteralPath $data -Recurse -Force }
        if (Test-Path -LiteralPath "$data-$id") { Move-Item -LiteralPath "$data-$id" -Destination $data }
        Remove-Item -LiteralPath $build -Recurse -Force
    }
}
