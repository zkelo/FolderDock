param(
    [Parameter(Mandatory)]
    [ValidateSet('Configuration', 'Retained', 'Application', 'Installer')]
    [string] $Stage
)

$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/ReleaseSigning.ps1"

switch ($Stage) {
    'Configuration' {
        Assert-SigningConfiguration
    }
    'Retained' {
        foreach ($name in $env:RETAINED -split '\r?\n') {
            gh release download "v$env:RELEASE_VERSION" --pattern $name --dir "$env:RUNNER_TEMP"
            if ($LASTEXITCODE) { throw "Could not download $name." }
            Assert-ReleaseSignature (Join-Path $env:RUNNER_TEMP $name) $env:RELEASE_VERSION
        }
    }
    'Application' {
        foreach ($arch in 'x64', 'arm64') {
            $app = "bin/$arch/Release/$env:TFM/win-$arch/publish/FolderDock.exe"
            Copy-Item -LiteralPath "signed-exe/$arch/FolderDock.exe" -Destination $app -Force
            Assert-ReleaseSignature $app $env:RELEASE_VERSION
        }
    }
    'Installer' {
        foreach ($arch in 'x64', 'arm64') {
            $name = "FolderDock-Setup-$env:RELEASE_VERSION-$arch.exe"
            Copy-Item -LiteralPath "signed-setup/$name" -Destination $name -Force
            Assert-ReleaseSignature $name $env:RELEASE_VERSION
        }
    }
}
