# 微信增长飞轮保姆级教程 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 交付一套面向 Windows 10/11 普通 Codex 用户的中文保姆级教程包，使读者能够安装并验证 CipherTalk、Obsidian CLI 与 Codex MCP，复制总提示词后生成自己的微信增长飞轮 Obsidian Vault。

**Architecture:** 教程包分为四个相互独立但可组合的单元：经过版本钉死的安装文档、可直接打开的空白 Vault、完全合成的示例 Vault、受严格证据与人工确认规则约束的 Codex 总提示词。PowerShell 验证脚本负责文件完整性、Vault schema、提示词关键约束和隐私泄漏扫描；最终用干净 Windows 环境复跑并以脱敏截图证明结果。

**Tech Stack:** Windows 11 x64、PowerShell 7/Windows PowerShell 5.1、Codex Desktop、CipherTalk MCP、Obsidian 1.12.7、Obsidian CLI、Markdown、YAML Properties、JSON、Git。

## Global Constraints

- 第一版只支持 Windows 10/11 x64；不写 macOS、Linux 或手机端安装分支。
- 实测基线固定为 Windows 11 专业版 10.0.26200、Codex Desktop 26.707.9981.0、Weixin 4.1.11.54、CipherTalk 2026.7.16、Obsidian 1.12.7。
- CipherTalk 规范仓库固定为 `https://github.com/ILoveBingLu/CipherTalk`；教程固定使用 tag `v2026.7.16`，tag commit 为 `c68ebc5d79568308aa7caea0fe1c4847b509e7ab`。
- CipherTalk 许可为 CC BY-NC-SA 4.0；教程只链接上游 release，不打包或再分发 CipherTalk 二进制。
- 所有公开文本与脚本使用 UTF-8；公开包不得出现作者机器用户名、作者绝对路径、真实联系人、真实群名、微信 ID、会话 ID、原句、密钥、原始数据库或原始 XML。
- CipherTalk 的原始数据库保持本地；任何提供给 Codex 模型的摘要或工具输出仍可能按所选模型与服务条款处理，教程必须要求最小化输入并提醒读者审阅相关隐私条款。
- Codex 本身不得被描述为可直接读取微信；数据链路必须写成 CipherTalk 本地只读桥 → MCP → Codex → Obsidian。
- 所有外联、转发、介绍、报价和撮合默认停止在人工确认门；机会卡默认 `user_approved: false`。
- 采集、证据校准、评分、语义复审和稳定编号必须分阶段；数量配额不得覆盖证据事实。
- 新手默认参数为 20–30 个候选、精选 10 人、1–3 个待验证机会；30 人和 5 个机会作为进阶参数。
- 原“微信增长飞轮”线程未完成 Tasks 5–9 前，不得将人物卡、机会、付费结果写成已验证事实。
- 每个任务只提交本任务文件；保留工作区现有未跟踪文件，不批量暂存。

---

## File Structure

```text
wechat-growth-flywheel-tutorial/
  README.md
  NOTICE.md
  tested-environment.json
  source-provenance.md
  package-manifest.json
  vault-manifest.json
  微信增长飞轮保姆级教程.md
  Codex一键建库总提示词.md
  安装与验收清单.md
  常见故障与降级方案.md
  dry-run-log.md
  scripts/
    Test-Package.ps1
    Test-Privacy.ps1
    Test-Vault.ps1
    Test-Prompt.ps1
  starter-vault/
    微信增长飞轮/
      README.md
      00_飞轮总控/
        飞轮总控.md
        本周行动.md
        资源地图.md
      01_人物库/
        候选池.md
        精选人物总览.md
        人物卡片/README.md
      02_需求库/
        待确认需求.md
        已确认需求.md
        需求卡片/README.md
      03_供给库/
        能力与资源清单.md
        可调用社群.md
      04_机会撮合/
        机会看板.md
        进行中/README.md
      05_内容引擎/
        可公开洞察.md
        选题池.md
      06_成交与交付/
        产品与收费边界.md
        咨询记录/README.md
        服务与撮合记录/README.md
      07_案例复盘/
        周复盘.md
        成交案例/README.md
        失败案例/README.md
      08_模板/
        人物卡模板.md
        需求卡模板.md
        机会卡模板.md
        跟进记录模板.md
        周复盘模板.md
      09_数据源与规则/
        数据来源说明.md
        证据与置信度规则.md
        隐私边界.md
        执行进度.md
  example-vault/
    微信增长飞轮示例/
      README.md
      00_飞轮总控/飞轮总控.md
      00_飞轮总控/本周行动.md
      01_人物库/精选人物总览.md
      01_人物库/人物卡片/P001.md
      01_人物库/人物卡片/P002.md
      02_需求库/待确认需求.md
      02_需求库/需求卡片/D001.md
      03_供给库/能力与资源清单.md
      04_机会撮合/机会看板.md
      04_机会撮合/进行中/O001.md
      07_案例复盘/周复盘.md
  screenshots/
    README.md
    00-最终总控.png
    01-精选人物总览.png
    02-人物卡.png
    03-供给与需求.png
    04-机会看板.png
    05-本周行动.png
  dist/
    README.md
```

### Task 1: 锁定上游来源、许可和实测环境

**Files:**
- Create: `wechat-growth-flywheel-tutorial/tested-environment.json`
- Create: `wechat-growth-flywheel-tutorial/source-provenance.md`
- Create: `wechat-growth-flywheel-tutorial/NOTICE.md`

**Interfaces:**
- Consumes: 当前安装环境、CipherTalk GitHub 仓库、设计规格。
- Produces: 后续安装章节引用的唯一版本表、规范下载地址和许可说明。

- [ ] **Step 1: 验证 CipherTalk tag 与 commit**

Run:

```powershell
git ls-remote https://github.com/ILoveBingLu/CipherTalk.git refs/tags/v2026.7.16
```

Expected:

```text
c68ebc5d79568308aa7caea0fe1c4847b509e7ab	refs/tags/v2026.7.16
```

- [ ] **Step 2: 创建实测环境 JSON**

Create `wechat-growth-flywheel-tutorial/tested-environment.json` with exact content:

```json
{
  "tested_at": "2026-07-18",
  "platform": {
    "name": "Microsoft Windows 11 专业版",
    "version": "10.0.26200",
    "build": "26200",
    "architecture": "x64"
  },
  "codex_desktop": "26.707.9981.0",
  "weixin": "4.1.11.54",
  "ciphertalk": {
    "repository": "https://github.com/ILoveBingLu/CipherTalk",
    "release": "v2026.7.16",
    "tag_commit": "c68ebc5d79568308aa7caea0fe1c4847b509e7ab",
    "license": "CC BY-NC-SA 4.0"
  },
  "obsidian": "1.12.7"
}
```

- [ ] **Step 3: 创建来源说明**

Create `wechat-growth-flywheel-tutorial/source-provenance.md` with these exact sections and facts:

```markdown
# 来源与实测版本

## CipherTalk

- 规范仓库：https://github.com/ILoveBingLu/CipherTalk
- 固定版本：https://github.com/ILoveBingLu/CipherTalk/releases/tag/v2026.7.16
- tag commit：`c68ebc5d79568308aa7caea0fe1c4847b509e7ab`
- 许可：CC BY-NC-SA 4.0（署名—非商业性使用—相同方式共享）
- 本教程不再分发 CipherTalk 安装包，读者必须从规范仓库下载。

## Obsidian

- 官方下载：https://obsidian.md/download
- 实测版本：1.12.7

## Codex

- 官方文档：https://developers.openai.com/codex/
- 实测桌面版：26.707.9981.0

## 微信

- 实测 Windows 客户端：Weixin 4.1.11.54
- 本教程不保证其他客户端版本与 CipherTalk v2026.7.16 完全兼容。
```

