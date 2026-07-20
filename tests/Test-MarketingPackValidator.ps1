param()

$ErrorActionPreference = 'Stop'

$repositoryRoot = Split-Path -Parent $PSScriptRoot
$sourcePackage = Join-Path $repositoryRoot 'wechat-growth-flywheel-tutorial'
$windowsPowerShell = (Get-Command powershell.exe -ErrorAction Stop).Source
$tempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ('marketing-pack-validator-tests-' + [guid]::NewGuid().ToString('N'))
$extensionRelative = 'extensions\marketing-skills-growth-pack'
$installGuideName = (([char]0x5B89) + ([char]0x88C5) + ([char]0x4E0E) + ([char]0x9A8C) + ([char]0x6536) + '.md')
$enhancementName = ('10_' + ([char]0x589E) + ([char]0x957F) + ([char]0x589E) + ([char]0x5F3A))
$productSummaryName = (([char]0x4EA7) + ([char]0x54C1) + ([char]0x8425) + ([char]0x9500) + ([char]0x4E0A) + ([char]0x4E0B) + ([char]0x6587) + ([char]0x6458) + ([char]0x8981) + '.md')
$customerThemesName = (([char]0x5BA2) + ([char]0x6237) + ([char]0x4FE1) + ([char]0x53F7) + ([char]0x4E3B) + ([char]0x9898) + '.md')
$contentOpportunitiesName = (([char]0x5185) + ([char]0x5BB9) + ([char]0x673A) + ([char]0x4F1A) + ([char]0x6C60) + '.md')
$growthLoopName = (([char]0x589E) + ([char]0x957F) + ([char]0x5FAA) + ([char]0x73AF) + '.md')
$contentDraftsName = (([char]0x5185) + ([char]0x5BB9) + ([char]0x8349) + ([char]0x7A3F))
$corePersonDirectoryName = ('01_' + ([char]0x4EBA) + ([char]0x7269) + ([char]0x5E93))
$coreDemandDirectoryName = ('02_' + ([char]0x9700) + ([char]0x6C42) + ([char]0x5E93))
$loopInputHeading = (([char]0x8F93) + ([char]0x5165) + ([char]0x8303) + ([char]0x56F4))
$draftNamingToken = ('C001-' + ([char]0x4E3B) + ([char]0x9898) + ([char]0x77ED) + ([char]0x540D) + '.md')
$overlayPrefix = 'vault-overlay/' + $enhancementName
$expectedOverlayPaths = @(
  ($overlayPrefix + '/README.md'),
  ($overlayPrefix + '/' + $productSummaryName),
  ($overlayPrefix + '/' + $customerThemesName),
  ($overlayPrefix + '/' + $contentOpportunitiesName),
  ($overlayPrefix + '/' + $growthLoopName),
  ($overlayPrefix + '/' + $contentDraftsName + '/README.md')
)
$extensionPackagePrefix = $extensionRelative.Replace('\', '/')
$expectedPackageOverlayPaths = @($expectedOverlayPaths | ForEach-Object { ($extensionPackagePrefix + '/' + $_) })
$expectedInstallCommand = 'npx skills@1.5.19 add https://github.com/coreyhaines31/marketingskills/tree/67264763cb107d61749f418d081c56e5bcbc0209 --agent codex --copy --yes --skill product-marketing --skill customer-research --skill content-strategy --skill marketing-loops --skill copywriting'
$script:passed = 0
$script:skipped = 0
$script:failures = @()
$script:cleanupSafe = $true
$script:knownReparsePaths = @()

function Write-Utf8File {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Path,

    [Parameter(Mandatory = $true)]
    [string]$Content
  )

  $parent = Split-Path -Parent $Path
  if (-not (Test-Path -LiteralPath $parent -PathType Container)) {
    New-Item -ItemType Directory -Path $parent -Force | Out-Null
  }

  $utf8 = New-Object System.Text.UTF8Encoding($false)
  [System.IO.File]::WriteAllText($Path, $Content, $utf8)
}

function New-ValidatorSandbox {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Name
  )

  $sandbox = Join-Path $tempRoot $Name
  New-Item -ItemType Directory -Path $sandbox -Force | Out-Null
  Copy-Item -LiteralPath $sourcePackage -Destination $sandbox -Recurse -Force
  return (Join-Path $sandbox 'wechat-growth-flywheel-tutorial')
}

function Invoke-Validator {
  param(
    [Parameter(Mandatory = $true)]
    [string]$ScriptPath,

    [string[]]$Arguments = @()
  )

  $commandArguments = @(
    '-NoProfile',
    '-ExecutionPolicy', 'Bypass',
    '-File', $ScriptPath
  ) + @($Arguments)

  $previousErrorActionPreference = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  try {
    $captured = & $windowsPowerShell @commandArguments 2>&1
    $exitCode = $LASTEXITCODE
  }
  finally {
    $ErrorActionPreference = $previousErrorActionPreference
  }

  $output = ($captured | ForEach-Object { $_.ToString() }) -join [Environment]::NewLine
  return [pscustomobject]@{
    ExitCode = $exitCode
    Output = $output
  }
}

function Record-Pass {
  param([string]$Name)

  $script:passed++
  Write-Output "PASS $Name"
}

function Record-Failure {
  param(
    [string]$Name,
    [string]$Reason
  )

  $script:failures += "$Name - $Reason"
  Write-Output "FAIL $Name - $Reason"
}

function Record-Skip {
  param(
    [string]$Name,
    [string]$Reason
  )

  $script:skipped++
  Write-Output "SKIP $Name - $Reason"
}

function Get-RejectionProblem {
  param(
    [Parameter(Mandatory = $true)]
    [psobject]$Result,

    [string[]]$Expected = @()
  )

  if ($Result.ExitCode -ne 1) {
    return "expected exit 1, received exit $($Result.ExitCode)"
  }

  foreach ($fragment in $Expected) {
    if ($Result.Output.IndexOf($fragment, [System.StringComparison]::OrdinalIgnoreCase) -lt 0) {
      $singleLine = $Result.Output -replace '\r?\n', ' | '
      return "missing output fragment '$fragment'; output=$singleLine"
    }
  }

  return $null
}

function Assert-Rejected {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Name,

    [Parameter(Mandatory = $true)]
    [psobject]$Result,

    [string[]]$Expected = @()
  )

  $problem = Get-RejectionProblem -Result $Result -Expected $Expected
  if ($null -ne $problem) {
    Record-Failure $Name $problem
  } else {
    Record-Pass $Name
  }
}

function Assert-Accepted {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Name,

    [Parameter(Mandatory = $true)]
    [psobject]$Result,

    [Parameter(Mandatory = $true)]
    [string]$Expected
  )

  if ($Result.ExitCode -ne 0) {
    $singleLine = $Result.Output -replace '\r?\n', ' | '
    Record-Failure $Name "expected exit 0, received exit $($Result.ExitCode); output=$singleLine"
    return
  }

  $actual = $Result.Output.Trim()
  if ($actual -cne $Expected) {
    Record-Failure $Name "unexpected output '$actual'; expected '$Expected'"
    return
  }

  Record-Pass $Name
}

function Invoke-ScriptContent {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Name,

    [Parameter(Mandatory = $true)]
    [string]$Content,

    [Parameter(Mandatory = $true)]
    [string]$WorkingDirectory
  )

  $scriptPath = Join-Path $tempRoot ("fixture-$Name.ps1")
  Write-Utf8File $scriptPath $Content
  Push-Location $WorkingDirectory
  try {
    return Invoke-Validator $scriptPath
  }
  finally {
    Pop-Location
  }
}

function Get-PowerShellBlock {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Content,

    [Parameter(Mandatory = $true)]
    [string]$Needle
  )

  $matches = [regex]::Matches($Content, '(?ms)```powershell[ \t]*\r?\n(.*?)\r?\n```')
  $selected = @($matches | Where-Object { $_.Groups[1].Value.IndexOf($Needle, [System.StringComparison]::Ordinal) -ge 0 })
  if ($selected.Count -ne 1) {
    throw "Expected one PowerShell block containing: $Needle"
  }

  return $selected[0].Groups[1].Value
}

