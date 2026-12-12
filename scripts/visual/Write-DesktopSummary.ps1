$ErrorActionPreference = 'Stop'
if ($env:REPORT_URL) { "[Open interactive report]($env:REPORT_URL)" >> $env:GITHUB_STEP_SUMMARY }
if ($env:VIDEO_URL) { "[Watch the recording]($env:VIDEO_URL)" >> $env:GITHUB_STEP_SUMMARY }
"" >> $env:GITHUB_STEP_SUMMARY
$table = Join-Path "$env:RUNNER_TEMP/$env:EVIDENCE_NAME" 'visual-summary.md'
if (Test-Path -LiteralPath $table) { Get-Content -LiteralPath $table -Raw >> $env:GITHUB_STEP_SUMMARY }
