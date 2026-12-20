function Save-VisualFile([string] $Path) {
    $bytes = $null
    if ([IO.File]::Exists($Path)) { $bytes = [IO.File]::ReadAllBytes($Path) }
    [pscustomobject]@{ Path = $Path; Bytes = $bytes }
}

function Restore-VisualFile($Snapshot) {
    if (!$Snapshot) { return }
    if ($null -eq $Snapshot.Bytes) { [IO.File]::Delete($Snapshot.Path) }
    else { [IO.File]::WriteAllBytes($Snapshot.Path, $Snapshot.Bytes) }
}

function Save-RegistryValue([string] $KeyPath, [string] $Name) {
    $key = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey($KeyPath)
    $entry = [pscustomobject]@{ KeyPath = $KeyPath; Name = $Name; Existed = $false; Kind = $null; Value = $null }
    if ($key) {
        try {
            if ($key.GetValueNames() -contains $Name) {
                $entry.Existed = $true
                $entry.Kind = $key.GetValueKind($Name)
                $entry.Value = $key.GetValue($Name, $null, [Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
            }
        } finally { $key.Dispose() }
    }
    $entry
}

function Restore-RegistryValue($Entry) {
    $key = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey($Entry.KeyPath, $true)
    if (!$key -and $Entry.Existed) { $key = [Microsoft.Win32.Registry]::CurrentUser.CreateSubKey($Entry.KeyPath) }
    if (!$key) { return }
    try {
        if ($Entry.Existed) { $key.SetValue($Entry.Name, $Entry.Value, $Entry.Kind) }
        else { $key.DeleteValue($Entry.Name, $false) }
    } finally { $key.Dispose() }
}

function Save-VisualSettings([string] $SettingsFile) {
    $folder = [IO.Path]::GetDirectoryName($SettingsFile)
    [pscustomobject]@{
        Preferences = (Save-VisualFile $SettingsFile)
        Schedule = (Save-VisualFile (Join-Path $folder 'update-check.json'))
    }
}

function Restore-VisualSettings($Snapshot) {
    if (!$Snapshot) { return }
    try { Restore-VisualFile $Snapshot.Preferences } finally { Restore-VisualFile $Snapshot.Schedule }
}

function Invoke-WithVisualSettings([string] $SettingsFile, [scriptblock] $Action) {
    Stop-VisualApp
    $snapshot = Save-VisualSettings $SettingsFile
    try {
        & $Action $snapshot.Schedule.Path
    } catch {
        # Capture the folder or manager before restoring settings stops the process.
        Write-VisualFailureContext
        throw
    } finally {
        try { Stop-VisualApp } finally { Restore-VisualSettings $snapshot }
    }
}
