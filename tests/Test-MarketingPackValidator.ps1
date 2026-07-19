param()

$ErrorActionPreference = 'Stop'

$repositoryRoot = Split-Path -Parent $PSScriptRoot
$sourcePackage = Join-Path $repositoryRoot 'wechat-growth-flywheel-tutorial'
$windowsPowerShell = (Get-Command powershell.exe -ErrorAction Stop).Source
$tempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ('marketing-pack-validator-tests-' + [guid]::NewGuid().ToString('N'))
$extensionRelative = 'extensions\marketing-skills-growth-pack'
$installGuideName = (([char]0x5B89) + ([char]0x88C5) + ([char]0x4E0E) + ([char]0x9A8C) + ([char]0x6536) + '.md')
$script:passed = 0
$script:failures = @()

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

New-Item -ItemType Directory -Path $tempRoot -Force | Out-Null

try {
  $validatorSource = Join-Path $sourcePackage 'scripts\Test-MarketingPack.ps1'
  $validatorWasMissing = -not (Test-Path -LiteralPath $validatorSource -PathType Leaf)

  $package = New-ValidatorSandbox 'baseline'
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
  Assert-Accepted 'baseline accepts current extension' $result 'MARKETING_PACK_OK mode=repository files=2 skills=5'

  if (-not $validatorWasMissing) {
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
  }
}
finally {
  if (Test-Path -LiteralPath $tempRoot) {
    Remove-Item -LiteralPath $tempRoot -Recurse -Force
  }
}

if ($script:failures.Count -gt 0) {
  Write-Output "MARKETING_PACK_VALIDATOR_TESTS_FAILED passed=$script:passed failed=$($script:failures.Count)"
  $script:failures | ForEach-Object { Write-Output "  $_" }
  exit 1
}

Write-Output "MARKETING_PACK_VALIDATOR_TESTS_OK passed=$script:passed"
