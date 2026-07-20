param(
  [ValidateSet('repository')]
  [string]$Mode = 'repository'
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$extensionRoot = Join-Path $root 'extensions\marketing-skills-growth-pack'
$manifestPath = Join-Path $extensionRoot 'extension-manifest.json'
$rootFullPath = [System.IO.Path]::GetFullPath($root).TrimEnd('\', '/')
$rootPrefix = $rootFullPath + [System.IO.Path]::DirectorySeparatorChar
$extensionFullPath = [System.IO.Path]::GetFullPath($extensionRoot).TrimEnd('\', '/')
$extensionPrefix = $extensionFullPath + [System.IO.Path]::DirectorySeparatorChar
$script:issues = @()
$fileCount = 0

$sourceRepository = 'https://github.com/coreyhaines31/marketingskills'
$sourceSlug = 'coreyhaines31/marketingskills'
$sourceVersion = 'v2.8.12'
$sourceCommit = '67264763cb107d61749f418d081c56e5bcbc0209'
$sourceLicense = 'MIT'
$installerRepository = 'https://github.com/vercel-labs/skills'
$installerSlug = 'vercel-labs/skills'
$installerVersion = '1.5.19'
$installerLicense = 'MIT'
$installerAgent = 'codex'
$installerScope = 'project'
$installerMode = 'copy'
$expectedSkills = @(
  'product-marketing',
  'customer-research',
  'content-strategy',
  'marketing-loops',
  'copywriting'
)
$expectedInstallCommand = 'npx skills@1.5.19 add https://github.com/coreyhaines31/marketingskills/tree/67264763cb107d61749f418d081c56e5bcbc0209 --agent codex --copy --yes --skill product-marketing --skill customer-research --skill content-strategy --skill marketing-loops --skill copywriting'
$expectedInstallBlock = ('$env:DISABLE_TELEMETRY = ''1''' + "`n" + $expectedInstallCommand + "`n" + 'Remove-Item Env:DISABLE_TELEMETRY')
$installGuideName = (([char]0x5B89) + ([char]0x88C5) + ([char]0x4E0E) + ([char]0x9A8C) + ([char]0x6536) + '.md')
$corePromptName = ('Codex' + ([char]0x4E00) + ([char]0x952E) + ([char]0x5EFA) + ([char]0x5E93) + ([char]0x603B) + ([char]0x63D0) + ([char]0x793A) + ([char]0x8BCD) + '.md')
$enhancementDirectoryName = ('10_' + ([char]0x589E) + ([char]0x957F) + ([char]0x589E) + ([char]0x5F3A))
$productSummaryName = (([char]0x4EA7) + ([char]0x54C1) + ([char]0x8425) + ([char]0x9500) + ([char]0x4E0A) + ([char]0x4E0B) + ([char]0x6587) + ([char]0x6458) + ([char]0x8981) + '.md')
$customerThemesName = (([char]0x5BA2) + ([char]0x6237) + ([char]0x4FE1) + ([char]0x53F7) + ([char]0x4E3B) + ([char]0x9898) + '.md')
$contentOpportunitiesName = (([char]0x5185) + ([char]0x5BB9) + ([char]0x673A) + ([char]0x4F1A) + ([char]0x6C60) + '.md')
$growthLoopName = (([char]0x589E) + ([char]0x957F) + ([char]0x5FAA) + ([char]0x73AF) + '.md')
$contentDraftsName = (([char]0x5185) + ([char]0x5BB9) + ([char]0x8349) + ([char]0x7A3F))
$corePersonDirectoryName = ('01_' + ([char]0x4EBA) + ([char]0x7269) + ([char]0x5E93))
$coreDemandDirectoryName = ('02_' + ([char]0x9700) + ([char]0x6C42) + ([char]0x5E93))
$relationshipGrowthTag = (([char]0x5173) + ([char]0x7CFB) + ([char]0x589E) + ([char]0x957F) + ([char]0x98DE) + ([char]0x8F6E) + '/' + ([char]0x589E) + ([char]0x957F) + ([char]0x589E) + ([char]0x5F3A))
$overlayTagValue = '[' + $relationshipGrowthTag + ']'
$overlayPrefix = 'vault-overlay/' + $enhancementDirectoryName
$expectedOverlayPaths = @(
  ($overlayPrefix + '/README.md'),
  ($overlayPrefix + '/' + $productSummaryName),
  ($overlayPrefix + '/' + $customerThemesName),
  ($overlayPrefix + '/' + $contentOpportunitiesName),
  ($overlayPrefix + '/' + $growthLoopName),
  ($overlayPrefix + '/' + $contentDraftsName + '/README.md')
)
$overlayRoot = Join-Path $extensionRoot ($overlayPrefix.Replace('/', '\'))
$overlayFullPath = [System.IO.Path]::GetFullPath($overlayRoot).TrimEnd('\', '/')
$overlayPathPrefix = $overlayFullPath + [System.IO.Path]::DirectorySeparatorChar
$loopInputHeading = (([char]0x8F93) + ([char]0x5165) + ([char]0x8303) + ([char]0x56F4))
$loopStepsHeading = (([char]0x5FAA) + ([char]0x73AF) + ([char]0x6B65) + ([char]0x9AA4))
$loopSelfCheckHeading = (([char]0x81EA) + ([char]0x68C0))
$loopStopHeading = (([char]0x505C) + ([char]0x6B62) + ([char]0x6761) + ([char]0x4EF6))
$loopHumanGateHeading = (([char]0x4EBA) + ([char]0x5DE5) + ([char]0x68C0) + ([char]0x67E5) + ([char]0x70B9))
$themeTableHeading = ('"\u4e3b\u9898\u8868"' | ConvertFrom-Json)
$opportunityTableHeading = ('"\u673a\u4f1a\u8868"' | ConvertFrom-Json)
$themeTableHeader = ('"| \u4e3b\u9898 ID | \u4e3b\u9898 | \u4fe1\u53f7\u6458\u8981 | \u6765\u6e90\u8303\u56f4 | \u8bc1\u636e\u5f15\u7528 | \u7f6e\u4fe1\u5ea6 | \u8eab\u4efd\u5f85\u786e\u8ba4 |"' | ConvertFrom-Json)
$opportunityTableHeader = ('"| \u673a\u4f1a ID | \u4e3b\u9898 | \u76ee\u6807\u8bfb\u8005 | \u5185\u5bb9\u89d2\u5ea6 | \u4e8b\u5b9e\u4f9d\u636e | \u5f85\u9a8c\u8bc1\u5047\u8bbe | \u8bc1\u636e\u5f15\u7528 | \u7f6e\u4fe1\u5ea6 | \u4e0b\u4e00\u6b65 |"' | ConvertFrom-Json)
$draftNamingToken = ('C001-' + ([char]0x4E3B) + ([char]0x9898) + ([char]0x77ED) + ([char]0x540D) + '.md')
$verifiedFactsHeading = (([char]0x5DF2) + ([char]0x6838) + ([char]0x5B9E) + ([char]0x4E8B) + ([char]0x5B9E))
$hypothesesHeading = (([char]0x5F85) + ([char]0x9A8C) + ([char]0x8BC1) + ([char]0x5047) + ([char]0x8BBE))

function Add-Issue {
  param([string]$Message)

  $script:issues += $Message
}

function Assert-JsonString {
  param(
    [object]$Object,
    [string]$Name,
    [string]$Expected,
    [string]$Context
  )

  if ($null -eq $Object) {
    return
  }

  $property = $Object.PSObject.Properties[$Name]
  if ($null -eq $property) {
    Add-Issue "Missing manifest constant: $Context.$Name"
    return
  }

  $actual = $property.Value
  if (-not ($actual -is [string]) -or $actual -cne $Expected) {
    Add-Issue "Manifest constant mismatch: $Context.$Name"
  }
}

function Assert-JsonInteger {
  param(
    [object]$Object,
    [string]$Name,
    [int]$Expected,
    [string]$Context
  )

  if ($null -eq $Object) {
    return
  }

  $property = $Object.PSObject.Properties[$Name]
  if ($null -eq $property) {
    Add-Issue "Missing manifest constant: $Context.$Name"
    return
  }

  $actual = $property.Value
  if (-not ($actual -is [int]) -or $actual -ne $Expected) {
    Add-Issue "Manifest constant mismatch: $Context.$Name"
  }
}

function Assert-JsonBoolean {
  param(
    [object]$Object,
    [string]$Name,
    [bool]$Expected,
    [string]$Context
  )

  if ($null -eq $Object) {
    return
  }

  $property = $Object.PSObject.Properties[$Name]
  if ($null -eq $property) {
    Add-Issue "Missing manifest constant: $Context.$Name"
    return
  }

  $actual = $property.Value
  if (-not ($actual -is [bool]) -or $actual -ne $Expected) {
    Add-Issue "Manifest constant mismatch: $Context.$Name"
  }
}

function Get-ManifestObject {
  param(
    [object]$Object,
    [string]$Name,
    [string]$Context
  )

  if ($null -eq $Object) {
    return $null
  }

  $property = $Object.PSObject.Properties[$Name]
  if ($null -eq $property -or $null -eq $property.Value) {
    Add-Issue "Missing manifest object: $Context.$Name"
    return $null
  }

  return $property.Value
}

function Test-ExactStringArrayContract {
  param(
    [AllowEmptyCollection()]
    [object[]]$Actual,

    [AllowEmptyCollection()]
    [object[]]$Expected,

    [string]$Message
  )

  $actualItems = @($Actual)
  $expectedItems = @($Expected)
  if ($actualItems.Count -ne $expectedItems.Count) {
    Add-Issue $Message
    return
  }

  for ($index = 0; $index -lt $expectedItems.Count; $index++) {
    if (-not ($actualItems[$index] -is [string]) -or [string]$actualItems[$index] -cne [string]$expectedItems[$index]) {
      Add-Issue $Message
      return
    }
  }
}

function Read-Utf8Document {
  param(
    [string]$Path,
    [string]$Label
  )

  if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
    Add-Issue "Missing required document: $Label"
    return $null
  }

  try {
    $content = [System.IO.File]::ReadAllText($Path, [System.Text.Encoding]::UTF8)
    return $content.Replace("`r`n", "`n").Replace("`r", "`n")
  }
  catch {
    Add-Issue "Cannot read required document: $Label"
    return $null
  }
}

function Get-ReparseAwareTreeEntries {
  param([string]$TreeRoot)

  $entries = @()
  $rootItem = Get-Item -LiteralPath $TreeRoot -Force -ErrorAction SilentlyContinue
  if ($null -eq $rootItem -or -not $rootItem.PSIsContainer) {
    return $entries
  }
  if (($rootItem.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) {
    return $entries
  }

  $pending = New-Object 'System.Collections.Generic.Stack[string]'
  $pending.Push($rootItem.FullName)
  while ($pending.Count -gt 0) {
    $current = $pending.Pop()
    try {
      $children = @(Get-ChildItem -LiteralPath $current -Force -ErrorAction Stop)
    }
    catch {
      if ($current -ieq $rootFullPath) {
        $relative = '.'
      } else {
        $relative = $current.Substring($rootPrefix.Length).Replace('\', '/')
      }
      Add-Issue "Cannot enumerate public package tree: $relative"
      continue
    }

    foreach ($child in $children) {
      $childFullPath = [System.IO.Path]::GetFullPath($child.FullName)
      if (($child.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) {
        if ($childFullPath -ieq $extensionFullPath) {
          $relative = '.'
          Add-Issue "Extension tree contains a reparse point: $relative"
        } elseif ($childFullPath.StartsWith($extensionPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
          $relative = $childFullPath.Substring($extensionPrefix.Length).Replace('\', '/')
          Add-Issue "Extension tree contains a reparse point: $relative"
        } else {
          $relative = $childFullPath.Substring($rootPrefix.Length).Replace('\', '/')
          Add-Issue "Public package tree contains a reparse point: $relative"
        }
        continue
      }

      $entries += $child
      if ($child.PSIsContainer) {
        $pending.Push($childFullPath)
      }
    }
  }

  return $entries
}

function Get-OverlayFrontmatter {
  param(
    [string]$Content,
    [string]$Label
  )

  if ($null -eq $Content) {
    return $null
  }

  $lines = $Content.Split([char]0x0A)
  if ($lines.Count -lt 3 -or $lines[0] -cne '---') {
    Add-Issue "Invalid overlay frontmatter: $Label"
    return $null
  }

  $closingIndex = -1
  for ($index = 1; $index -lt $lines.Count; $index++) {
    if ($lines[$index] -ceq '---') {
      $closingIndex = $index
      break
    }
  }
  if ($closingIndex -lt 0) {
    Add-Issue "Invalid overlay frontmatter: $Label"
    return $null
  }

  $fields = New-Object 'System.Collections.Generic.Dictionary[string,string]' -ArgumentList ([System.StringComparer]::Ordinal)
  for ($index = 1; $index -lt $closingIndex; $index++) {
    $line = [string]$lines[$index]
    if ([string]::IsNullOrWhiteSpace($line)) {
      continue
    }

    $match = [regex]::Match($line, '^(?<name>[A-Za-z_][A-Za-z0-9_]*):(?: (?<value>.*))?$')
    if (-not $match.Success) {
      Add-Issue "Invalid overlay frontmatter syntax in ${Label}: $line"
      continue
    }

    $name = $match.Groups['name'].Value
    if ($fields.ContainsKey($name)) {
      Add-Issue "Duplicate overlay frontmatter field: $name in $Label"
      continue
    }
    $fields[$name] = $match.Groups['value'].Value
  }

  return $fields
}

function Test-OverlayFrontmatterField {
  param(
    [object]$Fields,
    [string]$Name,
    [string]$Expected,
    [string]$Label
  )

  if ($null -eq $Fields) {
    return
  }
  if (-not $Fields.ContainsKey($Name)) {
    Add-Issue "Missing overlay frontmatter field: $Name in $Label"
    return
  }
  if ([string]$Fields[$Name] -cne $Expected) {
    Add-Issue "Invalid overlay frontmatter value shape: $Name in $Label"
  }
}

function Test-OverlaySafetyFields {
  param(
    [string]$Content,
    [string]$Label
  )

  if ($null -eq $Content) {
    return
  }

  $contracts = @(
    [pscustomobject]@{
      Name = 'user_approved'
      SafeValue = 'false'
      Message = "Overlay template must keep user_approved false: $Label"
    },
    [pscustomobject]@{
      Name = 'external_action'
      SafeValue = 'none'
      Message = "Overlay template must keep external_action none: $Label"
    }
  )
  $safeSuffixPattern = '(?=[ \t]*(?:\||\r?\n|\z)|[\x22\x27\x60)\]}]|-->|(?:\u3001|\u3002|\uFF0C|\uFF1B)[ \t]*(?:\||\r?\n|\z))'
  $rawSafeSuffixPattern = '(?:(?:[\x22\x27\x60)\]}]|\u3001|\u3002|\uFF0C|\uFF1B|-->)[ \t]*)*'
  $wrapperClosingCharacters = @([char]0x2A, [char]0x5F, [char]0x60, [char]0x5D, [char]0x29, [char]0x22, [char]0x27)
  foreach ($contract in $contracts) {
    $normalizedContent = $Content
    $keyPattern = [regex]::Escape($contract.Name)
    $wrapperPatterns = @(
      ('\[[ \t]*' + $keyPattern + '[ \t]*\]\([^\r\n)]*\)'),
      ('\[[ \t]*' + $keyPattern + '[ \t]*\]\[[^\r\n\]]*\]'),
      ('\[[ \t]*' + $keyPattern + '[ \t]*\]'),
      ('(?<codeTicks>\x60+)[ \t]*' + $keyPattern + '[ \t]*\k<codeTicks>'),
      ('\*\*[ \t]*' + $keyPattern + '[ \t]*\*\*'),
      ('__[ \t]*' + $keyPattern + '[ \t]*__'),
      ('\*[ \t]*' + $keyPattern + '[ \t]*\*'),
      ('(?<![A-Za-z0-9_])_[ \t]*' + $keyPattern + '[ \t]*_(?![A-Za-z0-9_])')
    )
    for ($pass = 0; $pass -lt 3; $pass++) {
      foreach ($wrapperPattern in $wrapperPatterns) {
        $normalizedContent = [regex]::Replace($normalizedContent, $wrapperPattern, $contract.Name, [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
      }
    }

    $assignmentPattern = '(?i:(?<![A-Za-z0-9_])(?<keyQuote>[\x22\x27]?)' + [regex]::Escape($contract.Name) + '\k<keyQuote>)[ \t]*:[ \t]*'
    foreach ($match in [regex]::Matches($normalizedContent, $assignmentPattern)) {
      $remaining = $normalizedContent.Substring($match.Index + $match.Length)
      $safePattern = '^' + [regex]::Escape($contract.SafeValue) + $safeSuffixPattern
      if (-not [regex]::IsMatch($remaining, $safePattern)) {
        Add-Issue $contract.Message
        break
      }
    }

    $rawKeyPattern = '(?i)(?<![A-Za-z0-9_])' + [regex]::Escape($contract.Name) + '(?![A-Za-z0-9_])'
    foreach ($line in $Content.Split([char]0x0A)) {
      $rawUnsafe = $false
      foreach ($keyMatch in [regex]::Matches([string]$line, $rawKeyPattern)) {
        $keyEnd = $keyMatch.Index + $keyMatch.Length
        $colonIndex = ([string]$line).LastIndexOf([char]0x3A)
        while ($colonIndex -ge $keyEnd) {
          $between = ([string]$line).Substring($keyEnd, $colonIndex - $keyEnd).TrimEnd()
          if ($between.Length -gt 0 -and ($wrapperClosingCharacters -ccontains $between[$between.Length - 1])) {
            $cellEnd = ([string]$line).IndexOf([char]0x7C, $colonIndex + 1)
            if ($cellEnd -lt 0) {
              $cellEnd = ([string]$line).Length
            }
            $value = ([string]$line).Substring($colonIndex + 1, $cellEnd - $colonIndex - 1).Trim()
            $rawSafePattern = '^' + [regex]::Escape($contract.SafeValue) + '[ \t]*' + $rawSafeSuffixPattern + '$'
            if (-not [regex]::IsMatch($value, $rawSafePattern)) {
              Add-Issue $contract.Message
              $rawUnsafe = $true
            }
            break
          }
          if ($colonIndex -eq 0) {
            break
          }
          $colonIndex = ([string]$line).LastIndexOf([char]0x3A, $colonIndex - 1)
        }
        if ($rawUnsafe) {
          break
        }
      }
      if ($rawUnsafe) {
        break
      }
    }
  }
}

function Get-MarkdownIndentWidth {
  param([string]$Line)

  $width = 0
  foreach ($character in $Line.ToCharArray()) {
    if ($character -ceq [char]0x20) {
      $width++
      continue
    }
    if ($character -ceq [char]0x09) {
      $width += 4 - ($width % 4)
      continue
    }
    break
  }
  return $width
}

function Get-VisibleMarkdownContent {
  param([string]$Content)

  if ($null -eq $Content) {
    return $null
  }

  $lines = $Content.Split([char]0x0A)
  $visibleLines = @()
  $inHtmlComment = $false
  $fenceCharacter = $null
  $fenceLength = 0
  $fenceIndentMinimum = 0
  $fenceIndentMaximum = 3
  $fenceContentIndent = $null
  $fenceBlockquoteDepth = 0
  $activeListContentIndent = $null
  $activeListBlockquoteDepth = 0
  $inIndentedCode = $false
  $indentedCodeMinimum = 4
  $indentedCodeBlockquoteDepth = 0
  $previousLineWasBlank = $true

  for ($index = 0; $index -lt $lines.Count; $index++) {
    $line = [string]$lines[$index]
    if ($null -eq $fenceCharacter -and $inHtmlComment) {
      $commentEnd = $line.IndexOf('-->', [System.StringComparison]::Ordinal)
      if ($commentEnd -lt 0) {
        $visibleLines += ''
        $previousLineWasBlank = $true
        continue
      }
      $line = $line.Substring($commentEnd + 3)
      $inHtmlComment = $false
    }

    $probeLine = $line
    $blockquoteDepth = 0
    while ($true) {
      $blockquoteMatch = [regex]::Match($probeLine, '^ {0,3}>[ \t]?')
      if (-not $blockquoteMatch.Success) {
        break
      }
      $probeLine = $probeLine.Substring($blockquoteMatch.Length)
      $blockquoteDepth++
    }

    if ($null -ne $fenceCharacter) {
      if ($blockquoteDepth -lt $fenceBlockquoteDepth) {
        $fenceCharacter = $null
        $fenceLength = 0
        $fenceIndentMinimum = 0
        $fenceIndentMaximum = 3
        $fenceContentIndent = $null
        $fenceBlockquoteDepth = 0
        $activeListContentIndent = $null
        $activeListBlockquoteDepth = 0
        $index--
        continue
      }

      if ($null -ne $fenceContentIndent -and -not [string]::IsNullOrWhiteSpace($probeLine)) {
        $lineIndent = [regex]::Match($probeLine, '^ *').Value.Length
        if ($lineIndent -lt [int]$fenceContentIndent) {
          $fenceCharacter = $null
          $fenceLength = 0
          $fenceIndentMinimum = 0
          $fenceIndentMaximum = 3
          $fenceContentIndent = $null
          $fenceBlockquoteDepth = 0
          $activeListContentIndent = $null
          $activeListBlockquoteDepth = 0
          $index--
          continue
        }
      }

      $closingPattern = '^[ ]{' + $fenceIndentMinimum + ',' + $fenceIndentMaximum + '}' + [regex]::Escape($fenceCharacter) + '{' + $fenceLength + ',}[ \t]*$'
      if ([regex]::IsMatch($probeLine, $closingPattern)) {
        $fenceCharacter = $null
        $fenceLength = 0
        $fenceIndentMinimum = 0
        $fenceIndentMaximum = 3
        $fenceContentIndent = $null
        $fenceBlockquoteDepth = 0
      }
      continue
    }

    if ($inIndentedCode) {
      if ([string]::IsNullOrWhiteSpace($probeLine)) {
        $visibleLines += ''
        $previousLineWasBlank = $true
        continue
      }
      $lineIndent = Get-MarkdownIndentWidth -Line $probeLine
      if ($blockquoteDepth -eq $indentedCodeBlockquoteDepth -and $lineIndent -ge $indentedCodeMinimum) {
        $visibleLines += ''
        $previousLineWasBlank = $false
        continue
      }
      $inIndentedCode = $false
      $indentedCodeMinimum = 4
      $indentedCodeBlockquoteDepth = 0
      $previousLineWasBlank = $true
      $index--
      continue
    }

    if ($null -ne $activeListContentIndent -and $blockquoteDepth -ne $activeListBlockquoteDepth) {
      $activeListContentIndent = $null
      $activeListBlockquoteDepth = 0
    }
    if ($null -ne $activeListContentIndent -and -not [string]::IsNullOrWhiteSpace($probeLine)) {
      $lineIndent = Get-MarkdownIndentWidth -Line $probeLine
      if ($lineIndent -lt [int]$activeListContentIndent) {
        $activeListContentIndent = $null
        $activeListBlockquoteDepth = 0
      }
    }

    if (-not [string]::IsNullOrWhiteSpace($probeLine)) {
      $lineIndent = Get-MarkdownIndentWidth -Line $probeLine
      $indentedCodeThreshold = 4
      if ($null -ne $activeListContentIndent -and $blockquoteDepth -eq $activeListBlockquoteDepth) {
        $indentedCodeThreshold = [int]$activeListContentIndent + 4
      }
      if ($previousLineWasBlank -and $lineIndent -ge $indentedCodeThreshold) {
        $inIndentedCode = $true
        $indentedCodeMinimum = $indentedCodeThreshold
        $indentedCodeBlockquoteDepth = $blockquoteDepth
        $visibleLines += ''
        $previousLineWasBlank = $false
        continue
      }
    }

    $fenceMatch = [regex]::Match($probeLine, '^(?<leading> *)(?:(?<list>[-+*]|\d{1,9}[.)])(?<padding> {1,4}))?(?<marker>\x60{3,}|~{3,})(?<info>.*)$')
    if ($fenceMatch.Success) {
      $leadingLength = $fenceMatch.Groups['leading'].Value.Length
      $listContentIndent = $null
      $fenceAllowed = $false
      if ($fenceMatch.Groups['list'].Success) {
        if ($leadingLength -le 3 -or ($null -ne $activeListContentIndent -and $leadingLength -ge [int]$activeListContentIndent)) {
          $listContentIndent = $leadingLength + $fenceMatch.Groups['list'].Value.Length + $fenceMatch.Groups['padding'].Value.Length
          $fenceAllowed = $true
        }
      } elseif ($null -ne $activeListContentIndent -and $leadingLength -ge [int]$activeListContentIndent -and $leadingLength -le ([int]$activeListContentIndent + 3)) {
        $listContentIndent = [int]$activeListContentIndent
        $fenceAllowed = $true
      } elseif ($leadingLength -le 3) {
        $fenceAllowed = $true
      }

      $marker = $fenceMatch.Groups['marker'].Value
      $candidateCharacter = $marker.Substring(0, 1)
      $info = $fenceMatch.Groups['info'].Value
      if ($fenceAllowed -and ($candidateCharacter -cne ([string][char]0x60) -or $info.IndexOf([char]0x60) -lt 0)) {
        $fenceCharacter = $candidateCharacter
        $fenceLength = $marker.Length
        $fenceBlockquoteDepth = $blockquoteDepth
        if ($null -ne $listContentIndent) {
          $fenceIndentMinimum = [int]$listContentIndent
          $fenceIndentMaximum = $fenceIndentMinimum + 3
          $fenceContentIndent = $fenceIndentMinimum
          $activeListContentIndent = $fenceIndentMinimum
          $activeListBlockquoteDepth = $blockquoteDepth
        } else {
          $fenceIndentMinimum = 0
          $fenceIndentMaximum = 3
          $fenceContentIndent = $null
          $activeListContentIndent = $null
          $activeListBlockquoteDepth = 0
        }
        continue
      }
    }

    $commentSearchStart = 0
    while ($true) {
      $commentStart = $line.IndexOf('<!--', $commentSearchStart, [System.StringComparison]::Ordinal)
      if ($commentStart -lt 0) {
        break
      }
      $commentEnd = $line.IndexOf('-->', $commentStart + 4, [System.StringComparison]::Ordinal)
      if ($commentEnd -lt 0) {
        $line = $line.Substring(0, $commentStart)
        $inHtmlComment = $true
        break
      }
      $line = $line.Substring(0, $commentStart) + $line.Substring($commentEnd + 3)
      $commentSearchStart = $commentStart
    }

    $probeLine = $line
    $blockquoteDepth = 0
    while ($true) {
      $blockquoteMatch = [regex]::Match($probeLine, '^ {0,3}>[ \t]?')
      if (-not $blockquoteMatch.Success) {
        break
      }
      $probeLine = $probeLine.Substring($blockquoteMatch.Length)
      $blockquoteDepth++
    }

    $listItemMatch = [regex]::Match($probeLine, '^(?<leading> *)(?<list>[-+*]|\d{1,9}[.)])(?<padding> {1,4})(?<content>.*)$')
    if ($listItemMatch.Success) {
      $leadingLength = $listItemMatch.Groups['leading'].Value.Length
      if ($leadingLength -le 3 -or ($null -ne $activeListContentIndent -and $leadingLength -ge [int]$activeListContentIndent)) {
        $activeListContentIndent = $leadingLength + $listItemMatch.Groups['list'].Value.Length + $listItemMatch.Groups['padding'].Value.Length
        $activeListBlockquoteDepth = $blockquoteDepth
      }
    }

    $visibleLines += $line
    $previousLineWasBlank = [string]::IsNullOrWhiteSpace($probeLine)
  }

  return ($visibleLines -join "`n")
}

function Test-RequiredEmptyOverlayTable {
  param(
    [string]$Content,
    [string]$Label,
    [string]$Heading,
    [string]$ExpectedHeader
  )

  if ($null -eq $Content) {
    return
  }

  $section = Get-MarkdownSectionBody -Content $Content -Label $Label -Heading $Heading
  if ($null -eq $section) {
    return
  }

  $lines = $section.Split([char]0x0A)
  $headerIndexes = @()
  for ($index = 0; $index -lt $lines.Count; $index++) {
    if ([string]$lines[$index] -ceq $ExpectedHeader) {
      $headerIndexes += $index
    }
  }
  if ($headerIndexes.Count -eq 0) {
    Add-Issue "Missing required overlay table: $Label"
    return
  }
  if ($headerIndexes.Count -gt 1) {
    Add-Issue "Duplicate required overlay table: $Label"
    return
  }

  $headerIndex = [int]$headerIndexes[0]
  $columnCount = $ExpectedHeader.Split([char]0x7C).Count - 2
  $separatorCells = @()
  for ($columnIndex = 0; $columnIndex -lt $columnCount; $columnIndex++) {
    $separatorCells += '---'
  }
  $expectedSeparator = '| ' + ($separatorCells -join ' | ') + ' |'
  if (($headerIndex + 1) -ge $lines.Count -or [string]$lines[$headerIndex + 1] -cne $expectedSeparator) {
    Add-Issue "Invalid required overlay table separator: $Label"
    return
  }

  $dataIndex = $headerIndex + 2
  if ($dataIndex -lt $lines.Count -and ([string]$lines[$dataIndex]).IndexOf([char]0x7C) -ge 0) {
    Add-Issue "Overlay table must be empty: $Label"
  }
}

function Get-MarkdownHeadings {
  param([string]$Content)

  if ($null -eq $Content) {
    return @()
  }

  $headings = @()
  $lines = $Content.Split([char]0x0A)
  $lineStart = 0
  $fenceCharacter = $null
  $fenceLength = 0
  $fenceIndentMinimum = 0
  $fenceIndentMaximum = 3
  $fenceContentIndent = $null
  $activeListContentIndent = $null
  $paragraphLines = @()

  for ($index = 0; $index -lt $lines.Count; $index++) {
    $line = [string]$lines[$index]
    $lineEnd = $lineStart + $line.Length
    if ($index -lt ($lines.Count - 1)) {
      $nextLineStart = $lineEnd + 1
    } else {
      $nextLineStart = $lineEnd
    }

    if ($null -ne $fenceCharacter) {
      if ($null -ne $fenceContentIndent -and -not [string]::IsNullOrWhiteSpace($line)) {
        $lineIndent = [regex]::Match($line, '^ *').Value.Length
        if ($lineIndent -lt [int]$fenceContentIndent) {
          $fenceCharacter = $null
          $fenceLength = 0
          $fenceIndentMinimum = 0
          $fenceIndentMaximum = 3
          $fenceContentIndent = $null
          $activeListContentIndent = $null
          $paragraphLines = @()
          $index--
          continue
        }
      }

      $closingPattern = '^[ ]{' + $fenceIndentMinimum + ',' + $fenceIndentMaximum + '}' + [regex]::Escape($fenceCharacter) + '{' + $fenceLength + ',}[ \t]*$'
      if ([regex]::IsMatch($line, $closingPattern)) {
        $fenceCharacter = $null
        $fenceLength = 0
        $fenceIndentMinimum = 0
        $fenceIndentMaximum = 3
        $fenceContentIndent = $null
      }
      $paragraphLines = @()
      $lineStart = $nextLineStart
      continue
    }

    if ($null -ne $activeListContentIndent -and -not [string]::IsNullOrWhiteSpace($line)) {
      $lineIndent = [regex]::Match($line, '^ *').Value.Length
      if ($lineIndent -lt [int]$activeListContentIndent) {
        $activeListContentIndent = $null
        $paragraphLines = @()
      }
    }

    $fenceMatch = [regex]::Match($line, '^(?<leading> *)(?:(?<list>[-+*]|\d{1,9}[.)])(?<padding> {1,4}))?(?<marker>\x60{3,}|~{3,})(?<info>.*)$')
    if ($fenceMatch.Success) {
      $leadingLength = $fenceMatch.Groups['leading'].Value.Length
      $listContentIndent = $null
      $fenceAllowed = $false
      if ($fenceMatch.Groups['list'].Success) {
        if ($leadingLength -le 3 -or ($null -ne $activeListContentIndent -and $leadingLength -ge [int]$activeListContentIndent)) {
          $listContentIndent = $leadingLength + $fenceMatch.Groups['list'].Value.Length + $fenceMatch.Groups['padding'].Value.Length
          $fenceAllowed = $true
        }
      } elseif ($null -ne $activeListContentIndent -and $leadingLength -ge [int]$activeListContentIndent -and $leadingLength -le ([int]$activeListContentIndent + 3)) {
        $listContentIndent = [int]$activeListContentIndent
        $fenceAllowed = $true
      } elseif ($leadingLength -le 3) {
        $fenceAllowed = $true
      }

      $marker = $fenceMatch.Groups['marker'].Value
      $candidateCharacter = $marker.Substring(0, 1)
      $info = $fenceMatch.Groups['info'].Value
      if ($fenceAllowed -and ($candidateCharacter -cne ([string][char]0x60) -or $info.IndexOf([char]0x60) -lt 0)) {
        $fenceCharacter = $candidateCharacter
        $fenceLength = $marker.Length
        if ($null -ne $listContentIndent) {
          $fenceIndentMinimum = [int]$listContentIndent
          $fenceIndentMaximum = $fenceIndentMinimum + 3
          $fenceContentIndent = $fenceIndentMinimum
          $activeListContentIndent = $fenceIndentMinimum
        } else {
          $fenceIndentMinimum = 0
          $fenceIndentMaximum = 3
          $fenceContentIndent = $null
          $activeListContentIndent = $null
        }
        $paragraphLines = @()
        $lineStart = $nextLineStart
        continue
      }
    }

    $atxMatch = [regex]::Match($line, '^[ ]{0,3}(?<marks>#{1,6})(?:[ \t]+(?<text>.*)|[ \t]*)$')
    if ($atxMatch.Success) {
      $headingText = $atxMatch.Groups['text'].Value
      $headingText = [regex]::Replace($headingText, '[ \t]+#+[ \t]*$', '')
      $headingText = [regex]::Replace($headingText, '^[ \t]+|[ \t]+$', '')
      $headingText = [regex]::Replace($headingText, '[ \t]+', ' ')
      $headings += [pscustomobject]@{
        Level = $atxMatch.Groups['marks'].Value.Length
        Text = $headingText
        Start = $lineStart
        End = $nextLineStart
      }
      $paragraphLines = @()
      $lineStart = $nextLineStart
      continue
    }

    $setextMatch = [regex]::Match($line, '^[ ]{0,3}(?<marker>=+|-+)[ \t]*$')
    if ($setextMatch.Success) {
      if ($paragraphLines.Count -gt 0) {
        $titleParts = @()
        foreach ($paragraphLine in $paragraphLines) {
          $titleMatch = [regex]::Match([string]$paragraphLine.Text, '^[ ]{0,3}(?<text>.*?)[ \t]*$')
          if ($titleMatch.Success -and -not [string]::IsNullOrWhiteSpace($titleMatch.Groups['text'].Value)) {
            $titlePart = [regex]::Replace($titleMatch.Groups['text'].Value, '^[ \t]+|[ \t]+$', '')
            $titleParts += [regex]::Replace($titlePart, '[ \t]+', ' ')
          }
        }
        $headingText = $titleParts -join ' '
        if ($setextMatch.Groups['marker'].Value[0] -ceq [char]0x3D) {
          $headingLevel = 1
        } else {
          $headingLevel = 2
        }
        $headings += [pscustomobject]@{
          Level = $headingLevel
          Text = $headingText
          Start = [int]$paragraphLines[0].Start
          End = $nextLineStart
        }
      }
      $paragraphLines = @()
      $lineStart = $nextLineStart
      continue
    }

    $listItemMatch = [regex]::Match($line, '^(?<leading> *)(?<list>[-+*]|\d{1,9}[.)])(?<padding> {1,4})(?<content>.*)$')
    if ($listItemMatch.Success) {
      $leadingLength = $listItemMatch.Groups['leading'].Value.Length
      if ($leadingLength -le 3 -or ($null -ne $activeListContentIndent -and $leadingLength -ge [int]$activeListContentIndent)) {
        $activeListContentIndent = $leadingLength + $listItemMatch.Groups['list'].Value.Length + $listItemMatch.Groups['padding'].Value.Length
        $paragraphLines = @()
        $lineStart = $nextLineStart
        continue
      }
    }

    if ([string]::IsNullOrWhiteSpace($line) -or [regex]::IsMatch($line, '^(?: {4}|\t)')) {
      $paragraphLines = @()
    } else {
      $paragraphLines += [pscustomobject]@{
        Text = $line
        Start = $lineStart
      }
    }
    $lineStart = $nextLineStart
  }

  return $headings
}

function Get-MarkdownSectionBody {
  param(
    [string]$Content,
    [string]$Label,
    [string]$Heading
  )

  if ($null -eq $Content) {
    return $null
  }

  $headings = @(Get-MarkdownHeadings -Content $Content)
  $matches = @($headings | Where-Object { $_.Text -ceq $Heading })
  if ($matches.Count -eq 0) {
    Add-Issue "Missing structured source section in ${Label}: $Heading"
    return $null
  }
  if ($matches.Count -gt 1) {
    Add-Issue "Duplicate structured source section in ${Label}: $Heading"
    return $null
  }

  $selected = $matches[0]
  $bodyEnd = $Content.Length
  foreach ($candidate in $headings) {
    if ([int]$candidate.Start -gt [int]$selected.Start -and [int]$candidate.Level -le [int]$selected.Level) {
      $bodyEnd = [int]$candidate.Start
      break
    }
  }

  $bodyStart = [int]$selected.End
  return $Content.Substring($bodyStart, $bodyEnd - $bodyStart)
}

function Test-ContractPattern {
  param(
    [string]$Section,
    [string]$Pattern,
    [string]$Message
  )

  if ($null -ne $Section -and -not [regex]::IsMatch($Section, $Pattern)) {
    Add-Issue $Message
  }
}

function Get-YamlRecordBody {
  param(
    [string]$Section,
    [string]$Label,
    [string]$Heading
  )

  if ($null -eq $Section) {
    return $null
  }

  $matches = [regex]::Matches($Section, '(?ms)```yaml[ \t]*\r?\n(?<body>.*?)\r?\n```')
  if ($matches.Count -ne 1) {
    Add-Issue "Expected exactly one YAML source record in ${Label}: $Heading"
    return $null
  }

  return $matches[0].Groups['body'].Value
}

function Test-YamlContractField {
  param(
    [string]$Record,
    [string]$Name,
    [string]$Expected,
    [string]$Message
  )

  if ($null -eq $Record) {
    return
  }

  $pattern = '(?m)^[ \t]*' + [regex]::Escape($Name) + ':[ \t]*(?<value>[^\r\n]*?)[ \t]*$'
  $matches = [regex]::Matches($Record, $pattern)
  if ($matches.Count -ne 1 -or $matches[0].Groups['value'].Value -cne $Expected) {
    Add-Issue $Message
  }
}

function Get-StructuredRecordLine {
  param(
    [string]$Section,
    [string]$Label,
    [string]$Heading,
    [string]$RecordPrefix
  )

  if ($null -eq $Section) {
    return $null
  }

  $pattern = '(?m)^' + [regex]::Escape($RecordPrefix) + '[^\r\n]*$'
  $matches = [regex]::Matches($Section, $pattern)
  if ($matches.Count -eq 0) {
    Add-Issue "Missing structured source record in ${Label}: $Heading"
    return $null
  }
  if ($matches.Count -gt 1) {
    Add-Issue "Duplicate structured source record in ${Label}: $Heading"
    return $null
  }

  return $matches[0].Value
}

function Test-LabeledBulletField {
  param(
    [string]$Section,
    [string]$FieldLabel,
    [string]$Expected,
    [string]$Message
  )

  if ($null -eq $Section) {
    return
  }

  $pattern = '(?m)^-[ \t]+' + [regex]::Escape($FieldLabel) + '(?<value>[^\r\n]*?)[ \t]*$'
  $matches = [regex]::Matches($Section, $pattern)
  if ($matches.Count -ne 1 -or $matches[0].Groups['value'].Value -cne $Expected) {
    Add-Issue $Message
  }
}

function Test-ExactRecord {
  param(
    [string]$Record,
    [string]$Pattern,
    [string]$Message
  )

  if ($null -ne $Record -and -not [regex]::IsMatch($Record, $Pattern)) {
    Add-Issue $Message
  }
}

function Test-DocumentContracts {
  param(
    [string]$Content,
    [string]$Label
  )

  if ($null -eq $Content) {
    return
  }

  $marketing = Get-MarkdownSectionBody -Content $Content -Label $Label -Heading 'Marketing Skills'
  $installer = Get-MarkdownSectionBody -Content $Content -Label $Label -Heading 'Agent Skills CLI'

  if ($Label -in @('extension README', 'install guide')) {
    $marketingRecord = Get-YamlRecordBody -Section $marketing -Label $Label -Heading 'Marketing Skills'
    Test-YamlContractField -Record $marketingRecord -Name 'repository' -Expected $sourceRepository -Message "Marketing Skills contract mismatch in ${Label}: repository"
    Test-YamlContractField -Record $marketingRecord -Name 'version' -Expected $sourceVersion -Message "Marketing Skills contract mismatch in ${Label}: version"
    Test-YamlContractField -Record $marketingRecord -Name 'commit' -Expected $sourceCommit -Message "Marketing Skills contract mismatch in ${Label}: commit"
    Test-YamlContractField -Record $marketingRecord -Name 'license' -Expected $sourceLicense -Message "Marketing Skills contract mismatch in ${Label}: license"

    $installerRecord = Get-YamlRecordBody -Section $installer -Label $Label -Heading 'Agent Skills CLI'
    Test-YamlContractField -Record $installerRecord -Name 'repository' -Expected $installerRepository -Message "Agent Skills CLI contract mismatch in ${Label}: repository"
    Test-YamlContractField -Record $installerRecord -Name 'version' -Expected $installerVersion -Message "Agent Skills CLI contract mismatch in ${Label}: version"
    Test-YamlContractField -Record $installerRecord -Name 'license' -Expected $installerLicense -Message "Agent Skills CLI contract mismatch in ${Label}: license"
    Test-YamlContractField -Record $installerRecord -Name 'agent' -Expected $installerAgent -Message "Agent Skills CLI contract mismatch in ${Label}: agent"
    Test-YamlContractField -Record $installerRecord -Name 'scope' -Expected $installerScope -Message "Agent Skills CLI contract mismatch in ${Label}: scope"
    Test-YamlContractField -Record $installerRecord -Name 'mode' -Expected $installerMode -Message "Agent Skills CLI contract mismatch in ${Label}: mode"
    Test-YamlContractField -Record $installerRecord -Name 'confirmation' -Expected 'yes' -Message "Agent Skills CLI contract mismatch in ${Label}: confirmation"
    Test-YamlContractField -Record $installerRecord -Name 'telemetry_disabled' -Expected 'true' -Message "Agent Skills CLI contract mismatch in ${Label}: telemetry_disabled"
    Test-YamlContractField -Record $installerRecord -Name 'telemetry_variable' -Expected 'DISABLE_TELEMETRY=1' -Message "Agent Skills CLI contract mismatch in ${Label}: telemetry_variable"
    return
  }

  if ($Label -ceq 'source-provenance.md') {
    $fullWidthColon = [char]0xFF1A
    $upstreamRepository = (([char]0x4E0A) + ([char]0x6E38) + ([char]0x4ED3) + ([char]0x5E93))
    $fixedVersion = (([char]0x56FA) + ([char]0x5B9A) + ([char]0x7248) + ([char]0x672C))
    $fixedCommit = (([char]0x56FA) + ([char]0x5B9A) + ' commit')
    $license = (([char]0x8BB8) + ([char]0x53EF))
    $projectInstall = (([char]0x4F7F) + ([char]0x7528) + ([char]0x9879) + ([char]0x76EE) + ([char]0x7EA7) + ([char]0x672C) + ([char]0x5730) + ([char]0x5B89) + ([char]0x88C5))
    $telemetryInstall = (([char]0x5B89) + ([char]0x88C5) + ([char]0x65F6) + ([char]0x8BBE) + ([char]0x7F6E))
    $bulletPrefix = '- '

    Test-LabeledBulletField -Section $marketing -FieldLabel ($upstreamRepository + $fullWidthColon) -Expected $sourceRepository -Message "Marketing Skills contract mismatch in ${Label}: repository"
    Test-LabeledBulletField -Section $marketing -FieldLabel ($fixedVersion + $fullWidthColon) -Expected $sourceVersion -Message "Marketing Skills contract mismatch in ${Label}: version"
    Test-LabeledBulletField -Section $marketing -FieldLabel ($fixedCommit + $fullWidthColon) -Expected ('`' + $sourceCommit + '`') -Message "Marketing Skills contract mismatch in ${Label}: commit"
    Test-LabeledBulletField -Section $marketing -FieldLabel ($license + $fullWidthColon) -Expected $sourceLicense -Message "Marketing Skills contract mismatch in ${Label}: license"

    Test-LabeledBulletField -Section $installer -FieldLabel ($upstreamRepository + $fullWidthColon) -Expected $installerRepository -Message "Agent Skills CLI contract mismatch in ${Label}: repository"
    Test-LabeledBulletField -Section $installer -FieldLabel ($fixedVersion + $fullWidthColon) -Expected $installerVersion -Message "Agent Skills CLI contract mismatch in ${Label}: version"
    Test-LabeledBulletField -Section $installer -FieldLabel ($license + $fullWidthColon) -Expected $installerLicense -Message "Agent Skills CLI contract mismatch in ${Label}: license"

    $projectRecord = Get-StructuredRecordLine -Section $installer -Label $Label -Heading 'Agent Skills CLI project install' -RecordPrefix ($bulletPrefix + $projectInstall)
    $projectPattern = '^- \u4F7F\u7528\u9879\u76EE\u7EA7\u672C\u5730\u5B89\u88C5\uFF0C\u76EE\u6807 agent \u4E3A `codex`\uFF0C\u5E76\u4F7F\u7528 `--copy` \u548C `--yes`\u3002[ \t]*$'
    Test-ExactRecord -Record $projectRecord -Pattern $projectPattern -Message "Agent Skills CLI contract mismatch in ${Label}: agent"
    Test-ExactRecord -Record $projectRecord -Pattern $projectPattern -Message "Agent Skills CLI contract mismatch in ${Label}: scope"
    Test-ExactRecord -Record $projectRecord -Pattern $projectPattern -Message "Agent Skills CLI contract mismatch in ${Label}: mode"
    Test-ExactRecord -Record $projectRecord -Pattern $projectPattern -Message "Agent Skills CLI contract mismatch in ${Label}: confirmation"

    $telemetryRecord = Get-StructuredRecordLine -Section $installer -Label $Label -Heading 'Agent Skills CLI telemetry' -RecordPrefix ($bulletPrefix + $telemetryInstall)
    $telemetryPattern = '^- \u5B89\u88C5\u65F6\u8BBE\u7F6E `DISABLE_TELEMETRY=1`\uFF0C\u9009\u62E9\u9000\u51FA\u533F\u540D\u9065\u6D4B\u3002[ \t]*$'
    Test-ExactRecord -Record $telemetryRecord -Pattern $telemetryPattern -Message "Agent Skills CLI contract mismatch in ${Label}: telemetry_variable"
    return
  }

  if ($Label -ceq 'NOTICE.md') {
    $marketingRecord = Get-StructuredRecordLine -Section $marketing -Label $Label -Heading 'Marketing Skills' -RecordPrefix 'Marketing Skills '
    $marketingPattern = '^Marketing Skills \u6765\u81EA `' + [regex]::Escape($sourceSlug) + '`\uFF0C\u56FA\u5B9A\u4E3A ' + [regex]::Escape($sourceVersion) + '\u3001commit `' + [regex]::Escape($sourceCommit) + '`\uFF0C\u91C7\u7528 ' + [regex]::Escape($sourceLicense) + ' \u8BB8\u53EF\u3002\u672C\u9879\u76EE\u53EA\u9009\u62E9 `product-marketing`\u3001`customer-research`\u3001`content-strategy`\u3001`marketing-loops` \u548C `copywriting` \u4E94\u4E2A Skill\uFF0C\u4E0D\u5B89\u88C5\u5B8C\u6574\u4E0A\u6E38\u4ED3\u5E93\u3002[ \t]*$'
    Test-ExactRecord -Record $marketingRecord -Pattern $marketingPattern -Message "Marketing Skills contract mismatch in ${Label}: repository"
    Test-ExactRecord -Record $marketingRecord -Pattern $marketingPattern -Message "Marketing Skills contract mismatch in ${Label}: version"
    Test-ExactRecord -Record $marketingRecord -Pattern $marketingPattern -Message "Marketing Skills contract mismatch in ${Label}: commit"
    Test-ExactRecord -Record $marketingRecord -Pattern $marketingPattern -Message "Marketing Skills contract mismatch in ${Label}: license"

    $installerRecord = Get-StructuredRecordLine -Section $installer -Label $Label -Heading 'Agent Skills CLI' -RecordPrefix 'Agent Skills CLI '
    $installerPattern = '^Agent Skills CLI \u6765\u81EA `' + [regex]::Escape($installerSlug) + '`\uFF0C\u56FA\u5B9A\u4E3A ' + [regex]::Escape($installerVersion) + '\uFF0C\u91C7\u7528 ' + [regex]::Escape($installerLicense) + ' \u8BB8\u53EF\u3002\u5B89\u88C5\u4EC5\u53D1\u751F\u5728\u8BFB\u8005\u81EA\u5DF1\u7684\u9879\u76EE\u5185\uFF0C\u76EE\u6807 agent \u4E3A `codex`\uFF0C\u4F7F\u7528 `--copy`\u3001`--yes`\uFF0C\u5E76\u901A\u8FC7 `DISABLE_TELEMETRY=1` \u9009\u62E9\u9000\u51FA\u533F\u540D\u9065\u6D4B\u3002[ \t]*$'
    Test-ExactRecord -Record $installerRecord -Pattern $installerPattern -Message "Agent Skills CLI contract mismatch in ${Label}: repository"
    Test-ExactRecord -Record $installerRecord -Pattern $installerPattern -Message "Agent Skills CLI contract mismatch in ${Label}: version"
    Test-ExactRecord -Record $installerRecord -Pattern $installerPattern -Message "Agent Skills CLI contract mismatch in ${Label}: license"
    Test-ExactRecord -Record $installerRecord -Pattern $installerPattern -Message "Agent Skills CLI contract mismatch in ${Label}: agent"
    Test-ExactRecord -Record $installerRecord -Pattern $installerPattern -Message "Agent Skills CLI contract mismatch in ${Label}: scope"
    Test-ExactRecord -Record $installerRecord -Pattern $installerPattern -Message "Agent Skills CLI contract mismatch in ${Label}: mode"
    Test-ExactRecord -Record $installerRecord -Pattern $installerPattern -Message "Agent Skills CLI contract mismatch in ${Label}: confirmation"
    Test-ExactRecord -Record $installerRecord -Pattern $installerPattern -Message "Agent Skills CLI contract mismatch in ${Label}: telemetry_variable"
  }
}

$extensionPathSafe = $true
$extensionsRoot = Split-Path -Parent $extensionFullPath
foreach ($path in @($rootFullPath, $extensionsRoot, $extensionFullPath)) {
  if (Test-Path -LiteralPath $path) {
    $item = Get-Item -LiteralPath $path -Force
    if (($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) {
      Add-Issue "Extension path contains a reparse point: $path"
      $extensionPathSafe = $false
    }
  }
}

$publicTreeEntries = @(Get-ReparseAwareTreeEntries -TreeRoot $rootFullPath)
$extensionTreeEntries = @($publicTreeEntries | Where-Object {
  $_.FullName.StartsWith($extensionPrefix, [System.StringComparison]::OrdinalIgnoreCase)
})
$safeExtensionFiles = New-Object 'System.Collections.Generic.Dictionary[string,bool]' -ArgumentList ([System.StringComparer]::OrdinalIgnoreCase)
foreach ($extensionFile in @($extensionTreeEntries | Where-Object { -not $_.PSIsContainer })) {
  $safeExtensionFiles[$extensionFile.FullName] = $true
}
$overlayTreeFiles = @($extensionTreeEntries | Where-Object {
  -not $_.PSIsContainer -and $_.FullName.StartsWith($overlayPathPrefix, [System.StringComparison]::OrdinalIgnoreCase)
})

$manifest = $null
if (-not $extensionPathSafe) {
} else {
  $manifestItem = Get-Item -LiteralPath $manifestPath -Force -ErrorAction SilentlyContinue
  if ($null -eq $manifestItem -or $manifestItem.PSIsContainer) {
    Add-Issue 'Extension manifest is missing'
  } elseif (($manifestItem.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) {
    Add-Issue 'Extension manifest is a reparse point'
  } else {
    try {
      $manifest = Get-Content -Raw -Encoding UTF8 -LiteralPath $manifestPath | ConvertFrom-Json
    }
    catch {
      Add-Issue 'Extension manifest JSON is invalid'
    }
  }
}

if ($null -ne $manifest) {
  Assert-JsonInteger -Object $manifest -Name 'schema_version' -Expected 1 -Context 'manifest'

  $source = Get-ManifestObject -Object $manifest -Name 'source' -Context 'manifest'
  Assert-JsonString -Object $source -Name 'repository' -Expected $sourceRepository -Context 'source'
  Assert-JsonString -Object $source -Name 'version' -Expected $sourceVersion -Context 'source'
  Assert-JsonString -Object $source -Name 'commit' -Expected $sourceCommit -Context 'source'
  Assert-JsonString -Object $source -Name 'license' -Expected $sourceLicense -Context 'source'

  $installer = Get-ManifestObject -Object $manifest -Name 'installer' -Context 'manifest'
  Assert-JsonString -Object $installer -Name 'repository' -Expected $installerRepository -Context 'installer'
  Assert-JsonString -Object $installer -Name 'version' -Expected $installerVersion -Context 'installer'
  Assert-JsonString -Object $installer -Name 'license' -Expected $installerLicense -Context 'installer'
  Assert-JsonString -Object $installer -Name 'agent' -Expected $installerAgent -Context 'installer'
  Assert-JsonString -Object $installer -Name 'scope' -Expected $installerScope -Context 'installer'
  Assert-JsonString -Object $installer -Name 'mode' -Expected $installerMode -Context 'installer'
  Assert-JsonBoolean -Object $installer -Name 'telemetry_disabled' -Expected $true -Context 'installer'

  $requiredProperty = $manifest.PSObject.Properties['required_skills']
  if ($null -eq $requiredProperty) {
    Add-Issue 'Missing manifest array: required_skills'
    $requiredSkills = @()
  } else {
    $requiredSkills = @($requiredProperty.Value)
  }

  foreach ($skill in $expectedSkills) {
    $matches = @($requiredSkills | Where-Object { $_ -is [string] -and $_ -ceq $skill })
    if ($matches.Count -eq 0) {
      Add-Issue "Missing required skill: $skill"
    } elseif ($matches.Count -gt 1) {
      Add-Issue "Duplicate required skill: $skill"
    }
  }

  foreach ($skill in $requiredSkills) {
    if (-not ($skill -is [string]) -or [string]::IsNullOrWhiteSpace([string]$skill)) {
      Add-Issue 'Required skill entry must be a non-empty string'
    } elseif (-not ($expectedSkills -ccontains [string]$skill)) {
      Add-Issue "Unexpected required skill: $skill"
    }
  }

  $forbiddenProperty = $manifest.PSObject.Properties['forbidden_skills']
  if ($null -eq $forbiddenProperty) {
    Add-Issue 'Missing manifest array: forbidden_skills'
    $forbiddenSkills = @()
  } else {
    $forbiddenSkills = @($forbiddenProperty.Value)
  }

  foreach ($skill in $requiredSkills) {
    if ($skill -is [string] -and $forbiddenSkills -ccontains [string]$skill) {
      Add-Issue "Required skill overlaps forbidden skill: $skill"
    }
  }

  $files = Get-ManifestObject -Object $manifest -Name 'files' -Context 'manifest'
  $seenPaths = @{}
  $manifestLeafPaths = @()
  $manifestOverlayEntries = @()

  foreach ($groupName in @('docs', 'overlay', 'example')) {
    if ($null -eq $files) {
      $entries = @()
    } else {
      $groupProperty = $files.PSObject.Properties[$groupName]
      if ($null -eq $groupProperty) {
        Add-Issue "Missing manifest file array: files.$groupName"
        $entries = @()
      } elseif ($null -eq $groupProperty.Value) {
        Add-Issue "Manifest file group is not an array: files.$groupName"
        $entries = @()
      } elseif (-not ($groupProperty.Value -is [System.Array])) {
        Add-Issue "Manifest file group is not an array: files.$groupName"
        $entries = @($groupProperty.Value)
      } else {
        $entries = @($groupProperty.Value)
      }
    }

    if ($groupName -ceq 'overlay') {
      $manifestOverlayEntries = @($entries)
    }

    $fileCount += $entries.Count
    foreach ($entry in $entries) {
      if (-not ($entry -is [string]) -or [string]::IsNullOrWhiteSpace([string]$entry)) {
        Add-Issue "Extension path must be a non-empty string: files.$groupName"
        continue
      }

      $relative = [string]$entry
      if ($relative -cne $relative.Trim()) {
        Add-Issue "Extension path has surrounding whitespace: $relative"
        continue
      }

      $segments = @($relative -split '[\\/]')
      if ([System.IO.Path]::IsPathRooted($relative) -or $segments -contains '..') {
        Add-Issue "Extension path must stay inside the extension: $relative"
        continue
      }

      if ($segments -contains '' -or $segments -contains '.') {
        Add-Issue "Extension path is not canonical: $relative"
        continue
      }

      $normalized = $relative.Replace('\', '/')
      if ($seenPaths.ContainsKey($normalized)) {
        Add-Issue "Duplicate extension path: $relative"
        continue
      }
      $seenPaths[$normalized] = $true

      try {
        $resolved = [System.IO.Path]::GetFullPath((Join-Path $extensionFullPath $relative))
      }
      catch {
        Add-Issue "Extension path is invalid: $relative"
        continue
      }

      if (-not $resolved.StartsWith($extensionPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
        Add-Issue "Extension path must stay inside the extension: $relative"
        continue
      }

      $crossesReparsePoint = $false
      $cursor = $extensionFullPath
      foreach ($segment in $segments) {
        $cursor = Join-Path $cursor $segment
        if (Test-Path -LiteralPath $cursor) {
          $item = Get-Item -LiteralPath $cursor -Force
          if (($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) {
            Add-Issue "Extension path crosses a reparse point: $relative"
            $crossesReparsePoint = $true
            break
          }
        }
      }
      if ($crossesReparsePoint) {
        continue
      }

      if (-not (Test-Path -LiteralPath $resolved)) {
        Add-Issue "Missing extension file: $relative"
      } elseif (-not (Test-Path -LiteralPath $resolved -PathType Leaf)) {
        Add-Issue "Extension entry is not a leaf file: $relative"
      }

      if ($normalized -ceq 'extension-manifest.json') {
        Add-Issue 'Extension manifest must not list itself'
      } else {
        $manifestLeafPaths += $normalized
      }
    }
  }

  Test-ExactStringArrayContract -Actual $manifestOverlayEntries -Expected $expectedOverlayPaths -Message 'Manifest overlay paths do not match required copy-only overlay'

  $expectedLeafSet = @{
    'extension-manifest.json' = $true
  }
  foreach ($relative in $manifestLeafPaths) {
    $expectedLeafSet[$relative] = $true
  }

  $actualLeafSet = @{}
  if (-not (Test-Path -LiteralPath $extensionFullPath -PathType Container)) {
    Add-Issue 'Extension root is missing'
  } else {
    foreach ($file in @($extensionTreeEntries | Where-Object { -not $_.PSIsContainer })) {
      $relative = $file.FullName.Substring($extensionPrefix.Length).Replace('\', '/')
      $actualLeafSet[$relative] = $true
    }
  }

  foreach ($relative in $expectedLeafSet.Keys) {
    if (-not $actualLeafSet.ContainsKey($relative)) {
      Add-Issue "Missing extension leaf file: $relative"
    }
  }
  foreach ($relative in $actualLeafSet.Keys) {
    if (-not $expectedLeafSet.ContainsKey($relative)) {
      Add-Issue "Unlisted extension leaf file: $relative"
    }
  }
}

if ($extensionPathSafe) {
  $ownedContextRelative = $overlayPrefix + '/.agents/product-marketing.md'
  foreach ($overlayFile in $overlayTreeFiles) {
    $relative = $overlayFile.FullName.Substring($extensionPrefix.Length).Replace('\', '/')
    if ($relative -ceq $ownedContextRelative) {
      Add-Issue 'Overlay must not own .agents/product-marketing.md'
    }
    $content = Read-Utf8Document -Path $overlayFile.FullName -Label $relative
    Test-OverlaySafetyFields -Content $content -Label $relative
  }

  $overlaySpecs = @(
    [pscustomobject]@{
      Relative = $expectedOverlayPaths[0]
      Kind = 'root-readme'
      Fields = [ordered]@{
        tags = $overlayTagValue
        user_approved = 'false'
        external_action = 'none'
      }
    },
    [pscustomobject]@{
      Relative = $expectedOverlayPaths[1]
      Kind = 'product-summary'
      Fields = [ordered]@{
        tags = $overlayTagValue
        context_version = 'v1'
        synced_at = ''
        source_scope = ''
        evidence_refs = '[]'
        user_approved = 'false'
        external_action = 'none'
      }
    },
    [pscustomobject]@{
      Relative = $expectedOverlayPaths[2]
      Kind = 'empty-table'
      TableHeading = $themeTableHeading
      TableHeader = $themeTableHeader
      Fields = [ordered]@{
        tags = $overlayTagValue
        source_scope = ''
        source_count = ''
        evidence_refs = '[]'
        confidence = 'low'
        confidence_scheme = 'marketing-v1'
        identity_pending = 'false'
        user_approved = 'false'
        external_action = 'none'
      }
    },
    [pscustomobject]@{
      Relative = $expectedOverlayPaths[3]
      Kind = 'empty-table'
      TableHeading = $opportunityTableHeading
      TableHeader = $opportunityTableHeader
      Fields = [ordered]@{
        tags = $overlayTagValue
        source_scope = ''
        source_count = ''
        evidence_refs = '[]'
        confidence = 'low'
        confidence_scheme = 'marketing-v1'
        identity_pending = 'false'
        user_approved = 'false'
        external_action = 'none'
      }
    },
    [pscustomobject]@{
      Relative = $expectedOverlayPaths[4]
      Kind = 'growth-loop'
      Fields = [ordered]@{
        tags = $overlayTagValue
        source_scope = ''
        source_count = ''
        evidence_refs = '[]'
        confidence = 'low'
        confidence_scheme = 'marketing-v1'
        identity_pending = 'false'
        user_approved = 'false'
        external_action = 'none'
        state = 'draft'
        last_run = ''
        dedupe_key = ''
      }
    },
    [pscustomobject]@{
      Relative = $expectedOverlayPaths[5]
      Kind = 'draft-readme'
      Fields = [ordered]@{
        tags = $overlayTagValue
        user_approved = 'false'
        external_action = 'none'
      }
    }
  )

  foreach ($spec in $overlaySpecs) {
    $overlayPath = [System.IO.Path]::GetFullPath((Join-Path $extensionRoot ($spec.Relative.Replace('/', '\'))))
    if (-not $safeExtensionFiles.ContainsKey($overlayPath)) {
      continue
    }
    $content = Read-Utf8Document -Path $overlayPath -Label $spec.Relative
    if ($null -eq $content) {
      continue
    }
    $visibleContent = Get-VisibleMarkdownContent -Content $content

    $fields = Get-OverlayFrontmatter -Content $content -Label $spec.Relative
    if ($null -ne $fields) {
      foreach ($actualFieldName in $fields.Keys) {
        if (-not (@($spec.Fields.Keys) -ccontains [string]$actualFieldName)) {
          Add-Issue "Unknown overlay frontmatter field: $actualFieldName in $($spec.Relative)"
        }
      }
    }
    foreach ($fieldName in $spec.Fields.Keys) {
      Test-OverlayFrontmatterField -Fields $fields -Name $fieldName -Expected ([string]$spec.Fields[$fieldName]) -Label $spec.Relative
    }
    if ($null -ne $fields -and $fields.ContainsKey('confidence')) {
      Test-OverlayFrontmatterField -Fields $fields -Name 'confidence_scheme' -Expected 'marketing-v1' -Label $spec.Relative
    }

    $hasCoreTarget = $content.IndexOf($corePersonDirectoryName, [System.StringComparison]::Ordinal) -ge 0
    if (-not $hasCoreTarget) {
      $hasCoreTarget = $content.IndexOf($coreDemandDirectoryName, [System.StringComparison]::Ordinal) -ge 0
    }
    if ($hasCoreTarget) {
      Add-Issue "Overlay must not reference core person or demand paths: $($spec.Relative)"
    }

    switch ($spec.Kind) {
      'root-readme' {
        $hasContextPath = $visibleContent.IndexOf('.agents/product-marketing.md', [System.StringComparison]::Ordinal) -ge 0
        $hasAuthority = $visibleContent.IndexOf('authoritative context', [System.StringComparison]::OrdinalIgnoreCase) -ge 0
        if (-not $hasContextPath -or -not $hasAuthority) {
          Add-Issue 'Overlay README missing contract: authoritative context'
        }
        if ($visibleContent.IndexOf('visible mirror', [System.StringComparison]::OrdinalIgnoreCase) -lt 0) {
          Add-Issue 'Overlay README missing contract: visible mirror'
        }
        if ($visibleContent.IndexOf('downstream aggregation rule', [System.StringComparison]::OrdinalIgnoreCase) -lt 0 -or $visibleContent.IndexOf('confidence_scheme: marketing-v1', [System.StringComparison]::Ordinal) -lt 0) {
          Add-Issue 'Overlay README missing contract: downstream confidence scheme'
        }
        if ($visibleContent.IndexOf('does not overwrite core confidence', [System.StringComparison]::OrdinalIgnoreCase) -lt 0) {
          Add-Issue 'Overlay README missing contract: core confidence isolation'
        }
        if ($visibleContent.IndexOf('optional and removable', [System.StringComparison]::OrdinalIgnoreCase) -lt 0) {
          Add-Issue 'Overlay README missing contract: optional removal'
        }
      }
      'product-summary' {
        if ($visibleContent.IndexOf('.agents/product-marketing.md', [System.StringComparison]::Ordinal) -lt 0 -or $visibleContent.IndexOf('visible mirror', [System.StringComparison]::OrdinalIgnoreCase) -lt 0) {
          Add-Issue 'Overlay product summary must remain an authoritative-context mirror'
        }
      }
      'empty-table' {
        Test-RequiredEmptyOverlayTable -Content $visibleContent -Label $spec.Relative -Heading $spec.TableHeading -ExpectedHeader $spec.TableHeader
        if ($visibleContent.IndexOf('input_policy: exclude_identity_pending_true', [System.StringComparison]::Ordinal) -lt 0) {
          Add-Issue "Overlay page missing identity exclusion policy: $($spec.Relative)"
        }
        if ($visibleContent.IndexOf('missing_data: unknown_or_null', [System.StringComparison]::Ordinal) -lt 0) {
          Add-Issue "Overlay page missing unknown-data policy: $($spec.Relative)"
        }
      }
      'growth-loop' {
        $headings = @(Get-MarkdownHeadings -Content $visibleContent)
        foreach ($requiredHeading in @($loopInputHeading, $loopStepsHeading, $loopSelfCheckHeading, $loopStopHeading, $loopHumanGateHeading, 'Changelog')) {
          $headingMatches = @($headings | Where-Object { $_.Text -ceq $requiredHeading })
          if ($headingMatches.Count -eq 0) {
            Add-Issue "Missing overlay heading: $requiredHeading in $($spec.Relative)"
          } elseif ($headingMatches.Count -gt 1) {
            Add-Issue "Duplicate overlay heading: $requiredHeading in $($spec.Relative)"
          }
        }
        foreach ($token in @('check_cadence:', 'acts_when:', 'self_check:', 'stop_on_error:', 'manual_kill_switch:', 'human_gate:', 'output: local_report_or_draft')) {
          if ($visibleContent.IndexOf($token, [System.StringComparison]::Ordinal) -lt 0) {
            Add-Issue "Growth loop missing plan contract: $token"
          }
        }
      }
      'draft-readme' {
        if ($visibleContent.IndexOf($draftNamingToken, [System.StringComparison]::Ordinal) -lt 0) {
          Add-Issue 'Overlay draft README missing naming contract'
        }
        $headings = @(Get-MarkdownHeadings -Content $visibleContent)
        foreach ($requiredHeading in @($verifiedFactsHeading, $hypothesesHeading)) {
          if (@($headings | Where-Object { $_.Text -ceq $requiredHeading }).Count -eq 0) {
            Add-Issue "Overlay draft README missing fact-hypothesis heading: $requiredHeading"
          }
        }
      }
    }
  }
}

$extensionReadmePath = Join-Path $extensionRoot 'README.md'
$installGuidePath = Join-Path $extensionRoot $installGuideName
$sourceProvenancePath = Join-Path $root 'source-provenance.md'
$noticePath = Join-Path $root 'NOTICE.md'
$extensionReadme = $null
$installGuide = $null
if ($extensionPathSafe) {
  $extensionReadmeFullPath = [System.IO.Path]::GetFullPath($extensionReadmePath)
  $installGuideFullPath = [System.IO.Path]::GetFullPath($installGuidePath)
  if ($safeExtensionFiles.ContainsKey($extensionReadmeFullPath)) {
    $extensionReadme = Read-Utf8Document -Path $extensionReadmeFullPath -Label 'extension README'
  }
  if ($safeExtensionFiles.ContainsKey($installGuideFullPath)) {
    $installGuide = Read-Utf8Document -Path $installGuideFullPath -Label 'install guide'
  }
}
$sourceProvenance = Read-Utf8Document -Path $sourceProvenancePath -Label 'source-provenance.md'
$notice = Read-Utf8Document -Path $noticePath -Label 'NOTICE.md'
Test-DocumentContracts -Content $sourceProvenance -Label 'source-provenance.md'
Test-DocumentContracts -Content $notice -Label 'NOTICE.md'
Test-DocumentContracts -Content $extensionReadme -Label 'extension README'
Test-DocumentContracts -Content $installGuide -Label 'install guide'

if ($null -ne $installGuide) {
  $commandMatches = [regex]::Matches($installGuide, '(?im)^[ \t]*npx[ \t]+skills@[^ \t\r\n]+[ \t]+add[^\r\n]*$')
  if ($commandMatches.Count -ne 1) {
    Add-Issue 'Install guide must contain exactly one skills add command'
  }

  if ($commandMatches.Count -gt 0) {
    $command = $commandMatches[0].Value.Trim()
    $normalizedCommand = [regex]::Replace($command, '[ \t]+', ' ')
    if ($normalizedCommand -cne $expectedInstallCommand) {
      Add-Issue 'Install guide command does not match fixed contract'
    }

    if (-not [regex]::IsMatch($command, '(?i)^npx[ \t]+skills@1\.5\.19[ \t]+add(?:[ \t]|$)')) {
      Add-Issue 'Install guide missing: skills@1.5.19'
    }

    $requiredCommandFragments = @(
      [pscustomobject]@{ Value = ($sourceRepository + '/tree/' + $sourceCommit); Error = 'fixed source commit' }
    )
    foreach ($fragment in $requiredCommandFragments) {
      if ($command.IndexOf($fragment.Value, [System.StringComparison]::Ordinal) -lt 0) {
        Add-Issue "Install guide missing: $($fragment.Error)"
      }
    }

    if (-not [regex]::IsMatch($command, '(?i)(?<!\S)--agent\s+codex(?!\S)')) {
      Add-Issue 'Install guide missing: --agent codex'
    }
    if (-not [regex]::IsMatch($command, '(?i)(?<!\S)--copy(?!\S)')) {
      Add-Issue 'Install guide missing: --copy'
    }
    if (-not [regex]::IsMatch($command, '(?i)(?<!\S)--yes(?!\S)')) {
      Add-Issue 'Install guide missing: --yes'
    }

    $skillMatches = [regex]::Matches($command, '(?i)(?<!\S)--skill\s+([A-Za-z0-9-]+)')
    $commandSkills = @($skillMatches | ForEach-Object { $_.Groups[1].Value })
    if ($commandSkills.Count -ne 5) {
      Add-Issue "Install guide must contain exactly five --skill flags; found $($commandSkills.Count)"
    }
    foreach ($skill in $expectedSkills) {
      $matches = @($commandSkills | Where-Object { $_ -ceq $skill })
      if ($matches.Count -eq 0) {
        Add-Issue "Install guide missing skill flag: $skill"
      } elseif ($matches.Count -gt 1) {
        Add-Issue "Install guide duplicate skill flag: $skill"
      }
    }
    foreach ($skill in $commandSkills) {
      if (-not ($expectedSkills -ccontains $skill)) {
        Add-Issue "Install guide has unexpected skill flag: $skill"
      }
    }

    if ([regex]::IsMatch($command, '(?i)(?<!\S)-g(?!\S)')) {
      Add-Issue 'Install guide must not use -g'
    }
    if ([regex]::IsMatch($command, '(?i)(?<!\S)--global(?!\S)')) {
      Add-Issue 'Install guide must not use --global'
    }
    if ([regex]::IsMatch($command, '(?i)(?:tree/|archive/|@)main(?:[/?#\s]|$)')) {
      Add-Issue 'Install guide must not use main source'
    }
  }

  $powershellBlocks = [regex]::Matches($installGuide, '(?ms)```powershell[ \t]*\r?\n(.*?)\r?\n```')
  $installBlocks = @($powershellBlocks | Where-Object { $_.Groups[1].Value.IndexOf('DISABLE_TELEMETRY', [System.StringComparison]::Ordinal) -ge 0 })
  if ($installBlocks.Count -ne 1) {
    Add-Issue 'Install guide must contain exactly one telemetry install block'
  } else {
    $installBlock = $installBlocks[0].Groups[1].Value.Replace("`r`n", "`n").Trim()
    if ($installBlock -cne $expectedInstallBlock) {
      Add-Issue 'Install guide telemetry block does not match fixed contract'
    }
  }

  if (-not [regex]::IsMatch($installGuide, "(?m)^\s*\`$env:DISABLE_TELEMETRY\s*=\s*'1'\s*$")) {
    Add-Issue 'Install guide missing: DISABLE_TELEMETRY=1'
  }
  if (-not [regex]::IsMatch($installGuide, '(?m)^\s*Remove-Item\s+Env:DISABLE_TELEMETRY\s*$')) {
    Add-Issue 'Install guide missing telemetry cleanup'
  }
}

$redistributed = @{}
if ($extensionPathSafe) {
  foreach ($item in $publicTreeEntries) {
    $relative = $item.FullName.Substring($rootPrefix.Length).Replace('\', '/')
    $segments = @($relative -split '/')
    $hasSkillPath = $false
    for ($index = 0; $index -lt ($segments.Count - 1); $index++) {
      if ($segments[$index] -ieq '.agents' -and $segments[$index + 1] -ieq 'skills') {
        $hasSkillPath = $true
        break
      }
    }
    $isSkillFile = -not $item.PSIsContainer -and $item.Name -ieq 'SKILL.md'
    if (($hasSkillPath -or $isSkillFile) -and -not $redistributed.ContainsKey($relative)) {
      $redistributed[$relative] = $true
      Add-Issue "Redistributed third-party skill: $relative"
    }
  }
}

$corePromptPath = Join-Path $root $corePromptName
$corePrompt = Read-Utf8Document -Path $corePromptPath -Label 'core master prompt'
if ($null -ne $corePrompt) {
  foreach ($skill in $expectedSkills) {
    if ($corePrompt.IndexOf($skill, [System.StringComparison]::OrdinalIgnoreCase) -ge 0) {
      Add-Issue "Core prompt contains marketing enhancement step: $skill"
    }
  }
}

foreach ($vaultContainerName in @('starter-vault', 'example-vault')) {
  $vaultContainer = Join-Path $root $vaultContainerName
  if (-not (Test-Path -LiteralPath $vaultContainer -PathType Container)) {
    Add-Issue "Core Vault container is missing: $vaultContainerName"
    continue
  }

  $vaultFullPath = [System.IO.Path]::GetFullPath($vaultContainer).TrimEnd('\', '/')
  $vaultPrefix = $vaultFullPath + [System.IO.Path]::DirectorySeparatorChar
  foreach ($vaultItem in @($publicTreeEntries | Where-Object {
    $_.FullName.StartsWith($vaultPrefix, [System.StringComparison]::OrdinalIgnoreCase)
  })) {
    $hasEnhancementName = $vaultItem.Name -ceq $enhancementDirectoryName
    if (-not $vaultItem.PSIsContainer -and $vaultItem.BaseName -ceq $enhancementDirectoryName) {
      $hasEnhancementName = $true
    }
    if ($hasEnhancementName) {
      $relative = $vaultItem.FullName.Substring($rootPrefix.Length).Replace('\', '/')
      Add-Issue "Core Vault contains marketing enhancement path: $relative"
    }

    if (-not $vaultItem.PSIsContainer -and ($vaultItem.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -eq 0) {
      $relative = $vaultItem.FullName.Substring($rootPrefix.Length).Replace('\', '/')
      try {
        $vaultContent = [System.IO.File]::ReadAllText($vaultItem.FullName, [System.Text.Encoding]::UTF8)
        if ($vaultContent.IndexOf($enhancementDirectoryName, [System.StringComparison]::Ordinal) -ge 0) {
          Add-Issue "Core Vault references marketing enhancement path: $relative"
        }
      }
      catch {
        Add-Issue "Cannot read core Vault file: $relative"
      }
    }
  }
}

if ($script:issues.Count -gt 0) {
  foreach ($issue in $script:issues) {
    [Console]::Error.WriteLine($issue)
  }
  exit 1
}

Write-Output "MARKETING_PACK_OK mode=$Mode files=$fileCount skills=5"