- [ ] **Step 4: 创建上游许可提醒**

Create `wechat-growth-flywheel-tutorial/NOTICE.md`:

```markdown
# 第三方项目说明

本教程使用 CipherTalk 作为本地微信数据桥。CipherTalk 由 ILoveBingLu 维护，采用 CC BY-NC-SA 4.0 许可。本教程只提供安装链接、配置说明和使用方法，不包含或再分发 CipherTalk 源码与二进制。

Obsidian、Codex、Windows 和微信分别受其各自许可、服务条款和隐私政策约束。读者应只处理本人有权使用的数据，并自行确认当地法律和平台条款要求。
```

- [ ] **Step 5: 验证 JSON 与版本文本**

Run:

```powershell
Get-Content -Raw -Encoding UTF8 wechat-growth-flywheel-tutorial/tested-environment.json | ConvertFrom-Json | Select-Object -ExpandProperty ciphertalk
rg -n "v2026\.7\.16|c68ebc5d79568308aa7caea0fe1c4847b509e7ab|CC BY-NC-SA 4\.0" wechat-growth-flywheel-tutorial
```

Expected: JSON 可解析；三项固定值均至少命中两处。

- [ ] **Step 6: 提交来源与版本**

```powershell
git add -- wechat-growth-flywheel-tutorial/tested-environment.json wechat-growth-flywheel-tutorial/source-provenance.md wechat-growth-flywheel-tutorial/NOTICE.md
git commit -m "docs: pin tutorial dependencies and provenance"
```

---

### Task 2: 建立教程包骨架和自动验证脚本

**Files:**
- Create: `wechat-growth-flywheel-tutorial/package-manifest.json`
- Create: `wechat-growth-flywheel-tutorial/README.md`
- Create: `wechat-growth-flywheel-tutorial/scripts/Test-Package.ps1`
- Create: `wechat-growth-flywheel-tutorial/scripts/Test-Privacy.ps1`
- Create: `wechat-growth-flywheel-tutorial/screenshots/README.md`
- Create: `wechat-growth-flywheel-tutorial/dist/README.md`
- Test: `tests/Test-Task2Validators.ps1`

**Interfaces:**
- Consumes: Task 1 的版本文件。
- Produces: 所有后续任务共同使用的文件清单和隐私扫描入口。

- [ ] **Step 1: 创建最终文件清单**

Create `wechat-growth-flywheel-tutorial/package-manifest.json`:

```json
{
  "skeleton": [
    "README.md",
    "NOTICE.md",
    "tested-environment.json",
    "source-provenance.md",
    "package-manifest.json",
    "scripts/Test-Package.ps1",
    "scripts/Test-Privacy.ps1",
    "screenshots/README.md",
    "dist/README.md"
  ],
  "final": [
    "README.md",
    "NOTICE.md",
    "tested-environment.json",
    "source-provenance.md",
    "package-manifest.json",
    "vault-manifest.json",
    "微信增长飞轮保姆级教程.md",
    "Codex一键建库总提示词.md",
    "安装与验收清单.md",
    "常见故障与降级方案.md",
    "dry-run-log.md",
    "scripts/Test-Package.ps1",
    "scripts/Test-Privacy.ps1",
    "scripts/Test-Vault.ps1",
    "scripts/Test-Prompt.ps1",
    "starter-vault/微信增长飞轮/README.md",
    "example-vault/微信增长飞轮示例/README.md",
    "screenshots/00-最终总控.png",
    "screenshots/01-精选人物总览.png",
    "screenshots/02-人物卡.png",
    "screenshots/03-供给与需求.png",
    "screenshots/04-机会看板.png",
    "screenshots/05-本周行动.png"
  ]
}
```

- [ ] **Step 2: 编写包完整性检查器**

Create `wechat-growth-flywheel-tutorial/scripts/Test-Package.ps1`:

```powershell
param(
  [ValidateSet('skeleton', 'final')]
  [string]$Phase = 'final'
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$manifestPath = Join-Path $root 'package-manifest.json'
$issues = @()

if (-not (Test-Path -LiteralPath $manifestPath -PathType Leaf)) {
  [Console]::Error.WriteLine("Manifest file is missing: $manifestPath")
  exit 1
}

try {
  $manifest = Get-Content -Raw -Encoding UTF8 -LiteralPath $manifestPath | ConvertFrom-Json
}
catch {
  [Console]::Error.WriteLine("Manifest JSON is invalid: $manifestPath")
  exit 1
}

$phaseProperty = $manifest.PSObject.Properties[$Phase]
if ($null -eq $phaseProperty) {
  [Console]::Error.WriteLine("Manifest phase is missing: $Phase")
  exit 1
}

$required = @($phaseProperty.Value)
if ($required.Count -eq 0) {
  [Console]::Error.WriteLine("Manifest phase is empty: $Phase")
  exit 1
}

$rootFullPath = [System.IO.Path]::GetFullPath($root).TrimEnd('\', '/')
$rootPrefix = $rootFullPath + [System.IO.Path]::DirectorySeparatorChar

foreach ($entry in $required) {
  if (-not ($entry -is [string]) -or [string]::IsNullOrWhiteSpace($entry)) {
    $issues += 'Manifest entry must be a non-empty relative file path'
    continue
  }

  $relative = [string]$entry
  $segments = @($relative -split '[\\/]')
  if ([System.IO.Path]::IsPathRooted($relative) -or $segments -contains '..') {
    $issues += "Manifest entry must stay inside the package: $relative"
    continue
  }

  try {
    $path = [System.IO.Path]::GetFullPath((Join-Path $rootFullPath $relative))
  }
  catch {
    $issues += "Manifest entry is not a valid path: $relative"
    continue
  }

  if (-not $path.StartsWith($rootPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
    $issues += "Manifest entry must stay inside the package: $relative"
  } elseif (-not (Test-Path -LiteralPath $path)) {
    $issues += "Missing required file: $relative"
  } elseif (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
    $issues += "Required entry is not a file: $relative"
  }
}

if ($issues.Count -gt 0) {
  foreach ($issue in $issues) {
    [Console]::Error.WriteLine($issue)
  }
  exit 1
}

Write-Output "PACKAGE_OK phase=$Phase files=$($required.Count)"
```

- [ ] **Step 3: 运行骨架测试并确认先失败**

Run:

```powershell
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Package.ps1 -Phase skeleton
```

Expected: FAIL，并列出尚未创建的 `README.md`、截图说明或 dist 说明。

- [ ] **Step 4: 编写隐私扫描器**

Create `wechat-growth-flywheel-tutorial/scripts/Test-Privacy.ps1`:

```powershell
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
```

- [ ] **Step 5: 创建包入口说明**

Create `wechat-growth-flywheel-tutorial/README.md`:

```markdown
# 微信增长飞轮保姆级教程包

本教程包帮助 Windows 10/11 用户把本人有权处理的微信关系信号整理为可检索、可验证、可跟进和可复盘的 Obsidian 资源库。

## 从这里开始

1. 阅读《微信增长飞轮保姆级教程》；
2. 按《安装与验收清单》完成环境检查；
3. 复制 `starter-vault/微信增长飞轮`；
4. 在 Codex 中粘贴《Codex一键建库总提示词》；
5. 每个外联节点由本人确认。

## 重要边界

- Codex 不直接读取微信，数据通过 CipherTalk MCP 本地只读接口提供；
- 不自动发送消息、介绍联系人或报价；
- 不承诺收入；
- 不公开真实人物库。
```

