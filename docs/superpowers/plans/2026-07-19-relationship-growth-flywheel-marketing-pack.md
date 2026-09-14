> 历史设计记录：名称与来源已于 2026-09-14 迁移到 WeFlow。下文旧接入草案不作为当前安装或实测依据；当前流程、HTTP API 和验证状态以 `wechat-growth-flywheel-tutorial/安装与验收清单.md`、`source-provenance.md`、`tested-environment.json` 为准。WeFlow 5.0.0 是源码版本，不是已核实的 release tag。

# Relationship Growth Flywheel Marketing Pack Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Rebrand the repository as Relationship Growth Flywheel, add an optional five-skill Marketing Skills enhancement pack, prove that the core WeChat tutorial still works without it, then complete a real clean-Windows dry run and publishable ZIP audit.

**Architecture:** Keep the existing `wechat-growth-flywheel-tutorial/` package, core 00–09 Vaults, 12-phase master prompt, and six screenshots stable. Add a self-contained extension under `extensions/marketing-skills-growth-pack/` with its own manifest, validator, overlay, synthetic fixture, prompts, and install verifier; expose it through root/package navigation and an unnumbered optional tutorial chapter. Only a private or disposable test Vault receives upstream Skill files.

**Tech Stack:** UTF-8 Markdown, Obsidian-flavored Markdown, JSON manifests, Windows PowerShell 5.1-compatible validation scripts, Node.js/npm/npx for the optional Agent Skills CLI install, Git, ZIP/SHA-256 release artifacts.

## Global Constraints

- Public project name: `关系增长飞轮 / Relationship Growth Flywheel`; repository name: `relationship-growth-flywheel`; first edition: `关系增长飞轮：微信实战版`.
- Project license: MIT, with `Copyright (c) 2026 Relationship Growth Flywheel contributors`; third-party components keep their own licenses.
- The first tested edition remains Windows 10/11 x64 only; do not add macOS, Linux, or mobile installation branches.
- Preserve the tested core baseline: Windows 11 Pro 10.0.26200, Codex Desktop 26.707.9981.0, Weixin 4.1.11.54, WeFlow 5.0.0 at `692fbe817e8604d07c103bea3fa21dd77ba97eee`, and Obsidian 1.12.7.
- Marketing Skills is fixed to `coreyhaines31/marketingskills` v2.8.12 at commit `67264763cb107d61749f418d081c56e5bcbc0209`, MIT.
- Agent Skills CLI is fixed to `vercel-labs/skills` version 1.5.19, MIT; install project-local for agent `codex` with `--copy`, `--yes`, and `DISABLE_TELEMETRY=1`.
- Install exactly `product-marketing`, `customer-research`, `content-strategy`, `marketing-loops`, and `copywriting`; do not install all upstream skills.
- The public repository and release ZIP must not contain `.agents/skills/**` or any redistributed third-party `SKILL.md`.
- Keep `Codex一键建库总提示词.md`, the core starter/example Vault paths, the 00–09 core directory structure, and the six existing screenshots unchanged except for navigation copy that does not alter their behavior.
- The enhancement pack is optional. All core tests must pass when the overlay and five Skills are absent from a reader's private Vault.
- Core evidence confidence remains governed by `09_数据源与规则/证据与置信度规则.md`; the enhancement pack's three-source marketing aggregation rule is downstream-only and must not overwrite core person/demand confidence.
- Public text and scripts use UTF-8 and must not contain an author username, author absolute path, real contact, real group, WeChat ID, conversation ID, raw quote, secret, raw database, raw XML, or local configuration.
- Codex is not described as directly reading WeChat. The core data chain remains WeFlow local read-only bridge → MCP → Codex → Obsidian.
- All send, publish, spend, contact, introduce, quote, and match actions stop at an explicit human gate. Enhancement outputs always default to `user_approved: false` and `external_action: none`.
- Tool failure and missing samples stay `未知` or `null`; they never become zero. `identity_pending: true` excludes the record from enhancement input.
- The user's authorization for automatic execution covers local files, local validation, versioned context, and drafts only; it is not permission for any external communication, publication, ad spend, quote, introduction, or matching action.
- Do not fabricate a clean-Windows log. Task 9 may complete only with Windows Sandbox, a disposable Windows VM, or a genuinely separate local user profile that does not reuse the author's Codex/Obsidian configuration.
- Each task stages only its listed files and preserves unrelated working-tree changes.

## File Structure

```text
README.md
LICENSE
tests/
├─ Test-BrandingAndProvenance.ps1
└─ Test-MarketingPackValidator.ps1
wechat-growth-flywheel-tutorial/
├─ LICENSE
├─ README.md
├─ NOTICE.md
├─ source-provenance.md
├─ tested-environment.json
├─ dry-run-log.md
├─ package-manifest.json
├─ scripts/
│  ├─ Test-MarketingPack.ps1
│  └─ Test-MarkdownLinks.ps1
└─ extensions/
   └─ marketing-skills-growth-pack/
      ├─ README.md
      ├─ 安装与验收.md
      ├─ 关系库转营销上下文提示词.md
      ├─ 每周增长循环提示词.md
      ├─ extension-manifest.json
      ├─ vault-overlay/
      │  └─ 10_增长增强/
      │     ├─ README.md
      │     ├─ 产品营销上下文摘要.md
      │     ├─ 客户信号主题.md
      │     ├─ 内容机会池.md
      │     ├─ 增长循环.md
      │     └─ 内容草稿/README.md
      └─ example/
         └─ 完全虚构的增强结果示例/
            ├─ README.md
            ├─ 已确认脱敏聚合输入.md
            ├─ .agents/product-marketing.md
            └─ 10_增长增强/
               ├─ README.md
               ├─ 产品营销上下文摘要.md
               ├─ 客户信号主题.md
               ├─ 内容机会池.md
               ├─ 增长循环.md
               └─ 内容草稿/C001-三周内容节奏草稿.md
```

---

### Task 1: Add open-source branding, MIT licensing, and provenance

**Files:**
- Create: `README.md`
- Create: `LICENSE`
- Create: `wechat-growth-flywheel-tutorial/LICENSE`
- Create: `tests/Test-BrandingAndProvenance.ps1`
- Modify: `wechat-growth-flywheel-tutorial/README.md`
- Modify: `wechat-growth-flywheel-tutorial/NOTICE.md`
- Modify: `wechat-growth-flywheel-tutorial/source-provenance.md`
- Modify: `wechat-growth-flywheel-tutorial/package-manifest.json`

**Interfaces:**
- Consumes: the approved design and the existing core tutorial package.
- Produces: stable public names, identical root/package MIT licenses, and exact third-party metadata that later extension documents link to.

- [ ] **Step 1: Write the failing branding and provenance test**

Create `tests/Test-BrandingAndProvenance.ps1` with this behavior:

