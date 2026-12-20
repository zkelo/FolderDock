[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string] $Installer,
    [Parameter(Mandatory)] [version] $Version,
    [Parameter(Mandatory)] [string] $ExpectedVersion
)

$ErrorActionPreference = 'Stop'
if ($env:RUNNER_ENVIRONMENT -ne 'github-hosted' -or !$IsWindows) {
    throw 'Background upgrades require a disposable GitHub-hosted Windows runner.'
}
$key = 'SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\{7B7C2A4E-6F1D-4A0B-9E64-3C55D1A9F0DC}_is1'
if ((Test-Path "HKLM:\$key") -or (Test-Path "HKCU:\$key") -or
    (Get-Process FolderDock -ErrorAction SilentlyContinue)) {
    throw 'The background upgrade test requires a clean runner.'
}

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
$silent = @('/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART')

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

function Invoke-Setup([string] $File, [string[]] $Arguments) {
    $log = Join-Path $build "$([IO.Path]::GetFileName($File)).log"
    $start = [Diagnostics.ProcessStartInfo]::new($File)
    $start.UseShellExecute = $false
    foreach ($arg in ($Arguments + "/LOG=$log")) { $start.ArgumentList.Add($arg) }
    $process = [Diagnostics.Process]::Start($start)
    try {
        if (!$process.WaitForExit(120000)) {
            $process.Kill($true)
            throw "Timed out waiting for $File."
        }
        if ($process.ExitCode) { throw "$File exited with code $($process.ExitCode)." }
    } catch {
        if (Test-Path -LiteralPath $log) { Get-Content -LiteralPath $log -Tail 30 | Out-Host }
        throw
    } finally { $process.Dispose() }
}

function Remove-TestInstallation {
    $uninstaller = Join-Path $installDir 'unins000.exe'
    if (!(Test-Path -LiteralPath $uninstaller)) { return }
    Invoke-Setup $uninstaller $silent

    # Inno's temporary helper outlives unins000.exe and keeps its log open.
    $log = Join-Path $build 'unins000.exe.log'
    $timer = [Diagnostics.Stopwatch]::StartNew()
    do {
        Start-Sleep -Milliseconds 250
        if ((Test-Path -LiteralPath $uninstaller) -or (Test-Path -LiteralPath $app) -or
            (Test-Path "HKLM:\$key")) { continue }
        try {
            [IO.File]::Delete($log)
            return
        } catch [IO.IOException] {
            Write-Verbose "Waiting for Inno Setup to close its log. $($_.Exception.Message)"
        }
    } while ($timer.Elapsed.TotalSeconds -lt 30)
    throw 'The test uninstaller did not finish cleanup within 30 seconds.'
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
        $installed = Get-ItemPropertyValue -LiteralPath "HKLM:\$key" -Name DisplayVersion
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
    Invoke-Setup "$build/source.exe" ($silent + @('/ALLUSERS', '/NOICONS', "/DIR=$installDir"))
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
        Remove-TestInstallation
    } finally {
        if (Test-Path -LiteralPath $data) { Remove-Item -LiteralPath $data -Recurse -Force }
        if (Test-Path -LiteralPath "$data-$id") { Move-Item -LiteralPath "$data-$id" -Destination $data }
        Remove-Item -LiteralPath $build -Recurse -Force
    }
}
