$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot

$forbiddenExtensions = @(
  '.db',
  '.db3',
  '.db-shm',
  '.db-wal',
  '.log',
  '.sqlite',
  '.sqlite3',
  '.sqlite-shm',
  '.sqlite-wal',
  '.xml'
)

$textExtensions = @(
  '.bat',
  '.cfg',
  '.cmd',
  '.conf',
  '.config',
  '.env',
  '.ini',
  '.json',
  '.jsonc',
  '.md',
  '.markdown',
  '.properties',
  '.ps1',
  '.psd1',
  '.psm1',
  '.sha256',
  '.toml',
  '.txt',
  '.yaml',
  '.yml'
)

$contentRules = @(
  [pscustomobject]@{
    Name = 'wxid'
    Pattern = '(?i)\bwxid_[A-Za-z0-9_-]+\b'
  },
  [pscustomobject]@{
    Name = 'absolute-path'
    Pattern = '(?i)(?<![A-Za-z0-9_])[A-Z]:[\\/]'
  },
  [pscustomobject]@{
    Name = 'absolute-path'
    Pattern = '(?<![\\/])\\\\[^\\/\s<>"'']+[\\/][^\\/\s<>"'']+'
  },
  [pscustomobject]@{
    Name = 'quoted-credential'
    Pattern = '(?i)(?<![$A-Za-z0-9_])["'']?(?:api[_-]?key|access[_-]?token|refresh[_-]?token|token|client[_-]?secret|secret|password|passwd|private[_-]?key)["'']?\s*[:=]\s*["''](?!\s*(?:<|\$\{|\$env:|REPLACE_|YOUR_|EXAMPLE_|CHANGEME|PLACEHOLDER|null\b|none\b))[^"'']+["'']'
  },
  [pscustomobject]@{
    Name = 'unquoted-credential'
    Pattern = '(?i)^\s*(?:export\s+|set\s+|setx\s+|\$env:)?(?:api[_-]?key|access[_-]?token|refresh[_-]?token|token|client[_-]?secret|secret|password|passwd|private[_-]?key)\s*=\s*(?!["''])(?!\s*(?:<|\$\{|\$env:|REPLACE_|YOUR_|EXAMPLE_|CHANGEME|PLACEHOLDER|null\b|none\b))\S+'
  }
)

$script:issues = @()
$script:scannedTextFiles = 0
$script:scannedArchives = 0
$script:zipAssemblyLoaded = $false

function Add-PrivacyIssue {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Message
  )

  $script:issues += $Message
}

function Get-RelativeDisplayPath {
  param(
    [Parameter(Mandatory = $true)]
    [string]$ScanRoot,

    [Parameter(Mandatory = $true)]
    [string]$FullName,

    [string]$DisplayRoot = ''
  )

  $normalizedRoot = [System.IO.Path]::GetFullPath($ScanRoot).TrimEnd('\', '/')
  $offset = $normalizedRoot.Length
  if ($FullName.Length -gt $offset -and
      ($FullName[$offset] -eq [System.IO.Path]::DirectorySeparatorChar -or
       $FullName[$offset] -eq [System.IO.Path]::AltDirectorySeparatorChar)) {
    $offset++
  }

  $relative = $FullName.Substring($offset)
  if ([string]::IsNullOrEmpty($DisplayRoot)) {
    return $FullName
  }

  return ('{0}::{1}' -f $DisplayRoot, $relative)
}

function Test-TextContent {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Path,

    [Parameter(Mandatory = $true)]
    [string]$DisplayPath
  )

  $script:scannedTextFiles++
  try {
    $lines = @(Get-Content -LiteralPath $Path -Encoding UTF8 -ErrorAction Stop)
  }
  catch {
    Add-PrivacyIssue ("Unreadable public text file: {0}" -f $DisplayPath)
    return
  }

  for ($lineIndex = 0; $lineIndex -lt $lines.Count; $lineIndex++) {
    $line = [string]$lines[$lineIndex]
    foreach ($rule in $contentRules) {
      if ([regex]::IsMatch($line, $rule.Pattern)) {
        Add-PrivacyIssue ('Sensitive content [{0}]: {1}:{2}' -f $rule.Name, $DisplayPath, ($lineIndex + 1))
      }
    }
  }
}

function Test-ZipArchive {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Path,

    [Parameter(Mandatory = $true)]
    [string]$DisplayPath,

    [Parameter(Mandatory = $true)]
    [int]$Depth
  )

  $script:scannedArchives++
  if ($Depth -ge 4) {
    Add-PrivacyIssue ("ZIP nesting limit exceeded: $DisplayPath")
    return
  }

  if (-not $script:zipAssemblyLoaded) {
    Add-Type -AssemblyName System.IO.Compression.FileSystem -ErrorAction Stop
    $script:zipAssemblyLoaded = $true
  }

  $extractRoot = Join-Path ([System.IO.Path]::GetTempPath()) ('tutorial-privacy-' + [guid]::NewGuid().ToString('N'))
  New-Item -ItemType Directory -Path $extractRoot -Force | Out-Null
  try {
    [System.IO.Compression.ZipFile]::ExtractToDirectory($Path, $extractRoot)
    Test-PublicTree -ScanRoot $extractRoot -DisplayRoot $DisplayPath -Depth ($Depth + 1)
  }
  catch {
    Add-PrivacyIssue ("Unreadable ZIP archive: $DisplayPath")
  }
  finally {
    if (Test-Path -LiteralPath $extractRoot) {
      Remove-Item -LiteralPath $extractRoot -Recurse -Force -ErrorAction SilentlyContinue
    }
  }
}

function Test-PublicTree {
  param(
    [Parameter(Mandatory = $true)]
    [string]$ScanRoot,

    [string]$DisplayRoot = '',

    [int]$Depth = 0
  )

  $directories = @(Get-ChildItem -LiteralPath $ScanRoot -Recurse -Directory -Force -ErrorAction Stop)
  foreach ($directory in $directories) {
    if ($directory.Name -eq '.git') {
      $displayPath = Get-RelativeDisplayPath -ScanRoot $ScanRoot -FullName $directory.FullName -DisplayRoot $DisplayRoot
      Add-PrivacyIssue ("Forbidden repository metadata: $displayPath")
    }
  }

  $files = @(Get-ChildItem -LiteralPath $ScanRoot -Recurse -File -Force -ErrorAction Stop)
  foreach ($file in $files) {
    $displayPath = Get-RelativeDisplayPath -ScanRoot $ScanRoot -FullName $file.FullName -DisplayRoot $DisplayRoot
    $extension = $file.Extension.ToLowerInvariant()
    $name = $file.Name.ToLowerInvariant()

    if ($forbiddenExtensions -contains $extension) {
      Add-PrivacyIssue ("Forbidden raw-data file: $displayPath")
    }

    if ($extension -eq '.zip') {
      Test-ZipArchive -Path $file.FullName -DisplayPath $displayPath -Depth $Depth
      continue
    }

    $scanAsText = $textExtensions -contains $extension
    if ($name -eq '.env' -or $name.StartsWith('.env.')) {
      $scanAsText = $true
    }

    if ($scanAsText) {
      Test-TextContent -Path $file.FullName -DisplayPath $displayPath
    }
  }
}

Test-PublicTree -ScanRoot $root

if ($script:issues.Count -gt 0) {
  foreach ($issue in $script:issues) {
    [Console]::Error.WriteLine($issue)
  }
  exit 1
}

Write-Output "PRIVACY_OK files=$script:scannedTextFiles archives=$script:scannedArchives"
