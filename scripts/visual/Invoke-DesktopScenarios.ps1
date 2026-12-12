$ErrorActionPreference = 'Stop'
$directory = [IO.Directory]::CreateDirectory("$env:RUNNER_TEMP/$env:EVIDENCE_NAME").FullName
[DateTime]::UtcNow.ToString('o') | Set-Content -LiteralPath (Join-Path $directory 'started-utc.txt')
powershell.exe -NoProfile -STA -ExecutionPolicy RemoteSigned -File "$PSScriptRoot/Invoke-VisualTests.ps1" -AppPath "$env:RUNNER_TEMP/$env:PUBLISH_DIR/FolderDock.exe" -OutputPath $directory -RequireTwoMonitors -SkipScreenshotReport
exit $LASTEXITCODE