function Get-MarkdownSectionMatch {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Content,

    [Parameter(Mandatory = $true)]
    [string]$Heading
  )

  $pattern = '(?ms)^#{2,6}[ \t]+' + [regex]::Escape($Heading) + '[ \t]*\r?\n(?<body>.*?)(?=^#{1,6}[ \t]+|\z)'
  return [regex]::Match($Content, $pattern)
}

function Set-MarkdownSectionPattern {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Path,

    [Parameter(Mandatory = $true)]
    [string]$Heading,

    [Parameter(Mandatory = $true)]
    [string]$Pattern,

    [Parameter(Mandatory = $true)]
    [string]$Replacement
  )

  $content = Get-Content -Raw -Encoding UTF8 -LiteralPath $Path
  $section = Get-MarkdownSectionMatch -Content $content -Heading $Heading
  if (-not $section.Success) {
    throw "Missing structured section '$Heading': $Path"
  }

  $bodyGroup = $section.Groups['body']
  $regex = New-Object System.Text.RegularExpressions.Regex($Pattern)
  if (-not $regex.IsMatch($bodyGroup.Value)) {
    throw "Missing structured value '$Pattern' in section '$Heading': $Path"
  }

  $newBody = $regex.Replace($bodyGroup.Value, $Replacement, 1)
  $updated = $content.Substring(0, $bodyGroup.Index) + $newBody + $content.Substring($bodyGroup.Index + $bodyGroup.Length)
  Write-Utf8File $Path $updated
}

function Insert-BeforeMarkdownHeading {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Path,

    [Parameter(Mandatory = $true)]
    [string]$Heading,

    [Parameter(Mandatory = $true)]
    [string]$InsertedText
  )

  $content = Get-Content -Raw -Encoding UTF8 -LiteralPath $Path
  $pattern = '(?m)^(?<marks>#{2,6})[ \t]+' + [regex]::Escape($Heading) + '[ \t]*$'
  $match = [regex]::Match($content, $pattern)
  if (-not $match.Success) {
    throw "Missing heading '$Heading': $Path"
  }

  $insert = $match.Groups['marks'].Value + ' Unrelated Metadata' + [Environment]::NewLine + $InsertedText + [Environment]::NewLine + [Environment]::NewLine
  $updated = $content.Substring(0, $match.Index) + $insert + $content.Substring($match.Index)
  Write-Utf8File $Path $updated
}

function Append-ToMarkdownSection {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Path,

    [Parameter(Mandatory = $true)]
    [string]$Heading,

    [Parameter(Mandatory = $true)]
    [string]$InsertedText
  )

  $content = Get-Content -Raw -Encoding UTF8 -LiteralPath $Path
  $section = Get-MarkdownSectionMatch -Content $content -Heading $Heading
  if (-not $section.Success) {
    throw "Missing structured section '$Heading': $Path"
  }

  $bodyGroup = $section.Groups['body']
  $newBody = $bodyGroup.Value.TrimEnd("`r", "`n") + [Environment]::NewLine + $InsertedText + [Environment]::NewLine
  $updated = $content.Substring(0, $bodyGroup.Index) + $newBody + $content.Substring($bodyGroup.Index + $bodyGroup.Length)
  Write-Utf8File $Path $updated
}

function Get-SourceDocuments {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Package
  )

  $extension = Join-Path $Package $extensionRelative
  return @(
    [pscustomobject]@{ Label = 'source-provenance.md'; Path = (Join-Path $Package 'source-provenance.md') },
    [pscustomobject]@{ Label = 'NOTICE.md'; Path = (Join-Path $Package 'NOTICE.md') },
    [pscustomobject]@{ Label = 'extension README'; Path = (Join-Path $extension 'README.md') },
    [pscustomobject]@{ Label = 'install guide'; Path = (Join-Path $extension $installGuideName) }
  )
}

function Get-OverlayFilePath {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Package,

    [Parameter(Mandatory = $true)]
    [string]$RelativePath
  )

  $extension = Join-Path $Package $extensionRelative
  return (Join-Path $extension ($RelativePath.Replace('/', '\')))
}

function Set-ExpectedOverlayManifest {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Package
  )

  $manifestPath = Join-Path (Join-Path $Package $extensionRelative) 'extension-manifest.json'
  $manifest = Get-Content -Raw -Encoding UTF8 -LiteralPath $manifestPath | ConvertFrom-Json
  $manifest.files.overlay = @($expectedOverlayPaths)
  Write-Utf8File $manifestPath ($manifest | ConvertTo-Json -Depth 8)
}

function Assert-ExactStringArray {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Name,

    [AllowNull()]
    [AllowEmptyCollection()]
    [object[]]$Actual,

    [Parameter(Mandatory = $true)]
    [AllowEmptyCollection()]
    [object[]]$Expected
  )

  $actualItems = @($Actual)
  $expectedItems = @($Expected)
  $matches = $actualItems.Count -eq $expectedItems.Count
  if ($matches) {
    for ($index = 0; $index -lt $expectedItems.Count; $index++) {
      if (-not ($actualItems[$index] -is [string]) -or [string]$actualItems[$index] -cne [string]$expectedItems[$index]) {
        $matches = $false
        break
      }
    }
  }

  if ($matches) {
    Record-Pass $Name
  } else {
    Record-Failure $Name ("actual=[{0}] expected=[{1}]" -f ($actualItems -join ', '), ($expectedItems -join ', '))
  }
}

function Test-SourceOverlayManifests {
  $extensionManifestPath = Join-Path (Join-Path $sourcePackage $extensionRelative) 'extension-manifest.json'
  $extensionManifest = Get-Content -Raw -Encoding UTF8 -LiteralPath $extensionManifestPath | ConvertFrom-Json
  Assert-ExactStringArray -Name 'extension manifest lists exact overlay files' -Actual @($extensionManifest.files.overlay) -Expected $expectedOverlayPaths

  $packageManifestPath = Join-Path $sourcePackage 'package-manifest.json'
  $packageManifest = Get-Content -Raw -Encoding UTF8 -LiteralPath $packageManifestPath | ConvertFrom-Json
  $overlayPackagePrefix = $extensionPackagePrefix + '/vault-overlay/'
  foreach ($phase in @('marketing', 'final')) {
    $phaseEntries = @($packageManifest.PSObject.Properties[$phase].Value)
    $actualOverlay = @($phaseEntries | Where-Object {
      $_ -is [string] -and ([string]$_).StartsWith($overlayPackagePrefix, [System.StringComparison]::Ordinal)
    })
    Assert-ExactStringArray -Name ("package manifest {0} lists exact overlay files" -f $phase) -Actual $actualOverlay -Expected $expectedPackageOverlayPaths
  }

  $skeletonEntries = @($packageManifest.skeleton)
  $skeletonOverlay = @($skeletonEntries | Where-Object {
    $_ -is [string] -and ([string]$_).StartsWith($overlayPackagePrefix, [System.StringComparison]::Ordinal)
  })
  Assert-ExactStringArray -Name 'package manifest skeleton excludes overlay files' -Actual $skeletonOverlay -Expected @()
}

function Set-OverlayFieldValue {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Package,

    [Parameter(Mandatory = $true)]
    [string]$RelativePath,

    [Parameter(Mandatory = $true)]
    [string]$Field,

    [Parameter(Mandatory = $true)]
    [string]$Value
  )

  $path = Get-OverlayFilePath -Package $Package -RelativePath $RelativePath
  if (Test-Path -LiteralPath $path -PathType Leaf) {
    $content = Get-Content -Raw -Encoding UTF8 -LiteralPath $path
    $pattern = '(?m)^' + [regex]::Escape($Field) + ':[^\r\n]*$'
    if (-not [regex]::IsMatch($content, $pattern)) {
      throw "Missing overlay field fixture: $Field"
    }
    Write-Utf8File $path ([regex]::Replace($content, $pattern, ($Field + ': ' + $Value), 1))
  } else {
    Write-Utf8File $path ($Field + ': ' + $Value + [Environment]::NewLine)
  }
}