```powershell
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$package = Join-Path $root 'wechat-growth-flywheel-tutorial'
$issues = @()

function Require-FileText {
  param([string]$Path, [string[]]$Phrases)
  if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
    $script:issues += "Missing file: $Path"
    return
  }
  $text = Get-Content -Raw -Encoding UTF8 -LiteralPath $Path
  foreach ($phrase in $Phrases) {
    if ($text.IndexOf($phrase, [System.StringComparison]::Ordinal) -lt 0) {
      $script:issues += "Missing phrase '$phrase' in $Path"
    }
  }
}

$rootReadme = Join-Path $root 'README.md'
$packageReadme = Join-Path $package 'README.md'
$rootLicense = Join-Path $root 'LICENSE'
$packageLicense = Join-Path $package 'LICENSE'
$notice = Join-Path $package 'NOTICE.md'
$provenance = Join-Path $package 'source-provenance.md'

Require-FileText $rootReadme @(
  '关系增长飞轮',
  'Relationship Growth Flywheel',
  '关系增长飞轮：微信实战版',
  '不自动外联'
)
Require-FileText $packageReadme @('关系增长飞轮：微信实战版')
Require-FileText $rootLicense @('MIT License', 'Relationship Growth Flywheel contributors')
Require-FileText $packageLicense @('MIT License', 'Relationship Growth Flywheel contributors')
Require-FileText $notice @('coreyhaines31/marketingskills', 'vercel-labs/skills')
Require-FileText $provenance @(
  '67264763cb107d61749f418d081c56e5bcbc0209',
  'v2.8.12',
  '1.5.19',
  'MIT'
)

if ((Test-Path $rootLicense) -and (Test-Path $packageLicense)) {
  $rootHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $rootLicense).Hash
  $packageHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $packageLicense).Hash
  if ($rootHash -ne $packageHash) {
    $issues += 'Root and package LICENSE files differ'
  }
}

if ($issues.Count -gt 0) {
  $issues | ForEach-Object { Write-Error $_ }
  exit 1
}

Write-Output 'BRANDING_OK rules=6 licenses=identical'
```

- [ ] **Step 2: Run the test and verify it fails for missing branding files**

Run:

```powershell
powershell -ExecutionPolicy Bypass -File tests/Test-BrandingAndProvenance.ps1
```

Expected: exit 1 with missing root `README.md` and `LICENSE` errors.

- [ ] **Step 3: Add the two identical MIT license files**

Use this exact text for both `LICENSE` files:

```text
MIT License

Copyright (c) 2026 Relationship Growth Flywheel contributors

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

- [ ] **Step 4: Create the root brand README**

Create `README.md` with these exact sections and links:

```markdown
# 关系增长飞轮 / Relationship Growth Flywheel

用 Codex、WeFlow 和 Obsidian，把本人有权处理的聊天信号变成可验证、可行动、可复盘的私人关系资产库。

当前唯一实测版本是 [关系增长飞轮：微信实战版](wechat-growth-flywheel-tutorial/README.md)，支持 Windows 10/11 x64。

## 从这里开始

1. 阅读[微信实战版主教程](wechat-growth-flywheel-tutorial/微信增长飞轮保姆级教程.md)。
2. 复制[核心 Starter Vault](wechat-growth-flywheel-tutorial/starter-vault/微信增长飞轮/README.md)。
3. 使用[核心一键建库提示词](wechat-growth-flywheel-tutorial/Codex一键建库总提示词.md)。
4. 核心建库完成后，可选择安装 Marketing Skills 增长增强包。

## 安全边界

- 不自动外联、发布、投放、报价、介绍、撮合或花费预算。
- 不公开真实联系人、群名、微信 ID、聊天原句或本地路径。
- 所有外部动作都需要针对该动作的明确人工批准。
- 不承诺收入；草稿、机会和匹配不等于成交或付费验证。

## 第三方与许可

本项目自身采用 [MIT License](LICENSE)。WeFlow、Marketing Skills、Agent Skills CLI、Obsidian、Codex、Windows 和微信继续适用各自许可与条款，详见[来源与实测版本](wechat-growth-flywheel-tutorial/source-provenance.md)和[第三方说明](wechat-growth-flywheel-tutorial/NOTICE.md)。
```

- [ ] **Step 5: Update package branding and provenance**

Make these exact changes:

- Change the package README H1 to `# 关系增长飞轮：微信实战版` and keep “微信增长飞轮保姆级教程包” in the opening paragraph as a compatibility/search phrase.
- Add `LICENSE` to the `final` array in `package-manifest.json`; keep the historical `skeleton` array and its nine-file output unchanged.
- Append separate `## Marketing Skills` and `## Agent Skills CLI` sections to `source-provenance.md` with the fixed repositories, versions, commit, MIT license, selected-five rule, project-local install, `codex`, `--copy`, and telemetry opt-out.
- Append equivalent third-party notices to `NOTICE.md`; state that this repository does not redistribute either upstream project's source files.

- [ ] **Step 6: Run focused and baseline checks**

Run:

```powershell
powershell -ExecutionPolicy Bypass -File tests/Test-BrandingAndProvenance.ps1
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Package.ps1 -Phase skeleton
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Privacy.ps1
git diff --check
```

Expected:

```text
BRANDING_OK rules=6 licenses=identical
PACKAGE_OK phase=skeleton files=9
PRIVACY_OK ...
```

- [ ] **Step 7: Commit the branding and provenance task**

```powershell
git add -- README.md LICENSE tests/Test-BrandingAndProvenance.ps1 wechat-growth-flywheel-tutorial/LICENSE wechat-growth-flywheel-tutorial/README.md wechat-growth-flywheel-tutorial/NOTICE.md wechat-growth-flywheel-tutorial/source-provenance.md wechat-growth-flywheel-tutorial/package-manifest.json
git commit -m "docs: brand relationship growth flywheel release"
```

---

### Task 2: Harden core privacy and Vault boundaries before adding the extension

**Files:**
- Modify: `wechat-growth-flywheel-tutorial/scripts/Test-Privacy.ps1`
- Modify: `wechat-growth-flywheel-tutorial/scripts/Test-Vault.ps1`
- Modify: `tests/Test-Task2Validators.ps1`

**Interfaces:**
- Consumes: the unchanged 31-file starter Vault, 12-file example Vault, and existing Privacy validator contract.
- Produces: core validators that reject enhancement vendoring and PII while keeping the historical success tokens and core counts unchanged.

- [ ] **Step 1: Add negative fixtures before changing validators**

Extend `tests/Test-Task2Validators.ps1` with rejection cases for:

```text
private.pem
private.key
identity.p12
identity.pfx
13800138000
reader@example.invalid
contact_id: "contact-fixture"
session_id: "session-fixture"
raw_quote: "fixture quote"
.agents/skills/product-marketing/SKILL.md
```

Add Vault-copy cases that place an extra Markdown file, `.obsidian/workspace.json`, or top-level `10_增长增强/README.md` into starter/example and expect `Test-Vault.ps1` to reject the exact relative path.

- [ ] **Step 2: Run the negative suite and verify the new cases fail**

```powershell
powershell -ExecutionPolicy Bypass -File tests/Test-Task2Validators.ps1
```

Expected: the existing 19 cases pass, while every new fixture is reported as an unexpected acceptance.

- [ ] **Step 3: Extend `Test-Privacy.ps1` without weakening current rules**

