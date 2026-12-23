param(
    [ValidateSet('Install', 'Uninstall')]
    [string]$Action = 'Install'
)
$ErrorActionPreference = 'Stop'

# Script is installed into <install dir>\resources and invoked with cwd = install dir.
$installDir = Split-Path -Parent $PSScriptRoot
$exePath = Join-Path $installDir 'digestly.exe'
$workDir = $installDir

$desktopDir = [Environment]::GetFolderPath('Desktop')
$programsDir = [Environment]::GetFolderPath('Programs')
$desktopLnk = Join-Path $desktopDir 'digestly.lnk'
$startMenuLnk = Join-Path $programsDir 'digestly.lnk'

$ws = New-Object -ComObject WScript.Shell

function Set-DigestlyShortcut([string]$Path) {
    $s = $ws.CreateShortcut($Path)
    $s.TargetPath = $exePath
    $s.WorkingDirectory = $workDir
    $s.Description = 'digestly'
    $s.IconLocation = "$exePath,0"
    $s.Save()
}

if ($Action -eq 'Install') {
    if (-not (Test-Path -LiteralPath $exePath)) { throw "target exe not found: $exePath" }
    New-Item -ItemType Directory -Force -Path $desktopDir, $programsDir | Out-Null
    Set-DigestlyShortcut $desktopLnk
    Set-DigestlyShortcut $startMenuLnk

    # Clean up shortcuts created by older per-machine MSI versions so there are no duplicates.
    $legacyDir = Join-Path $env:ProgramData 'Microsoft\Windows\Start Menu\Programs\digestly'
    $legacyPaths = @(
        (Join-Path $env:ProgramData 'Desktop\digestly.lnk'),
        (Join-Path $legacyDir 'digestly.lnk')
    )
    foreach ($p in $legacyPaths) {
        if (Test-Path -LiteralPath $p) {
            try {
                $existing = $ws.CreateShortcut($p)
                if ($existing.TargetPath -like '*\digestly.exe') {
                    Remove-Item -LiteralPath $p -Force -ErrorAction Stop
                }
            } catch { }
        }
    }
    if ((Test-Path -LiteralPath $legacyDir) -and -not (Get-ChildItem -LiteralPath $legacyDir -Force -ErrorAction SilentlyContinue)) {
        Remove-Item -LiteralPath $legacyDir -Force -ErrorAction SilentlyContinue
    }
} else {
    foreach ($p in @($desktopLnk, $startMenuLnk)) {
        if (Test-Path -LiteralPath $p) {
            Remove-Item -LiteralPath $p -Force -ErrorAction SilentlyContinue
        }
    }
}
