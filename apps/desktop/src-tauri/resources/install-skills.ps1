param(
    [string]$Source = '',
    [string]$Target = ''
)
$ErrorActionPreference = 'Stop'
# Deferred MSI custom actions run with the working directory set to the install dir,
# and the script lives in <install dir>\resources.
if ([string]::IsNullOrWhiteSpace($Source)) { $Source = Join-Path $PSScriptRoot 'skills' }
if ([string]::IsNullOrWhiteSpace($Target)) { $Target = Join-Path $env:USERPROFILE '.agents\skills' }
if (-not (Test-Path -LiteralPath $Source)) { throw "skills source not found: $Source" }
New-Item -ItemType Directory -Force -Path $Target | Out-Null
Copy-Item -Path (Join-Path $Source '*') -Destination $Target -Recurse -Force
