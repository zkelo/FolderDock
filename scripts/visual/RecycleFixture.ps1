param([switch] $RequestRestore)

function Find-RecycledFixture($Bin, [string] $SourceDirectory, [string] $FileName) {
    $baseName = [IO.Path]::GetFileNameWithoutExtension($FileName)
    $extension = [IO.Path]::GetExtension($FileName)
    foreach ($item in $Bin.Items()) {
        if ($item.ExtendedProperty('System.Recycle.DeletedFrom') -ne $SourceDirectory) { continue }
        if ($item.Name -eq $FileName -or ($item.Name -eq $baseName -and
            [IO.Path]::GetExtension([string]$item.Path) -eq $extension)) { return $item }
    }
}

function Test-RestoredFixture([string] $Path, [string] $ExpectedBytes) {
    [IO.File]::Exists($Path) -and [Convert]::ToBase64String([IO.File]::ReadAllBytes($Path)) -ceq $ExpectedBytes
}

function Restore-RecycledFixture([string] $Path, [string] $ExpectedBytes) {
    if ([IO.File]::Exists($Path)) {
        if (Test-RestoredFixture $Path $ExpectedBytes) { return }
        throw "The restore destination already contains a different file: $Path"
    }

    $start = [Diagnostics.ProcessStartInfo]::new((Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'))
    $start.UseShellExecute = $false
    $start.CreateNoWindow = $true
    $start.Arguments = '-NoProfile -NonInteractive -STA -File "{0}" -RequestRestore' -f (Join-Path $PSScriptRoot 'RecycleFixture.ps1')
    $start.EnvironmentVariables['FOLDERDOCK_RECYCLE_FIXTURE'] = $Path
    $worker = [Diagnostics.Process]::Start($start)
    try {
        # The Shell can finish the move asynchronously, including after the worker exits.
        $null = Wait-VisualCondition "the original bytes to return to $Path" {
            Test-RestoredFixture $Path $ExpectedBytes
        } 25
    } catch {
        $state = if ($worker.HasExited) { "exit code $($worker.ExitCode)" } else { 'still running' }
        throw "Recycle Bin restore worker $state. $($_.Exception.Message)"
    } finally {
        try {
            if (!$worker.WaitForExit(1500)) { $worker.Kill() }
        } finally { $worker.Dispose() }
    }
}

if ($RequestRestore) {
    $ErrorActionPreference = 'Stop'
    $path = $env:FOLDERDOCK_RECYCLE_FIXTURE
    if (![IO.Path]::IsPathRooted($path) -or [IO.File]::Exists($path)) { throw 'Expected an absent original file.' }
    $directory = [IO.Path]::GetDirectoryName($path)
    $shell = New-Object -ComObject Shell.Application
    $bin = $shell.NameSpace(10)
    $fixture = Find-RecycledFixture $bin $directory ([IO.Path]::GetFileName($path))
    if (!$fixture) { throw "The exact fixture is missing from the Recycle Bin: $path" }
    $destination = $shell.NameSpace($directory)
    if (!$destination) { throw "The original fixture folder is unavailable: $directory" }
    # Move the virtual Shell item into its original folder. Rename on collision to avoid replacing any file.
    $destination.MoveHere($fixture, (4 -bor 8 -bor 1024))
    $deadline = [Diagnostics.Stopwatch]::StartNew()
    while (![IO.File]::Exists($path) -and $deadline.Elapsed.TotalSeconds -lt 20) {
        Start-Sleep -Milliseconds 100
    }
}