function Remove-OverlayField {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Package,

    [Parameter(Mandatory = $true)]
    [string]$RelativePath,

    [Parameter(Mandatory = $true)]
    [string]$Field
  )

  $path = Get-OverlayFilePath -Package $Package -RelativePath $RelativePath
  if (Test-Path -LiteralPath $path -PathType Leaf) {
    $content = Get-Content -Raw -Encoding UTF8 -LiteralPath $path
    $pattern = '(?m)^' + [regex]::Escape($Field) + ':[^\r\n]*(?:\r?\n|$)'
    if (-not [regex]::IsMatch($content, $pattern)) {
      throw "Missing overlay field fixture: $Field"
    }
    Write-Utf8File $path ([regex]::Replace($content, $pattern, '', 1))
  } else {
    Write-Utf8File $path ("---{0}---{0}" -f [Environment]::NewLine)
  }
}

function Get-FileId {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Path
  )

  $previousErrorActionPreference = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  try {
    $captured = & fsutil.exe file queryfileid $Path 2>&1
    $exitCode = $LASTEXITCODE
  }
  finally {
    $ErrorActionPreference = $previousErrorActionPreference
  }

  $text = ($captured | ForEach-Object { $_.ToString() }) -join ' '
  $match = [regex]::Match($text, '0x[0-9A-Fa-f]+')
  if ($exitCode -ne 0 -or -not $match.Success) {
    throw "Cannot read file ID: $Path"
  }

  return $match.Value.ToLowerInvariant()
}

function Remove-ReparseFixture {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Path
  )

  $item = Get-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue
  if ($null -eq $item) {
    $script:knownReparsePaths = @($script:knownReparsePaths | Where-Object { $_ -ine $Path })
    return
  }
  if (($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -eq 0) {
    $script:cleanupSafe = $false
    throw "Refusing to remove non-reparse fixture: $Path"
  }
  $item.Delete()
  $remaining = Get-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue
  if ($null -ne $remaining) {
    $script:cleanupSafe = $false
    throw "Failed to remove reparse fixture: $Path"
  }
  $script:knownReparsePaths = @($script:knownReparsePaths | Where-Object { $_ -ine $Path })
}

function Register-ReparseFixture {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Path
  )

  if ($script:knownReparsePaths -notcontains $Path) {
    $script:knownReparsePaths += $Path
  }
}

function Test-IsUnsupportedSymbolicLinkError {
  param(
    [Parameter(Mandatory = $true)]
    [System.Management.Automation.ErrorRecord]$ErrorRecord
  )

  if ($ErrorRecord.FullyQualifiedErrorId -eq 'NewItemSymbolicLinkElevationRequired,Microsoft.PowerShell.Commands.NewItemCommand') {
    return $true
  }

  $exception = $ErrorRecord.Exception
  while ($null -ne $exception) {
    if ($exception -is [System.ComponentModel.Win32Exception] -and $exception.NativeErrorCode -in @(1, 50, 1314)) {
      return $true
    }
    $exception = $exception.InnerException
  }

  return $false
}

New-Item -ItemType Directory -Path $tempRoot -Force | Out-Null

