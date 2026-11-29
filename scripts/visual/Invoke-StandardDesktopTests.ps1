# Runs the same checks on a disposable GitHub-hosted desktop as a local standard user.
[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string] $AppPath,
    [Parameter(Mandatory)] [string] $OutputPath,
    [int] $ExpectedSession = -1,
    [string] $RecorderDirectory
)

$ErrorActionPreference = 'Stop'
$AppPath = (Resolve-Path -LiteralPath $AppPath).Path
$OutputPath = [IO.Path]::GetFullPath($OutputPath)
$currentSession = [Diagnostics.Process]::GetCurrentProcess().SessionId

if ($ExpectedSession -ge 0) {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = [Security.Principal.WindowsPrincipal]::new($identity)
    if ($principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator) -or
        $currentSession -ne $ExpectedSession -or $currentSession -eq 0) {
        throw 'The test process must run as a standard user in the interactive runner session.'
    }

    # Secondary logon does not always replace the caller's profile environment.
    $env:USERPROFILE = [Environment]::GetFolderPath('UserProfile')
    $env:LOCALAPPDATA = [Environment]::GetFolderPath('LocalApplicationData')
    $env:APPDATA = [Environment]::GetFolderPath('ApplicationData')
    $env:TEMP = [IO.Directory]::CreateDirectory((Join-Path $env:LOCALAPPDATA 'Temp')).FullName
    $env:TMP = $env:TEMP
    $env:FOLDERDOCK_STANDARD_DESKTOP = 'true'
    if ($RecorderDirectory) { $env:PATH = $RecorderDirectory + ';' + $env:PATH }
    Write-Host "Running visual checks as a standard account in desktop session $currentSession."
    & "$PSScriptRoot/Invoke-VisualTests.ps1" -AppPath $AppPath -OutputPath $OutputPath
    exit $LASTEXITCODE
}

if ($env:GITHUB_ACTIONS -ne 'true' -or $env:RUNNER_ENVIRONMENT -ne 'github-hosted') {
    throw 'This entry point provisions a temporary test user only on a disposable GitHub-hosted runner.'
}
if ($currentSession -eq 0) { throw 'The runner must have an interactive desktop.' }
$OutputPath = [IO.Directory]::CreateDirectory($OutputPath).FullName
$nonce = [guid]::NewGuid().ToString('N')
$userName = 'fdci' + $nonce.Substring(0, 12)
$randomBytes = New-Object byte[] 32
$generator = [Security.Cryptography.RandomNumberGenerator]::Create()
try { $generator.GetBytes($randomBytes) } finally { $generator.Dispose() }
$password = ConvertTo-SecureString ('aA1!' + [Convert]::ToBase64String($randomBytes)) -AsPlainText -Force
[Array]::Clear($randomBytes, 0, $randomBytes.Length)

function Grant-TestDirectoryAccess([string] $Path, [Security.AccessControl.FileSystemRights] $Rights) {
    $acl = Get-Acl -LiteralPath $Path
    $rule = [Security.AccessControl.FileSystemAccessRule]::new(
        $account.SID, $Rights, 'ContainerInherit,ObjectInherit', 'None', 'Allow')
    $acl.AddAccessRule($rule)
    Set-Acl -LiteralPath $Path -AclObject $acl
}

$stdout = Join-Path $env:RUNNER_TEMP ("visual-$nonce-stdout.txt")
$stderr = Join-Path $env:RUNNER_TEMP ("visual-$nonce-stderr.txt")
try {
    $account = New-LocalUser -Name $userName -Password $password -Description 'Ephemeral FolderDock UI tests'
    $users = Get-LocalGroup -SID 'S-1-5-32-545'
    if (!(Get-LocalGroupMember -Group $users | Where-Object { $_.SID -eq $account.SID })) {
        Add-LocalGroupMember -Group $users -Member $account
    }
    Grant-TestDirectoryAccess $PSScriptRoot 'ReadAndExecute'
    Grant-TestDirectoryAccess (Split-Path $AppPath) 'ReadAndExecute'
    Grant-TestDirectoryAccess $OutputPath 'Modify'
    $argsForChild = @('-NoLogo', '-NoProfile', '-STA', '-ExecutionPolicy', 'RemoteSigned',
        '-File', ('"' + $PSCommandPath + '"'), '-AppPath', ('"' + $AppPath + '"'),
        '-OutputPath', ('"' + $OutputPath + '"'), '-ExpectedSession', $currentSession)
    $encoder = Get-Command ffmpeg.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($encoder) {
        $bin = Split-Path $encoder.Source
        if ($bin.StartsWith($env:RUNNER_TEMP.TrimEnd('\') + '\', [StringComparison]::OrdinalIgnoreCase)) {
            Grant-TestDirectoryAccess $bin 'ReadAndExecute'
        }
        $argsForChild += @('-RecorderDirectory', ('"' + $bin + '"'))
    }

    $qualifiedName = "$env:COMPUTERNAME\$userName"
    $credential = [Management.Automation.PSCredential]::new($qualifiedName, $password)
    $process = Start-Process -FilePath "$PSHOME\powershell.exe" -Credential $credential -LoadUserProfile -PassThru -WindowStyle Hidden -WorkingDirectory $PSScriptRoot -ArgumentList $argsForChild -RedirectStandardOutput $stdout -RedirectStandardError $stderr
    if (!$process.WaitForExit(1200000)) { throw 'Standard-user desktop checks exceeded 20 minutes.' }
    $process.WaitForExit()
    if ($process.ExitCode -ne 0 -or !(Test-Path -LiteralPath (Join-Path $OutputPath 'scenarios.json'))) {
        throw "Standard-user visual checks failed (exit code $($process.ExitCode))."
    }
} finally {
    foreach ($log in @($stdout, $stderr)) {
        if (Test-Path -LiteralPath $log) { Get-Content -LiteralPath $log | Out-Host }
    }
    if ($account) {
        # Only processes started by this newly created account belong to this test.
        Get-Process -IncludeUserName -ErrorAction SilentlyContinue |
            Where-Object { $_.UserName -eq "$env:COMPUTERNAME\$userName" } |
            Stop-Process -Force -ErrorAction SilentlyContinue
        Remove-LocalUser -SID $account.SID
    }
    $password.Dispose()
}
