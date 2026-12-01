$ErrorActionPreference = 'Stop'

# Screen.AllScreens is cached by WinForms. Probe the interactive desktop in a new
# process each time so a single-screen result cannot outlive a topology change.
$screenProbe = @'
$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Windows.Forms
$screens = [System.Windows.Forms.Screen]::AllScreens
$primary = [System.Windows.Forms.Screen]::PrimaryScreen
foreach ($screen in $screens) {
    Write-Host "$($screen.DeviceName) $($screen.Bounds) primary=$($screen.Primary)"
}
foreach ($screen in $screens) {
    if (!$screen.Primary -and $screen.Bounds.Width -gt 0 -and $screen.Bounds.Height -gt 0 -and
        !$screen.Bounds.IntersectsWith($primary.Bounds)) { exit 0 }
}
exit 2
'@
$probeCommand = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($screenProbe))

function Invoke-DisplayCommand {
    param([string]$File, [string[]]$Arguments)
    $process = Start-Process -FilePath $File -ArgumentList $Arguments -PassThru -NoNewWindow
    try {
        if (!$process.WaitForExit(30000)) {
            $process.Kill()
            throw "$File timed out."
        }
        return $process.ExitCode
    }
    finally {
        $process.Dispose()
    }
}

function Test-ExtendedDesktop {
    $shell = Join-Path $env:SystemRoot 'System32/WindowsPowerShell/v1.0/powershell.exe'
    $result = Invoke-DisplayCommand $shell @('-NoProfile', '-NonInteractive', '-EncodedCommand', $probeCommand)
    if ($result -eq 2) { return $false }
    if ($result -ne 0) { throw "Display enumeration failed (exit $result)." }
    return $true
}

if (Test-ExtendedDesktop) { return }

$directory = Join-Path $env:RUNNER_TEMP "folderdock-display-$([Guid]::NewGuid())"
$null = New-Item -ItemType Directory -Path $directory
$archive = Join-Path $directory 'driver.zip'
$uri = 'https://github.com/rustdesk-org/rdev/releases/download/usbmmidd_v2/usbmmidd_v2.zip'
Invoke-WebRequest -UseBasicParsing -Uri $uri -OutFile $archive -TimeoutSec 60
$expectedHash = '629b51e9944762bae73948171c65d09a79595cf4c771a82ebc003fbba5b24f51'
if ((Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash -ne $expectedHash) {
    throw 'The downloaded virtual display driver has an unexpected SHA-256 digest.'
}
Expand-Archive -LiteralPath $archive -DestinationPath $directory
$installers = @(Get-ChildItem -LiteralPath $directory -Filter deviceinstaller64.exe -File -Recurse)
if ($installers.Count -ne 1) { throw 'Expected one x64 display driver installer in the archive.' }
$installer = $installers[0]
Push-Location $installer.DirectoryName
try {
    if (!(Test-Path -LiteralPath usbmmIdd.inf -PathType Leaf)) { throw 'Missing usbmmIdd.inf.' }
    $result = Invoke-DisplayCommand $installer.FullName @('install', 'usbmmIdd.inf', 'usbmmidd')
    if ($result -ne 0) { throw "Display driver installation failed (exit $result)." }

    $deadline = [DateTime]::UtcNow.AddSeconds(40)
    do {
        $adapter = Get-CimInstance Win32_PnPEntity -Filter "PNPClass='Display'" -OperationTimeoutSec 5 |
            Where-Object { $_.HardwareID -contains 'usbmmidd' -and $_.ConfigManagerErrorCode -eq 0 }
        if ($adapter) { break }
        Start-Sleep -Seconds 1
    } while ([DateTime]::UtcNow -lt $deadline)
    if (!$adapter) { throw 'The virtual display adapter did not become ready.' }

    # Some headless VMs use the first virtual monitor as their primary display.
    foreach ($attempt in 1..2) {
        $result = Invoke-DisplayCommand $installer.FullName @('enableidd', '1')
        if ($result -ne 0) { throw "Virtual monitor creation failed (exit $result)." }
        $deadline = [DateTime]::UtcNow.AddSeconds(20)
        do {
            if (Test-ExtendedDesktop) { return }
            $null = Invoke-DisplayCommand "$env:SystemRoot/System32/DisplaySwitch.exe" @('/extend')
            Start-Sleep -Seconds 2
        } while ([DateTime]::UtcNow -lt $deadline)
    }
    if (!(Test-ExtendedDesktop)) { throw 'Windows did not expose a primary and a separate secondary desktop.' }
}
finally {
    Pop-Location
}