Add forbidden extensions `.pem`, `.key`, `.p12`, and `.pfx`. Add narrowly scoped regex rules for Chinese mobile numbers, email addresses, non-empty identity fields (`wechat_id`, `微信号`, `group_name`, `群名`, `contact_id`, `session_id`, `conversation_id`), and assigned raw/verbatim quote fields. Allow empty strings, `null`, `unknown`, and documented variable placeholders.

Reject any directory path segment `.agents/skills`, including inside ZIP archives, while allowing the synthetic example's `.agents/product-marketing.md`. Keep the script ASCII-only by storing Chinese field names as escaped Unicode code points or by reading them from a UTF-8 data block proven compatible in the root test.

- [ ] **Step 4: Make `Test-Vault.ps1` enforce an exact safe file set**

For both modes:

- require a non-empty manifest array;
- reject rooted paths, `..`, duplicates, directories, and paths outside the Vault;
- compare the actual recursive file set to the manifest exactly;
- reject `.obsidian`, `10_增长增强`, raw-data extensions, logs, and unexpected Markdown;
- preserve the person-template semantic check and synthetic opportunity `user_approved: false` check;
- preserve outputs `VAULT_OK mode=starter files=31` and `VAULT_OK mode=example files=12`.

- [ ] **Step 5: Run the hardened core suite**

```powershell
powershell -ExecutionPolicy Bypass -File tests/Test-Task2Validators.ps1
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Vault.ps1 -Mode starter
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Vault.ps1 -Mode example
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Privacy.ps1
git diff --check
```

Expected: all new negative cases pass, core counts remain 31/12, and Privacy returns `PRIVACY_OK`.

- [ ] **Step 6: Commit the core boundary hardening**

```powershell
git add -- tests/Test-Task2Validators.ps1 wechat-growth-flywheel-tutorial/scripts/Test-Privacy.ps1 wechat-growth-flywheel-tutorial/scripts/Test-Vault.ps1
git commit -m "test: harden core privacy and vault boundaries"
```

---

### Task 3: Build the extension contract, installer guide, and validator

**Files:**
- Create: `wechat-growth-flywheel-tutorial/extensions/marketing-skills-growth-pack/README.md`
- Create: `wechat-growth-flywheel-tutorial/extensions/marketing-skills-growth-pack/安装与验收.md`
- Create: `wechat-growth-flywheel-tutorial/extensions/marketing-skills-growth-pack/extension-manifest.json`
- Create: `wechat-growth-flywheel-tutorial/scripts/Test-MarketingPack.ps1`
- Create: `tests/Test-MarketingPackValidator.ps1`
- Modify: `wechat-growth-flywheel-tutorial/scripts/Test-Package.ps1`
- Modify: `wechat-growth-flywheel-tutorial/package-manifest.json`

**Interfaces:**
- Consumes: Task 1 brand/provenance constants.
- Produces: `extension-manifest.json` as the single list of selected Skills and extension files; `Test-MarketingPack.ps1` is extended by Tasks 4–6 without changing its output contract.

- [ ] **Step 1: Create mutation tests that initially fail because the validator is missing**

Create `tests/Test-MarketingPackValidator.ps1` using the same temporary-copy and subprocess pattern as `tests/Test-Task2Validators.ps1`. It must run five cases:

```text
1. baseline accepts the current extension and prints MARKETING_PACK_OK
2. required_skills containing cold-email is rejected with "Unexpected required skill"
3. removing --copy from 安装与验收.md is rejected with "Install guide missing: --copy"
4. adding extensions/.../.agents/skills/fake/SKILL.md is rejected with "Redistributed third-party skill"
5. a marketing manifest path using .. is rejected by both Package and Marketing validators
```

The helper must invoke Windows PowerShell with `-NoProfile -ExecutionPolicy Bypass -File` and remove its temporary directory in `finally`.

- [ ] **Step 2: Run the mutation test and verify the missing validator failure**

Run:

```powershell
powershell -ExecutionPolicy Bypass -File tests/Test-MarketingPackValidator.ps1
```

Expected: exit 1 because `scripts/Test-MarketingPack.ps1` does not exist.

- [ ] **Step 3: Create the extension manifest**

Create `extension-manifest.json` with exact keys:

```json
{
  "schema_version": 1,
  "source": {
    "repository": "https://github.com/coreyhaines31/marketingskills",
    "version": "v2.8.12",
    "commit": "67264763cb107d61749f418d081c56e5bcbc0209",
    "license": "MIT"
  },
  "installer": {
    "repository": "https://github.com/vercel-labs/skills",
    "version": "1.5.19",
    "license": "MIT",
    "agent": "codex",
    "scope": "project",
    "mode": "copy",
    "telemetry_disabled": true
  },
  "required_skills": [
    "product-marketing",
    "customer-research",
    "content-strategy",
    "marketing-loops",
    "copywriting"
  ],
  "forbidden_skills": [
    "cold-email",
    "prospecting",
    "ads",
    "ad-creative",
    "social",
    "emails",
    "public-relations",
    "directory-submissions"
  ],
  "files": {
    "docs": [
      "README.md",
      "安装与验收.md"
    ],
    "overlay": [],
    "example": []
  }
}
```

- [ ] **Step 4: Write the extension README and install guide**

The extension README must contain these headings and exact rules:

```markdown
# Marketing Skills 增长增强包

> 可选模块：核心关系库完成最终验收后再使用；跳过本模块不影响核心教程。

## 五个固定 Skill
## 安装与运行是两个不同阶段
## `.agents/product-marketing.md` 是唯一权威上下文
## 默认隐私模式 `privacy_first`
## 默认不安装的外联与投放 Skill
## 文件导航
## 快速开始
## 停止与人工批准门
```

The install guide must include the exact one-line-equivalent PowerShell command:

```powershell
$env:DISABLE_TELEMETRY = '1'
npx skills@1.5.19 add https://github.com/coreyhaines31/marketingskills/tree/67264763cb107d61749f418d081c56e5bcbc0209 --agent codex --copy --yes --skill product-marketing --skill customer-research --skill content-strategy --skill marketing-loops --skill copywriting
Remove-Item Env:DISABLE_TELEMETRY
```

Also include:

- `node --version`, `npm --version`, and `npx --version` preflight;
- project-scope expected path `.agents/skills/`;
- a five-directory acceptance table;
- a fixed-commit ZIP fallback that copies only the five named folders;
- rollback that removes only those five project-local directories after the user confirms the target path;
- explicit `user_approved: false`, `external_action: none`, no-send/no-publish/no-spend acceptance.

- [ ] **Step 5: Implement `Test-MarketingPack.ps1` for the Task 3 contract**

The script must:

1. load `extension-manifest.json` as UTF-8 JSON;
2. hard-code and compare schema/source/installer constants so coordinated manifest/doc edits cannot weaken them;
3. compare `required_skills` to the exact five-name unordered set and reject extras, missing names, or duplicates;
4. reject any overlap with `forbidden_skills`;
5. verify every current `files.docs`, `files.overlay`, and `files.example` relative path is safe, unique, inside the extension root, and a leaf file; the actual extension leaf-file set must equal their union plus `extension-manifest.json`;
6. verify the install guide contains CLI version 1.5.19, fixed commit, `--agent codex`, `--copy`, `--yes`, telemetry opt-out, and exactly the five repeated `--skill` flags, with no `-g`, `--global`, or `main` source;
7. recursively reject any `SKILL.md` and any path segment `.agents/skills` inside the public package;
8. require source constants to match `source-provenance.md`, `NOTICE.md`, the extension README, and install guide;
9. confirm the core master prompt does not contain the enhancement phase sequence and core starter/example Vaults do not contain `10_增长增强`;
10. calculate `$fileCount` from the three manifest file arrays and print `MARKETING_PACK_OK mode=repository files=$fileCount skills=5` on success.

