# Prepare the official portable viewer on a disposable Windows runner.
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$version = '4.6.0'
# SHA-256 published for QuickLook-4.6.0.zip in the QL-Win/QuickLook release.
$sha256 = 'a0f6cf0bb06252ae6dd499dedd0939e68751b9ff9e38399d78b08a530cd6f975'
$folder = Join-Path $env:RUNNER_TEMP ("FolderDock-QuickLook-" + [guid]::NewGuid())
$null = New-Item -ItemType Directory -Path $folder
$archive = Join-Path $folder 'QuickLook.zip'
try {
    $url = "https://github.com/QL-Win/QuickLook/releases/download/$version/QuickLook-$version.zip"
    Invoke-WebRequest -Uri $url -OutFile $archive -TimeoutSec 90 -MaximumRetryCount 2
    if ((Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash -ne $sha256) {
        throw 'QuickLook release archive failed SHA-256 verification.'
    }
    [IO.Compression.ZipFile]::ExtractToDirectory($archive, $folder)
    $exe = Join-Path $folder 'QuickLook.exe'
    $actual = [Reflection.AssemblyName]::GetAssemblyName($exe).Version.ToString(3)
    if ($actual -ne $version -or !(Test-Path -LiteralPath (Join-Path $folder 'portable.lock'))) {
        throw "Expected portable QuickLook $version, found $actual."
    }
    "FOLDERDOCK_TEST_QUICKLOOK=$exe" | Out-File -LiteralPath $env:GITHUB_ENV -Encoding utf8 -Append
} finally {
    if (Test-Path -LiteralPath $archive) { Remove-Item -LiteralPath $archive }
}
