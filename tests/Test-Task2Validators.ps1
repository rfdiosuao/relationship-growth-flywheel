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

function Get-SandboxVaultRoot {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Package,

    [Parameter(Mandatory = $true)]
    [ValidateSet('starter', 'example')]
    [string]$Mode
  )

  $container = Join-Path $Package ("{0}-vault" -f $Mode)
  $vaults = @(Get-ChildItem -LiteralPath $container -Directory -Force)
  if ($vaults.Count -ne 1) {
    throw "Expected one $Mode Vault root, found $($vaults.Count)"
  }

  return $vaults[0].FullName
}

function Set-SandboxVaultManifestMode {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Package,

    [Parameter(Mandatory = $true)]
    [ValidateSet('starter', 'example')]
    [string]$Mode,

    [Parameter(Mandatory = $true)]
    [AllowEmptyCollection()]
    [object]$Value
  )

  $path = Join-Path $Package 'vault-manifest.json'
  $manifest = Get-Content -Raw -Encoding UTF8 -LiteralPath $path | ConvertFrom-Json
  $manifest.PSObject.Properties[$Mode].Value = $Value
  Write-Utf8File $path ($manifest | ConvertTo-Json -Depth 4)
}

function Remove-DirectoryJunction {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Path
  )

  if (-not (Test-Path -LiteralPath $Path)) {
    return
  }

  $item = Get-Item -LiteralPath $Path -Force
  if (($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -eq 0) {
    throw "Refusing to remove non-reparse directory fixture: $Path"
  }

  $item.Delete()
  if (Test-Path -LiteralPath $Path) {
    throw "Failed to remove reparse directory fixture: $Path"
  }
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

  $privacyFixtures = @(
    [pscustomobject]@{
      Sandbox = 'privacy-pem'
      Name = 'privacy rejects PEM private key'
      RelativePath = 'private.pem'
      Content = 'fixture'
      Expected = @('private.pem')
    },
    [pscustomobject]@{
      Sandbox = 'privacy-key'
      Name = 'privacy rejects KEY private key'
      RelativePath = 'private.key'
      Content = 'fixture'
      Expected = @('private.key')
    },
    [pscustomobject]@{
      Sandbox = 'privacy-p12'
      Name = 'privacy rejects P12 identity bundle'
      RelativePath = 'identity.p12'
      Content = 'fixture'
      Expected = @('identity.p12')
    },
    [pscustomobject]@{
      Sandbox = 'privacy-pfx'
      Name = 'privacy rejects PFX identity bundle'
      RelativePath = 'identity.pfx'
      Content = 'fixture'
      Expected = @('identity.pfx')
    },
    [pscustomobject]@{
      Sandbox = 'privacy-mobile'
      Name = 'privacy rejects Chinese mobile number'
      RelativePath = 'mobile.md'
      Content = '13800138000'
      Expected = @('mobile.md', 'cn-mobile')
    },
    [pscustomobject]@{
      Sandbox = 'privacy-email'
      Name = 'privacy rejects email address'
      RelativePath = 'email.md'
      Content = 'reader@example.invalid'
      Expected = @('email.md', 'email-address')
    },
    [pscustomobject]@{
      Sandbox = 'privacy-contact-id'
      Name = 'privacy rejects assigned contact identity'
      RelativePath = 'contact.md'
      Content = 'contact_id: "contact-fixture"'
      Expected = @('contact.md', 'identity-field')
    },
    [pscustomobject]@{
      Sandbox = 'privacy-session-id'
      Name = 'privacy rejects assigned session identity'
      RelativePath = 'session.md'
      Content = 'session_id: "session-fixture"'
      Expected = @('session.md', 'identity-field')
    },
    [pscustomobject]@{
      Sandbox = 'privacy-raw-quote'
      Name = 'privacy rejects assigned raw quote'
      RelativePath = 'quote.md'
      Content = 'raw_quote: "fixture quote"'
      Expected = @('quote.md', 'raw-quote')
    },
    [pscustomobject]@{
      Sandbox = 'privacy-vendored-skill'
      Name = 'privacy rejects vendored skill path'
      RelativePath = '.agents\skills\product-marketing\SKILL.md'
      Content = 'fixture'
      Expected = @('.agents', 'skills', 'SKILL.md')
    }
  )

  foreach ($fixture in $privacyFixtures) {
    $package = New-ValidatorSandbox $fixture.Sandbox
    Write-Utf8File (Join-Path $package $fixture.RelativePath) $fixture.Content
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-Privacy.ps1')
    Assert-Rejected $fixture.Name $result $fixture.Expected
  }

  $weixinIdField = ([char]0x5fae) + ([char]0x4fe1) + ([char]0x53f7)
  $groupNameField = ([char]0x7fa4) + ([char]0x540d)
  $identityFixtures = @(
    [pscustomobject]@{
      Sandbox = 'privacy-wechat-id'
      Name = 'privacy rejects assigned WeChat identity'
      Content = 'wechat_id: "wechat-fixture"'
    },
    [pscustomobject]@{
      Sandbox = 'privacy-weixin-id'
      Name = 'privacy rejects assigned Chinese Weixin identity'
      Content = ('{0}: "weixin-fixture"' -f $weixinIdField)
    },
    [pscustomobject]@{
      Sandbox = 'privacy-group-name'
      Name = 'privacy rejects assigned group name'
      Content = 'group_name: "group-fixture"'
    },
    [pscustomobject]@{
      Sandbox = 'privacy-chinese-group-name'
      Name = 'privacy rejects assigned Chinese group name'
      Content = ('{0}: "group-fixture"' -f $groupNameField)
    },
    [pscustomobject]@{
      Sandbox = 'privacy-conversation-id'
      Name = 'privacy rejects assigned conversation identity'
      Content = 'conversation_id: "conversation-fixture"'
    }
  )

  foreach ($fixture in $identityFixtures) {
    $package = New-ValidatorSandbox $fixture.Sandbox
    Write-Utf8File (Join-Path $package 'identity.md') $fixture.Content
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-Privacy.ps1')
    Assert-Rejected $fixture.Name $result @('identity.md', 'identity-field')
  }

  $package = New-ValidatorSandbox 'privacy-verbatim-quote'
  Write-Utf8File (Join-Path $package 'quote.md') 'verbatim_quote: "fixture quote"'
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-Privacy.ps1')
  Assert-Rejected 'privacy rejects assigned verbatim quote' $result @('quote.md', 'raw-quote')

  $privacyBoundaryFixtures = @(
    [pscustomobject]@{
      Sandbox = 'privacy-angle-prose-placeholder'
      Name = 'privacy rejects prose disguised as angle placeholder'
      RelativePath = 'quote.md'
      Content = 'raw_quote: <fixture quote>'
      Expected = @('quote.md', 'raw-quote')
    },
    [pscustomobject]@{
      Sandbox = 'privacy-braced-prose-placeholder'
      Name = 'privacy rejects prose disguised as braced placeholder'
      RelativePath = 'identity.md'
      Content = 'contact_id: ${real contact id}'
      Expected = @('identity.md', 'identity-field')
    },
    [pscustomobject]@{
      Sandbox = 'privacy-compact-json-identity'
      Name = 'privacy rejects compact JSON identity field'
      RelativePath = 'identity.json'
      Content = '{"meta":1,"contact_id":"contact-fixture"}'
      Expected = @('identity.json', 'identity-field')
    },
    [pscustomobject]@{
      Sandbox = 'privacy-compact-json-raw-quote'
      Name = 'privacy rejects compact JSON raw quote field'
      RelativePath = 'quote.json'
      Content = '{"meta":1,"verbatim_quote":"fixture quote"}'
      Expected = @('quote.json', 'raw-quote')
    },
    [pscustomobject]@{
      Sandbox = 'privacy-compact-json-identity-after-safe'
      Name = 'privacy rejects later compact JSON identity after safe value'
      RelativePath = 'identity.json'
      Content = '{"contact_id":null,"session_id":"session-fixture"}'
      Expected = @('identity.json', 'identity-field')
    },
    [pscustomobject]@{
      Sandbox = 'privacy-compact-json-raw-after-safe'
      Name = 'privacy rejects later compact JSON raw quote after safe value'
      RelativePath = 'quote.json'
      Content = '{"raw_quote":null,"verbatim_quote":"fixture quote"}'
      Expected = @('quote.json', 'raw-quote')
    }
  )

  foreach ($fixture in $privacyBoundaryFixtures) {
    $package = New-ValidatorSandbox $fixture.Sandbox
    Write-Utf8File (Join-Path $package $fixture.RelativePath) $fixture.Content
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-Privacy.ps1')
    Assert-Rejected $fixture.Name $result $fixture.Expected
  }

  $package = New-ValidatorSandbox 'privacy-allowed-placeholders'
  $allowedLines = @(
    'contact_id: ""',
    'session_id: null',
    'conversation_id: unknown',
    'wechat_id: <WECHAT_ID>',
    ('{0}: ${{WECHAT_ID}}' -f $weixinIdField),
    'group_name: $env:GROUP_NAME',
    ('{0}: YOUR_GROUP_NAME' -f $groupNameField),
    'raw_quote: PLACEHOLDER',
    'verbatim_quote: REPLACE_QUOTE'
  )
  Write-Utf8File (Join-Path $package '.agents\product-marketing.md') ($allowedLines -join [Environment]::NewLine)
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-Privacy.ps1')
  Assert-Accepted 'privacy allows placeholders and synthetic agent note' $result 'PRIVACY_OK'

  $ancestorSandbox = Join-Path $tempRoot 'privacy-ancestor\.agents\skills\workspace'
  New-Item -ItemType Directory -Path $ancestorSandbox -Force | Out-Null
  Copy-Item -LiteralPath $sourcePackage -Destination $ancestorSandbox -Recurse -Force
  $package = Join-Path $ancestorSandbox 'wechat-growth-flywheel-tutorial'
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-Privacy.ps1')
  Assert-Accepted 'privacy ignores vendored segment outside scan root' $result 'PRIVACY_OK'

  $package = New-ValidatorSandbox 'privacy-zip-content'
  $staging = Join-Path $tempRoot 'zip-staging'
  New-Item -ItemType Directory -Path $staging -Force | Out-Null
  Write-Utf8File (Join-Path $staging 'inside.md') 'contact=wxid_zip_fixture'
  Write-Utf8File (Join-Path $staging 'inside.sqlite') 'fixture'
  $archive = Join-Path $package 'dist\fixture.zip'
  Compress-Archive -Path (Join-Path $staging '*') -DestinationPath $archive -CompressionLevel Optimal
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-Privacy.ps1')
  Assert-Rejected 'privacy inspects ZIP names and text content' $result @('fixture.zip', 'inside.md', 'inside.sqlite')

  $package = New-ValidatorSandbox 'privacy-zip-vendored-skill'
  $skillStaging = Join-Path $tempRoot 'skill-zip-staging'
  Write-Utf8File (Join-Path $skillStaging '.agents\skills\product-marketing\SKILL.md') 'fixture'
  $skillArchive = Join-Path $package 'dist\vendored-skill.zip'
  Compress-Archive -Path (Join-Path $skillStaging '*') -DestinationPath $skillArchive -CompressionLevel Optimal
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-Privacy.ps1')
  Assert-Rejected 'privacy rejects vendored skill path inside ZIP' $result @('vendored-skill.zip', '.agents', 'skills')

  $enhancementDirectory = '10_' + ([char]0x589e) + ([char]0x957f) + ([char]0x589e) + ([char]0x5f3a)
  $vaultFixtures = @(
    [pscustomobject]@{
      Sandbox = 'extra-markdown'
      RelativePath = 'unexpected.md'
    },
    [pscustomobject]@{
      Sandbox = 'obsidian-workspace'
      RelativePath = '.obsidian/workspace.json'
    },
    [pscustomobject]@{
      Sandbox = 'enhancement-readme'
      RelativePath = "$enhancementDirectory/README.md"
    }
  )

  foreach ($mode in @('starter', 'example')) {
    foreach ($fixture in $vaultFixtures) {
      $package = New-ValidatorSandbox ("vault-{0}-{1}" -f $mode, $fixture.Sandbox)
      $vaultRoot = Get-SandboxVaultRoot -Package $package -Mode $mode
      $fixturePath = $fixture.RelativePath -replace '/', '\'
      Write-Utf8File (Join-Path $vaultRoot $fixturePath) 'fixture'
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-Vault.ps1') @('-Mode', $mode)
      Assert-Rejected ("vault {0} rejects {1}" -f $mode, $fixture.RelativePath) $result @($fixture.RelativePath)
    }
  }

  $package = New-ValidatorSandbox 'vault-empty-manifest'
  Set-SandboxVaultManifestMode -Package $package -Mode starter -Value ([object[]]@())
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-Vault.ps1') @('-Mode', 'starter')
  Assert-Rejected 'vault rejects empty manifest array' $result @('Manifest array is empty: starter')

  $package = New-ValidatorSandbox 'vault-scalar-manifest'
  Set-SandboxVaultManifestMode -Package $package -Mode starter -Value 'README.md'
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-Vault.ps1') @('-Mode', 'starter')
  Assert-Rejected 'vault rejects scalar manifest value' $result @('Manifest mode is not an array: starter')

  $package = New-ValidatorSandbox 'vault-rooted-manifest'
  Set-SandboxVaultManifestMode -Package $package -Mode starter -Value ([object[]]@('C:\outside.md'))
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-Vault.ps1') @('-Mode', 'starter')
  Assert-Rejected 'vault rejects rooted manifest path' $result @('Rooted manifest path', 'C:\outside.md')

  $package = New-ValidatorSandbox 'vault-parent-traversal'
  Write-Utf8File (Join-Path $package 'starter-vault\outside.md') 'fixture'
  Set-SandboxVaultManifestMode -Package $package -Mode starter -Value ([object[]]@('../outside.md'))
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-Vault.ps1') @('-Mode', 'starter')
  Assert-Rejected 'vault rejects parent traversal outside Vault' $result @('Parent traversal manifest path', '../outside.md')

  $package = New-ValidatorSandbox 'vault-duplicate-manifest'
  Set-SandboxVaultManifestMode -Package $package -Mode starter -Value ([object[]]@('README.md', 'README.md'))
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-Vault.ps1') @('-Mode', 'starter')
  Assert-Rejected 'vault rejects duplicate manifest path' $result @('Duplicate manifest path', 'README.md')

  $package = New-ValidatorSandbox 'vault-directory-manifest'
  Set-SandboxVaultManifestMode -Package $package -Mode starter -Value ([object[]]@('.'))
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-Vault.ps1') @('-Mode', 'starter')
  Assert-Rejected 'vault rejects directory manifest path' $result @('Manifest entry is a directory', '.')

  $forbiddenVaultFixtures = @(
    [pscustomobject]@{
      Sandbox = 'manifest-obsidian'
      RelativePath = '.obsidian/workspace.json'
      ExpectedRule = 'Forbidden Vault directory'
    },
    [pscustomobject]@{
      Sandbox = 'manifest-enhancement'
      RelativePath = "$enhancementDirectory/README.md"
      ExpectedRule = 'Forbidden Vault directory'
    },
    [pscustomobject]@{
      Sandbox = 'manifest-raw-data'
      RelativePath = 'raw.sqlite'
      ExpectedRule = 'Forbidden Vault file type'
    },
    [pscustomobject]@{
      Sandbox = 'manifest-log'
      RelativePath = 'events.log'
      ExpectedRule = 'Forbidden Vault file type'
    }
  )

  foreach ($fixture in $forbiddenVaultFixtures) {
    $package = New-ValidatorSandbox ("vault-{0}" -f $fixture.Sandbox)
    $vaultRoot = Get-SandboxVaultRoot -Package $package -Mode starter
    $fixturePath = $fixture.RelativePath -replace '/', '\'
    Write-Utf8File (Join-Path $vaultRoot $fixturePath) 'fixture'
    $manifestPath = Join-Path $package 'vault-manifest.json'
    $manifest = Get-Content -Raw -Encoding UTF8 -LiteralPath $manifestPath | ConvertFrom-Json
    $manifest.starter = @($manifest.starter) + @($fixture.RelativePath)
    Write-Utf8File $manifestPath ($manifest | ConvertTo-Json -Depth 4)
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-Vault.ps1') @('-Mode', 'starter')
    Assert-Rejected ("vault rejects manifested forbidden path {0}" -f $fixture.RelativePath) $result @($fixture.ExpectedRule, $fixture.RelativePath)
  }

  $package = New-ValidatorSandbox 'vault-reparse-tree'
  $vaultRoot = Get-SandboxVaultRoot -Package $package -Mode starter
  $externalTarget = Join-Path ([System.IO.Path]::GetTempPath()) ('task2-vault-reparse-target-' + [guid]::NewGuid().ToString('N'))
  $junctionPath = Join-Path $vaultRoot 'external-link'
  try {
    New-Item -ItemType Directory -Path $externalTarget -Force | Out-Null
    New-Item -ItemType Junction -Path $junctionPath -Target $externalTarget -ErrorAction Stop | Out-Null
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-Vault.ps1') @('-Mode', 'starter')
    Assert-Rejected 'vault rejects reparse point in actual tree' $result @('Reparse point in Vault', 'external-link')
  }
  finally {
    Remove-DirectoryJunction -Path $junctionPath
    if (Test-Path -LiteralPath $externalTarget) {
      Remove-Item -LiteralPath $externalTarget -Recurse -Force
    }
    if (Test-Path -LiteralPath $externalTarget) {
      throw "Failed to remove external reparse target fixture: $externalTarget"
    }
  }

  $package = New-ValidatorSandbox 'vault-reparse-manifest'
  $vaultRoot = Get-SandboxVaultRoot -Package $package -Mode starter
  $externalTarget = Join-Path ([System.IO.Path]::GetTempPath()) ('task2-vault-reparse-target-' + [guid]::NewGuid().ToString('N'))
  $junctionPath = Join-Path $vaultRoot 'external-link'
  try {
    Write-Utf8File (Join-Path $externalTarget 'outside.md') 'fixture'
    New-Item -ItemType Junction -Path $junctionPath -Target $externalTarget -ErrorAction Stop | Out-Null
    $manifestPath = Join-Path $package 'vault-manifest.json'
    $manifest = Get-Content -Raw -Encoding UTF8 -LiteralPath $manifestPath | ConvertFrom-Json
    $manifest.starter = @($manifest.starter) + @('external-link/outside.md')
    Write-Utf8File $manifestPath ($manifest | ConvertTo-Json -Depth 4)
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-Vault.ps1') @('-Mode', 'starter')
    Assert-Rejected 'vault rejects manifest path through reparse point' $result @('Manifest path crosses reparse point', 'external-link/outside.md')
  }
  finally {
    Remove-DirectoryJunction -Path $junctionPath
    if (Test-Path -LiteralPath $externalTarget) {
      Remove-Item -LiteralPath $externalTarget -Recurse -Force
    }
    if (Test-Path -LiteralPath $externalTarget) {
      throw "Failed to remove external reparse target fixture: $externalTarget"
    }
  }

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
