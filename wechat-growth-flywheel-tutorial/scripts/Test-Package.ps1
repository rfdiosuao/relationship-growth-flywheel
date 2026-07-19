param(
  [ValidateSet('skeleton', 'marketing', 'final')]
  [string]$Phase = 'final'
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$manifestPath = Join-Path $root 'package-manifest.json'
$issues = @()

if (-not (Test-Path -LiteralPath $manifestPath -PathType Leaf)) {
  [Console]::Error.WriteLine("Manifest file is missing: $manifestPath")
  exit 1
}

try {
  $manifest = Get-Content -Raw -Encoding UTF8 -LiteralPath $manifestPath | ConvertFrom-Json
}
catch {
  [Console]::Error.WriteLine("Manifest JSON is invalid: $manifestPath")
  exit 1
}

$phaseProperty = $manifest.PSObject.Properties[$Phase]
if ($null -eq $phaseProperty) {
  [Console]::Error.WriteLine("Manifest phase is missing: $Phase")
  exit 1
}

$required = @($phaseProperty.Value)
if ($required.Count -eq 0) {
  [Console]::Error.WriteLine("Manifest phase is empty: $Phase")
  exit 1
}

$finalProperty = $manifest.PSObject.Properties['final']
if ($null -eq $finalProperty) {
  $issues += 'Manifest phase is missing: final'
  $finalRequired = @()
} else {
  $finalRequired = @($finalProperty.Value)
  if ($finalRequired.Count -eq 0) {
    $issues += 'Manifest phase is empty: final'
  }
}

foreach ($basePhase in @('skeleton', 'marketing')) {
  $baseProperty = $manifest.PSObject.Properties[$basePhase]
  if ($null -eq $baseProperty) {
    $issues += "Manifest phase is missing: $basePhase"
    continue
  }

  $baseRequired = @($baseProperty.Value)
  if ($baseRequired.Count -eq 0) {
    $issues += "Manifest phase is empty: $basePhase"
    continue
  }

  foreach ($entry in $baseRequired) {
    if ($entry -is [string] -and -not ($finalRequired -contains $entry)) {
      $issues += "Final phase must include $basePhase entry: $entry"
    }
  }
}

$rootFullPath = [System.IO.Path]::GetFullPath($root).TrimEnd('\', '/')
$rootPrefix = $rootFullPath + [System.IO.Path]::DirectorySeparatorChar

foreach ($entry in $required) {
  if (-not ($entry -is [string]) -or [string]::IsNullOrWhiteSpace($entry)) {
    $issues += 'Manifest entry must be a non-empty relative file path'
    continue
  }

  $relative = [string]$entry
  $segments = @($relative -split '[\\/]')
  if ([System.IO.Path]::IsPathRooted($relative) -or $segments -contains '..') {
    $issues += "Manifest entry must stay inside the package: $relative"
    continue
  }

  try {
    $path = [System.IO.Path]::GetFullPath((Join-Path $rootFullPath $relative))
  }
  catch {
    $issues += "Manifest entry is not a valid path: $relative"
    continue
  }

  if (-not $path.StartsWith($rootPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
    $issues += "Manifest entry must stay inside the package: $relative"
  } elseif (-not (Test-Path -LiteralPath $path)) {
    $issues += "Missing required file: $relative"
  } elseif (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
    $issues += "Required entry is not a file: $relative"
  }
}

if ($issues.Count -gt 0) {
  foreach ($issue in $issues) {
    [Console]::Error.WriteLine($issue)
  }
  exit 1
}

Write-Output "PACKAGE_OK phase=$Phase files=$($required.Count)"
