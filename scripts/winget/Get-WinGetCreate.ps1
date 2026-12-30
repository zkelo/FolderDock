$ErrorActionPreference = 'Stop'
$uri = 'https://github.com/microsoft/winget-create/releases/download/v1.28.1.0/wingetcreate.exe'
Invoke-WebRequest -Uri $uri -OutFile wingetcreate.exe -MaximumRetryCount 3
if ((Get-FileHash wingetcreate.exe).Hash -ne '63d980ba79e97042395bd6eb5992c2db9e01e9e7a8a22958a95c288f27310413') {
    throw 'WinGetCreate SHA256 mismatch.'
}
