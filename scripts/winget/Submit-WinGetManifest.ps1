$ErrorActionPreference = 'Stop'
if (!$env:WINGET_CREATE_GITHUB_TOKEN) { throw 'Set the WINGET_TOKEN repository secret and rerun this job.' }
./wingetcreate.exe submit --no-open --prtitle "$env:PR_TITLE" ./manifests
