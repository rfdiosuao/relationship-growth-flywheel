param()

$ErrorActionPreference = 'Stop'

$repositoryRoot = Split-Path -Parent $PSScriptRoot
$sourcePackage = Join-Path $repositoryRoot 'wechat-growth-flywheel-tutorial'
$windowsPowerShell = (Get-Command powershell.exe -ErrorAction Stop).Source
$tempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ('task2-validator-tests-' + [guid]::NewGuid().ToString('N'))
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

function Assert-Rejected {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Name,

    [Parameter(Mandatory = $true)]
    [psobject]$Result,

    [string[]]$Expected = @()
  )

  if ($Result.ExitCode -eq 0) {
    Record-Failure $Name 'expected exit 1, received exit 0'
    return
  }

  foreach ($fragment in $Expected) {
    if ($Result.Output.IndexOf($fragment, [System.StringComparison]::OrdinalIgnoreCase) -lt 0) {
      $singleLine = $Result.Output -replace '\r?\n', ' | '
      Record-Failure $Name "missing output fragment '$fragment'; output=$singleLine"
      return
    }
  }

  Record-Pass $Name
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

  if ($Result.Output.IndexOf($Expected, [System.StringComparison]::OrdinalIgnoreCase) -lt 0) {
    Record-Failure $Name "missing output fragment '$Expected'"
    return
  }

  Record-Pass $Name
}

function Test-ValidatorSource {
  $names = @('Test-Package.ps1', 'Test-Privacy.ps1')
  $nonAsciiFiles = @()
  foreach ($name in $names) {
    $path = Join-Path (Join-Path $sourcePackage 'scripts') $name
    $text = [System.IO.File]::ReadAllText($path)
    if (($text.ToCharArray() | Where-Object { [int]$_ -gt 127 } | Select-Object -First 1)) {
      $nonAsciiFiles += $name
    }
  }

  if ($nonAsciiFiles.Count -gt 0) {
    Record-Failure 'validator source is ASCII-only' ($nonAsciiFiles -join ', ')
  } else {
    Record-Pass 'validator source is ASCII-only'
  }

  $privacyPath = Join-Path (Join-Path $sourcePackage 'scripts') 'Test-Privacy.ps1'
  $privacyText = [System.IO.File]::ReadAllText($privacyPath)
  $authorLiteral = '(?i)[A-Z]:(?:\\\\|\\)Users(?:\\\\|\\)[A-Za-z0-9._-]+'
  if ([regex]::IsMatch($privacyText, $authorLiteral)) {
    Record-Failure 'privacy source has no author path literal' 'found a literal drive user path'
  } else {
    Record-Pass 'privacy source has no author path literal'
  }
}

function Test-ValidatorAst {
  $parseFailures = @()
  foreach ($name in @('Test-Package.ps1', 'Test-Privacy.ps1')) {
    $path = Join-Path (Join-Path $sourcePackage 'scripts') $name
    $tokens = $null
    $errors = $null
    [System.Management.Automation.Language.Parser]::ParseFile($path, [ref]$tokens, [ref]$errors) | Out-Null
    if ($errors.Count -gt 0) {
      $parseFailures += "${name}: $($errors[0].Message)"
    }
  }

  if ($parseFailures.Count -gt 0) {
    Record-Failure 'validator AST parses on Windows PowerShell' ($parseFailures -join '; ')
  } else {
    Record-Pass 'validator AST parses on Windows PowerShell'
  }
}

New-Item -ItemType Directory -Path $tempRoot -Force | Out-Null

