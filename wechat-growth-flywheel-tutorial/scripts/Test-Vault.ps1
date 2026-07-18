param(
  [ValidateSet('starter', 'example')]
  [string]$Mode
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$manifest = Get-Content -Raw -Encoding UTF8 -LiteralPath (Join-Path $root 'vault-manifest.json') | ConvertFrom-Json
$vaultRoot = if ($Mode -eq 'starter') {
  Join-Path $root 'starter-vault/微信增长飞轮'
} else {
  Join-Path $root 'example-vault/微信增长飞轮示例'
}

$missing = @()
foreach ($relative in $manifest.$Mode) {
  $path = Join-Path $vaultRoot $relative
  if (-not (Test-Path -LiteralPath $path)) {
    $missing += $relative
  }
}

if ($missing.Count -gt 0) {
  $missing | ForEach-Object { Write-Error "Missing vault file: $_" }
  exit 1
}

if ($Mode -eq 'starter') {
  $personTemplate = Get-Content -Raw -Encoding UTF8 -LiteralPath (Join-Path $vaultRoot '08_模板/人物卡模板.md')
  foreach ($required in 'person_id: P000', 'relationship_strength:', '# 证据', '# 下一步最小动作') {
    if ($personTemplate -notmatch [regex]::Escape($required)) {
      Write-Error "Person template missing: $required"
      exit 1
    }
  }
}

if ($Mode -eq 'example') {
  $opportunity = Get-Content -Raw -Encoding UTF8 -LiteralPath (Join-Path $vaultRoot '04_机会撮合/进行中/O001.md')
  if ($opportunity -notmatch 'user_approved:\s*false') {
    Write-Error 'Synthetic opportunity must remain unapproved.'
    exit 1
  }
}

Write-Output "VAULT_OK mode=$Mode files=$($manifest.$Mode.Count)"