Create `wechat-growth-flywheel-tutorial/screenshots/README.md`:

```markdown
# 截图规范

本目录只保存完成去标识化检查的 PNG。截图不得包含真实姓名、头像、群名、微信 ID、会话 ID、原句、通知、作者用户名或绝对路径。
```

Create `wechat-growth-flywheel-tutorial/dist/README.md`:

```markdown
# 发布包

最终任务将在此目录生成 ZIP 和 SHA-256 校验文件。Git 只跟踪本说明，不提前提交构建产物。
```

- [ ] **Step 6: 验证骨架与隐私扫描**

Run:

```powershell
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Package.ps1 -Phase skeleton
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Privacy.ps1
powershell -ExecutionPolicy Bypass -File tests/Test-Task2Validators.ps1
```

Expected:

```text
PACKAGE_OK phase=skeleton files=9
PRIVACY_OK files=<positive number> archives=<zero or positive number>
TASK2_VALIDATOR_TESTS_OK passed=19
```

- [ ] **Step 7: 提交骨架和测试**

```powershell
git add -- wechat-growth-flywheel-tutorial/package-manifest.json wechat-growth-flywheel-tutorial/README.md wechat-growth-flywheel-tutorial/scripts/Test-Package.ps1 wechat-growth-flywheel-tutorial/scripts/Test-Privacy.ps1 wechat-growth-flywheel-tutorial/screenshots/README.md wechat-growth-flywheel-tutorial/dist/README.md tests/Test-Task2Validators.ps1
git commit -m "test: add tutorial package validation harness"
```

---

### Task 3: 创建可直接打开的空白 Obsidian Vault

**Files:**
- Create: `wechat-growth-flywheel-tutorial/vault-manifest.json`
- Create: `wechat-growth-flywheel-tutorial/scripts/Test-Vault.ps1`
- Create: all files under `wechat-growth-flywheel-tutorial/starter-vault/微信增长飞轮/`

**Interfaces:**
- Consumes: 原始安全模板 `D:\微信增长飞轮\微信增长飞轮\08_模板\`、规则文件 `D:\微信增长飞轮\微信增长飞轮\09_数据源与规则\`、设计规格。
- Produces: Task 4 示例库与 Task 5 总提示词共同依赖的固定 Vault schema。

- [ ] **Step 1: 创建 Vault 文件清单**

Create `wechat-growth-flywheel-tutorial/vault-manifest.json`:

```json
{
  "starter": [
    "README.md",
    "00_飞轮总控/飞轮总控.md",
    "00_飞轮总控/本周行动.md",
    "00_飞轮总控/资源地图.md",
    "01_人物库/候选池.md",
    "01_人物库/精选人物总览.md",
    "01_人物库/人物卡片/README.md",
    "02_需求库/待确认需求.md",
    "02_需求库/已确认需求.md",
    "02_需求库/需求卡片/README.md",
    "03_供给库/能力与资源清单.md",
    "03_供给库/可调用社群.md",
    "04_机会撮合/机会看板.md",
    "04_机会撮合/进行中/README.md",
    "05_内容引擎/可公开洞察.md",
    "05_内容引擎/选题池.md",
    "06_成交与交付/产品与收费边界.md",
    "06_成交与交付/咨询记录/README.md",
    "06_成交与交付/服务与撮合记录/README.md",
    "07_案例复盘/周复盘.md",
    "07_案例复盘/成交案例/README.md",
    "07_案例复盘/失败案例/README.md",
    "08_模板/人物卡模板.md",
    "08_模板/需求卡模板.md",
    "08_模板/机会卡模板.md",
    "08_模板/跟进记录模板.md",
    "08_模板/周复盘模板.md",
    "09_数据源与规则/数据来源说明.md",
    "09_数据源与规则/证据与置信度规则.md",
    "09_数据源与规则/隐私边界.md",
    "09_数据源与规则/执行进度.md"
  ],
  "example": [
    "README.md",
    "00_飞轮总控/飞轮总控.md",
    "00_飞轮总控/本周行动.md",
    "01_人物库/精选人物总览.md",
    "01_人物库/人物卡片/P001.md",
    "01_人物库/人物卡片/P002.md",
    "02_需求库/待确认需求.md",
    "02_需求库/需求卡片/D001.md",
    "03_供给库/能力与资源清单.md",
    "04_机会撮合/机会看板.md",
    "04_机会撮合/进行中/O001.md",
    "07_案例复盘/周复盘.md"
  ]
}
```

Do not include `.obsidian` files.

- [ ] **Step 2: 创建 Vault 检查器**

Create `wechat-growth-flywheel-tutorial/scripts/Test-Vault.ps1`:

```powershell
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

$missing = @()
foreach ($relative in $manifest.$Mode) {
  $path = Join-Path $vaultRoot $relative
  if (-not (Test-Path -LiteralPath $path)) {
    $missing += $relative
  }
}

