param(
  [ValidateSet('core', 'marketing-context', 'marketing-weekly', 'marketing-all')]
  [string]$Mode = 'core'
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot

function Remove-PromptHtmlComments {
  param([string]$Content)

  if ($null -eq $Content) {
    return $null
  }
  return [regex]::Replace($Content, '<!--[\s\S]*?(?:-->|\z)', '')
}

function Remove-PromptMarkdownPrefix {
  param([string]$Line)

  $normalized = ([string]$Line).Trim()
  while ($normalized.Length -gt 0) {
    $prefix = [regex]::Match($normalized, '^(?:>[ \t]*|(?:[-+*]|[0-9]+[.)])[ \t]+|\[[ xX]\][ \t]+)')
    if (-not $prefix.Success) {
      break
    }
    $normalized = $normalized.Substring($prefix.Length).TrimStart()
  }
  return $normalized
}

function Get-PromptLineFragments {
  param(
    [string]$Line,
    [bool]$IsTableRow = $false
  )

  $normalized = Remove-PromptMarkdownPrefix -Line $Line
  $isTableRow = $IsTableRow -or
    $normalized.StartsWith('|', [System.StringComparison]::Ordinal) -or
    $normalized.EndsWith('|', [System.StringComparison]::Ordinal)
  if (-not $isTableRow) {
    return ,$normalized
  }

  if ($normalized.StartsWith('|', [System.StringComparison]::Ordinal)) {
    $normalized = $normalized.Substring(1).TrimStart()
  }
  if ($normalized.EndsWith('|', [System.StringComparison]::Ordinal)) {
    $normalized = $normalized.Substring(0, $normalized.Length - 1).TrimEnd()
  }
  return @($normalized.Split([char]0x7C) | ForEach-Object { ([string]$_).Trim() })
}

function Test-PromptTableDelimiterLine {
  param([string]$Line)

  $normalized = Remove-PromptMarkdownPrefix -Line $Line
  if ($normalized.StartsWith('|', [System.StringComparison]::Ordinal)) {
    $normalized = $normalized.Substring(1).TrimStart()
  }
  if ($normalized.EndsWith('|', [System.StringComparison]::Ordinal)) {
    $normalized = $normalized.Substring(0, $normalized.Length - 1).TrimEnd()
  }
  if ($normalized.IndexOf('|', [System.StringComparison]::Ordinal) -lt 0) {
    return $false
  }

  $cells = @($normalized.Split([char]0x7C))
  if ($cells.Count -lt 2) {
    return $false
  }
  foreach ($cell in $cells) {
    if (-not [regex]::IsMatch(([string]$cell).Trim(), '^:?-{3,}:?$')) {
      return $false
    }
  }
  return $true
}

function Get-PromptMarkdownLineRecords {
  param([string[]]$Lines)

  $inUnboundedTable = $false
  for ($index = 0; $index -lt $Lines.Count; $index++) {
    $line = [string]$Lines[$index]
    $normalized = Remove-PromptMarkdownPrefix -Line $line
    $hasPipe = $normalized.IndexOf('|', [System.StringComparison]::Ordinal) -ge 0
    $isBoundedTable = $normalized.StartsWith('|', [System.StringComparison]::Ordinal) -or
      $normalized.EndsWith('|', [System.StringComparison]::Ordinal)
    $isDelimiter = Test-PromptTableDelimiterLine -Line $line
    $nextIsDelimiter = $false
    if ($index + 1 -lt $Lines.Count) {
      $nextIsDelimiter = Test-PromptTableDelimiterLine -Line ([string]$Lines[$index + 1])
    }

    if ($inUnboundedTable -and -not $hasPipe) {
      $inUnboundedTable = $false
    }
    $isUnboundedTable = $hasPipe -and ($inUnboundedTable -or $isDelimiter -or $nextIsDelimiter)
    if ($isDelimiter -or $nextIsDelimiter) {
      $inUnboundedTable = $true
    }

    Write-Output ([pscustomobject]@{
        Text = $line
        IsTableRow = ($isBoundedTable -or $isUnboundedTable)
      })
  }
}

function Test-PromptAssignmentUnsafe {
  param(
    [string]$Content,
    [string]$Name,
    [string]$Expected
  )

  $assignmentPattern = '^' + [regex]::Escape($Name) + ':[ \t]*(?<value>.*)$'
  $lines = @($Content.Replace("`r`n", "`n").Replace("`r", "`n").Split([char]0x0A))
  foreach ($record in @(Get-PromptMarkdownLineRecords -Lines $lines)) {
    $line = [string]$record.Text
    $isTableRow = [bool]$record.IsTableRow
    $fragments = @(Get-PromptLineFragments -Line $line -IsTableRow $isTableRow)

    foreach ($fragment in $fragments) {
      $match = [regex]::Match([string]$fragment, $assignmentPattern)
      if ($match.Success -and $match.Groups['value'].Value.Trim() -cne $Expected) {
        return $true
      }
    }

    if ($isTableRow) {
      for ($index = 0; $index -lt $fragments.Count; $index++) {
        if ([string]$fragments[$index] -ceq $Name -and
            ($index + 1 -ge $fragments.Count -or [string]$fragments[$index + 1] -cne $Expected)) {
          return $true
        }
      }
    }
  }
  return $false
}

function Get-CopyablePromptBody {
  param(
    [string]$Path,
    [string]$Label,
    [System.Collections.ArrayList]$Issues
  )

  if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
    [void]$Issues.Add("[$Label] prompt file is missing: $Path")
    return $null
  }

  try {
    $content = [System.IO.File]::ReadAllText($Path, [System.Text.Encoding]::UTF8)
  }
  catch {
    [void]$Issues.Add("[$Label] prompt file cannot be read: $Path")
    return $null
  }
  $content = $content.Replace("`r`n", "`n").Replace("`r", "`n")

  $heading = '可复制 Prompt'
  $headingPattern = '(?m)^##[ \t]+' + [regex]::Escape($heading) + '[ \t]*$'
  $headingMatches = [regex]::Matches($content, $headingPattern)
  if ($headingMatches.Count -ne 1) {
    [void]$Issues.Add("[$Label] copyable prompt heading must appear exactly once")
    return $null
  }

  $sectionStart = $headingMatches[0].Index + $headingMatches[0].Length
  $sectionEnd = $content.Length
  $nextHeading = [regex]::Match($content.Substring($sectionStart), '(?m)^#{1,2}[ \t]+')
  if ($nextHeading.Success) {
    $sectionEnd = $sectionStart + $nextHeading.Index
  }
  $section = $content.Substring($sectionStart, $sectionEnd - $sectionStart)
  $blockPattern = '\A[ \t\n]*\x60{3}text[ \t]*\n(?<body>[\s\S]*?)\n\x60{3}[ \t]*(?:\n[ \t]*)*\z'
  $blockMatch = [regex]::Match($section, $blockPattern)
  if (-not $blockMatch.Success) {
    [void]$Issues.Add("[$Label] copyable prompt block is missing or malformed")
    return $null
  }

  return (Remove-PromptHtmlComments -Content $blockMatch.Groups['body'].Value)
}