try {
  Test-ValidatorSource
  Test-ValidatorAst

  $package = New-ValidatorSandbox 'package-missing-phase'
  Write-Utf8File (Join-Path $package 'package-manifest.json') '{"final":["README.md"]}'
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-Package.ps1') @('-Phase', 'skeleton')
  Assert-Rejected 'package rejects missing manifest phase' $result @('Manifest phase is missing: skeleton')

  $package = New-ValidatorSandbox 'package-empty-phase'
  Write-Utf8File (Join-Path $package 'package-manifest.json') '{"skeleton":[]}'
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-Package.ps1') @('-Phase', 'skeleton')
  Assert-Rejected 'package rejects empty manifest phase' $result @('Manifest phase is empty: skeleton')

  $package = New-ValidatorSandbox 'package-directory-entry'
  New-Item -ItemType Directory -Path (Join-Path $package 'fixture-dir') -Force | Out-Null
  Write-Utf8File (Join-Path $package 'package-manifest.json') '{"skeleton":["fixture-dir"]}'
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-Package.ps1') @('-Phase', 'skeleton')
  Assert-Rejected 'package rejects directory manifest entry' $result @('Required entry is not a file: fixture-dir')

  $package = New-ValidatorSandbox 'package-all-missing'
  Write-Utf8File (Join-Path $package 'package-manifest.json') '{"skeleton":["first-missing.md","second-missing.md"]}'
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-Package.ps1') @('-Phase', 'skeleton')
  Assert-Rejected 'package reports every missing file' $result @('Missing required file: first-missing.md', 'Missing required file: second-missing.md')

  $package = New-ValidatorSandbox 'privacy-forbidden-extensions'
  foreach ($name in @('raw.db', 'raw.db3', 'raw.sqlite', 'raw.sqlite3', 'raw.xml', 'raw.log')) {
    Write-Utf8File (Join-Path $package $name) 'fixture'
  }
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-Privacy.ps1')
  Assert-Rejected 'privacy rejects forbidden raw extensions' $result @('raw.db', 'raw.db3', 'raw.sqlite', 'raw.sqlite3', 'raw.xml', 'raw.log')

  $package = New-ValidatorSandbox 'privacy-public-script'
  Write-Utf8File (Join-Path $package 'scripts\Public-Sample.ps1') 'Write-Output "wxid_script_fixture"'
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-Privacy.ps1')
  Assert-Rejected 'privacy scans public scripts' $result @('Public-Sample.ps1', 'wxid')

  $package = New-ValidatorSandbox 'privacy-drive-path'
  Write-Utf8File (Join-Path $package 'drive-path.md') 'Reader path E:\Users\FixtureUser\private\contacts.db'
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-Privacy.ps1')
  Assert-Rejected 'privacy rejects generic drive absolute path' $result @('drive-path.md', 'absolute-path')

  $package = New-ValidatorSandbox 'privacy-unc-path'
  Write-Utf8File (Join-Path $package 'unc-path.md') 'Backup path \\fileserver\share\private'
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-Privacy.ps1')
  Assert-Rejected 'privacy rejects generic UNC absolute path' $result @('unc-path.md', 'absolute-path')

  $package = New-ValidatorSandbox 'privacy-json-secret'
  Write-Utf8File (Join-Path $package 'secret.json') '{"token":"real-json-value"}'
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-Privacy.ps1')
  Assert-Rejected 'privacy rejects quoted JSON secret' $result @('secret.json', 'quoted-credential')

  $package = New-ValidatorSandbox 'privacy-toml-secret'
  Write-Utf8File (Join-Path $package 'secret.toml') 'api_key = "real-toml-value"'
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-Privacy.ps1')
  Assert-Rejected 'privacy rejects quoted TOML secret' $result @('secret.toml', 'quoted-credential')

  $package = New-ValidatorSandbox 'privacy-yaml-secret'
  Write-Utf8File (Join-Path $package 'secret.yaml') 'password: "real-yaml-value"'
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-Privacy.ps1')
  Assert-Rejected 'privacy rejects quoted YAML secret' $result @('secret.yaml', 'quoted-credential')

  $package = New-ValidatorSandbox 'privacy-unquoted-secret'
  Write-Utf8File (Join-Path $package '.env') 'TOKEN=real-environment-value'
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-Privacy.ps1')
  Assert-Rejected 'privacy rejects unquoted secret assignment' $result @('.env', 'unquoted-credential')

  $package = New-ValidatorSandbox 'privacy-wxid'
  Write-Utf8File (Join-Path $package 'wxid.md') 'contact=wxid_fixture_001'
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-Privacy.ps1')
  Assert-Rejected 'privacy rejects wxid identifier' $result @('wxid.md', 'wxid')

  $package = New-ValidatorSandbox 'privacy-zip-content'
  $staging = Join-Path $tempRoot 'zip-staging'
  New-Item -ItemType Directory -Path $staging -Force | Out-Null
  Write-Utf8File (Join-Path $staging 'inside.md') 'contact=wxid_zip_fixture'
  Write-Utf8File (Join-Path $staging 'inside.sqlite') 'fixture'
  $archive = Join-Path $package 'dist\fixture.zip'
  Compress-Archive -Path (Join-Path $staging '*') -DestinationPath $archive -CompressionLevel Optimal
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-Privacy.ps1')
  Assert-Rejected 'privacy inspects ZIP names and text content' $result @('fixture.zip', 'inside.md', 'inside.sqlite')

  $package = New-ValidatorSandbox 'clean-baseline'
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-Package.ps1') @('-Phase', 'skeleton')
  Assert-Accepted 'package accepts current skeleton' $result 'PACKAGE_OK phase=skeleton files=9'
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-Privacy.ps1')
  Assert-Accepted 'privacy accepts current package' $result 'PRIVACY_OK'
}
finally {
  if (Test-Path -LiteralPath $tempRoot) {
    Remove-Item -LiteralPath $tempRoot -Recurse -Force
  }
}

if ($script:failures.Count -gt 0) {
  Write-Output "TASK2_VALIDATOR_TESTS_FAILED passed=$script:passed failed=$($script:failures.Count)"
  $script:failures | ForEach-Object { Write-Output "  $_" }
  exit 1
}

Write-Output "TASK2_VALIDATOR_TESTS_OK passed=$script:passed"