Use ASCII-only PowerShell source, aggregate all issues before exiting 1, and never embed an author absolute path.

- [ ] **Step 6: Add an independently testable marketing package phase**

Extend `Test-Package.ps1` `ValidateSet` to `skeleton`, `marketing`, and `final`. Require `final` to be a superset of both `skeleton` and `marketing`, while preserving all existing error messages and `PACKAGE_OK phase=skeleton files=9`.

Add a `marketing` array to `package-manifest.json` containing the package license, provenance/notice, extension manifest, the two Task 3 documents, and `scripts/Test-MarketingPack.ps1`. Add the same extension entries to `final`, restore `screenshots/README.md` and `dist/README.md` to `final`, and leave the real `dry-run-log.md` final gate untouched.

- [ ] **Step 7: Run validator tests and existing baselines**

```powershell
powershell -ExecutionPolicy Bypass -File tests/Test-MarketingPackValidator.ps1
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Package.ps1 -Phase marketing
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-MarketingPack.ps1 -Mode repository
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Vault.ps1 -Mode starter
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Vault.ps1 -Mode example
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Privacy.ps1
git diff --check
```

Expected: mutation suite passes, marketing package phase passes, marketing validator reports `mode=repository` and `skills=5`, and both core Vault tests remain unchanged.

- [ ] **Step 8: Commit the extension contract task**

```powershell
git add -- tests/Test-MarketingPackValidator.ps1 wechat-growth-flywheel-tutorial/extensions/marketing-skills-growth-pack/README.md wechat-growth-flywheel-tutorial/extensions/marketing-skills-growth-pack/安装与验收.md wechat-growth-flywheel-tutorial/extensions/marketing-skills-growth-pack/extension-manifest.json wechat-growth-flywheel-tutorial/scripts/Test-MarketingPack.ps1 wechat-growth-flywheel-tutorial/scripts/Test-Package.ps1 wechat-growth-flywheel-tutorial/package-manifest.json
git commit -m "feat: add optional marketing skills extension contract"
```

---

### Task 4: Add the optional Obsidian overlay templates

**Files:**
- Create: `wechat-growth-flywheel-tutorial/extensions/marketing-skills-growth-pack/vault-overlay/10_增长增强/README.md`
- Create: `wechat-growth-flywheel-tutorial/extensions/marketing-skills-growth-pack/vault-overlay/10_增长增强/产品营销上下文摘要.md`
- Create: `wechat-growth-flywheel-tutorial/extensions/marketing-skills-growth-pack/vault-overlay/10_增长增强/客户信号主题.md`
- Create: `wechat-growth-flywheel-tutorial/extensions/marketing-skills-growth-pack/vault-overlay/10_增长增强/内容机会池.md`
- Create: `wechat-growth-flywheel-tutorial/extensions/marketing-skills-growth-pack/vault-overlay/10_增长增强/增长循环.md`
- Create: `wechat-growth-flywheel-tutorial/extensions/marketing-skills-growth-pack/vault-overlay/10_增长增强/内容草稿/README.md`
- Modify: `wechat-growth-flywheel-tutorial/extensions/marketing-skills-growth-pack/extension-manifest.json`
- Modify: `wechat-growth-flywheel-tutorial/scripts/Test-MarketingPack.ps1`
- Modify: `tests/Test-MarketingPackValidator.ps1`
- Modify: `wechat-growth-flywheel-tutorial/package-manifest.json`

**Interfaces:**
- Consumes: Task 3 manifest and validator.
- Produces: a copy-only `10_增长增强` overlay that never modifies or becomes required by the core 00–09 Vault.

- [ ] **Step 1: Extend mutation tests for overlay safety**

Add cases that reject:

```text
- missing overlay file
- user_approved: true in any overlay template
- external_action other than none
- an overlay `.agents/product-marketing.md` template
- a core starter Vault link to 10_增长增强 before the overlay is copied
```

- [ ] **Step 2: Run the new tests and verify they fail before overlay files exist**

Expected: exit 1 with missing overlay file errors.

- [ ] **Step 3: Create the overlay navigation and templates**

Use `tags: [关系增长飞轮/增长增强]` and these minimum frontmatter contracts:

`产品营销上下文摘要.md`:

```yaml
---
context_version: v1
synced_at:
source_scope:
evidence_refs: []
user_approved: false
external_action: none
---
```

`客户信号主题.md` and `内容机会池.md`:

```yaml
---
source_scope:
source_count:
evidence_refs: []
confidence: low
confidence_scheme: marketing-v1
identity_pending: false
user_approved: false
external_action: none
---
```

`增长循环.md` adds:

```yaml
state: draft
last_run:
dedupe_key:
```

The overlay README must state that `.agents/product-marketing.md` is authoritative, the visible summary is a mirror, `confidence_scheme: marketing-v1` is a downstream aggregation rule that does not overwrite core confidence, and the entire overlay can be skipped or removed without breaking the core Vault.

The content pages must include actual empty tables for themes/opportunities, while `增长循环.md` must include headings `输入范围`, `循环步骤`, `自检`, `停止条件`, `人工检查点`, and `Changelog`. `内容草稿/README.md` must define `C001-主题短名.md` naming and the required fact/hypothesis distinction.

- [ ] **Step 4: Add exact overlay paths to both manifests**

Populate the extension `files.overlay` array with the six paths relative to the extension root and add the same six package-relative files to `package-manifest.json` `marketing` and `final`.

- [ ] **Step 5: Extend `Test-MarketingPack.ps1` for overlay semantics**

For every overlay content page, require the appropriate fields including `confidence_scheme: marketing-v1` where confidence is present. Reject `user_approved: true`, any non-`none` external action, `.agents/skills`, and an overlay-owned `.agents/product-marketing.md`. Confirm no core starter/example file contains `10_增长增强` and no enhancement output rewrites a core person/demand confidence field.

- [ ] **Step 6: Run overlay, core Vault, privacy, and link checks**

```powershell
powershell -ExecutionPolicy Bypass -File tests/Test-MarketingPackValidator.ps1
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-MarketingPack.ps1
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Vault.ps1 -Mode starter
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Vault.ps1 -Mode example
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Privacy.ps1
git diff --check
```

- [ ] **Step 7: Commit the overlay task**

```powershell
git add -- tests/Test-MarketingPackValidator.ps1 wechat-growth-flywheel-tutorial/extensions/marketing-skills-growth-pack/vault-overlay wechat-growth-flywheel-tutorial/extensions/marketing-skills-growth-pack/extension-manifest.json wechat-growth-flywheel-tutorial/scripts/Test-MarketingPack.ps1 wechat-growth-flywheel-tutorial/package-manifest.json
git commit -m "feat: add optional marketing growth vault overlay"
```