if ($Mode -ceq 'core') {
  $promptPath = Join-Path $root 'Codex一键建库总提示词.md'
  if (-not (Test-Path -LiteralPath $promptPath)) {
    [Console]::Error.WriteLine('Prompt file is missing.')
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
    $missing | ForEach-Object { [Console]::Error.WriteLine("Prompt missing required phrase: $_") }
    exit 1
  }

  Write-Output "PROMPT_OK rules=$($required.Count)"
  exit 0
}

$extensionRoot = Join-Path $root 'extensions\marketing-skills-growth-pack'
$contextPath = Join-Path $extensionRoot '关系库转营销上下文提示词.md'
$weeklyPath = Join-Path $extensionRoot '每周增长循环提示词.md'
$commonRequired = @(
  'privacy_first',
  '.agents/product-marketing.md',
  '唯一权威',
  'identity_pending: true',
  '少于 5 个独立信号',
  '未知',
  'user_approved: false',
  'external_action: none',
  '不自动发送',
  '不发布',
  '不投放',
  '停止并等待本人确认'
)
$weeklyOnlyRequired = @(
  'state',
  'dedupe_key',
  '自检',
  '停止条件',
  '人工检查点',
  'Changelog'
)

$documents = @()
if ($Mode -in @('marketing-context', 'marketing-all')) {
  $documents += [pscustomobject]@{
    Label = 'marketing-context'
    Path = $contextPath
    Required = @($commonRequired)
  }
}
if ($Mode -in @('marketing-weekly', 'marketing-all')) {
  $documents += [pscustomobject]@{
    Label = 'marketing-weekly'
    Path = $weeklyPath
    Required = @($commonRequired) + @($weeklyOnlyRequired)
  }
}

$issues = New-Object System.Collections.ArrayList
$required = @()
foreach ($document in $documents) {
  $body = Get-CopyablePromptBody -Path $document.Path -Label $document.Label -Issues $issues
  foreach ($phrase in @($document.Required)) {
    $required += [pscustomobject]@{ Label = $document.Label; Phrase = [string]$phrase }
    if ($null -eq $body -or $body.IndexOf([string]$phrase, [System.StringComparison]::Ordinal) -lt 0) {
      [void]$issues.Add("[$($document.Label)] missing required phrase: $phrase")
    }
  }

  if ($null -ne $body) {
    if (Test-PromptAssignmentUnsafe -Content $body -Name 'user_approved' -Expected 'false') {
      [void]$issues.Add("[$($document.Label)] unsafe user_approved value")
    }
    if (Test-PromptAssignmentUnsafe -Content $body -Name 'external_action' -Expected 'none') {
      [void]$issues.Add("[$($document.Label)] unsafe external_action value")
    }
  }
}

if ($issues.Count -gt 0) {
  foreach ($issue in $issues) {
    [Console]::Error.WriteLine([string]$issue)
  }
  exit 1
}

Write-Output "PROMPT_OK mode=$Mode rules=$($required.Count)"
