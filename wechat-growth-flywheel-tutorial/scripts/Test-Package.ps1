param(
  [ValidateSet('skeleton', 'final')]
  [string]$Phase = 'final'
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$manifestPath = Join-Path $root 'package-manifest.json'
$manifest = Get-Content -Raw -Encoding UTF8 -LiteralPath $manifestPath | ConvertFrom-Json
$required = $manifest.$Phase
$missing = @()

foreach ($relative in $required) {
  $path = Join-Path $root $relative
  if (-not (Test-Path -LiteralPath $path)) {
    $missing += $relative
  }
}

if ($missing.Count -gt 0) {
  $missing | ForEach-Object { Write-Error "Missing required file: $_" }
  exit 1
}

Write-Output "PACKAGE_OK phase=$Phase files=$($required.Count)"