---

### Task 5: Add a complete synthetic enhancement fixture

**Files:**
- Create: `wechat-growth-flywheel-tutorial/extensions/marketing-skills-growth-pack/example/完全虚构的增强结果示例/README.md`
- Create: `wechat-growth-flywheel-tutorial/extensions/marketing-skills-growth-pack/example/完全虚构的增强结果示例/已确认脱敏聚合输入.md`
- Create: `wechat-growth-flywheel-tutorial/extensions/marketing-skills-growth-pack/example/完全虚构的增强结果示例/.agents/product-marketing.md`
- Create: six files under `.../10_增长增强/` matching the design file structure
- Modify: extension and package manifests
- Modify: marketing validator and mutation test

**Interfaces:**
- Consumes: Task 4 overlay schema.
- Produces: deterministic synthetic input/output used by prompt validation and the clean-Windows dry run.

- [ ] **Step 1: Add failing tests for the synthetic fixture**

Test these exact invariants:

- at least six independent synthetic signals exist, plus one explicitly low-confidence single-signal counterexample;
- no person name, WeChat ID, group, contact detail, or raw chat quote appears;
- `.agents/product-marketing.md` has `Document version: v1` and a v1 Changelog entry;
- visible summary `context_version: v1` matches the authority file;
- every theme/opportunity/loop/draft output has `confidence_scheme: marketing-v1`, `identity_pending: false`, `user_approved: false`, and `external_action: none`;
- no `source_count: 0` is used to represent unknown or failed input;
- every synthetic evidence reference resolves to an ID in `已确认脱敏聚合输入.md`;
- the draft says `本地草稿、未审核、未发布`.

- [ ] **Step 2: Create the fixed synthetic input**

`已确认脱敏聚合输入.md` must use synthetic IDs `S001`–`S007`, no people, and contain six recurring signals around “small teams cannot turn scattered customer conversations into a repeatable content rhythm” plus one separate low-confidence signal. Each signal includes a synthetic evidence reference, date-free summary, and confirmation state.

- [ ] **Step 3: Create the authority context and visible outputs**

The synthetic `.agents/product-marketing.md` must describe a fictional local-first research workflow, not the real project or a real company. Its Changelog starts with:

```markdown
## Changelog
- v1 (2026-07-19) — Initial context created from seven fully synthetic, de-identified signals.
```

The content opportunity fixture must produce one three-week educational series. The weekly loop must include state, dedupe key, self-check, stop condition, and human checkpoint. The C001 draft must separate verified synthetic facts from hypotheses and remain local/unpublished.

- [ ] **Step 4: Update manifests and validator**

List every synthetic file in the extension `files.example` array and package `marketing` and `final` arrays. Extend the validator with version-match, public-field, sample-size, low-confidence counterexample, and no-redistributed-skills checks.

- [ ] **Step 5: Run tests**

```powershell
powershell -ExecutionPolicy Bypass -File tests/Test-MarketingPackValidator.ps1
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-MarketingPack.ps1
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Privacy.ps1
git diff --check
```

Expected: `MARKETING_PACK_OK` with the expanded file count and `skills=5`.

- [ ] **Step 6: Commit the synthetic example task**

```powershell
git add -- tests/Test-MarketingPackValidator.ps1 wechat-growth-flywheel-tutorial/extensions/marketing-skills-growth-pack/example wechat-growth-flywheel-tutorial/extensions/marketing-skills-growth-pack/extension-manifest.json wechat-growth-flywheel-tutorial/scripts/Test-MarketingPack.ps1 wechat-growth-flywheel-tutorial/package-manifest.json
git commit -m "docs: add synthetic marketing growth example"
```

---

### Task 6: Add the two guarded Marketing Skills prompts

**Files:**
- Create: `wechat-growth-flywheel-tutorial/extensions/marketing-skills-growth-pack/关系库转营销上下文提示词.md`
- Create: `wechat-growth-flywheel-tutorial/extensions/marketing-skills-growth-pack/每周增长循环提示词.md`
- Modify: `wechat-growth-flywheel-tutorial/extensions/marketing-skills-growth-pack/extension-manifest.json`
- Modify: `wechat-growth-flywheel-tutorial/package-manifest.json`
- Modify: `wechat-growth-flywheel-tutorial/scripts/Test-MarketingPack.ps1`
- Modify: `wechat-growth-flywheel-tutorial/scripts/Test-Prompt.ps1`
- Modify: `tests/Test-MarketingPackValidator.ps1`

**Interfaces:**
- Consumes: Task 4 overlay schema and Task 5 synthetic fixture.
- Produces: two copy-paste prompts; the first creates authority context and staged research/content artifacts, the second performs one manual weekly loop iteration.

- [ ] **Step 1: Add failing prompt-guardrail tests**

The context prompt must be rejected if any of these exact requirements are absent:

```text
privacy_first
.agents/product-marketing.md
唯一权威
identity_pending: true
少于 5 个独立信号
未知
user_approved: false
external_action: none
不自动发送
不发布
不投放
停止并等待本人确认
```

The weekly prompt additionally requires:

```text
state
dedupe_key
自检
停止条件
人工检查点
Changelog
```

Mutation cases change `user_approved: false` to true and remove the stop condition; both must fail. They invoke both `Test-MarketingPack.ps1 -Mode repository` and the corresponding `Test-Prompt.ps1` mode.

- [ ] **Step 2: Write the context-building prompt**

Use this exact phase order:

```text
Phase 0 — 环境与 Skill 预检
Phase 1 — 本人授权范围确认
Phase 2 — 身份、隐私与原句停止门
Phase 3 — 已确认脱敏聚合输入校验
Phase 4 — 创建或更新 .agents/product-marketing.md
Phase 5 — 同步 Obsidian 可见摘要并核对版本
Phase 6 — customer-research 主题提炼
Phase 7 — content-strategy 内容机会池
Phase 8 — copywriting 本地草稿
Phase 9 — 最终验收与停止
```

The prompt may read only user-selected confirmed aggregates. It cannot scan the whole private Vault, cannot resolve pending identities, cannot copy contact details or raw quotes in `privacy_first`, and cannot call any send/publish/spend tool. Every output writes evidence references, sample count, confidence, approval, and external action fields.

- [ ] **Step 3: Write the manual weekly-loop prompt**

The prompt runs exactly one iteration. It reads the current authority context, the visible summary version, the approved theme/opportunity files, and the last loop state; it then checks whether any action condition is met. Most valid runs may write “checked, nothing to do.” It stages only a local report or draft, updates state/idempotency markers, appends one Changelog line, and stops at the human checkpoint.

- [ ] **Step 4: Update manifests and validator**

Add the two prompt paths to `files.docs` and package `marketing` and `final`. Extend `Test-MarketingPack.ps1` with exact phase-order checks.

Extend `Test-Prompt.ps1` with `-Mode core|marketing-context|marketing-weekly|marketing-all`. No parameter remains equivalent to `core` and must still print `PROMPT_OK rules=13`. Marketing modes aggregate all missing requirements and print `PROMPT_OK mode=$Mode rules=$($required.Count)` only on success.

