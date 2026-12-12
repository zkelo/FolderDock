$ErrorActionPreference = 'Stop'
$started = [DateTime]::Parse((Get-Content -LiteralPath "$env:RUNNER_TEMP/$env:EVIDENCE_NAME/started-utc.txt"))
$events = @(Get-WinEvent -FilterHashtable @{ LogName = 'Application'; StartTime = $started; Id = 1000, 1001, 1026 } -MaxEvents 30 -ErrorAction SilentlyContinue)
$crashes = @($events | Where-Object { $_.Message -match 'powershell\.exe|FolderDock\.exe|explorer\.exe|ffmpeg\.exe' })
$crashes | Select-Object TimeCreated, Id, ProviderName, Message | Format-List | Out-String -Width 240 | Write-Host
if (!$crashes.Count) { Write-Host 'No matching application crash events were recorded during this desktop run.' }