try {
  $validatorSource = Join-Path $sourcePackage 'scripts\Test-MarketingPack.ps1'
  $validatorWasMissing = -not (Test-Path -LiteralPath $validatorSource -PathType Leaf)

  Test-SourceOverlayManifests

  $package = New-ValidatorSandbox 'baseline'
  Set-ExpectedOverlayManifest -Package $package
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
  Assert-Accepted 'baseline accepts current extension' $result 'MARKETING_PACK_OK mode=repository files=8 skills=5'

  if (-not $validatorWasMissing) {
    $package = New-ValidatorSandbox 'crlf-baseline'
    Set-ExpectedOverlayManifest -Package $package
    foreach ($document in @(Get-SourceDocuments -Package $package)) {
      $content = Get-Content -Raw -Encoding UTF8 -LiteralPath $document.Path
      Write-Utf8File $document.Path ([regex]::Replace($content, '\r\n|\r|\n', "`r`n"))
    }
    foreach ($relativePath in $expectedOverlayPaths) {
      $overlayPath = Get-OverlayFilePath -Package $package -RelativePath $relativePath
      if (Test-Path -LiteralPath $overlayPath -PathType Leaf) {
        $content = Get-Content -Raw -Encoding UTF8 -LiteralPath $overlayPath
        Write-Utf8File $overlayPath ([regex]::Replace($content, '\r\n|\r|\n', "`r`n"))
      }
    }
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Accepted 'baseline accepts CRLF source documents' $result 'MARKETING_PACK_OK mode=repository files=8 skills=5'

    $package = New-ValidatorSandbox 'mixed-eol-duplicates'
    $provenancePath = Join-Path $package 'source-provenance.md'
    $provenance = Get-Content -Raw -Encoding UTF8 -LiteralPath $provenancePath
    $sourceRepository = 'https://github.com/coreyhaines31/marketingskills'
    $repositoryLine = [regex]::Match($provenance, '(?m)^-[^\r\n]*' + [regex]::Escape($sourceRepository) + '[^\r\n]*$')
    if (-not $repositoryLine.Success) {
      throw 'Missing source-provenance repository fixture line'
    }
    $wrongRepositoryLine = $repositoryLine.Value.Replace($sourceRepository, 'https://evil.invalid/marketingskills')
    Write-Utf8File $provenancePath ($provenance.Replace($repositoryLine.Value, ($wrongRepositoryLine + "`r`n" + $repositoryLine.Value)))

    $readmePath = Join-Path (Join-Path $package $extensionRelative) 'README.md'
    $readme = Get-Content -Raw -Encoding UTF8 -LiteralPath $readmePath
    $licenseLine = 'license: MIT'
    $licenseIndex = $readme.IndexOf($licenseLine, [System.StringComparison]::Ordinal)
    if ($licenseIndex -lt 0) {
      throw 'Missing extension README license fixture line'
    }
    $readme = $readme.Substring(0, $licenseIndex) + 'license: Apache-2.0' + "`r`n" + $licenseLine + $readme.Substring($licenseIndex + $licenseLine.Length)
    Write-Utf8File $readmePath $readme

    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'mixed-EOL duplicate provenance fields are rejected' $result @('Marketing Skills contract mismatch in source-provenance.md: repository', 'Marketing Skills contract mismatch in extension README: license')

    $package = New-ValidatorSandbox 'unexpected-required-skill'
    $manifestPath = Join-Path (Join-Path $package $extensionRelative) 'extension-manifest.json'
    $manifest = Get-Content -Raw -Encoding UTF8 -LiteralPath $manifestPath | ConvertFrom-Json
    $manifest.required_skills = @($manifest.required_skills) + @('cold-email')
    Write-Utf8File $manifestPath ($manifest | ConvertTo-Json -Depth 8)
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'required skills reject cold-email' $result @('Unexpected required skill')

    $package = New-ValidatorSandbox 'missing-copy-flag'
    $installGuidePath = Join-Path (Join-Path $package $extensionRelative) $installGuideName
    $installGuide = Get-Content -Raw -Encoding UTF8 -LiteralPath $installGuidePath
    Write-Utf8File $installGuidePath ($installGuide.Replace('--copy', ''))
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'install guide requires copy mode' $result @('Install guide missing: --copy')

    $package = New-ValidatorSandbox 'redistributed-skill'
    $redistributedPath = Join-Path (Join-Path $package $extensionRelative) '.agents\skills\fake\SKILL.md'
    Write-Utf8File $redistributedPath 'fixture'
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'public extension rejects redistributed skill' $result @('Redistributed third-party skill')

    $package = New-ValidatorSandbox 'missing-overlay-file'
    Set-ExpectedOverlayManifest -Package $package
    $missingOverlayRelative = $expectedOverlayPaths[2]
    $missingOverlayPath = Get-OverlayFilePath -Package $package -RelativePath $missingOverlayRelative
    Remove-Item -LiteralPath $missingOverlayPath -Force -ErrorAction SilentlyContinue
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'overlay rejects missing required file' $result @("Missing extension file: $missingOverlayRelative")

    $package = New-ValidatorSandbox 'overlay-user-approved'
    Set-ExpectedOverlayManifest -Package $package
    $approvalRelative = $expectedOverlayPaths[2]
    Set-OverlayFieldValue -Package $package -RelativePath $approvalRelative -Field 'user_approved' -Value 'true'
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'overlay rejects user approval true' $result @("Overlay template must keep user_approved false: $approvalRelative")

    $package = New-ValidatorSandbox 'overlay-external-action'
    Set-ExpectedOverlayManifest -Package $package
    $externalActionRelative = $expectedOverlayPaths[3]
    Set-OverlayFieldValue -Package $package -RelativePath $externalActionRelative -Field 'external_action' -Value 'publish'
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'overlay rejects non-none external action' $result @("Overlay template must keep external_action none: $externalActionRelative")

    $package = New-ValidatorSandbox 'overlay-owned-context'
    Set-ExpectedOverlayManifest -Package $package
    $ownedContextRelative = $overlayPrefix + '/.agents/product-marketing.md'
    $ownedContextPath = Get-OverlayFilePath -Package $package -RelativePath $ownedContextRelative
    Write-Utf8File $ownedContextPath 'fixture'
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'overlay rejects owned product marketing context' $result @('Overlay must not own .agents/product-marketing.md')

    $package = New-ValidatorSandbox 'core-overlay-link'
    Set-ExpectedOverlayManifest -Package $package
    $starterContainer = Join-Path $package 'starter-vault'
    $starterRoot = @(Get-ChildItem -LiteralPath $starterContainer -Directory -Force)[0].FullName
    $starterReadmePath = Join-Path $starterRoot 'README.md'
    $starterReadme = Get-Content -Raw -Encoding UTF8 -LiteralPath $starterReadmePath
    Write-Utf8File $starterReadmePath ($starterReadme + [Environment]::NewLine + ('[[{0}/README]]' -f $enhancementName) + [Environment]::NewLine)
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'core Vault rejects overlay link before copy' $result @('Core Vault references marketing enhancement path')

    $package = New-ValidatorSandbox 'overlay-core-confidence-rewrite'
    Set-ExpectedOverlayManifest -Package $package
    $confidenceRewriteRelative = $expectedOverlayPaths[1]
    $confidenceRewritePath = Get-OverlayFilePath -Package $package -RelativePath $confidenceRewriteRelative
    $confidenceRewrite = ''
    if (Test-Path -LiteralPath $confidenceRewritePath -PathType Leaf) {
      $confidenceRewrite = Get-Content -Raw -Encoding UTF8 -LiteralPath $confidenceRewritePath
    }
    $confidenceRewrite += [Environment]::NewLine + ('target: {0}/fixture.md' -f $corePersonDirectoryName) + [Environment]::NewLine + 'confidence: high' + [Environment]::NewLine
    Write-Utf8File $confidenceRewritePath $confidenceRewrite
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'overlay rejects core confidence rewrite' $result @('Overlay must not rewrite core confidence')

    $package = New-ValidatorSandbox 'overlay-missing-confidence-scheme'
    Set-ExpectedOverlayManifest -Package $package
    $confidenceSchemeRelative = $expectedOverlayPaths[2]
    Remove-OverlayField -Package $package -RelativePath $confidenceSchemeRelative -Field 'confidence_scheme'
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'overlay requires confidence scheme' $result @('Missing overlay frontmatter field: confidence_scheme')

    $package = New-ValidatorSandbox 'overlay-nonempty-opportunity-table'
    Set-ExpectedOverlayManifest -Package $package
    $opportunityRelative = $expectedOverlayPaths[3]
    $opportunityPath = Get-OverlayFilePath -Package $package -RelativePath $opportunityRelative
    if (Test-Path -LiteralPath $opportunityPath -PathType Leaf) {
      $opportunityContent = Get-Content -Raw -Encoding UTF8 -LiteralPath $opportunityPath
      $separator = [regex]::Match($opportunityContent, '(?m)^\|[ \t]*---[ \t]*\|[^\r\n]*$')
      if (-not $separator.Success) {
        throw 'Missing empty opportunity table fixture'
      }
      $insertAt = $separator.Index + $separator.Length
      $opportunityContent = $opportunityContent.Substring(0, $insertAt) + [Environment]::NewLine + '| fixture |' + $opportunityContent.Substring($insertAt)
      Write-Utf8File $opportunityPath $opportunityContent
    } else {
      Write-Utf8File $opportunityPath ("| column |{0}| --- |{0}| fixture |{0}" -f [Environment]::NewLine)
    }
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'overlay opportunity table stays truly empty' $result @('Overlay table must be empty')

    $package = New-ValidatorSandbox 'overlay-loop-missing-heading'
    Set-ExpectedOverlayManifest -Package $package
    $loopRelative = $expectedOverlayPaths[4]
    $loopPath = Get-OverlayFilePath -Package $package -RelativePath $loopRelative
    if (Test-Path -LiteralPath $loopPath -PathType Leaf) {
      $loopContent = Get-Content -Raw -Encoding UTF8 -LiteralPath $loopPath
      $headingPattern = '(?m)^#{1,6}[ \t]+' + [regex]::Escape($loopInputHeading) + '[ \t]*$'
      if (-not [regex]::IsMatch($loopContent, $headingPattern)) {
        throw 'Missing loop heading fixture'
      }
      Write-Utf8File $loopPath ([regex]::Replace($loopContent, $headingPattern, '## Removed input scope', 1))
    } else {
      Write-Utf8File $loopPath 'fixture'
    }
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'overlay loop requires input heading' $result @('Missing overlay heading')

    $package = New-ValidatorSandbox 'overlay-readme-authority'
    Set-ExpectedOverlayManifest -Package $package
    $overlayReadmeRelative = $expectedOverlayPaths[0]
    $overlayReadmePath = Get-OverlayFilePath -Package $package -RelativePath $overlayReadmeRelative
    if (Test-Path -LiteralPath $overlayReadmePath -PathType Leaf) {
      $overlayReadme = Get-Content -Raw -Encoding UTF8 -LiteralPath $overlayReadmePath
      Write-Utf8File $overlayReadmePath ($overlayReadme.Replace('.agents/product-marketing.md', '.agents/context.md'))
    } else {
      Write-Utf8File $overlayReadmePath 'fixture'
    }
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'overlay README requires authoritative context contract' $result @('Overlay README missing contract: authoritative context')

    $package = New-ValidatorSandbox 'overlay-draft-naming'
    Set-ExpectedOverlayManifest -Package $package
    $draftReadmeRelative = $expectedOverlayPaths[5]
    $draftReadmePath = Get-OverlayFilePath -Package $package -RelativePath $draftReadmeRelative
    if (Test-Path -LiteralPath $draftReadmePath -PathType Leaf) {
      $draftReadme = Get-Content -Raw -Encoding UTF8 -LiteralPath $draftReadmePath
      Write-Utf8File $draftReadmePath ($draftReadme.Replace($draftNamingToken, 'C999-file.md'))
    } else {
      Write-Utf8File $draftReadmePath 'fixture'
    }
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'overlay draft README requires naming contract' $result @('Overlay draft README missing naming contract')

    $package = New-ValidatorSandbox 'parent-traversal'
    $packageManifestPath = Join-Path $package 'package-manifest.json'
    $packageManifest = Get-Content -Raw -Encoding UTF8 -LiteralPath $packageManifestPath | ConvertFrom-Json
    $marketingProperty = $packageManifest.PSObject.Properties['marketing']
    if ($null -eq $marketingProperty) {
      $packageManifest | Add-Member -MemberType NoteProperty -Name 'marketing' -Value @('../outside.md')
    } else {
      $packageManifest.marketing = @($packageManifest.marketing) + @('../outside.md')
    }
    Write-Utf8File $packageManifestPath ($packageManifest | ConvertTo-Json -Depth 8)

    $extensionManifestPath = Join-Path (Join-Path $package $extensionRelative) 'extension-manifest.json'
    $extensionManifest = Get-Content -Raw -Encoding UTF8 -LiteralPath $extensionManifestPath | ConvertFrom-Json
    $extensionManifest.files.docs = @($extensionManifest.files.docs) + @('../outside.md')
    Write-Utf8File $extensionManifestPath ($extensionManifest | ConvertTo-Json -Depth 8)

    $packageResult = Invoke-Validator (Join-Path $package 'scripts\Test-Package.ps1') @('-Phase', 'marketing')
    $marketingResult = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    $packageProblem = Get-RejectionProblem -Result $packageResult -Expected @('Manifest entry must stay inside the package: ../outside.md')
    $marketingProblem = Get-RejectionProblem -Result $marketingResult -Expected @('Extension path must stay inside the extension: ../outside.md')
    if ($null -ne $packageProblem -or $null -ne $marketingProblem) {
      Record-Failure 'both validators reject parent traversal' "package=[$packageProblem] marketing=[$marketingProblem]"
    } else {
      Record-Pass 'both validators reject parent traversal'
    }

    $validatorText = [System.IO.File]::ReadAllText($validatorSource)
    $reparseCheckIndex = $validatorText.IndexOf('Extension manifest is a reparse point', [System.StringComparison]::Ordinal)
    $manifestReadIndex = $validatorText.IndexOf('$manifest = Get-Content -Raw -Encoding UTF8 -LiteralPath $manifestPath | ConvertFrom-Json', [System.StringComparison]::Ordinal)
    if ($reparseCheckIndex -lt 0 -or $manifestReadIndex -lt 0 -or $reparseCheckIndex -gt $manifestReadIndex) {
      Record-Failure 'validator checks manifest reparse before reading' 'missing or late manifest reparse check'
    } else {
      Record-Pass 'validator checks manifest reparse before reading'
    }

    $structuredDocsReady = $true
    $missingSections = @()
    foreach ($document in @(Get-SourceDocuments -Package $sourcePackage)) {
      $content = Get-Content -Raw -Encoding UTF8 -LiteralPath $document.Path
      foreach ($heading in @('Marketing Skills', 'Agent Skills CLI')) {
        $section = Get-MarkdownSectionMatch -Content $content -Heading $heading
        if (-not $section.Success) {
          $structuredDocsReady = $false
          $missingSections += "$($document.Label):$heading"
        }
      }
    }
    if ($structuredDocsReady) {
      Record-Pass 'all source documents use structured source sections'
    } else {
      Record-Failure 'all source documents use structured source sections' ($missingSections -join ', ')
    }

    $package = New-ValidatorSandbox 'extra-source'
    $installGuidePath = Join-Path (Join-Path $package $extensionRelative) $installGuideName
    $installGuide = Get-Content -Raw -Encoding UTF8 -LiteralPath $installGuidePath
    $fixedSource = 'https://github.com/coreyhaines31/marketingskills/tree/67264763cb107d61749f418d081c56e5bcbc0209'
    Write-Utf8File $installGuidePath ($installGuide.Replace($fixedSource, ('https://evil.invalid/pack ' + $fixedSource)))
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'install command rejects extra source' $result @('Install guide command does not match fixed contract')

    $package = New-ValidatorSandbox 'command-separator'
    $installGuidePath = Join-Path (Join-Path $package $extensionRelative) $installGuideName
    $installGuide = Get-Content -Raw -Encoding UTF8 -LiteralPath $installGuidePath
    Write-Utf8File $installGuidePath ($installGuide.Replace($expectedInstallCommand, ($expectedInstallCommand + '; Write-Output unsafe')))
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'install command rejects command separator' $result @('Install guide command does not match fixed contract')

    if ($structuredDocsReady) {
      $package = New-ValidatorSandbox 'marketing-source'
      foreach ($document in @(Get-SourceDocuments -Package $package)) {
        Set-MarkdownSectionPattern -Path $document.Path -Heading 'Marketing Skills' -Pattern '(?<![A-Za-z0-9-])MIT(?![A-Za-z0-9-])' -Replacement 'Apache-2.0'
        Append-ToMarkdownSection -Path $document.Path -Heading 'Marketing Skills' -InsertedText 'note: MIT'
      }
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      $expected = @((Get-SourceDocuments -Package $package) | ForEach-Object { "Marketing Skills contract mismatch in $($_.Label): license" })
      Assert-Rejected 'structured Marketing Skills provenance is bound in every document' $result $expected

      $package = New-ValidatorSandbox 'installer-source'
      foreach ($document in @(Get-SourceDocuments -Package $package)) {
        Set-MarkdownSectionPattern -Path $document.Path -Heading 'Agent Skills CLI' -Pattern '(?<![0-9.])1\.5\.19(?![0-9.])' -Replacement '1.5.190'
        Append-ToMarkdownSection -Path $document.Path -Heading 'Agent Skills CLI' -InsertedText 'note: 1.5.19'
      }
      foreach ($document in @((Get-SourceDocuments -Package $package) | Where-Object { $_.Label -in @('extension README', 'install guide') })) {
        Set-MarkdownSectionPattern -Path $document.Path -Heading 'Agent Skills CLI' -Pattern '(?im)^telemetry_disabled:\s*true\s*$' -Replacement 'telemetry_disabled: false'
        Append-ToMarkdownSection -Path $document.Path -Heading 'Agent Skills CLI' -InsertedText 'note: telemetry_disabled: true'
      }
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      $expected = @((Get-SourceDocuments -Package $package) | ForEach-Object { "Agent Skills CLI contract mismatch in $($_.Label): version" })
      $expected += @('Agent Skills CLI contract mismatch in extension README: telemetry_disabled', 'Agent Skills CLI contract mismatch in install guide: telemetry_disabled')
      Assert-Rejected 'structured Agent Skills CLI metadata is bound in every document' $result $expected

      $package = New-ValidatorSandbox 'notice-inline-decoys'
      $noticePath = Join-Path $package 'NOTICE.md'
      Set-MarkdownSectionPattern -Path $noticePath -Heading 'Agent Skills CLI' -Pattern ([regex]::Escape('`vercel-labs/skills`')) -Replacement '`evil/skills` (legacy `vercel-labs/skills`)'
      Set-MarkdownSectionPattern -Path $noticePath -Heading 'Agent Skills CLI' -Pattern '(?<![0-9.])1\.5\.19(?![0-9.])' -Replacement '1.5.190 (legacy 1.5.19)'
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected 'NOTICE rejects same-record provenance decoys' $result @('Agent Skills CLI contract mismatch in NOTICE.md: repository', 'Agent Skills CLI contract mismatch in NOTICE.md: version')

      $package = New-ValidatorSandbox 'notice-marketing-conflict'
      $noticePath = Join-Path $package 'NOTICE.md'
      $notice = Get-Content -Raw -Encoding UTF8 -LiteralPath $noticePath
      $marketingSection = Get-MarkdownSectionMatch -Content $notice -Heading 'Marketing Skills'
      $marketingRecord = [regex]::Match($marketingSection.Groups['body'].Value, '(?m)^Marketing Skills[^\r\n]*$')
      if (-not $marketingRecord.Success) {
        throw 'Missing NOTICE Marketing Skills record fixture line'
      }
      Write-Utf8File $noticePath ($notice.Replace($marketingRecord.Value, ($marketingRecord.Value + ' Contradictory license: Proprietary.')))
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected 'NOTICE rejects contradictory Marketing Skills suffix' $result @('Marketing Skills contract mismatch in NOTICE.md: license')

      $package = New-ValidatorSandbox 'provenance-inline-agent-decoy'
      $provenancePath = Join-Path $package 'source-provenance.md'
      Set-MarkdownSectionPattern -Path $provenancePath -Heading 'Agent Skills CLI' -Pattern ([regex]::Escape('`codex`')) -Replacement '`claude` (legacy `codex`)'
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected 'source provenance rejects same-record agent decoy' $result @('Agent Skills CLI contract mismatch in source-provenance.md: agent')

      $package = New-ValidatorSandbox 'duplicate-source-section'
      $readmePath = Join-Path (Join-Path $package $extensionRelative) 'README.md'
      $readme = Get-Content -Raw -Encoding UTF8 -LiteralPath $readmePath
      $readme += [Environment]::NewLine + '## Marketing Skills' + [Environment]::NewLine + 'duplicate: true' + [Environment]::NewLine
      $readme += [Environment]::NewLine + '## Agent Skills CLI' + [Environment]::NewLine + 'duplicate: true' + [Environment]::NewLine
      Write-Utf8File $readmePath $readme
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected 'source documents reject duplicate structured sections' $result @('Duplicate structured source section in extension README: Marketing Skills', 'Duplicate structured source section in extension README: Agent Skills CLI')
    }

    $duplicateHeadingMessages = @(
      'Duplicate structured source section in extension README: Marketing Skills',
      'Duplicate structured source section in extension README: Agent Skills CLI'
    )

    $package = New-ValidatorSandbox 'duplicate-leading-space-atx'
    $readmePath = Join-Path (Join-Path $package $extensionRelative) 'README.md'
    $readme = Get-Content -Raw -Encoding UTF8 -LiteralPath $readmePath
    $fixture = @(
      ' ## Marketing Skills',
      'duplicate: true',
      '',
      ' ## Agent Skills CLI',
      'duplicate: true'
    ) -join [Environment]::NewLine
    Write-Utf8File $readmePath ($readme + [Environment]::NewLine + $fixture + [Environment]::NewLine)
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'source documents reject one-space ATX duplicate sections' $result $duplicateHeadingMessages

    $package = New-ValidatorSandbox 'duplicate-closing-hash-atx'
    $readmePath = Join-Path (Join-Path $package $extensionRelative) 'README.md'
    $readme = Get-Content -Raw -Encoding UTF8 -LiteralPath $readmePath
    $fixture = @(
      '## Marketing Skills ##',
      'duplicate: true',
      '',
      '## Agent Skills CLI ##',
      'duplicate: true'
    ) -join [Environment]::NewLine
    Write-Utf8File $readmePath ($readme + [Environment]::NewLine + $fixture + [Environment]::NewLine)
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'source documents reject closing-hash ATX duplicate sections' $result $duplicateHeadingMessages

    $package = New-ValidatorSandbox 'duplicate-setext-h2'
    $readmePath = Join-Path (Join-Path $package $extensionRelative) 'README.md'
    $readme = Get-Content -Raw -Encoding UTF8 -LiteralPath $readmePath
    $fixture = @(
      'Marketing Skills',
      '----------------',
      'duplicate: true',
      '',
      'Agent Skills CLI',
      '----------------',
      'duplicate: true'
    ) -join [Environment]::NewLine
    Write-Utf8File $readmePath ($readme + [Environment]::NewLine + $fixture + [Environment]::NewLine)
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'source documents reject Setext H2 duplicate sections' $result $duplicateHeadingMessages

    $package = New-ValidatorSandbox 'duplicate-setext-h1'
    $readmePath = Join-Path (Join-Path $package $extensionRelative) 'README.md'
    $readme = Get-Content -Raw -Encoding UTF8 -LiteralPath $readmePath
    $fixture = @(
      'Marketing Skills',
      '================',
      'duplicate: true',
      '',
      'Agent Skills CLI',
      '================',
      'duplicate: true'
    ) -join [Environment]::NewLine
    Write-Utf8File $readmePath ($readme + [Environment]::NewLine + $fixture + [Environment]::NewLine)
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'source documents reject Setext H1 duplicate sections' $result $duplicateHeadingMessages

    $package = New-ValidatorSandbox 'duplicate-normalized-atx-spacing'
    $readmePath = Join-Path (Join-Path $package $extensionRelative) 'README.md'
    $readme = Get-Content -Raw -Encoding UTF8 -LiteralPath $readmePath
    $fixture = @(
      '   ##  Marketing   Skills  ###',
      'duplicate: true',
      '',
      "  ##`tAgent`tSkills CLI`t##",
      'duplicate: true'
    ) -join [Environment]::NewLine
    Write-Utf8File $readmePath ($readme + [Environment]::NewLine + $fixture + [Environment]::NewLine)
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'source documents reject whitespace-normalized ATX duplicates' $result $duplicateHeadingMessages

    $package = New-ValidatorSandbox 'duplicate-multiline-setext'
    $readmePath = Join-Path (Join-Path $package $extensionRelative) 'README.md'
    $readme = Get-Content -Raw -Encoding UTF8 -LiteralPath $readmePath
    $fixture = @(
      'Marketing',
      'Skills',
      '----------------',
      'duplicate: true',
      '',
      'Agent Skills',
      'CLI',
      '----------------',
      'duplicate: true'
    ) -join [Environment]::NewLine
    Write-Utf8File $readmePath ($readme + [Environment]::NewLine + $fixture + [Environment]::NewLine)
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'source documents reject multiline Setext duplicates' $result $duplicateHeadingMessages

    $package = New-ValidatorSandbox 'nested-structured-records'
    $readmePath = Join-Path (Join-Path $package $extensionRelative) 'README.md'
    $readme = Get-Content -Raw -Encoding UTF8 -LiteralPath $readmePath
    foreach ($heading in @('### Marketing Skills', '### Agent Skills CLI')) {
      $headingIndex = $readme.IndexOf($heading, [System.StringComparison]::Ordinal)
      if ($headingIndex -lt 0 -or $readme.IndexOf($heading, $headingIndex + $heading.Length, [System.StringComparison]::Ordinal) -ge 0) {
        throw "Expected exactly one canonical heading fixture: $heading"
      }
      $insertAt = $headingIndex + $heading.Length
      $readme = $readme.Substring(0, $insertAt) + [Environment]::NewLine + [Environment]::NewLine + '#### Source Record' + $readme.Substring($insertAt)
    }
    Write-Utf8File $readmePath $readme
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Accepted 'structured records remain inside nested subsections' $result 'MARKETING_PACK_OK mode=repository files=8 skills=5'

    $package = New-ValidatorSandbox 'fenced-heading-text'
    $readmePath = Join-Path (Join-Path $package $extensionRelative) 'README.md'
    $readme = Get-Content -Raw -Encoding UTF8 -LiteralPath $readmePath
    $fixture = @(
      '```markdown',
      '## Marketing Skills',
      'duplicate: true',
      '',
      '## Agent Skills CLI',
      'duplicate: true',
      '',
      'Marketing Skills',
      '----------------',
      'Agent Skills CLI',
      '================',
      '```'
    ) -join [Environment]::NewLine
    Write-Utf8File $readmePath ($readme + [Environment]::NewLine + $fixture + [Environment]::NewLine)
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Accepted 'source documents ignore heading text inside fenced code' $result 'MARKETING_PACK_OK mode=repository files=8 skills=5'

    $tick = [string][char]0x60
    $backtickFence = $tick + $tick + $tick

    $package = New-ValidatorSandbox 'list-contained-fenced-heading-text'
    $readmePath = Join-Path (Join-Path $package $extensionRelative) 'README.md'
    $readme = Get-Content -Raw -Encoding UTF8 -LiteralPath $readmePath
    $fixture = @(
      ("- {0}markdown" -f $backtickFence),
      '  ## Marketing Skills',
      '  Marketing Skills',
      '  ----------------',
      '  ## Agent Skills CLI ##',
      '  Agent Skills CLI',
      '  ================',
      ("  {0}" -f $backtickFence),
      '',
      '1. ~~~~markdown',
      '   ## Marketing Skills',
      '   Marketing Skills',
      '   ----------------',
      '   ## Agent Skills CLI ##',
      '   Agent Skills CLI',
      '   ================',
      '   ~~~~'
    ) -join [Environment]::NewLine
    Write-Utf8File $readmePath ($readme + [Environment]::NewLine + $fixture + [Environment]::NewLine)
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Accepted 'source documents ignore headings inside list-contained fenced code' $result 'MARKETING_PACK_OK mode=repository files=8 skills=5'

    $package = New-ValidatorSandbox 'list-contained-fence-close-recovery'
    $readmePath = Join-Path (Join-Path $package $extensionRelative) 'README.md'
    $readme = Get-Content -Raw -Encoding UTF8 -LiteralPath $readmePath
    $fixture = @(
      ("- {0}text" -f $backtickFence),
      '  harmless',
      ("  {0}" -f $backtickFence),
      '',
      '1. ~~~~text',
      '   harmless',
      '   ~~~~',
      '',
      ' ## Marketing Skills',
      'duplicate: true',
      '',
      'Agent Skills CLI',
      '----------------',
      'duplicate: true'
    ) -join [Environment]::NewLine
    Write-Utf8File $readmePath ($readme + [Environment]::NewLine + $fixture + [Environment]::NewLine)
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'source documents resume heading scan after list-contained fences' $result $duplicateHeadingMessages

    $package = New-ValidatorSandbox 'list-unclosed-backtick-outdent'
    $readmePath = Join-Path (Join-Path $package $extensionRelative) 'README.md'
    $readme = Get-Content -Raw -Encoding UTF8 -LiteralPath $readmePath
    $fixture = @(
      ("- {0}text" -f $backtickFence),
      '  harmless',
      ' ## Marketing Skills',
      'duplicate: true',
      '',
      'Agent Skills CLI',
      '----------------',
      'duplicate: true'
    ) -join [Environment]::NewLine
    Write-Utf8File $readmePath ($readme + [Environment]::NewLine + $fixture + [Environment]::NewLine)
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'unordered list fence ends on nonblank outdent' $result $duplicateHeadingMessages

    $package = New-ValidatorSandbox 'list-unclosed-tilde-outdent'
    $readmePath = Join-Path (Join-Path $package $extensionRelative) 'README.md'
    $readme = Get-Content -Raw -Encoding UTF8 -LiteralPath $readmePath
    $fixture = @(
      '1. ~~~~text',
      '   harmless',
      '  ## Marketing Skills',
      'duplicate: true',
      '',
      'Agent Skills CLI',
      '================',
      'duplicate: true'
    ) -join [Environment]::NewLine
    Write-Utf8File $readmePath ($readme + [Environment]::NewLine + $fixture + [Environment]::NewLine)
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'ordered list fence ends on nonblank outdent' $result $duplicateHeadingMessages

    $package = New-ValidatorSandbox 'continued-list-backtick-outdent'
    $readmePath = Join-Path (Join-Path $package $extensionRelative) 'README.md'
    $readme = Get-Content -Raw -Encoding UTF8 -LiteralPath $readmePath
    $fixture = @(
      '- list item',
      '  continued content',
      '',
      ("  {0}text" -f $backtickFence),
      '  harmless',
      ' ## Marketing Skills',
      'duplicate: true',
      '',
      'Agent Skills CLI',
      '----------------',
      'duplicate: true'
    ) -join [Environment]::NewLine
    Write-Utf8File $readmePath ($readme + [Environment]::NewLine + $fixture + [Environment]::NewLine)
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'continued unordered list fence ends on nonblank outdent' $result $duplicateHeadingMessages

    $package = New-ValidatorSandbox 'continued-list-tilde-outdent'
    $readmePath = Join-Path (Join-Path $package $extensionRelative) 'README.md'
    $readme = Get-Content -Raw -Encoding UTF8 -LiteralPath $readmePath
    $fixture = @(
      '1. list item',
      '   continued content',
      '',
      '   ~~~~text',
      '   harmless',
      '  ## Marketing Skills',
      'duplicate: true',
      '',
      'Agent Skills CLI',
      '================',
      'duplicate: true'
    ) -join [Environment]::NewLine
    Write-Utf8File $readmePath ($readme + [Environment]::NewLine + $fixture + [Environment]::NewLine)
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'continued ordered list fence ends on nonblank outdent' $result $duplicateHeadingMessages

    $package = New-ValidatorSandbox 'stale-list-top-level-fence'
    $readmePath = Join-Path (Join-Path $package $extensionRelative) 'README.md'
    $readme = Get-Content -Raw -Encoding UTF8 -LiteralPath $readmePath
    $fixture = @(
      '- list item',
      'outside paragraph',
      '',
      ("  {0}text" -f $backtickFence),
      '  harmless',
      '## Marketing Skills',
      'duplicate: true',
      '',
      'Agent Skills CLI',
      '----------------',
      'duplicate: true'
    ) -join [Environment]::NewLine
    Write-Utf8File $readmePath ($readme + [Environment]::NewLine + $fixture + [Environment]::NewLine)
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Accepted 'ended list does not capture later top-level indented fence' $result 'MARKETING_PACK_OK mode=repository files=8 skills=5'

    $package = New-ValidatorSandbox 'top-level-unclosed-fence'
    $readmePath = Join-Path (Join-Path $package $extensionRelative) 'README.md'
    $readme = Get-Content -Raw -Encoding UTF8 -LiteralPath $readmePath
    $fixture = @(
      ("{0}text" -f $backtickFence),
      'harmless',
      '## Marketing Skills',
      'duplicate: true',
      '',
      'Agent Skills CLI',
      '----------------',
      'duplicate: true'
    ) -join [Environment]::NewLine
    Write-Utf8File $readmePath ($readme + [Environment]::NewLine + $fixture + [Environment]::NewLine)
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Accepted 'top-level unclosed fence remains open to EOF' $result 'MARKETING_PACK_OK mode=repository files=8 skills=5'

    $package = New-ValidatorSandbox 'extension-junction'
    $extensionPath = Join-Path $package $extensionRelative
    $extensionTarget = Join-Path (Split-Path -Parent $package) 'extension-target'
    $junctionCreated = $false
    try {
      Move-Item -LiteralPath $extensionPath -Destination $extensionTarget
      New-Item -ItemType Junction -Path $extensionPath -Target $extensionTarget -ErrorAction Stop | Out-Null
      $junctionCreated = $true
      Register-ReparseFixture -Path $extensionPath
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected 'marketing rejects extension-root junction' $result @('Extension path contains a reparse point')
    }
    catch {
      Record-Failure 'marketing rejects extension-root junction' $_.Exception.Message
    }
    finally {
      if ($junctionCreated) {
        Remove-ReparseFixture -Path $extensionPath
      }
    }

    $package = New-ValidatorSandbox 'manifest-symlink'
    $manifestPath = Join-Path (Join-Path $package $extensionRelative) 'extension-manifest.json'
    $manifestTarget = Join-Path (Split-Path -Parent $package) 'manifest-target.json'
    $symlinkCreated = $false
    try {
      Move-Item -LiteralPath $manifestPath -Destination $manifestTarget
      try {
        New-Item -ItemType SymbolicLink -Path $manifestPath -Target $manifestTarget -ErrorAction Stop | Out-Null
        $symlinkCreated = $true
        Register-ReparseFixture -Path $manifestPath
        $linkItem = Get-Item -LiteralPath $manifestPath -Force -ErrorAction Stop
        if (($linkItem.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -eq 0) {
          throw 'Manifest symlink fixture lacks ReparsePoint'
        }
      }
      catch {
        if (Test-IsUnsupportedSymbolicLinkError -ErrorRecord $_) {
          Record-Skip 'marketing rejects manifest file symlink' 'file symlink unsupported in this Windows session'
        } else {
          Record-Failure 'marketing rejects manifest file symlink' $_.Exception.Message
        }
      }

      if ($symlinkCreated) {
        $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
        Assert-Rejected 'marketing rejects manifest file symlink' $result @('Extension manifest is a reparse point')
      }
    }
    finally {
      if ($symlinkCreated) {
        Remove-ReparseFixture -Path $manifestPath
        if (-not (Test-Path -LiteralPath $manifestTarget -PathType Leaf)) {
          $script:cleanupSafe = $false
          throw 'Manifest symlink target did not survive link deletion'
        }
      }
      if (Test-Path -LiteralPath $manifestTarget -PathType Leaf) {
        Move-Item -LiteralPath $manifestTarget -Destination $manifestPath -Force
      }
    }

    $package = New-ValidatorSandbox 'vault-enhancement-file'
    $starterContainer = Join-Path $package 'starter-vault'
    $starterRoot = @(Get-ChildItem -LiteralPath $starterContainer -Directory -Force)[0].FullName
    Write-Utf8File (Join-Path $starterRoot ($enhancementName + '.md')) 'fixture'
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'core Vault rejects enhancement-named file' $result @('Core Vault contains marketing enhancement path')

    $sourceGuidePath = Join-Path (Join-Path $sourcePackage $extensionRelative) $installGuideName
    $sourceGuide = Get-Content -Raw -Encoding UTF8 -LiteralPath $sourceGuidePath
    $guardBlock = Get-PowerShellBlock -Content $sourceGuide -Needle 'Stop: existing Skill target(s)'
    $guardProject = Join-Path $tempRoot 'guard-project'
    $guardTarget = Join-Path $guardProject '.agents\skills\product-marketing'
    New-Item -ItemType Directory -Path $guardTarget -Force | Out-Null
    $guardSentinel = Join-Path $guardTarget 'sentinel.txt'
    Write-Utf8File $guardSentinel 'keep'
    $escapedGuardProject = $guardProject.Replace("'", "''")
    $guardScript = @"
`$ErrorActionPreference = 'Stop'
`$fixtureProject = '$escapedGuardProject'
function Read-Host {
  param([string]`$Prompt)
  if (`$Prompt -ceq 'Type the confirmed project path') {
    return `$fixtureProject
  }
  throw 'Unexpected Read-Host prompt'
}
$guardBlock
"@
    $result = Invoke-ScriptContent -Name 'preexisting-target' -Content $guardScript -WorkingDirectory $guardProject
    $guardProblem = Get-RejectionProblem -Result $result -Expected @('Stop: existing Skill target')
    if ($null -ne $guardProblem -or -not (Test-Path -LiteralPath $guardSentinel -PathType Leaf)) {
      Record-Failure 'install guard preserves pre-existing Skill target' "problem=[$guardProblem] sentinel_exists=$(Test-Path -LiteralPath $guardSentinel -PathType Leaf)"
    } else {
      Record-Pass 'install guard preserves pre-existing Skill target'
    }

    $rollbackBlock = Get-PowerShellBlock -Content $sourceGuide -Needle 'REMOVE FIVE SKILLS'
    $rollbackProject = Join-Path $tempRoot 'rollback-project'
    $rollbackAgents = Join-Path $rollbackProject '.agents'
    $rollbackSkills = Join-Path $rollbackAgents 'skills'
    $savedAgents = Join-Path $tempRoot 'saved-agents'
    $outsideAgents = Join-Path $tempRoot 'outside-agents'
    $outsideSkills = Join-Path $outsideAgents 'skills'
    $swapMarker = Join-Path $tempRoot 'approval-swap.txt'
    $skillNames = @('product-marketing', 'customer-research', 'content-strategy', 'marketing-loops', 'copywriting')
    $recordLines = @()
    foreach ($skillName in $skillNames) {
      $localTarget = Join-Path $rollbackSkills $skillName
      New-Item -ItemType Directory -Path $localTarget -Force | Out-Null
      Write-Utf8File (Join-Path $localTarget 'local-sentinel.txt') 'keep'
      $localAttributes = [int](Get-Item -LiteralPath $localTarget -Force).Attributes
      $recordLines += ("  [pscustomobject]@{{ Path = '{0}'; FileId = '{1}'; Attributes = {2} }}" -f $localTarget.Replace("'", "''"), (Get-FileId -Path $localTarget), $localAttributes)

      $outsideTarget = Join-Path $outsideSkills $skillName
      New-Item -ItemType Directory -Path $outsideTarget -Force | Out-Null
      Write-Utf8File (Join-Path $outsideTarget 'outside-sentinel.txt') 'keep'
    }
    $rollbackPrefix = @(
      "`$ErrorActionPreference = 'Stop'",
      ("`$fixtureProject = '{0}'" -f $rollbackProject.Replace("'", "''")),
      ("`$fixtureAgents = '{0}'" -f $rollbackAgents.Replace("'", "''")),
      ("`$fixtureSavedAgents = '{0}'" -f $savedAgents.Replace("'", "''")),
      ("`$fixtureOutsideAgents = '{0}'" -f $outsideAgents.Replace("'", "''")),
      ("`$fixtureMarker = '{0}'" -f $swapMarker.Replace("'", "''")),
      '$createdSkillTargets = @('
    ) + $recordLines + @(
      ')',
      'function Read-Host {',
      '  param([string]$Prompt)',
      "  if (`$Prompt -ceq 'Type the confirmed project path') {",
      '    return $fixtureProject',
      '  }',
      "  if (`$Prompt -ceq 'Type REMOVE FIVE SKILLS to continue') {",
      '    Move-Item -LiteralPath $fixtureAgents -Destination $fixtureSavedAgents -ErrorAction Stop',
      '    New-Item -ItemType Junction -Path $fixtureAgents -Target $fixtureOutsideAgents -ErrorAction Stop | Out-Null',
      '    $fixtureLink = Get-Item -LiteralPath $fixtureAgents -Force -ErrorAction Stop',
      '    if (($fixtureLink.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -eq 0) {',
      "      throw 'Fixture junction lacks ReparsePoint'",
      '    }',
      "    [System.IO.File]::WriteAllText(`$fixtureMarker, 'swapped', (New-Object System.Text.UTF8Encoding(`$false)))",
      "    return 'REMOVE FIVE SKILLS'",
      '  }',
      '  throw "Unexpected Read-Host prompt: $Prompt"',
      '}'
    )
    $rollbackScript = ($rollbackPrefix -join [Environment]::NewLine) + [Environment]::NewLine + $rollbackBlock
    $result = $null
    try {
      $result = Invoke-ScriptContent -Name 'approval-junction' -Content $rollbackScript -WorkingDirectory $rollbackProject
    }
    finally {
      $agentsItem = Get-Item -LiteralPath $rollbackAgents -Force -ErrorAction SilentlyContinue
      if ($null -ne $agentsItem -and ($agentsItem.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) {
        Register-ReparseFixture -Path $rollbackAgents
        Remove-ReparseFixture -Path $rollbackAgents
      }
    }
    $rollbackProblem = Get-RejectionProblem -Result $result -Expected @('Stop: rollback ancestor changed after approval')
    $outsideMissing = @($skillNames | Where-Object { -not (Test-Path -LiteralPath (Join-Path (Join-Path $outsideSkills $_) 'outside-sentinel.txt') -PathType Leaf) })
    $savedMissing = @($skillNames | Where-Object { -not (Test-Path -LiteralPath (Join-Path (Join-Path (Join-Path $savedAgents 'skills') $_) 'local-sentinel.txt') -PathType Leaf) })
    $swapOccurred = Test-Path -LiteralPath $swapMarker -PathType Leaf
    if ($null -ne $rollbackProblem -or -not $swapOccurred -or $outsideMissing.Count -gt 0 -or $savedMissing.Count -gt 0) {
      Record-Failure 'rollback rechecks approval-time ancestor junction' "problem=[$rollbackProblem] swap=$swapOccurred outside_missing=$($outsideMissing -join ',') saved_missing=$($savedMissing -join ',')"
    } else {
      Record-Pass 'rollback rechecks approval-time ancestor junction'
    }

    foreach ($groupName in @('docs', 'overlay', 'example')) {
      $package = New-ValidatorSandbox ("null-{0}" -f $groupName)
      $manifestPath = Join-Path (Join-Path $package $extensionRelative) 'extension-manifest.json'
      $manifest = Get-Content -Raw -Encoding UTF8 -LiteralPath $manifestPath | ConvertFrom-Json
      $manifest.files.PSObject.Properties[$groupName].Value = $null
      Write-Utf8File $manifestPath ($manifest | ConvertTo-Json -Depth 8)
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected ("files.$groupName rejects JSON null" -f $groupName) $result @("Manifest file group is not an array: files.$groupName")
    }
  }
}
finally {
  foreach ($knownPath in @($script:knownReparsePaths)) {
    try {
      Remove-ReparseFixture -Path $knownPath
    }
    catch {
      $script:cleanupSafe = $false
      $script:failures += "cleanup - $($_.Exception.Message)"
      Write-Output "FAIL cleanup - $($_.Exception.Message)"
    }
  }
  if ($script:cleanupSafe -and (Test-Path -LiteralPath $tempRoot)) {
    Remove-Item -LiteralPath $tempRoot -Recurse -Force
  } elseif (-not $script:cleanupSafe) {
    Write-Output "CLEANUP_UNSAFE temp_root_preserved=$tempRoot"
  }
}

if ($script:failures.Count -gt 0) {
  Write-Output "MARKETING_PACK_VALIDATOR_TESTS_FAILED passed=$script:passed skipped=$script:skipped failed=$($script:failures.Count)"
  $script:failures | ForEach-Object { Write-Output "  $_" }
  exit 1
}

Write-Output "MARKETING_PACK_VALIDATOR_TESTS_OK passed=$script:passed skipped=$script:skipped"