- [ ] **Step 5: Run prompt and package tests**

```powershell
powershell -ExecutionPolicy Bypass -File tests/Test-MarketingPackValidator.ps1
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-MarketingPack.ps1 -Mode repository
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Prompt.ps1 -Mode core
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Prompt.ps1 -Mode marketing-all
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Privacy.ps1
git diff --check
```

The existing core prompt test must still report `PROMPT_OK rules=13`.

- [ ] **Step 6: Commit the guarded prompts task**

```powershell
git add -- tests/Test-MarketingPackValidator.ps1 wechat-growth-flywheel-tutorial/extensions/marketing-skills-growth-pack/关系库转营销上下文提示词.md wechat-growth-flywheel-tutorial/extensions/marketing-skills-growth-pack/每周增长循环提示词.md wechat-growth-flywheel-tutorial/extensions/marketing-skills-growth-pack/extension-manifest.json wechat-growth-flywheel-tutorial/scripts/Test-MarketingPack.ps1 wechat-growth-flywheel-tutorial/scripts/Test-Prompt.ps1 wechat-growth-flywheel-tutorial/package-manifest.json
git commit -m "feat: add guarded marketing growth prompts"
```

---

### Task 7: Integrate the optional chapter and final navigation

**Files:**
- Modify: `README.md`
- Modify: `wechat-growth-flywheel-tutorial/README.md`
- Modify: `wechat-growth-flywheel-tutorial/微信增长飞轮保姆级教程.md`
- Modify: `wechat-growth-flywheel-tutorial/extensions/marketing-skills-growth-pack/README.md`
- Modify: `wechat-growth-flywheel-tutorial/extensions/marketing-skills-growth-pack/安装与验收.md`
- Create: `wechat-growth-flywheel-tutorial/scripts/Test-MarkdownLinks.ps1`
- Modify: `wechat-growth-flywheel-tutorial/package-manifest.json`
- Modify: `wechat-growth-flywheel-tutorial/scripts/Test-MarketingPack.ps1`
- Modify: `tests/Test-MarketingPackValidator.ps1`

**Interfaces:**
- Consumes: all extension artifacts from Tasks 3–6.
- Produces: a beginner-visible optional route without renumbering the existing core chapters or changing the core master prompt.

- [ ] **Step 1: Add failing navigation checks**

Check that:

- root README links the extension README;
- package README links all extension deliverables;
- the main tutorial has exactly one `## 可选进阶章：完成关系库后安装 Marketing Skills 增长增强包` between numbered Chapters 9 and 10;
- existing Chapter 10 and 11 headings remain unchanged;
- the optional chapter contains a safe-skip instruction;
- no core starter/example note links `10_增长增强`;
- all local Markdown links resolve.

The mutation suite must also accept the starter template's documented unresolved `[[P000]]` placeholder while rejecting an ordinary broken Markdown link and an unresolved non-template wikilink.

- [ ] **Step 2: Implement the Markdown link validator**

`Test-MarkdownLinks.ps1` must support an optional `-Path` parameter. Without it, scan the tutorial package. With `-Path README.md`, scan the root brand page. It must:

- ignore fenced and inline code;
- skip network requests for `http`, `https`, and `mailto` targets;
- URI-decode local Markdown links and images, remove fragments, and require the target file;
- resolve wikilinks inside separate scopes for core starter, core example, overlay, and enhancement example rather than building one global basename index;
- support aliases, escaped table pipes, and embeds;
- allow only the starter template's `P000` unresolved placeholder;
- output `MARKDOWN_LINKS_OK files=$fileCount links=$linkCount wikilinks=$wikilinkCount`.

Add the script to package `marketing` and `final` arrays.

- [ ] **Step 3: Update public titles and navigation**

Change the main tutorial H1 to:

```markdown
# 关系增长飞轮：微信实战版（Windows 保姆级教程）
```

Rename `### 5.4 可选 Skill 的边界` to `### 5.4 可选 WeFlow 操作指导 Skill 的边界`.

Add the unnumbered optional chapter between Chapters 9 and 10. It must cover, in order:

1. core Phase 11 must already pass;
2. readers may skip directly to Chapter 10;
3. install exactly five Skills and copy the overlay;
4. run the context prompt before any downstream Skill;
5. create customer themes and content opportunities;
6. run one manual weekly loop;
7. create one local copy draft;
8. verify `user_approved: false`, `external_action: none`, and zero send/publish/spend actions.

At Chapter 10 start, state that core aggregate results do not change whether the optional pack was run.

- [ ] **Step 4: Finish root/package/extension navigation**

The package README adds the enhancement pack after the five core quick-start steps, never inside them. Link the extension README, install guide, both prompts, overlay README, and synthetic example README. Explain that the old package directory and filenames remain for compatibility.

- [ ] **Step 5: Run all documentation checks**

```powershell
powershell -ExecutionPolicy Bypass -File tests/Test-BrandingAndProvenance.ps1
powershell -ExecutionPolicy Bypass -File tests/Test-MarketingPackValidator.ps1
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-MarketingPack.ps1 -Mode repository
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-MarkdownLinks.ps1
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-MarkdownLinks.ps1 -Path README.md
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Vault.ps1 -Mode starter
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Vault.ps1 -Mode example
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Prompt.ps1 -Mode core
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Prompt.ps1 -Mode marketing-all
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Privacy.ps1
git diff --check
```

- [ ] **Step 6: Commit the tutorial integration task**

```powershell
git add -- README.md tests/Test-MarketingPackValidator.ps1 wechat-growth-flywheel-tutorial/README.md wechat-growth-flywheel-tutorial/微信增长飞轮保姆级教程.md wechat-growth-flywheel-tutorial/extensions/marketing-skills-growth-pack wechat-growth-flywheel-tutorial/scripts/Test-MarketingPack.ps1 wechat-growth-flywheel-tutorial/scripts/Test-MarkdownLinks.ps1 wechat-growth-flywheel-tutorial/package-manifest.json
git commit -m "docs: integrate optional marketing growth chapter"
```

---

### Task 8: Verify the pinned five-skill install in a disposable Vault

**Files:**
- Modify: `wechat-growth-flywheel-tutorial/scripts/Test-MarketingPack.ps1`
- Modify: `tests/Test-MarketingPackValidator.ps1`
- Modify: `wechat-growth-flywheel-tutorial/extensions/marketing-skills-growth-pack/安装与验收.md` only if the real command differs

**Interfaces:**
- Consumes: Task 3 install command and exact selected skill set.
- Produces: `Test-MarketingPack.ps1 -Mode installed` for an already-installed private Vault plus real evidence that the documented network install works without committing third-party files.

- [ ] **Step 1: Write a failing install-validator test case**

Add focused cases that assign a resolved fixture path to `$fixtureRoot`, invoke `Test-MarketingPack.ps1 -Mode installed -InstalledVaultRoot $fixtureRoot`, and reject: four selected Skill folders, six folders, a missing `SKILL.md`, a missing authority context, and authority/mirror version mismatch.

- [ ] **Step 2: Add installed mode to `Test-MarketingPack.ps1`**

Add `-Mode repository|installed` and `-InstalledVaultRoot`. In installed mode, resolve the supplied root, read `extension-manifest.json`, then validate:

- `.agents/skills` exists under that exact Vault root;
- the installed direct child directories exactly equal the five selected names;
- every directory contains a valid UTF-8 `SKILL.md` with matching `name:` frontmatter;
- no forbidden default skill directory exists;
- `.agents/product-marketing.md` exists after the full synthetic run;
- `10_增长增强` authority mirror and downstream outputs exist;
- authority and mirror versions match;
- all downstream outputs remain false/none;
- success output is exactly `MARKETING_PACK_OK mode=installed skills=5 scope=project`.

The script is read-only and must not remove or modify installed files.

- [ ] **Step 3: Run the documented install in a disposable directory**

Use a fresh temp directory, never the repository or the author's existing Vault:

```powershell
$tempVault = Join-Path ([System.IO.Path]::GetTempPath()) ('relationship-growth-install-' + [guid]::NewGuid().ToString('N'))
$repoRoot = (Resolve-Path (git rev-parse --show-toplevel)).Path
New-Item -ItemType Directory -Path $tempVault | Out-Null
Push-Location $tempVault
$env:DISABLE_TELEMETRY = '1'
try {
  npx skills@1.5.19 add https://github.com/coreyhaines31/marketingskills/tree/67264763cb107d61749f418d081c56e5bcbc0209 --agent codex --copy --yes --skill product-marketing --skill customer-research --skill content-strategy --skill marketing-loops --skill copywriting
  $fixture = Join-Path $repoRoot 'wechat-growth-flywheel-tutorial\extensions\marketing-skills-growth-pack\example\完全虚构的增强结果示例'
  Copy-Item -LiteralPath (Join-Path $fixture '.agents\product-marketing.md') -Destination (Join-Path $tempVault '.agents\product-marketing.md') -Force
  Copy-Item -LiteralPath (Join-Path $fixture '10_增长增强') -Destination $tempVault -Recurse -Force
  powershell -ExecutionPolicy Bypass -File (Join-Path $repoRoot 'wechat-growth-flywheel-tutorial\scripts\Test-MarketingPack.ps1') -Mode installed -InstalledVaultRoot $tempVault
}
finally {
  Remove-Item Env:DISABLE_TELEMETRY -ErrorAction SilentlyContinue
  Pop-Location
  Remove-Item -LiteralPath $tempVault -Recurse -Force
}
```

Do not write the resolved absolute path into any public file or report. This Task validates the documented install and installed-state contract using the fixed synthetic outputs; Task 9 is the separate proof that a clean environment can generate those outputs through the prompts.

- [ ] **Step 4: Verify no upstream Skill files entered Git**

```powershell
git status --short
rg --files . | rg '(^|/|\\)SKILL\.md$'
```

Expected: no public `SKILL.md`; only the new validator/doc files are changed.

- [ ] **Step 5: Run install, marketing pack, privacy, and diff checks**

Run the focused mutation test, `Test-MarketingPack.ps1`, `Test-Privacy.ps1`, and `git diff --check`.

- [ ] **Step 6: Commit the install verifier**

```powershell
git add -- tests/Test-MarketingPackValidator.ps1 wechat-growth-flywheel-tutorial/scripts/Test-MarketingPack.ps1 wechat-growth-flywheel-tutorial/extensions/marketing-skills-growth-pack/安装与验收.md
git commit -m "test: verify project-local marketing skills install"
```

---

### Task 9: Perform the real clean-Windows dry run

**Files:**
- Create: `wechat-growth-flywheel-tutorial/dry-run-log.md`
- Modify: `wechat-growth-flywheel-tutorial/tested-environment.json`
- Modify: any public tutorial or extension file proven inaccurate by the run

**Interfaces:**
- Consumes: the complete core package and enhancement pack from Tasks 1–8.
- Produces: truthful evidence that neither the core tutorial nor the optional extension depends on the author's existing Codex, Obsidian, or `.agents` configuration.

- [ ] **Step 1: Acquire a valid clean environment or stop without fabricating evidence**

Use, in priority order:

1. Windows Sandbox;
2. disposable Windows 11 VM;
3. separate local Windows user profile with no copied author configuration.

If none is available to the agent, record the exact read-only evidence in the implementer report and return `BLOCKED`. Do not create `dry-run-log.md`, do not prefill `tested-environment.json`, and do not substitute a temporary folder under the author's current profile for this requirement.

- [ ] **Step 2: Create the dry-run log header in the clean environment**

Fill every field during the same run:

```markdown
# 干净环境复跑日志

- 日期：
- Windows 版本：
- 环境类型：Windows Sandbox / VM / 新用户配置
- 是否使用作者原有配置：否
- Codex 版本：
- Weixin 版本或合成无数据模式：
- WeFlow 版本：5.0.0
- Obsidian 版本：1.12.7
- Node.js 版本：
- npm/npx 版本：
- Agent Skills CLI 版本：1.5.19
- Marketing Skills 版本：v2.8.12
- Marketing Skills commit：67264763cb107d61749f418d081c56e5bcbc0209
- 安装范围：project
- 安装 Skill 数量：5
```

- [ ] **Step 3: Follow the core tutorial without undocumented commands**

Record start/end time, commands, expected result, actual result, restart requirement, and correction for every chapter. Use authorized test data or synthetic/no-data mode; never copy the author's WeChat database.

- [ ] **Step 4: Run the optional extension from the synthetic fixture**

Install the five Skills in a fresh private test Vault, copy only the overlay, create/update the authority context, confirm visible-summary version match, generate theme/opportunity/one manual loop/one local draft, and verify zero external actions.

- [ ] **Step 5: Correct and rerun only failed steps**

Every mismatch must name the owning document, exact correction, rerun command, and corrected output. No unresolved install or privacy error may remain.

- [ ] **Step 6: Update tested environment from observed values**

Add a `marketing_skills_growth_pack` object to `tested-environment.json` containing observed Node/npm/npx versions, CLI 1.5.19, Marketing Skills v2.8.12 and commit, MIT licenses, project scope, `codex`, five selected skills, and the actual test date.

- [ ] **Step 7: Run the full automated suite in the clean environment**

```powershell
$cleanTestVault = (Resolve-Path '.\clean-test-vault').Path
powershell -ExecutionPolicy Bypass -File tests/Test-BrandingAndProvenance.ps1
powershell -ExecutionPolicy Bypass -File tests/Test-Task2Validators.ps1
powershell -ExecutionPolicy Bypass -File tests/Test-MarketingPackValidator.ps1
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Package.ps1 -Phase skeleton
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Package.ps1 -Phase marketing
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Package.ps1 -Phase final
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Vault.ps1 -Mode starter
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Vault.ps1 -Mode example
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Prompt.ps1 -Mode core
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Prompt.ps1 -Mode marketing-all
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-MarketingPack.ps1 -Mode repository
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-MarketingPack.ps1 -Mode installed -InstalledVaultRoot $cleanTestVault
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-MarkdownLinks.ps1
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-MarkdownLinks.ps1 -Path README.md
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Privacy.ps1
```

Expected: every command reports its stable `*_OK` token and exits 0. The resolved clean path is recorded only in private run notes, not in public files.

