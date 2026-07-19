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

$forbiddenExtensions = @(
  '.db',
  '.db3',
  '.db-shm',
  '.db-wal',
  '.key',
  '.log',
  '.p12',
  '.pem',
  '.pfx',
  '.sqlite',
  '.sqlite3',
  '.sqlite-shm',
  '.sqlite-wal',
  '.xml'
)
$enhancementDirectory = '10_' + ([char]0x589e) + ([char]0x957f) + ([char]0x589e) + ([char]0x5f3a)
$script:issues = @()

function Add-VaultIssue {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Message
  )

  $script:issues += $Message
}

function Write-VaultIssuesAndExit {
  foreach ($issue in $script:issues) {
    [Console]::Error.WriteLine($issue)
  }
  exit 1
}

function Get-VaultRelativePath {
  param(
    [Parameter(Mandatory = $true)]
    [string]$RootPath,

    [Parameter(Mandatory = $true)]
    [string]$FullName
  )

  $normalizedRoot = [System.IO.Path]::GetFullPath($RootPath).TrimEnd('\', '/')
  $offset = $normalizedRoot.Length
  if ($FullName.Length -gt $offset -and
      ($FullName[$offset] -eq [System.IO.Path]::DirectorySeparatorChar -or
       $FullName[$offset] -eq [System.IO.Path]::AltDirectorySeparatorChar)) {
    $offset++
  }

  return ($FullName.Substring($offset) -replace '\\', '/')
}

function Test-IsPathInsideVault {
  param(
    [Parameter(Mandatory = $true)]
    [string]$VaultFullPath,

    [Parameter(Mandatory = $true)]
    [string]$CandidateFullPath
  )

  if ($CandidateFullPath.Equals($VaultFullPath, [System.StringComparison]::OrdinalIgnoreCase)) {
    return $true
  }

  $prefix = $VaultFullPath.TrimEnd('\', '/') + [System.IO.Path]::DirectorySeparatorChar
  return $CandidateFullPath.StartsWith($prefix, [System.StringComparison]::OrdinalIgnoreCase)
}

function Test-PathCrossesReparsePoint {
  param(
    [Parameter(Mandatory = $true)]
    [string]$VaultFullPath,

    [Parameter(Mandatory = $true)]
    [string]$CandidateFullPath
  )

  $relative = Get-VaultRelativePath -RootPath $VaultFullPath -FullName $CandidateFullPath
  if ([string]::IsNullOrEmpty($relative)) {
    return $false
  }

  $current = $VaultFullPath
  foreach ($segment in @($relative -split '/')) {
    $current = Join-Path $current $segment
    if (-not (Test-Path -LiteralPath $current)) {
      return $false
    }

    $item = Get-Item -LiteralPath $current -Force
    if (($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) {
      return $true
    }
  }

  return $false
}

function Get-ForbiddenVaultRule {
  param(
    [Parameter(Mandatory = $true)]
    [AllowEmptyString()]
    [string]$RelativePath
  )

  $normalized = $RelativePath -replace '\\', '/'
  $segments = @($normalized -split '/')
  foreach ($segment in $segments) {
    if ($segment -ieq '.obsidian' -or $segment -ieq $enhancementDirectory) {
      return 'Forbidden Vault directory'
    }
  }

  $extension = [System.IO.Path]::GetExtension($normalized).ToLowerInvariant()
  if ($forbiddenExtensions -contains $extension) {
    return 'Forbidden Vault file type'
  }

  return $null
}

$modeProperty = $manifest.PSObject.Properties[$Mode]
if ($null -eq $modeProperty) {
  Add-VaultIssue "Manifest mode is missing: $Mode"
  Write-VaultIssuesAndExit
}

$modeValue = $modeProperty.Value
if ($null -eq $modeValue) {
  Add-VaultIssue "Manifest array is empty: $Mode"
  Write-VaultIssuesAndExit
}
if ($modeValue -isnot [System.Array]) {
  Add-VaultIssue "Manifest mode is not an array: $Mode"
  Write-VaultIssuesAndExit
}

$manifestEntries = @($modeValue)
if ($manifestEntries.Count -eq 0) {
  Add-VaultIssue "Manifest array is empty: $Mode"
  Write-VaultIssuesAndExit
}

$vaultFullPath = [System.IO.Path]::GetFullPath($vaultRoot).TrimEnd('\', '/')
$vaultRootItem = Get-Item -LiteralPath $vaultFullPath -Force
if (($vaultRootItem.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) {
  Add-VaultIssue 'Vault root is a reparse point.'
  Write-VaultIssuesAndExit
}

$manifestSet = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)

foreach ($entry in $manifestEntries) {
  if ($entry -isnot [string] -or [string]::IsNullOrWhiteSpace([string]$entry)) {
    Add-VaultIssue 'Manifest path must be a non-empty string.'
    continue
  }

  $relative = [string]$entry
  if ([System.IO.Path]::IsPathRooted($relative)) {
    Add-VaultIssue "Rooted manifest path: $relative"
    continue
  }

  $segments = @(($relative -replace '\\', '/') -split '/')
  if ($segments -contains '..') {
    Add-VaultIssue "Parent traversal manifest path: $relative"
    continue
  }

  try {
    $candidateFullPath = [System.IO.Path]::GetFullPath((Join-Path $vaultRoot $relative))
  }
  catch {
    Add-VaultIssue "Invalid manifest path: $relative"
    continue
  }

  if (-not (Test-IsPathInsideVault -VaultFullPath $vaultFullPath -CandidateFullPath $candidateFullPath)) {
    Add-VaultIssue "Manifest path outside Vault: $relative"
    continue
  }

  if (Test-PathCrossesReparsePoint -VaultFullPath $vaultFullPath -CandidateFullPath $candidateFullPath) {
    Add-VaultIssue "Manifest path crosses reparse point: $relative"
    continue
  }

  $canonicalRelative = Get-VaultRelativePath -RootPath $vaultFullPath -FullName $candidateFullPath
  if (-not $manifestSet.Add($canonicalRelative)) {
    Add-VaultIssue "Duplicate manifest path: $relative"
    continue
  }

  $forbiddenRule = Get-ForbiddenVaultRule -RelativePath $canonicalRelative
  if ($null -ne $forbiddenRule) {
    Add-VaultIssue ("{0}: {1}" -f $forbiddenRule, $canonicalRelative)
  }

  if (Test-Path -LiteralPath $candidateFullPath -PathType Container) {
    Add-VaultIssue "Manifest entry is a directory: $relative"
  } elseif (-not (Test-Path -LiteralPath $candidateFullPath -PathType Leaf)) {
    Add-VaultIssue "Missing vault file: $relative"
  }
}

if ($script:issues.Count -gt 0) {
  Write-VaultIssuesAndExit
}

$actualSet = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
$actualDirectories = @(Get-ChildItem -LiteralPath $vaultRoot -Recurse -Directory -Force -ErrorAction Stop)
foreach ($directory in $actualDirectories) {
  $relative = Get-VaultRelativePath -RootPath $vaultFullPath -FullName $directory.FullName
  if (($directory.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) {
    Add-VaultIssue "Reparse point in Vault: $relative"
  }

  $forbiddenRule = Get-ForbiddenVaultRule -RelativePath $relative
  if ($forbiddenRule -eq 'Forbidden Vault directory') {
    Add-VaultIssue ("{0}: {1}" -f $forbiddenRule, $relative)
  }
}

$actualFiles = @(Get-ChildItem -LiteralPath $vaultRoot -Recurse -File -Force -ErrorAction Stop)
foreach ($file in $actualFiles) {
  $relative = Get-VaultRelativePath -RootPath $vaultFullPath -FullName $file.FullName
  $null = $actualSet.Add($relative)

  if (($file.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) {
    Add-VaultIssue "Reparse point in Vault: $relative"
  }

  $forbiddenRule = Get-ForbiddenVaultRule -RelativePath $relative
  if ($null -ne $forbiddenRule) {
    Add-VaultIssue ("{0}: {1}" -f $forbiddenRule, $relative)
  }
}

foreach ($relative in @($actualSet | Sort-Object)) {
  if (-not $manifestSet.Contains($relative)) {
    Add-VaultIssue "Unexpected vault file: $relative"
  }
}

foreach ($relative in @($manifestSet | Sort-Object)) {
  if (-not $actualSet.Contains($relative)) {
    Add-VaultIssue "Missing vault file: $relative"
  }
}

if ($script:issues.Count -gt 0) {
  Write-VaultIssuesAndExit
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

Write-Output "VAULT_OK mode=$Mode files=$($manifestEntries.Count)"
