$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot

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
    Name = 'cn-mobile'
    Pattern = '(?<!\d)(?:\+?86[-\s]?)?1[3-9]\d{9}(?!\d)'
  },
  [pscustomobject]@{
    Name = 'email-address'
    Pattern = '(?i)(?<![A-Z0-9._%+-])[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,63}(?![A-Z0-9._%+-])'
  },
  [pscustomobject]@{
    Name = 'identity-field'
    Pattern = '(?i)^\s*(?:[-*+]\s+)?["'']?(?:wechat_id|\u5fae\u4fe1\u53f7|group_name|\u7fa4\u540d|contact_id|session_id|conversation_id)["'']?\s*[:=]\s*(?<value>.*?)\s*$'
    AssignedValue = $true
  },
  [pscustomobject]@{
    Name = 'raw-quote'
    Pattern = '(?i)^\s*(?:[-*+]\s+)?["'']?(?:(?:raw|verbatim)[_-]?(?:quote|text))["'']?\s*[:=]\s*(?<value>.*?)\s*$'
    AssignedValue = $true
  },
  [pscustomobject]@{
    Name = 'identity-field'
    Pattern = '(?i)(?:[{,])\s*"(?:wechat_id|\u5fae\u4fe1\u53f7|group_name|\u7fa4\u540d|contact_id|session_id|conversation_id)"\s*:\s*(?<value>"(?:\\.|[^"\\])*"|[^,}]+)'
    AssignedValue = $true
  },
  [pscustomobject]@{
    Name = 'raw-quote'
    Pattern = '(?i)(?:[{,])\s*"(?:(?:raw|verbatim)[_-]?(?:quote|text))"\s*:\s*(?<value>"(?:\\.|[^"\\])*"|[^,}]+)'
    AssignedValue = $true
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

function Test-IsSafeAssignedValue {
  param(
    [AllowEmptyString()]
    [string]$Value
  )

  $candidate = $Value.Trim()
  if ($candidate.EndsWith(',')) {
    $candidate = $candidate.Substring(0, $candidate.Length - 1).Trim()
  }

  if ($candidate.Length -eq 0) {
    return $true
  }

  if ($candidate.Length -ge 2) {
    $first = $candidate[0]
    $last = $candidate[$candidate.Length - 1]
    if (($first -eq '"' -and $last -eq '"') -or ($first -eq "'" -and $last -eq "'")) {
      $candidate = $candidate.Substring(1, $candidate.Length - 2).Trim()
      if ($candidate.Length -eq 0) {
        return $true
      }
    }
  }

  $placeholderPattern = '(?i)^(?:null|unknown|<[A-Z_][A-Z0-9_]*>|\$\{[A-Z_][A-Z0-9_]*\}|\$env:[A-Z_][A-Z0-9_]*|(?:REPLACE_|YOUR_|EXAMPLE_)[A-Z0-9_-]+|CHANGEME(?:_[A-Z0-9_-]+)?|PLACEHOLDER(?:_[A-Z0-9_-]+)?)$'
  return [regex]::IsMatch($candidate, $placeholderPattern)
}

function Test-IsVendoredSkillPath {
  param(
    [Parameter(Mandatory = $true)]
    [string]$ScanRoot,

    [Parameter(Mandatory = $true)]
    [string]$FullName
  )

  $normalizedRoot = [System.IO.Path]::GetFullPath($ScanRoot).TrimEnd('\', '/')
  $offset = $normalizedRoot.Length
  if ($FullName.Length -gt $offset -and
      ($FullName[$offset] -eq [System.IO.Path]::DirectorySeparatorChar -or
       $FullName[$offset] -eq [System.IO.Path]::AltDirectorySeparatorChar)) {
    $offset++
  }

  $normalized = $FullName.Substring($offset) -replace '\\', '/'
  return [regex]::IsMatch($normalized, '(?i)(?:^|/)\.agents/skills(?:/|$)')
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
      $matches = [regex]::Matches($line, $rule.Pattern)
      foreach ($match in $matches) {
        $assignedValueProperty = $rule.PSObject.Properties['AssignedValue']
        if ($null -ne $assignedValueProperty -and
            $assignedValueProperty.Value -and
            (Test-IsSafeAssignedValue -Value $match.Groups['value'].Value)) {
          continue
        }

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
    $displayPath = Get-RelativeDisplayPath -ScanRoot $ScanRoot -FullName $directory.FullName -DisplayRoot $DisplayRoot
    if ($directory.Name -eq '.git') {
      Add-PrivacyIssue ("Forbidden repository metadata: $displayPath")
    }

    if (Test-IsVendoredSkillPath -ScanRoot $ScanRoot -FullName $directory.FullName) {
      Add-PrivacyIssue ("Forbidden vendored skill directory: $displayPath")
    }
  }

  $files = @(Get-ChildItem -LiteralPath $ScanRoot -Recurse -File -Force -ErrorAction Stop)
  foreach ($file in $files) {
    $displayPath = Get-RelativeDisplayPath -ScanRoot $ScanRoot -FullName $file.FullName -DisplayRoot $DisplayRoot
    $extension = $file.Extension.ToLowerInvariant()
    $name = $file.Name.ToLowerInvariant()

    if (Test-IsVendoredSkillPath -ScanRoot $ScanRoot -FullName $file.FullName) {
      Add-PrivacyIssue ("Forbidden vendored skill path: $displayPath")
    }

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
