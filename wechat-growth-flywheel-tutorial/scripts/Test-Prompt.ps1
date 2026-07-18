$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$promptPath = Join-Path $root 'Codex一键建库总提示词.md'

if (-not (Test-Path -LiteralPath $promptPath)) {
  Write-Error 'Prompt file is missing.'
  exit 1
}

$content = Get-Content -Raw -Encoding UTF8 -LiteralPath $promptPath
$required = @(
  '只读',
  '环境预检',
  '证据校准',
  '不要在采集阶段评分',
  '语义复审',
  'user_approved: false',
  '不自动发送',
  '身份不唯一',
  '镜像同文',
  '搜索失败不能记为零命中',
  '最多 200 字',
  '未知',
  '最终验收'
)

$missing = @()
foreach ($phrase in $required) {
  if ($content -notmatch [regex]::Escape($phrase)) {
    $missing += $phrase
  }
}

if ($missing.Count -gt 0) {
  $missing | ForEach-Object { Write-Error "Prompt missing required phrase: $_" }
  exit 1
}

Write-Output "PROMPT_OK rules=$($required.Count)"
