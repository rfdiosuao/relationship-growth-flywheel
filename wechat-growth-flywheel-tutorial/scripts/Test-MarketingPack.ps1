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
    return [System.IO.File]::ReadAllText($Path, [System.Text.Encoding]::UTF8)
  }
  catch {
    Add-Issue "Cannot read required document: $Label"
    return $null
  }
}

function Test-SourceContract {
  param(
    [string]$Content,
    [string]$Label
  )

  if ($null -eq $Content) {
    return
  }

  $sourceIndex = $Content.IndexOf($sourceSlug, [System.StringComparison]::Ordinal)
  if ($sourceIndex -lt 0) {
    Add-Issue "Source contract missing from ${Label}: $sourceSlug"
    return
  }

  $installerIndex = $Content.IndexOf($installerSlug, $sourceIndex + $sourceSlug.Length, [System.StringComparison]::Ordinal)
  if ($installerIndex -lt 0) {
    Add-Issue "Source contract boundary missing from ${Label}: $installerSlug"
    $sourceRecord = $Content.Substring($sourceIndex)
  } else {
    $sourceRecord = $Content.Substring($sourceIndex, $installerIndex - $sourceIndex)
  }

  foreach ($fragment in @($sourceVersion, $sourceCommit, $sourceLicense)) {
    if ($sourceRecord.IndexOf($fragment, [System.StringComparison]::Ordinal) -lt 0) {
      Add-Issue "Source contract missing from ${Label}: $fragment"
    }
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

$manifest = $null
if (-not $extensionPathSafe) {
} elseif (-not (Test-Path -LiteralPath $manifestPath -PathType Leaf)) {
  Add-Issue 'Extension manifest is missing'
} else {
  try {
    $manifest = Get-Content -Raw -Encoding UTF8 -LiteralPath $manifestPath | ConvertFrom-Json
  }
  catch {
    Add-Issue 'Extension manifest JSON is invalid'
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

  foreach ($groupName in @('docs', 'overlay', 'example')) {
    if ($null -eq $files) {
      $entries = @()
    } else {
      $groupProperty = $files.PSObject.Properties[$groupName]
      if ($null -eq $groupProperty) {
        Add-Issue "Missing manifest file array: files.$groupName"
        $entries = @()
      } elseif ($null -eq $groupProperty.Value) {
        $entries = @()
      } elseif ($groupProperty.Value -is [string] -or -not ($groupProperty.Value -is [System.Collections.IEnumerable])) {
        Add-Issue "Manifest file group is not an array: files.$groupName"
        $entries = @($groupProperty.Value)
      } else {
        $entries = @($groupProperty.Value)
      }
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
    foreach ($file in @(Get-ChildItem -LiteralPath $extensionFullPath -Recurse -Force -File)) {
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

$extensionReadmePath = Join-Path $extensionRoot 'README.md'
$installGuidePath = Join-Path $extensionRoot $installGuideName
$sourceProvenancePath = Join-Path $root 'source-provenance.md'
$noticePath = Join-Path $root 'NOTICE.md'
if ($extensionPathSafe) {
  $extensionReadme = Read-Utf8Document -Path $extensionReadmePath -Label 'extension README'
  $installGuide = Read-Utf8Document -Path $installGuidePath -Label 'install guide'
} else {
  $extensionReadme = $null
  $installGuide = $null
}
$sourceProvenance = Read-Utf8Document -Path $sourceProvenancePath -Label 'source-provenance.md'
$notice = Read-Utf8Document -Path $noticePath -Label 'NOTICE.md'
Test-SourceContract -Content $sourceProvenance -Label 'source-provenance.md'
Test-SourceContract -Content $notice -Label 'NOTICE.md'
Test-SourceContract -Content $extensionReadme -Label 'extension README'
Test-SourceContract -Content $installGuide -Label 'install guide'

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
  foreach ($item in @(Get-ChildItem -LiteralPath $rootFullPath -Recurse -Force)) {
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

  foreach ($vaultItem in @(Get-ChildItem -LiteralPath $vaultContainer -Recurse -Force)) {
    $hasEnhancementName = $vaultItem.Name -ceq $enhancementDirectoryName
    if (-not $vaultItem.PSIsContainer -and $vaultItem.BaseName -ceq $enhancementDirectoryName) {
      $hasEnhancementName = $true
    }
    if ($hasEnhancementName) {
      $relative = $vaultItem.FullName.Substring($rootPrefix.Length).Replace('\', '/')
      Add-Issue "Core Vault contains marketing enhancement path: $relative"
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
