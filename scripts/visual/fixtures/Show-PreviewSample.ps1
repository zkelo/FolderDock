param([Parameter(Mandatory)] [string] $FilePath)

# The title exposes the exact argument to UI Automation and the body shows the file contents.
$contents = [IO.File]::ReadAllText($FilePath)
$null = (New-Object -ComObject WScript.Shell).Popup($contents, 20, $FilePath, 0x10040)