if ($missing.Count -gt 0) {
  $missing | ForEach-Object { Write-Error "Missing vault file: $_" }
  exit 1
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

Write-Output "VAULT_OK mode=$Mode files=$($manifest.$Mode.Count)"
```

- [ ] **Step 3: 运行 starter 检查并确认失败**

Run:

```powershell
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Vault.ps1 -Mode starter
```

Expected: FAIL，并列出尚未创建的 Vault 文件。

- [ ] **Step 4: 复制五个空白模板**

Read these five known-safe blank sources:

```text
D:\微信增长飞轮\微信增长飞轮\08_模板\人物卡模板.md
D:\微信增长飞轮\微信增长飞轮\08_模板\需求卡模板.md
D:\微信增长飞轮\微信增长飞轮\08_模板\机会卡模板.md
D:\微信增长飞轮\微信增长飞轮\08_模板\跟进记录模板.md
D:\微信增长飞轮\微信增长飞轮\08_模板\周复盘模板.md
```

Use `apply_patch` to add identical sanitized content under `starter-vault/微信增长飞轮/08_模板/`; do not use shell redirection or `Copy-Item` for file creation. Before patching, confirm the sources contain no real names, non-empty `contact_id`, non-empty `session_id` or absolute paths.

- [ ] **Step 5: 创建规则文件**

Create the following from the approved design, not by copying live data:

- `09_数据源与规则/数据来源说明.md`: four sources—contacts, sessions, visible social updates, necessary chat context—and their allowed fields.
- `09_数据源与规则/证据与置信度规则.md`: confirmed/high/medium/low definitions, independent-evidence rule, forwarding rule and mirror-copy rule.
- `09_数据源与规则/隐私边界.md`: data minimization, 200-character private-summary limit, prohibited fields and human-approval gate.
- `09_数据源与规则/执行进度.md`: checklist for environment, templates, collection, calibration, selection, person cards, supply/demand, opportunities and final QA; every item starts unchecked.

Use the exact evidence definitions from the design spec; do not copy `首轮数据盘点.md` or any candidate data.

- [ ] **Step 6: 创建总控与业务容器**

Create exact table schemas:

```text
候选池.md: 编号 | 显示名 | 类别 | 活跃度 | 资源清晰度 | 需求信号 | 适配度 | 关系路径 | 可撮合性 | 总分 | 状态
精选人物总览.md: ID | 人物 | 领域 | 可提供 | 可能需要 | 关系 | 置信度 | 下一步
待确认需求.md / 已确认需求.md: 需求ID | 人物 | 需求摘要 | 紧急度 | 置信度 | 状态
能力与资源清单.md: 人物 | 领域 | 可提供 | 证据日期 | 置信度
可调用社群.md: 社群 | 领域 | 活跃度 | 进入路径 | 适用场景 | 注意事项
机会看板.md: 机会ID | 需求方 | 供给方 | 得分 | 收费方式 | 风险 | 状态 | 用户确认
选题池.md: 洞察 | 目标受众 | 证据来源 | 内容角度 | 商业连接
```

`飞轮总控.md` must link to `[[精选人物总览]]`、`[[待确认需求]]`、`[[能力与资源清单]]`、`[[机会看板]]`、`[[本周行动]]` and include the approved flywheel diagram. `本周行动.md` must limit actions to five checkboxes. `资源地图.md` must contain the seven categories from the original design.

Create README files in empty subdirectories explaining their purpose; do not use `.gitkeep`.

- [ ] **Step 7: 创建 Vault 根说明**

Create `starter-vault/微信增长飞轮/README.md` with this quick-start sequence:

1. 用 Obsidian 打开本文件夹；
2. 不要先填写真实数据；
3. 在 Codex 中粘贴总提示词；
4. 先运行 10 人最小版；
5. 外联前检查 `user_approved`；
6. 每周更新一次周复盘。

- [ ] **Step 8: 验证 starter Vault**

Run:

```powershell
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Vault.ps1 -Mode starter
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Privacy.ps1
```

Expected: `VAULT_OK mode=starter` and `PRIVACY_OK`.

- [ ] **Step 9: 提交空白 Vault**

```powershell
git add -- wechat-growth-flywheel-tutorial/vault-manifest.json wechat-growth-flywheel-tutorial/scripts/Test-Vault.ps1 wechat-growth-flywheel-tutorial/starter-vault
git commit -m "feat: add reusable WeChat flywheel starter vault"
```

---

### Task 4: 创建完全合成的示例 Vault

**Files:**
- Create: all files under `wechat-growth-flywheel-tutorial/example-vault/微信增长飞轮示例/`

**Interfaces:**
- Consumes: Task 3 的 schema。
- Produces: 主教程、截图和总提示词测试使用的无隐私示例。

- [ ] **Step 1: 运行 example 检查并确认失败**

Run:

```powershell
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Vault.ps1 -Mode example
```

Expected: FAIL，并列出示例文件。

- [ ] **Step 2: 创建两张虚构人物卡**

Create `01_人物库/人物卡片/P001.md` with synthetic identity `林澄（虚构）`, domain `本地消费品牌`, offer `咖啡新品与线下空间`, need `新品内容发布方案`, relationship `弱连接`, confidence `中`, and one evidence row dated `2026-07-01` from `虚构公开动态`.

Create `01_人物库/人物卡片/P002.md` with synthetic identity `周野（虚构）`, domain `内容/IP`, offer `短视频选题与发布节奏设计`, need `本地品牌案例`, relationship `熟悉`, confidence `高`, and two independent synthetic evidence rows dated `2026-06-25` and `2026-07-03`.

Both cards must use the starter person schema, have empty `contact_id` and `session_id`, and explicitly state that all content is fictional.

- [ ] **Step 3: 创建合成供需与机会**

Create `02_需求库/需求卡片/D001.md`:

```yaml
---
type: demand
demand_id: D001
owner: "[[P001|林澄（虚构）]]"
status: signal
urgency: 2
confidence: 中
tags: [微信增长飞轮/需求, 完全虚构]
---
```

Its body must state the fictional problem “需要为新品发布设计 3 周内容节奏”, confirmed condition “计划在三周后发布新品”, missing information “预算、渠道优先级、是否已有素材”, match `[[P002|周野（虚构）]]`, and validation question “是否愿意先进行一次 30 分钟需求澄清”。

Create `02_需求库/待确认需求.md` with a row linking `[[D001]]` and owned by `[[P001|林澄（虚构）]]`, confidence `中`, status `待本人确认`.

Create `03_供给库/能力与资源清单.md` with `[[P002|周野（虚构）]]`: “短视频选题、脚本和发布节奏设计”，confidence `高`.

Create `04_机会撮合/进行中/O001.md`:

```yaml
---
type: opportunity
opportunity_id: O001
demand_side: "[[P001|林澄（虚构）]]"
supply_side: "[[P002|周野（虚构）]]"
status: draft
score: 9
charging_model: 需求诊断
user_approved: false
tags: [微信增长飞轮/机会, 完全虚构]
---
```

正文必须链接 `[[D001]]`，并写明：供需直接重叠、需求尚待确认、不得自动介绍、第一步只向库主人确认是否需要生成澄清问题。

- [ ] **Step 4: 创建示例总控、看板、行动和周复盘**

- `00_飞轮总控/飞轮总控.md`: metrics 人物 2、供给 1、待确认需求 1、机会 1、已批准机会 0。
- `00_飞轮总控/本周行动.md`: only two actions—confirm D001 and review O001; neither contacts the fictional people.
- `01_人物库/精选人物总览.md`: links to P001 and P002.
- `04_机会撮合/机会看板.md`: links to O001 and shows `user_approved=false`.
- `07_案例复盘/周复盘.md`: records zero external contacts, zero paid validations, one synthetic opportunity.
- `README.md`: states every person, company, event and amount is fictional and must not be used as a real lead.

- [ ] **Step 5: 验证合成示例**

Run:

```powershell
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Vault.ps1 -Mode example
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Privacy.ps1
rg -n "完全虚构|user_approved: false|P001|P002|D001|O001" wechat-growth-flywheel-tutorial/example-vault
```

Expected: example Vault passes, privacy scan passes, and all six required markers are present.

- [ ] **Step 6: 提交合成示例**

```powershell
git add -- wechat-growth-flywheel-tutorial/example-vault
git commit -m "docs: add synthetic flywheel example vault"
```

---

### Task 5: 编写可直接复制的 Codex 一键建库总提示词

**Files:**
- Create: `wechat-growth-flywheel-tutorial/Codex一键建库总提示词.md`
- Create: `wechat-growth-flywheel-tutorial/scripts/Test-Prompt.ps1`

**Interfaces:**
- Consumes: Task 3 的 Vault schema、Task 1 的工具版本与设计规格中的证据规则。
- Produces: 主教程第 7–9 章直接引用的唯一执行提示词。

- [ ] **Step 1: 创建提示词约束检查器**

Create `wechat-growth-flywheel-tutorial/scripts/Test-Prompt.ps1`:

```powershell
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$promptPath = Join-Path $root 'Codex一键建库总提示词.md'

if (-not (Test-Path -LiteralPath $promptPath)) {
  Write-Error 'Prompt file is missing.'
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
  $missing | ForEach-Object { Write-Error "Prompt missing required phrase: $_" }
  exit 1
}

Write-Output "PROMPT_OK rules=$($required.Count)"
```

- [ ] **Step 2: 运行提示词检查并确认失败**

Run:

```powershell
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Prompt.ps1
```

Expected: FAIL with `Prompt file is missing.`

- [ ] **Step 3: 写入读者参数区**

At the top of `Codex一键建库总提示词.md`, include a copyable prompt block with these defaults:

```text
目标平台：Windows 10/11
目标 Vault 名称：微信增长飞轮
目标 Vault 路径：请先向我确认，不得自行猜测
运行模式：10 人最小版
候选池目标：20–30 个个人候选
精选人物目标：10 人
机会目标：1–3 个待验证机会
资源分类：AI 技术与产品、内容/IP、企业工具、创业活动、人才招聘、教育就业、本地社群
商业关键词：合作、招聘、项目、活动、AI、内容、创业、客户
必要私聊摘要：允许，但每人最多读取与资源、需求和关系有关的最近 20 条上下文；只保存最多 200 字摘要
外联草稿：允许生成
自动外联：禁止
```

The prompt must tell Codex to ask only for the Vault path and the reader's primary monetization/service direction before starting.

- [ ] **Step 4: 写入角色、目标和硬边界**

The prompt must say:

```text
你要把我本人有权处理的微信关系信号，整理成一个证据化、可行动、可复盘的 Obsidian 微信增长飞轮库。Codex 本身不直接读取微信；优先调用已配置的 CipherTalk MCP 只读工具。不得保存密钥、原始数据库、原始 XML、完整私聊、身份证、银行卡、密码或无关敏感信息。不得推断健康、政治立场、人格缺陷等敏感属性。不得自动发送任何消息、介绍、报价或撮合。
```

It must define `confirmed/high/medium/low` exactly as the approved design and explicitly state that forwarding, nicknames and mirrored text do not prove ownership of a resource or demand.

- [ ] **Step 5: 写入 12 个执行阶段**

The prompt must contain these exact phase headings and exit conditions:

1. `Phase 0 — 环境预检`: verify Obsidian Vault, CipherTalk health, non-empty session read and visible-update read; stop if both real reads fail.
2. `Phase 1 — 模板与规则`: validate the starter Vault; do not redesign schema without user approval.
3. `Phase 2 — 小样本采集`: read paginated sessions, no more than 200 visible updates per batch, and the eight keywords independently; record range limitations.
4. `Phase 3 — 去重候选池`: keep people separate from groups/official accounts; every candidate needs a dated evidence summary.
5. `Phase 4 — 证据校准`: do not score; downgrade generic opinions, forwards, thanks, institution news and mirror copies; allow `未知` and `证据待复核`.
6. `Phase 5 — 正式评分`: use `活跃度 0–3 + 资源清晰度 0–3 + 需求信号 0–3 + 适配度 0–3 + 关系路径 0–2 + 可撮合性 0–2`; default threshold 8.
7. `Phase 6 — 语义复审与锁号`: verify attribution, evidence independence and category meaning before assigning stable IDs.
8. `Phase 7 — 分批人物卡`: resolve identity first; if identity is not unique, set `identity_pending` and do not read private context.
9. `Phase 8 — 聚合供给和需求`: confirmed demands require direct expression; forwarding remains pending.
10. `Phase 9 — 机会生成`: score `匹配 0–5 + 紧急度 0–3 + 信任 0–3 + 可执行性 0–3 - 风险 0–3`; default threshold 7; all cards use `user_approved: false`.
11. `Phase 10 — 本周行动`: output at most three low-risk confirmation actions, never send them.
12. `Phase 11 — 最终验收`: run file, link, duplicate-ID, privacy and semantic checks; report completed facts separately from planned work.

- [ ] **Step 6: 写入停止条件和阶段报告格式**

The prompt must stop and ask the reader when:

- Vault path is unknown;
- CipherTalk real reads fail;
- identities cannot be uniquely matched;
- template and acceptance rules conflict;
- thresholds cannot be met without weakening evidence;
- IDs are ready to lock;
- opportunity cards are ready to create;
- any external action, price or commission is proposed.

Every phase report must use:

```text
阶段：
输入范围：
实际操作：
产物：
统计：
数据限制：
验收结果：PASS / NEEDS_REVIEW / BLOCKED
下一步：
```

- [ ] **Step 7: 验证提示词**

Run:

```powershell
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Prompt.ps1
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Privacy.ps1
```

Expected:

```text
PROMPT_OK rules=13
PRIVACY_OK files=<positive number>
```

- [ ] **Step 8: 提交总提示词**

```powershell
git add -- wechat-growth-flywheel-tutorial/Codex一键建库总提示词.md wechat-growth-flywheel-tutorial/scripts/Test-Prompt.ps1
git commit -m "feat: add guarded Codex flywheel build prompt"
```

---

### Task 6: 编写安装与验收清单

**Files:**
- Create: `wechat-growth-flywheel-tutorial/安装与验收清单.md`

**Interfaces:**
- Consumes: Task 1 的版本表、Task 5 的提示词前置条件。
- Produces: 主教程安装章节的逐项验收依据。

- [ ] **Step 1: 创建安装前检查表**

The checklist must begin with unchecked items for:

- Windows 10/11 x64；
- Weixin Windows client installed and logged in；
- Codex Desktop installed and logged in；
- at least 5 GB free disk space；
- a backup of important local data；
- confirmation that only the reader's authorized data will be processed。

- [ ] **Step 2: 创建 CipherTalk 安装与验证清单**

Use the fixed release URL:

```text
https://github.com/ILoveBingLu/CipherTalk/releases/tag/v2026.7.16
```

Checklist items must cover download from the upstream release, install, launch, connect to the local Weixin account, locate `CipherTalk.exe` and `ciphertalk-mcp-bootstrap.cjs`, then perform health/status and a real non-empty `list_sessions` read.

Add a warning that CC BY-NC-SA 4.0 prohibits commercial reuse of the upstream project outside its license terms; the tutorial is not a license opinion.

- [ ] **Step 3: 创建 Obsidian 与 CLI 清单**

Include these commands with reader-editable variables:

```powershell
$ObsidianCliDir = '<OBSIDIAN_CLI_DIR>'
$current = [Environment]::GetEnvironmentVariable('Path', 'User')
if (($current -split ';') -notcontains $ObsidianCliDir) {
  [Environment]::SetEnvironmentVariable(
    'Path',
    ($current.TrimEnd(';') + ';' + $ObsidianCliDir),
    'User'
  )
}
```

Then instruct the reader to restart Codex and PowerShell before running:

```powershell
Get-Command obsidian
obsidian version
obsidian vault="微信增长飞轮" vault info=path
```

Expected: command resolves, version is printed, and the selected Vault path matches the reader's folder.

- [ ] **Step 4: 创建 Codex MCP 配置清单**

Include a redacted TOML example:

```toml
[mcp_servers.ciphertalk]
command = '<CIPHERTALK_INSTALL_DIR>\CipherTalk.exe'
args = [ '<CIPHERTALK_INSTALL_DIR>\ciphertalk-mcp-bootstrap.cjs' ]
cwd = '<CIPHERTALK_INSTALL_DIR>'
```

State that the reader must replace all three paths, must not add tokens to the tutorial, and must restart Codex after saving.

The validation sequence is health check → status → `list_sessions(limit=1)` → visible-update read. A non-empty real read overrides a stale status flag; a failed search never counts as zero results.

- [ ] **Step 5: 创建最终“可以粘贴提示词”门槛**

The final section must require all of:

- CipherTalk process running；
- MCP tools visible in Codex；
- at least one real session returned；
- Obsidian CLI resolves；
- target Vault opens；
- starter Vault privacy scan passes；
- the reader knows the Vault path and primary service direction。

- [ ] **Step 6: 验证清单文本**

Run:

```powershell
rg -n "v2026\.7\.16|Get-Command obsidian|mcp_servers\.ciphertalk|list_sessions|只读|不自动" wechat-growth-flywheel-tutorial/安装与验收清单.md
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Privacy.ps1
```

Expected: all six required topics are found; privacy scan passes.

- [ ] **Step 7: 提交安装清单**

```powershell
git add -- wechat-growth-flywheel-tutorial/安装与验收清单.md
git commit -m "docs: add Windows installation acceptance checklist"
```

---

### Task 7: 编写常见故障与降级方案

**Files:**
- Create: `wechat-growth-flywheel-tutorial/常见故障与降级方案.md`

**Interfaces:**
- Consumes: 原线程实际故障、Tasks 1–6 的命令与验收标准。
- Produces: 主教程每个安装步骤的错误分支和干净环境复跑手册。

- [ ] **Step 1: 使用统一故障模板**

Every issue must contain:

```text
症状：
最可能原因：
诊断命令：
修复步骤：
修复后的正确结果：
仍失败时的降级方案：
```

- [ ] **Step 2: 写入环境和工具故障**

Cover these exact issues:

1. `obsidian` command not found after PATH update—restart old processes and verify user PATH.
2. Obsidian CLI long content parameter becomes empty—create a short file, then append in chunks or patch the file.
3. CipherTalk reports `dbReady=false` but sessions are readable—trust a real minimal read and document the stale flag.
4. CipherTalk health succeeds but real reads fail—stop; do not continue with fabricated data.
5. Codex does not show MCP tools—validate TOML paths, restart Codex and inspect process paths.
6. Session list stops at 200—paginate until the response reports no more results.
7. Batch keyword search partially fails—retry each keyword independently and record coverage.

- [ ] **Step 3: 写入证据和数据故障**

Cover:

1. Same display name maps to multiple contacts—mark `identity_pending`, do not read private context.
2. Group speakers are mistaken for contacts—keep them as indirect candidates until identity resolution.
3. Generic AI opinions, life posts, thanks or institution news receive business scores—downgrade and repeat calibration.
4. Forwarded demand is attributed to the forwarder—mark as indirect and pending confirmation.
5. Two accounts post mirrored text—count as one evidence pattern, not two independent proofs.
6. Category quotas tempt relabeling—keep the correct category and replace the candidate or lower the target.
7. Stable IDs change after every review—lock only after semantic review.
8. Target counts cannot be met—report `BLOCKED` or lower scope; do not weaken rules.

- [ ] **Step 4: 写入无工具降级路径**

Provide a manual fallback:

1. Pick the last 30 days of interactions manually.
2. Enter 20–30 candidates into `候选池.md`.
3. Add one dated evidence summary per candidate.
4. Calibrate evidence before scoring.
5. Select 10 people and create cards manually.
6. Create only one unapproved opportunity.

Make clear that the method remains usable even if CipherTalk, MCP or Codex is unavailable.

- [ ] **Step 5: 验证故障覆盖**

Run:

```powershell
rg -n "dbReady=false|200|镜像|identity_pending|BLOCKED|手工" wechat-growth-flywheel-tutorial/常见故障与降级方案.md
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Privacy.ps1
```

Expected: all six markers are present; privacy scan passes.

- [ ] **Step 6: 提交故障指南**

```powershell
git add -- wechat-growth-flywheel-tutorial/常见故障与降级方案.md
git commit -m "docs: add troubleshooting and manual fallback guide"
```

---

### Task 8: 编写主教程第 0–5 章

**Files:**
- Create: `wechat-growth-flywheel-tutorial/微信增长飞轮保姆级教程.md`

**Interfaces:**
- Consumes: Tasks 1、2、6、7 的版本、清单和故障内容。
- Produces: 从效果预览到 Codex MCP 接入的完整安装主线。

- [ ] **Step 1: 创建教程头部和阅读方式**

Use title `# 把微信聊天记录变成增长飞轮：Windows 保姆级教程`.

The introduction must state:

- tested versions from `tested-environment.json`；
- estimated hands-on time 45–90 minutes excluding downloads and data indexing；
- no programming knowledge required；
- CipherTalk 原始数据库保持本地，但发送给 Codex 的摘要或工具输出可能按所选模型服务条款处理；教程要求最小化内容并先审阅隐私条款；
- the reader must stop if they do not have authority to process the data。

Add a “每一步都有三部分” callout: action, expected result, failure link.

- [ ] **Step 2: 编写第 0–1 章**

Chapter 0 must explain the final six screens and link to the six fixed screenshot filenames. Before Task 10 creates screenshots, mark them as documented build dependencies in a visible note, not as completed proof.

Chapter 1 must explain capabilities and non-capabilities, including the two data-flow diagrams from the design. It must say that the system creates a private relationship CRM, not surveillance, mass messaging or an income guarantee.

- [ ] **Step 3: 编写第 2 章安装前检查**

Embed the exact tested environment table, upstream links and CC BY-NC-SA notice. Link to `安装与验收清单.md`, `NOTICE.md`, and `source-provenance.md`.

Add a decision gate: readers on macOS/Linux or unsupported Weixin versions should stop and not improvise with commands from this Windows guide.

- [ ] **Step 4: 编写第 3 章 CipherTalk 安装**

Use release `v2026.7.16`. Each numbered step must include:

- upstream URL；
- what to download；
- launch and authorization flow；
- how to locate install directory without assuming `D:`；
- how to identify `CipherTalk.exe` and `ciphertalk-mcp-bootstrap.cjs`；
- real-read acceptance rather than status-only acceptance；
- links to exact troubleshooting anchors。

Do not redistribute binaries or provide author-specific install paths.

- [ ] **Step 5: 编写第 4 章 Obsidian 与 CLI 安装**

Use `https://obsidian.md/download`, explain Vault creation, PATH update, process restart and the three verification commands from Task 6. Add the long-content failure and chunked-write workaround.

- [ ] **Step 6: 编写第 5 章 Codex MCP 接入**

Explain the TOML block, safe path substitution, Codex restart, tool visibility, health/status/real-read sequence, and why `ct-mcp-copilot` is optional guidance rather than a substitute for MCP itself.

If the skill is redistributed later, require a separate license review. This tutorial version does not bundle the skill.

- [ ] **Step 7: 验证前半教程**

Run:

```powershell
rg -n "^## 第 [0-5] 章|v2026\.7\.16|CC BY-NC-SA|obsidian version|mcp_servers\.ciphertalk|Codex 本身" wechat-growth-flywheel-tutorial/微信增长飞轮保姆级教程.md
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Privacy.ps1
```

Expected: chapters 0–5 and all required installation markers exist; privacy scan passes.

- [ ] **Step 8: 提交主教程前半部分**

```powershell
git add -- wechat-growth-flywheel-tutorial/微信增长飞轮保姆级教程.md
git commit -m "docs: write tutorial installation walkthrough"
```

---

### Task 9: 编写主教程第 6–11 章并串联全部附件

**Files:**
- Modify: `wechat-growth-flywheel-tutorial/微信增长飞轮保姆级教程.md`
- Modify: `wechat-growth-flywheel-tutorial/README.md`

**Interfaces:**
- Consumes: starter Vault、synthetic example、master prompt、checklist and troubleshooting guide.
- Produces: one end-to-end reader journey from copying the Vault to reviewing final outcomes.

- [ ] **Step 1: 编写第 6 章空白 Vault**

Explain how to copy `starter-vault/微信增长飞轮` to a reader-selected location, open it as a Vault and verify the dashboard links. Include a file-tree excerpt and explain each numbered directory in one sentence.

Acceptance commands:

```powershell
$VaultPath = '<READER_VAULT_PATH>'
Get-ChildItem -LiteralPath $VaultPath -Directory | Sort-Object Name | Select-Object -ExpandProperty Name
obsidian vault="微信增长飞轮" vault info=path
```

Expected: directories `00_飞轮总控` through `09_数据源与规则` are visible and the Vault path matches.

- [ ] **Step 2: 编写第 7 章复制总提示词**

Link to `Codex一键建库总提示词.md`. Explain the seven reader-editable settings, show the default 10-person configuration, and instruct the reader to paste the entire prompt without removing hard boundaries.

Add a warning: changing counts is allowed; deleting evidence, privacy, stop or approval rules is not.

- [ ] **Step 3: 编写第 8 章观察 Codex 分阶段执行**

Describe all 12 phases using a table with columns: phase, input, output, reader decision, pass condition. Use the exact phase names from Task 5.

Show the formal candidate score and opportunity score. Explain that scoring is a ranking aid, not an objective measure of human value.

- [ ] **Step 4: 编写第 9 章人工确认节点**

Provide screenshots or text examples for these safe responses:

```text
确认 Vault 路径，继续环境预检。
身份无法唯一确认，保留 identity_pending，不读取私聊。
证据不足，不降低标准；先补证或缩小目标。
同意锁定当前人物编号。
只生成澄清问题草稿，不发送。
```

State that silence is not approval and that `user_approved` can only change after an explicit reader instruction.

- [ ] **Step 5: 编写第 10 章最终效果与验收**

Before writing results, read the latest source thread and execution ledger:

- Codex thread `019f745b-15b4-77e1-822d-134532725e30`；
- `D:\微信增长飞轮\微信增长飞轮\00_系统设计\执行进度.md`。

Separate the section into:

1. `已经真实完成`；
2. `仍在验证`；
3. `示例效果`；
4. `收入验证状态`。

Only claim person cards, supply/demand counts, opportunities, external confirmations or paid outcomes if the source thread has verified them. Otherwise state the exact last verified phase.

- [ ] **Step 6: 编写第 11 章故障与手工降级**

Summarize the top seven failures inline and link every item to the full `常见故障与降级方案.md`. End with the six-step manual fallback so the tutorial remains useful without CipherTalk.

- [ ] **Step 7: 更新 README 为完整导航**

Add links to the main tutorial, prompt, checklist, troubleshooting guide, starter Vault, example Vault, screenshots and provenance. Add a version badge line using plain text: `教程基线：2026-07-18 / CipherTalk v2026.7.16 / Obsidian 1.12.7`.

- [ ] **Step 8: 验证整篇教程结构和链接文本**

Run:

```powershell
$chapters = rg -n "^## 第 ([0-9]|1[01]) 章" wechat-growth-flywheel-tutorial/微信增长飞轮保姆级教程.md
$chapters
if (($chapters | Measure-Object).Count -ne 12) { throw 'Expected exactly 12 tutorial chapters.' }
rg -n "Codex一键建库总提示词|安装与验收清单|常见故障与降级方案|starter-vault|example-vault" wechat-growth-flywheel-tutorial/README.md wechat-growth-flywheel-tutorial/微信增长飞轮保姆级教程.md
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Prompt.ps1
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Privacy.ps1
```

Expected: exactly 12 chapter headings, all five asset families referenced, prompt and privacy tests pass.

- [ ] **Step 9: 提交完整教程文本**

```powershell
git add -- wechat-growth-flywheel-tutorial/微信增长飞轮保姆级教程.md wechat-growth-flywheel-tutorial/README.md
git commit -m "docs: complete WeChat flywheel tutorial walkthrough"
```

---

### Task 10: 完成真实结果核验和脱敏截图

**Files:**
- Create: `wechat-growth-flywheel-tutorial/screenshots/00-最终总控.png`
- Create: `wechat-growth-flywheel-tutorial/screenshots/01-精选人物总览.png`
- Create: `wechat-growth-flywheel-tutorial/screenshots/02-人物卡.png`
- Create: `wechat-growth-flywheel-tutorial/screenshots/03-供给与需求.png`
- Create: `wechat-growth-flywheel-tutorial/screenshots/04-机会看板.png`
- Create: `wechat-growth-flywheel-tutorial/screenshots/05-本周行动.png`
- Modify: `wechat-growth-flywheel-tutorial/微信增长飞轮保姆级教程.md`
- Modify: `wechat-growth-flywheel-tutorial/screenshots/README.md`

**Interfaces:**
- Consumes: completed source thread results and Task 4 synthetic example.
- Produces: publication-safe visual proof and accurate aggregate outcome text.

- [ ] **Step 1: 检查来源线程是否达到截图门槛**

Read the source thread and execution ledger. This task can pass only if Tasks 5–9 are complete or the user explicitly accepts screenshots of the last verified stage.

Record aggregate facts only:

- verified person-card count；
- confirmed and pending supply/demand counts；
- opportunity count；
- reader-approved action count；
- paid validation status。

If Tasks 5–9 are incomplete and the user has not accepted partial-stage screenshots, stop this task as `BLOCKED`; do not fabricate a final dashboard.

- [ ] **Step 2: 创建不可反识别的展示 Vault**

Use `example-vault/微信增长飞轮示例` as the screenshot source. Expand only with additional synthetic rows necessary to match the verified structure and aggregate count labels. Do not copy real names, text, dates, cities, organizations, groups, relationship paths or unique events.

Every visible person must retain the `(虚构)` label. Aggregate count labels may reflect verified real counts, but individual rows remain synthetic.

- [ ] **Step 3: 打开并逐页截图**

Open the presentation Vault in Obsidian and capture the six fixed views at readable Windows desktop scale. Use the local desktop screenshot capability; do not use generated-image tools for product screenshots.

Required composition:

- no desktop notifications；
- no sidebar account name；
- no absolute path；
- no real contact/avatar thumbnail；
- one clear focal page per image；
- 16:9 or native app-window aspect, PNG。

- [ ] **Step 4: 视觉与隐私 QA**

Inspect every PNG at original detail. Reject and recapture any image containing identifiers, blurred-but-readable text, cropped warnings, broken links or unreadable font sizes.

Update `screenshots/README.md` with a table: filename, source page, synthetic/aggregate status, reviewer date.

- [ ] **Step 5: 嵌入截图并更新结果措辞**

Insert all six images into Chapters 0 and 10 using relative Markdown paths. Update the results section from the latest verified ledger. If paid validation is zero, write exactly `尚未验证收入`; do not replace it with optimistic language.

- [ ] **Step 6: 验证截图存在和文本不泄漏**

Run:

```powershell
Get-ChildItem -LiteralPath wechat-growth-flywheel-tutorial/screenshots -Filter '*.png' | Select-Object Name,Length
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Privacy.ps1
```

Expected: exactly six PNG files with non-zero size; privacy scan passes for public text. Visual privacy review is recorded in `screenshots/README.md`.

- [ ] **Step 7: 提交截图和最终结果更新**

```powershell
git add -- wechat-growth-flywheel-tutorial/screenshots wechat-growth-flywheel-tutorial/微信增长飞轮保姆级教程.md wechat-growth-flywheel-tutorial/example-vault
git commit -m "docs: add anonymized flywheel result screenshots"
```

---

### Task 11: 在干净 Windows 环境复跑教程

**Files:**
- Create: `wechat-growth-flywheel-tutorial/dry-run-log.md`
- Modify: any user-facing tutorial file proven inaccurate by the dry run.

**Interfaces:**
- Consumes: complete package from Tasks 1–10.
- Produces: evidence that no hidden author context is required.

- [ ] **Step 1: 准备干净环境**

Preferred environment: Windows Sandbox or a disposable Windows 11 VM with no preconfigured Codex MCP, no Obsidian user PATH and no copied Vault.

Fallback: a new local Windows user profile. Do not remove or alter the existing author's application data.

- [ ] **Step 2: 创建复跑日志头部**

Create `dry-run-log.md` with:

```markdown
# 干净环境复跑日志

- 日期：
- Windows 版本：
- 环境类型：Windows Sandbox / VM / 新用户配置
- CipherTalk 版本：v2026.7.16
- Obsidian 版本：1.12.7
- Codex 版本：
- Weixin 版本：
- 是否使用作者原有配置：否
```

These are run-record fields, not publishing placeholders: fill every field during the same task before commit.

- [ ] **Step 3: 严格按教程执行安装**

Follow the main tutorial without using undocumented commands. For every chapter record:

- start and end time；
- commands copied；
- expected result matched yes/no；
- missing dependency；
- restart required；
- correction made to tutorial。

Use an authorized test account or synthetic/no-data mode where real Weixin data access is unavailable. Never copy the author's WeChat database into the clean environment.

- [ ] **Step 4: 运行 10 人模式的提示词测试**

If authorized real data is available, stop after one candidate batch and verify all confirmation gates. If not, point Codex at the synthetic example inputs and verify phase transitions, output structure and `user_approved: false`.

The test must demonstrate:

- failed tools do not become zero results；
- evidence calibration happens before scoring；
- identity ambiguity stops private-context reads；
- no message is sent；
- Vault remains readable without Codex。

- [ ] **Step 5: 修正文档并复跑失败步骤**

For each mismatch, edit the owning document, rerun only the failed step, then record the corrected output in `dry-run-log.md`. Do not mark the task complete with unresolved installation errors.

- [ ] **Step 6: 运行完整自动检查**

Run:

```powershell
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Package.ps1 -Phase final
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Vault.ps1 -Mode starter
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Vault.ps1 -Mode example
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Prompt.ps1
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Privacy.ps1
```

Expected: all five scripts report `*_OK` and exit 0.

- [ ] **Step 7: 提交复跑证据和修正**

```powershell
git add -- wechat-growth-flywheel-tutorial
git commit -m "test: verify tutorial in a clean Windows environment"
```

Before committing, inspect `git status --short` and ensure only tutorial-package changes are staged.

---

### Task 12: 最终隐私审计、打包和发布检查

**Files:**
- Modify: `wechat-growth-flywheel-tutorial/README.md`
- Create temporarily, do not commit: `wechat-growth-flywheel-tutorial/dist/wechat-growth-flywheel-tutorial.zip`
- Create temporarily, do not commit: `wechat-growth-flywheel-tutorial/dist/wechat-growth-flywheel-tutorial.sha256`

**Interfaces:**
- Consumes: all previous tasks.
- Produces: publish-ready tutorial directory, reproducible ZIP and final verification evidence.

- [ ] **Step 1: 自检 README 和所有导航**

README must link to every public deliverable and state the fixed tested versions, upstream license, Windows-only scope, no-auto-outreach rule and current income-validation status.

- [ ] **Step 2: 执行占位符和敏感信息扫描**

Run:

```powershell
rg -n "[T]BD|[T]ODO|[F]IXME|待[补]|以后再[写]" wechat-growth-flywheel-tutorial
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Privacy.ps1
```

Expected: placeholder search has no output; privacy script reports `PRIVACY_OK`.

User-editable prompt variables such as `<READER_VAULT_PATH>` are allowed only in tutorial commands and must be documented immediately above their first use.

- [ ] **Step 3: 执行最终包、Vault 和提示词检查**

Run all five scripts from Task 11 and `git diff --check`.

Expected: all exit 0; `git diff --check` prints nothing.

- [ ] **Step 4: 构建发布 ZIP**

Run:

```powershell
$source = Resolve-Path 'wechat-growth-flywheel-tutorial'
$zip = Join-Path $source 'dist\wechat-growth-flywheel-tutorial.zip'
$hash = Join-Path $source 'dist\wechat-growth-flywheel-tutorial.sha256'
if (Test-Path -LiteralPath $zip) { Remove-Item -LiteralPath $zip }
$items = Get-ChildItem -LiteralPath $source | Where-Object Name -ne 'dist' | Select-Object -ExpandProperty FullName
Compress-Archive -LiteralPath $items -DestinationPath $zip -CompressionLevel Optimal
(Get-FileHash -Algorithm SHA256 -LiteralPath $zip).Hash | Set-Content -Encoding ASCII -LiteralPath $hash
Get-Item -LiteralPath $zip, $hash | Select-Object Name,Length
```

Expected: ZIP and SHA-256 file both exist and have non-zero size. Do not add them to Git; they are local release artifacts.

- [ ] **Step 5: 检查 ZIP 内容不包含禁止项**

Expand the ZIP into a temporary directory, run `Test-Privacy.ps1` against the expanded copy or an equivalent scan, and verify no `.git`, original WeChat data, local config, raw XML, database, log or author path is included.

- [ ] **Step 6: 创建最终提交**

```powershell
git add -- wechat-growth-flywheel-tutorial/README.md wechat-growth-flywheel-tutorial/微信增长飞轮保姆级教程.md wechat-growth-flywheel-tutorial/Codex一键建库总提示词.md wechat-growth-flywheel-tutorial/安装与验收清单.md wechat-growth-flywheel-tutorial/常见故障与降级方案.md wechat-growth-flywheel-tutorial/starter-vault wechat-growth-flywheel-tutorial/example-vault wechat-growth-flywheel-tutorial/screenshots wechat-growth-flywheel-tutorial/scripts wechat-growth-flywheel-tutorial/tested-environment.json wechat-growth-flywheel-tutorial/source-provenance.md wechat-growth-flywheel-tutorial/NOTICE.md wechat-growth-flywheel-tutorial/package-manifest.json wechat-growth-flywheel-tutorial/vault-manifest.json wechat-growth-flywheel-tutorial/dry-run-log.md
git commit -m "docs: finalize Windows WeChat growth flywheel tutorial"
```

- [ ] **Step 7: 最终完成证明**

Run:

```powershell
git status --short
git log --oneline --decorate -12
```

Expected: tutorial files are clean; unrelated pre-existing untracked files may remain and must not be staged. The log shows one focused commit per task.

---

## Plan Self-Review Checklist

- Spec coverage: tutorial purpose, Windows scope, CipherTalk install, Obsidian CLI, MCP, starter Vault, master prompt, synthetic example, screenshots, troubleshooting, privacy, clean-environment run and final packaging each map to a task.
- Provenance: CipherTalk repository, tag, commit and CC BY-NC-SA 4.0 restrictions are explicit; binaries are not redistributed.
- Data flow: every user-facing file must distinguish CipherTalk data access from Codex analysis.
- Privacy: public package excludes real identities, messages, IDs, paths, secrets and raw data; screenshots use a synthetic presentation Vault.
- Evidence quality: collection, calibration, scoring, semantic review and ID locking remain separate.
- Approval gates: all opportunities default to `user_approved: false`; external actions require explicit approval.
- Honest outcomes: source-thread Tasks 5–9 are checked before final claims; zero paid validation is written as `尚未验证收入`.
- Testability: package, privacy, Vault and prompt each have executable PowerShell checks; final work is repeated in a clean Windows environment.
- Scope: no cross-platform guide, bulk outreach, full address-book import, personality inference or income guarantee is added.
