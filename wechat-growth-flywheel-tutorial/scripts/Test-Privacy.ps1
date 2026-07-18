$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$publicFiles = Get-ChildItem -LiteralPath $root -Recurse -File |
  Where-Object {
    $_.Extension -in '.md', '.json' -and
    $_.FullName -notmatch '[\\/]scripts[\\/]' -and
    $_.FullName -notmatch '[\\/]dist[\\/]'
  }

$patterns = @(
  'C:\\Users\\Administrator',
  'D:\\wxdaochu',
  'D:\\微信增长飞轮\\微信增长飞轮',
  'D:\\微信\\Weixin',
  'wxid_[A-Za-z0-9_-]+',
  '(?i)(api[_-]?key|token|secret|password)\s*[:=]\s*["''][^<\s][^"'']+["'']'
)

$hits = @()
foreach ($file in $publicFiles) {
  foreach ($pattern in $patterns) {
    $match = Select-String -LiteralPath $file.FullName -Pattern $pattern -AllMatches
    if ($match) {
      $hits += $match
    }
  }
}

if ($hits.Count -gt 0) {
  $hits | ForEach-Object { Write-Error "$($_.Path):$($_.LineNumber): $($_.Line.Trim())" }
  exit 1
}

Write-Output "PRIVACY_OK files=$($publicFiles.Count)"
