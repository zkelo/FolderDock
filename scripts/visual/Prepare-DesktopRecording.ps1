$ErrorActionPreference = 'Stop'
$directory = "$env:RUNNER_TEMP/$env:EVIDENCE_NAME"
$video = Join-Path $directory 'FolderDock UI tests.mp4'
$checkpoint = Join-Path $directory 'scenarios.checkpoint.json'
if (Test-Path -LiteralPath $checkpoint) {
  $results = @(Get-Content -LiteralPath $checkpoint -Raw | ConvertFrom-Json)
  foreach ($result in $results) {
    if ($result.Status -eq 'Running') {
      $result.Status = 'Failed'
      $result.Detail = 'The desktop test host exited before this scenario completed.'
      Write-Host "$($result.Name) - $($result.Status): $($result.Detail)"
    }
  }
  ConvertTo-Json -InputObject $results -Depth 5 | Set-Content -LiteralPath "$directory/scenarios.json" -Encoding UTF8
  "The desktop run stopped early. The report shows the interrupted scenario as failed." >> $env:GITHUB_STEP_SUMMARY
  if (!(Test-Path -LiteralPath $video -PathType Leaf) -and (Get-Command ffmpeg.exe -ErrorAction SilentlyContinue)) {
    python "$PSScriptRoot/recordings.py" $directory
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
  }
}
if (Test-Path -LiteralPath $video -PathType Leaf) {
  "path=$video" >> $env:GITHUB_OUTPUT
}