- [ ] **Step 8: Commit truthful dry-run evidence and corrections**

Inspect `git status --short`, stage only tutorial-package changes, and commit:

```powershell
git add -- wechat-growth-flywheel-tutorial
git commit -m "test: verify relationship growth tutorial clean run"
```

---

### Task 10: Final privacy audit, ZIP build, and release verification

**Files:**
- Modify: `.gitignore`
- Modify: `wechat-growth-flywheel-tutorial/README.md`
- Modify: `README.md`
- Modify: any manifest or public file required by final verified state
- Create temporarily, do not commit: `wechat-growth-flywheel-tutorial/dist/wechat-growth-flywheel-tutorial.zip`
- Create temporarily, do not commit: `wechat-growth-flywheel-tutorial/dist/wechat-growth-flywheel-tutorial.sha256`

**Interfaces:**
- Consumes: all approved task commits and the real Task 9 dry-run log.
- Produces: publish-ready repository/package, reproducible ZIP/hash, and evidence for the final whole-branch reviewer.

- [ ] **Step 1: Protect local release artifacts from Git**

Add:

```gitignore
wechat-growth-flywheel-tutorial/dist/*.zip
wechat-growth-flywheel-tutorial/dist/*.sha256
```

- [ ] **Step 2: Audit root and package navigation, licenses, versions, and honest outcome copy**

Both READMEs must link all public deliverables, state Windows-only scope, MIT project license, third-party licenses, no-auto-outreach rule, optional enhancement status, and `尚未验证收入` where outcome status is discussed.

- [ ] **Step 3: Run placeholder and forbidden-file scans**

```powershell
rg -n "[T]BD|[T]ODO|[F]IXME|以后再写|稍后补" README.md wechat-growth-flywheel-tutorial
rg --files . | rg '(^|/|\\)SKILL\.md$|(^|/|\\)\.agents[/\\]skills[/\\]'
```

Expected: both commands produce no forbidden public result. User-editable variables are allowed only when documented immediately above first use.

- [ ] **Step 4: Run the complete repository and package suite**

```powershell
powershell -ExecutionPolicy Bypass -File tests/Test-BrandingAndProvenance.ps1
powershell -ExecutionPolicy Bypass -File tests/Test-Task2Validators.ps1
powershell -ExecutionPolicy Bypass -File tests/Test-MarketingPackValidator.ps1
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Package.ps1 -Phase skeleton
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Package.ps1 -Phase marketing
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Package.ps1 -Phase final
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Vault.ps1 -Mode starter
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Vault.ps1 -Mode example
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Prompt.ps1 -Mode core
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Prompt.ps1 -Mode marketing-all
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-MarketingPack.ps1 -Mode repository
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-MarkdownLinks.ps1
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-MarkdownLinks.ps1 -Path README.md
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Privacy.ps1
git diff --check
```

Every command must exit 0 with no error output.

- [ ] **Step 5: Build ZIP and SHA-256**

Use the original compatible artifact names:

The ZIP intentionally contains the branded tutorial package only. The repository-level README is the GitHub landing page and is not duplicated into the ZIP because the package already contains its own branded README and identical MIT license.

```powershell
$source = Resolve-Path 'wechat-growth-flywheel-tutorial'
$dist = Join-Path $source 'dist'
$zip = Join-Path $dist 'wechat-growth-flywheel-tutorial.zip'
$hash = Join-Path $dist 'wechat-growth-flywheel-tutorial.sha256'
Remove-Item -LiteralPath $zip, $hash -Force -ErrorAction SilentlyContinue
$items = Get-ChildItem -LiteralPath $source | Where-Object Name -ne 'dist' | Select-Object -ExpandProperty FullName
Compress-Archive -LiteralPath $items -DestinationPath $zip -CompressionLevel Optimal
(Get-FileHash -Algorithm SHA256 -LiteralPath $zip).Hash | Set-Content -Encoding ASCII -LiteralPath $hash
Get-Item -LiteralPath $zip, $hash | Select-Object Name,Length
```

- [ ] **Step 6: Expand and scan the ZIP**

```powershell
$expanded = Join-Path ([System.IO.Path]::GetTempPath()) ('relationship-growth-release-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $expanded | Out-Null
try {
  Expand-Archive -LiteralPath $zip -DestinationPath $expanded
  Push-Location $expanded
  powershell -ExecutionPolicy Bypass -File scripts/Test-Package.ps1 -Phase final
  powershell -ExecutionPolicy Bypass -File scripts/Test-Vault.ps1 -Mode starter
  powershell -ExecutionPolicy Bypass -File scripts/Test-Vault.ps1 -Mode example
  powershell -ExecutionPolicy Bypass -File scripts/Test-Prompt.ps1 -Mode core
  powershell -ExecutionPolicy Bypass -File scripts/Test-Prompt.ps1 -Mode marketing-all
  powershell -ExecutionPolicy Bypass -File scripts/Test-MarketingPack.ps1 -Mode repository
  powershell -ExecutionPolicy Bypass -File scripts/Test-MarkdownLinks.ps1
  powershell -ExecutionPolicy Bypass -File scripts/Test-Privacy.ps1
  $forbidden = Get-ChildItem -LiteralPath . -Recurse -Force | Where-Object {
    $_.Name -eq '.git' -or
    $_.Name -eq 'SKILL.md' -or
    $_.FullName -match '[\\/]\.agents[\\/]skills(?:[\\/]|$)'
  }
  if ($forbidden) { $forbidden.FullName; throw 'Forbidden release content found' }
}
finally {
  Pop-Location -ErrorAction SilentlyContinue
  Remove-Item -LiteralPath $expanded -Recurse -Force -ErrorAction SilentlyContinue
}
```

The package and privacy validators cover required manifest entries, author paths, raw data, local configuration, logs, databases, XML, credentials, and ZIP-recursive content.

- [ ] **Step 7: Commit only final public source changes**

Confirm ZIP/hash remain ignored and unstaged, then commit:

```powershell
git add -- .gitignore README.md LICENSE tests wechat-growth-flywheel-tutorial
git status --short
git commit -m "docs: finalize relationship growth flywheel release"
```

- [ ] **Step 8: Record final evidence for whole-branch review**

Run:

```powershell
git status --short
git log --oneline --decorate -20
Get-FileHash -Algorithm SHA256 -LiteralPath wechat-growth-flywheel-tutorial/dist/wechat-growth-flywheel-tutorial.zip
```

Expected: source worktree clean, release artifacts present but ignored, one focused commit per task, and a non-empty SHA-256.

---

## Plan Self-Review Mapping

- Brand/name/license: Task 1.
- Core privacy and Vault optionality: Task 2.
- Exact upstream provenance, five-skill selection, and no redistribution: Task 3.
- Independent overlay with authority/mirror rules: Task 4.
- Fully synthetic reproducible data flow: Task 5.
- Guarded context and weekly-loop prompts: Task 6.
- Beginner navigation without changing core chapters, prompt, Vaults, or screenshots: Task 7.
- Real CLI install verification without committing Skill files: Task 8.
- Genuine clean Windows evidence and tested-environment update: Task 9.
- Privacy, package, ZIP, SHA-256, and release audit: Task 10.
