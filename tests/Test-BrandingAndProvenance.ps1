param()

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$package = Join-Path $root 'wechat-growth-flywheel-tutorial'
$issues = @()

function Require-FileText {
  param([string]$Path, [string[]]$Phrases)
  if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
    $script:issues += "Missing file: $Path"
    return
  }
  $text = Get-Content -Raw -Encoding UTF8 -LiteralPath $Path
  foreach ($phrase in $Phrases) {
    if ($text.IndexOf($phrase, [System.StringComparison]::Ordinal) -lt 0) {
      $script:issues += "Missing phrase '$phrase' in $Path"
    }
  }
}

$rootReadme = Join-Path $root 'README.md'
$packageReadme = Join-Path $package 'README.md'
$rootLicense = Join-Path $root 'LICENSE'
$packageLicense = Join-Path $package 'LICENSE'
$notice = Join-Path $package 'NOTICE.md'
$provenance = Join-Path $package 'source-provenance.md'

Require-FileText $rootReadme @(
  '关系增长飞轮',
  'Relationship Growth Flywheel',
  '关系增长飞轮：微信实战版',
  '不自动外联'
)
Require-FileText $packageReadme @('关系增长飞轮：微信实战版')
Require-FileText $rootLicense @('MIT License', 'Relationship Growth Flywheel contributors')
Require-FileText $packageLicense @('MIT License', 'Relationship Growth Flywheel contributors')
Require-FileText $notice @('coreyhaines31/marketingskills', 'vercel-labs/skills')
Require-FileText $provenance @(
  '67264763cb107d61749f418d081c56e5bcbc0209',
  'v2.8.12',
  '1.5.19',
  'MIT'
)

if ((Test-Path $rootLicense) -and (Test-Path $packageLicense)) {
  $rootHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $rootLicense).Hash
  $packageHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $packageLicense).Hash
  if ($rootHash -ne $packageHash) {
    $issues += 'Root and package LICENSE files differ'
  }
}

if ($issues.Count -gt 0) {
  $issues | ForEach-Object { Write-Error $_ }
  exit 1
}

Write-Output 'BRANDING_OK rules=6 licenses=identical'
