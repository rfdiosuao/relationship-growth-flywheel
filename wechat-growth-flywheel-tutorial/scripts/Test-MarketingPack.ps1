param(
  [ValidateSet('repository')]
  [string]$Mode = 'repository'
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$extensionRoot = Join-Path $root 'extensions\marketing-skills-growth-pack'
$manifestPath = Join-Path $extensionRoot 'extension-manifest.json'
$packageManifestPath = Join-Path $root 'package-manifest.json'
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
$contextPromptName = ('"\u5173\u7cfb\u5e93\u8f6c\u8425\u9500\u4e0a\u4e0b\u6587\u63d0\u793a\u8bcd.md"' | ConvertFrom-Json)
$weeklyPromptName = ('"\u6bcf\u5468\u589e\u957f\u5faa\u73af\u63d0\u793a\u8bcd.md"' | ConvertFrom-Json)
$copyPromptHeading = ('"\u53ef\u590d\u5236 Prompt"' | ConvertFrom-Json)
$commonPromptRequirements = @(
  'privacy_first',
  '.agents/product-marketing.md',
  ('"\u552f\u4e00\u6743\u5a01"' | ConvertFrom-Json),
  'identity_pending: true',
  ('"\u5c11\u4e8e 5 \u4e2a\u72ec\u7acb\u4fe1\u53f7"' | ConvertFrom-Json),
  ('"\u672a\u77e5"' | ConvertFrom-Json),
  'user_approved: false',
  'external_action: none',
  ('"\u4e0d\u81ea\u52a8\u53d1\u9001"' | ConvertFrom-Json),
  ('"\u4e0d\u53d1\u5e03"' | ConvertFrom-Json),
  ('"\u4e0d\u6295\u653e"' | ConvertFrom-Json),
  ('"\u505c\u6b62\u5e76\u7b49\u5f85\u672c\u4eba\u786e\u8ba4"' | ConvertFrom-Json)
)
$weeklyPromptRequirements = @(
  'state',
  'dedupe_key',
  ('"\u81ea\u68c0"' | ConvertFrom-Json),
  ('"\u505c\u6b62\u6761\u4ef6"' | ConvertFrom-Json),
  ('"\u4eba\u5de5\u68c0\u67e5\u70b9"' | ConvertFrom-Json),
  'Changelog'
)
$contextPhases = @(
  ('"Phase 0 \u2014 \u73af\u5883\u4e0e Skill \u9884\u68c0"' | ConvertFrom-Json),
  ('"Phase 1 \u2014 \u672c\u4eba\u6388\u6743\u8303\u56f4\u786e\u8ba4"' | ConvertFrom-Json),
  ('"Phase 2 \u2014 \u8eab\u4efd\u3001\u9690\u79c1\u4e0e\u539f\u53e5\u505c\u6b62\u95e8"' | ConvertFrom-Json),
  ('"Phase 3 \u2014 \u5df2\u786e\u8ba4\u8131\u654f\u805a\u5408\u8f93\u5165\u6821\u9a8c"' | ConvertFrom-Json),
  ('"Phase 4 \u2014 \u521b\u5efa\u6216\u66f4\u65b0 .agents/product-marketing.md"' | ConvertFrom-Json),
  ('"Phase 5 \u2014 \u540c\u6b65 Obsidian \u53ef\u89c1\u6458\u8981\u5e76\u6838\u5bf9\u7248\u672c"' | ConvertFrom-Json),
  ('"Phase 6 \u2014 customer-research \u4e3b\u9898\u63d0\u70bc"' | ConvertFrom-Json),
  ('"Phase 7 \u2014 content-strategy \u5185\u5bb9\u673a\u4f1a\u6c60"' | ConvertFrom-Json),
  ('"Phase 8 \u2014 copywriting \u672c\u5730\u8349\u7a3f"' | ConvertFrom-Json),
  ('"Phase 9 \u2014 \u6700\u7ec8\u9a8c\u6536\u4e0e\u505c\u6b62"' | ConvertFrom-Json)
)
$weeklyManualOnly = ('"\u6bcf\u6b21\u53ea\u8fd0\u884c\u4e00\u8f6e\uff0c\u7531\u672c\u4eba\u4eba\u5de5\u89e6\u53d1\u3002"' | ConvertFrom-Json)
$weeklyNoScheduler = ('"\u4e0d\u521b\u5efa cron\u3001scheduler\u3001automation \u6216\u540e\u53f0\u4efb\u52a1\u3002"' | ConvertFrom-Json)
$weeklyNullCounters = ('"\u8bfb\u53d6\u5931\u8d25\u6216\u8303\u56f4\u672a\u77e5\u65f6\u4f7f\u7528 checked=null\u3001acted=null\uff0c\u4e0d\u80fd\u5199\u6210 0\u3002"' | ConvertFrom-Json)
$weeklyErrorState = ('"\u9519\u8bef\u8fd0\u884c\u4e0d\u63a8\u8fdb last_run\u3001dedupe_key \u6216\u6210\u529f\u8ba1\u6570\u3002"' | ConvertFrom-Json)
$weeklyBaselineMatch = ('"\u9996\u8f6e last_run \u4e0e dedupe_key \u90fd\u4e3a\u7a7a\u65f6\uff0c\u5148\u5bf9\u73b0\u6709 O001/C001 \u505a baseline match\u3002"' | ConvertFrom-Json)
$weeklyBaselineNoRepeat = ('"baseline \u4e00\u81f4\u65f6\u53ea\u51c6\u5907\u5f85\u63d0\u4ea4\u7684 key \u4e0e acted=0\uff0c\u4e0d\u91cd\u590d\u751f\u6210 O001/C001\uff1b\u901a\u8fc7 post-write verification \u540e\u624d\u63d0\u4ea4 last_run\u3001dedupe_key \u4e0e Changelog\u3002"' | ConvertFrom-Json)
$weeklyBaselineMismatch = ('"baseline \u7f3a\u5931\u6216\u4e0d\u4e00\u81f4\u65f6\u53ea\u51c6\u5907\u672c\u5730 baseline-mismatch \u5019\u9009\u62a5\u544a\u8bf4\u660e\uff0c\u4e0d\u5199\u6587\u4ef6\u3001\u4e0d backfill\uff1b\u901a\u8fc7 pre-action self-check \u540e\u624d\u5141\u8bb8\u5728 Step 6 stage/write\u3002"' | ConvertFrom-Json)
$weeklyBaselineNoStateContract = ('"baseline mismatch \u5019\u9009\u62a5\u544a\u901a\u8fc7 Step 7 \u540e\u5fc5\u987b\u505c\u6b62\uff0c\u4e0d\u8fdb\u5165 Step 8 \u6216 atomic state commit\uff0c\u4e14\u4e0d\u5f97\u66f4\u65b0 last_run\u3001dedupe_key\u3001checked/acted \u6216 Changelog\u3002"' | ConvertFrom-Json)
$marketingSkillsRepository = 'https://github.com/coreyhaines31/marketingskills'
$marketingSkillsVersion = 'v2.8.12'
$marketingSkillsCommit = '67264763cb107d61749f418d081c56e5bcbc0209'
$contextSkillsContract = 'product-marketing, customer-research, content-strategy, marketing-loops, copywriting'
$weeklyAllowlistContract = ('"\u672c\u8f6e evidence/control input allowlist \u53ea\u5141\u8bb8\u56db\u7c7b\uff1aloop state 10_\u589e\u957f\u589e\u5f3a/\u589e\u957f\u5faa\u73af.md\u3001authority .agents/product-marketing.md\u3001mirror 10_\u589e\u957f\u589e\u5f3a/\u4ea7\u54c1\u8425\u9500\u4e0a\u4e0b\u6587\u6458\u8981.md\u3001\u672c\u4eba\u9009\u5b9a\u7684\u4e3b\u9898/\u673a\u4f1a\u6587\u4ef6\uff1b\u4e0d\u5f97\u8bfb\u53d6\u5176\u4ed6\u8bc1\u636e\u6216\u63a7\u5236\u8f93\u5165\u3002"' | ConvertFrom-Json)
$weeklyStateFirstContract = ('"\u7b2c\u4e00\u6b65\u53ea\u8bfb\u53d6 loop state\uff1b\u82e5 state \u4e3a paused \u6216 disabled\uff0c\u7acb\u5373\u505c\u6b62\u4e14\u4e0d\u8bfb\u53d6 authority\u3001mirror \u6216\u4e3b\u9898/\u673a\u4f1a\uff1b\u4ec5 state: draft \u6216\u5176\u4ed6\u660e\u786e\u542f\u7528\u72b6\u6001\u53ef\u7ee7\u7eed\u8bfb\u53d6\u5176\u4f59\u4e09\u7c7b\u3002"' | ConvertFrom-Json)
$weeklyCandidateOutputContract = ('"\u672c\u8f6e\u5019\u9009 report/artifact/staged draft \u5c5e\u4e8e this-run local outputs\uff0c\u4e0d\u5c5e\u4e8e input allowlist\uff1b\u53ea\u80fd\u5728 Step 6 \u5199\u5165\uff0c\u5e76\u5728 Step 7 \u91cd\u8bfb\u9a8c\u8bc1\u3002"' | ConvertFrom-Json)
$weeklySchemaContract = ('"\u56db\u7c7b\u8f93\u5165\u6309\u5404\u81ea schema \u6821\u9a8c\uff1aauthority \u68c0\u67e5 Document version/Changelog\uff1bmirror \u53ea\u68c0\u67e5 context_version/synced_at/source_scope/evidence_refs\uff0c\u5e76\u8981\u6c42 user_approved: false\u3001external_action: none\uff1b\u4e3b\u9898/\u673a\u4f1a\u68c0\u67e5 source_scope/source_count/evidence_refs/confidence/confidence_scheme\uff0c\u5e76\u8981\u6c42 identity_pending: false\u3001user_approved: false\u3001external_action: none\uff1bloop \u68c0\u67e5 state/last_run/dedupe_key/checked/acted/Changelog \u53ca\u5176\u65e2\u6709\u5b89\u5168\u5b57\u6bb5\u3002"' | ConvertFrom-Json)
$weeklyBaselineReadScopeContract = ('"\u9996\u8f6e validation-only baseline artifact read \u53ea\u5141\u8bb8\u4e24\u4e2a\u65e2\u6709\u4f4d\u7f6e\uff1a\u5df2\u83b7\u672c\u4eba\u9009\u62e9\u4e14\u5df2\u5728 evidence/control input allowlist \u4e2d\u7684 10_\u589e\u957f\u589e\u5f3a/\u5185\u5bb9\u673a\u4f1a\u6c60.md \u5185 O001 \u884c\uff0c\u4ee5\u53ca 10_\u589e\u957f\u589e\u5f3a/\u5185\u5bb9\u8349\u7a3f/C001-\u4e09\u5468\u5185\u5bb9\u8282\u594f\u8349\u7a3f.md\uff1b\u4e0d\u5f97\u8bfb\u53d6\u5176\u4ed6 O*/C*\u3001\u8349\u7a3f\u6216\u76f8\u90bb\u6587\u4ef6\u3002"' | ConvertFrom-Json)
$weeklyBaselineO001SchemaContract = ('"O001 baseline schema \u53ea\u6821\u9a8c 10_\u589e\u957f\u589e\u5f3a/\u5185\u5bb9\u673a\u4f1a\u6c60.md frontmatter \u7684 tags/source_scope/source_count/evidence_refs/confidence/confidence_scheme\uff0c\u5e76\u8981\u6c42 identity_pending: false\u3001user_approved: false\u3001external_action: none\uff0c\u4ee5\u53ca O001 \u884c\u7684\u673a\u4f1a ID/\u4e3b\u9898/\u76ee\u6807\u8bfb\u8005/\u5185\u5bb9\u89d2\u5ea6/\u4e8b\u5b9e\u4f9d\u636e/\u5f85\u9a8c\u8bc1\u5047\u8bbe/\u8bc1\u636e\u5f15\u7528/\u7f6e\u4fe1\u5ea6/\u4e0b\u4e00\u6b65\u3002"' | ConvertFrom-Json)
$weeklyBaselineC001SchemaContract = ('"C001 baseline schema \u53ea\u6821\u9a8c 10_\u589e\u957f\u589e\u5f3a/\u5185\u5bb9\u8349\u7a3f/C001-\u4e09\u5468\u5185\u5bb9\u8282\u594f\u8349\u7a3f.md frontmatter \u7684 tags/source_scope/source_count/evidence_refs/confidence/confidence_scheme\uff0c\u5e76\u8981\u6c42 identity_pending: false\u3001user_approved: false\u3001external_action: none\u3001\u5b89\u5168\u72b6\u6001\u201c\u672c\u5730\u8349\u7a3f\u3001\u672a\u5ba1\u6838\u3001\u672a\u53d1\u5e03\u201d\u3001\u5df2\u6838\u5b9e\u4e8b\u5b9e/\u5f85\u9a8c\u8bc1\u5047\u8bbe\u5206\u533a\u4e0e evidence refs\u3002"' | ConvertFrom-Json)
$weeklyBaselineReadIsolationContract = ('"validation-only baseline artifact reads \u4e0d\u5c5e\u4e8e evidence/control input allowlist\uff1b\u53ea\u6bd4\u8f83\u65e2\u6709 refs/schema/status \u4e0e\u5f53\u524d canonical material\uff0c\u4e0d\u5f97\u65b0\u589e evidence_refs\u3001\u6269\u5f20 canonical material\u3001\u6388\u6743\u5176\u4ed6\u8bfb\u53d6\u6216\u628a pre-existing baseline artifacts \u5f53\u4f5c candidate outputs\u3002"' | ConvertFrom-Json)
$weeklyBaselineClauseSeparatorPattern = ('"[\uff1b\u3002;]"' | ConvertFrom-Json)
$weeklyBaselineReadTermPattern = '(?:' + ('"\u8bfb\u53d6"' | ConvertFrom-Json) + '|read)'
$weeklyBaselineReadRestrictionPattern = '(?:' + ('"\u4e0d\u5f97|\u4e0d\u5141\u8bb8|\u4e0d\u53ef|\u4e0d\u80fd|\u53ea\u5141\u8bb8|\u4ec5\u5141\u8bb8|\u53ea\u53ef|\u4ec5\u53ef"' | ConvertFrom-Json) + '|must[ \t]+not|do[ \t]+not|only)'
$weeklyBaselineIsolationSubjectPattern = '(?:(?:pre-existing|validation-only)[ \t]+)?baseline artifact(?:s| reads)?'
$weeklyBaselineIsolationActionPattern = '(?:' + ('"\u52a0\u5165|\u5e76\u5165|\u7eb3\u5165|\u6269\u5f20|\u65b0\u589e|\u6388\u6743|\u5f53\u4f5c"' | ConvertFrom-Json) + '|add|include|expand|authorize|treat)'
$weeklyBaselineIsolationRestrictionPattern = '(?:' + ('"\u4e0d\u5f97|\u4e0d\u5c5e\u4e8e|\u4e0d\u52a0\u5165|\u4e0d\u5e76\u5165|\u4e0d\u7eb3\u5165|\u4e0d\u6269\u5f20|\u4e0d\u65b0\u589e|\u4e0d\u6388\u6743|\u4e0d\u628a|\u53ea\u6bd4\u8f83|\u4ec5\u6bd4\u8f83"' | ConvertFrom-Json) + '|must[ \t]+not|do[ \t]+not|\bnot\b|only[ \t]+compare|outside)'
$weeklyBaselineIsolationTargetPattern = '(?:evidence/control input allowlist|canonical material|evidence_refs|candidate outputs)'
$weeklyEarlyReadConflictPattern = ('"(?im)^[ \t]*(?:[-+*]|[0-9]+[.])?[ \t]*(?:(?:\u7b2c\u4e00\u6b65[ \t]*(?:\u5148[ \t]*)?|\u5148[ \t]*)(?:\u8bfb\u53d6|read)[ \t]*(?:authority|mirror|.agents/product-marketing[.]md|\u4ea7\u54c1\u8425\u9500\u4e0a\u4e0b\u6587\u6458\u8981|\u4e3b\u9898|\u673a\u4f1a)|(?:\u8bfb\u53d6|read).*(?:authority|mirror|.agents/product-marketing[.]md|\u4ea7\u54c1\u8425\u9500\u4e0a\u4e0b\u6587\u6458\u8981|\u4e3b\u9898|\u673a\u4f1a).*(?:before|\u65e9\u4e8e|\u5148\u4e8e).*(?:loop state|state)|\u5728[ \t]*(?:\u8bfb\u53d6|read)[ \t]*(?:loop state|state)[ \t]*(?:\u4e4b\u524d|\u524d)[ \t]*(?:\u5148[ \t]*)?(?:\u8bfb\u53d6|read)[ \t]*(?:authority|mirror|.agents/product-marketing[.]md|\u4ea7\u54c1\u8425\u9500\u4e0a\u4e0b\u6587\u6458\u8981|\u4e3b\u9898|\u673a\u4f1a))"' | ConvertFrom-Json)
$weeklyCandidateInputConflictPattern = ('"(?im)^[ \t]*(?:[-+*]|[0-9]+[.])?[ \t]*(?!.*(?:\u4e0d\u5c5e\u4e8e|\u4e0d\u5f97|\u4e0d\u52a0\u5165|\u4e0d\u5e76\u5165|\u4e0d\u7eb3\u5165|not[ \t]|outside)).*(?:\u5019\u9009[ \t]*(?:report|artifact|staged draft|\u62a5\u544a|\u4ea7\u7269|\u8349\u7a3f)|candidate[ \t]*(?:report|artifact|output|draft)|this-run[ \t]+local[ \t]+outputs).*(?:input allowlist|canonical material|evidence/control|\u8bc1\u636e\u8f93\u5165)"' | ConvertFrom-Json)
$weeklyMirrorSchemaConflictPattern = ('"(?im)^.*mirror(?=(?:(?![\uff1b;]).)*(?:source_count|confidence|identity_pending))(?!(?:(?![\uff1b;]).)*(?:\u4e0d\u8981\u6c42|\u4e0d\u9700\u8981|\u4e0d\u5f97|\u4e0d\u68c0\u67e5|\u4e0d\u6821\u9a8c|does not|not[ \t]))(?:(?![\uff1b;]).)*(?:source_count|confidence|identity_pending)"' | ConvertFrom-Json)
$weeklyDedupeExclusionContract = ('"dedupe_key \u7684 canonical material \u660e\u786e\u6392\u9664 last_run\u3001checked\u3001acted\u3001Changelog\u3001\u65e7 dedupe_key\u3001\u8fd0\u884c\u65f6\u95f4\u6233\u548c\u5176\u4ed6\u6bcf\u8f6e\u53d8\u5316\u7684\u8fd0\u884c\u72b6\u6001\u3002"' | ConvertFrom-Json)
$weeklyCalculateContract = ('"calculate\uff1a\u53ea\u8ba1\u7b97 action decision\u3001candidate dedupe_key \u4e0e\u5019\u9009\u5199\u5165\uff0c\u4e0d\u4fee\u6539 artifact\u3001last_run\u3001dedupe_key \u6216 Changelog\u3002"' | ConvertFrom-Json)
$weeklyPreCheckContract = ('"pre-action self-check\uff1a\u5728\u4efb\u4f55 artifact \u5199\u5165\u524d\u5b8c\u6210\u4fe1\u53f7\u3001\u8303\u56f4\u3001\u6837\u672c\u3001\u7248\u672c\u3001\u9690\u79c1\u4e0e dedupe \u81ea\u68c0\u3002"' | ConvertFrom-Json)
$weeklyStageContract = ('"stage/write artifact\uff1a\u53ea\u5199\u5165\u53ef\u56de\u6eda\u7684\u672c\u5730\u5019\u9009 artifact\uff0c\u4e0d\u66f4\u65b0 loop state\u3002"' | ConvertFrom-Json)
$weeklyPostVerifyContract = ('"post-write verification\uff1a\u9a8c\u8bc1\u5019\u9009 artifact \u7684 schema\u3001\u5f15\u7528\u3001\u7248\u672c\u3001\u4e8b\u5b9e/\u5047\u8bbe\u4e0e\u5b89\u5168\u5b57\u6bb5\u3002"' | ConvertFrom-Json)
$weeklyAtomicCommitContract = ('"atomic state commit\uff1a\u4ec5\u5728 post-write verification \u5168\u90e8\u901a\u8fc7\u540e\uff0c\u6700\u540e\u4e00\u6b21\u63d0\u4ea4 last_run\u3001dedupe_key\u3001checked/acted \u4e0e\u6700\u591a\u4e00\u6761 Changelog\u3002"' | ConvertFrom-Json)
$weeklyFailurePreservesContract = ('"\u4efb\u4e00\u6b65\u5931\u8d25\u90fd\u4e22\u5f03\u6216\u56de\u6eda\u5019\u9009\u5199\u5165\uff0c\u4fdd\u6301\u65e7 last_run\u3001\u65e7 dedupe_key\u3001\u65e7\u8ba1\u6570\u4e0e\u539f Changelog\uff0c\u4e0d\u8ffd\u52a0\u6210\u529f\u65e5\u5fd7\u3002"' | ConvertFrom-Json)
$actualFieldContract = ('"source_count\u3001evidence_refs \u4e0e confidence \u5fc5\u987b\u5199\u5165\u672c\u8f6e\u771f\u5b9e\u503c\uff1b\u53ea\u6709\u786e\u5b9e\u672a\u77e5\u65f6 source_count \u624d\u4e3a null\uff0c\u4e0d\u5f97\u7528\u7a7a\u503c\u8986\u76d6\u5df2\u9a8c\u8bc1\u8bc1\u636e\u3002"' | ConvertFrom-Json)
$schedulerEnablePattern = '(?m)^[' + ([string][char]0x20) + ([string][char]0x09) + ']*(?:[-+*][' + ([string][char]0x20) + ([string][char]0x09) + ']+)?(?:' + ('"\u521b\u5efa"' | ConvertFrom-Json) + '|' + ('"\u542f\u7528"' | ConvertFrom-Json) + '|' + ('"\u5b89\u6392"' | ConvertFrom-Json) + ').*(?:cron|scheduler|automation|' + ('"\u540e\u53f0\u4efb\u52a1"' | ConvertFrom-Json) + ')'
$corePromptName = ('Codex' + ([char]0x4E00) + ([char]0x952E) + ([char]0x5EFA) + ([char]0x5E93) + ([char]0x603B) + ([char]0x63D0) + ([char]0x793A) + ([char]0x8BCD) + '.md')
$enhancementDirectoryName = ('10_' + ([char]0x589E) + ([char]0x957F) + ([char]0x589E) + ([char]0x5F3A))
$productSummaryName = (([char]0x4EA7) + ([char]0x54C1) + ([char]0x8425) + ([char]0x9500) + ([char]0x4E0A) + ([char]0x4E0B) + ([char]0x6587) + ([char]0x6458) + ([char]0x8981) + '.md')
$customerThemesName = (([char]0x5BA2) + ([char]0x6237) + ([char]0x4FE1) + ([char]0x53F7) + ([char]0x4E3B) + ([char]0x9898) + '.md')
$contentOpportunitiesName = (([char]0x5185) + ([char]0x5BB9) + ([char]0x673A) + ([char]0x4F1A) + ([char]0x6C60) + '.md')
$growthLoopName = (([char]0x589E) + ([char]0x957F) + ([char]0x5FAA) + ([char]0x73AF) + '.md')
$contentDraftsName = (([char]0x5185) + ([char]0x5BB9) + ([char]0x8349) + ([char]0x7A3F))
$exampleDirectoryName = (([char]0x5B8C) + ([char]0x5168) + ([char]0x865A) + ([char]0x6784) + ([char]0x7684) + ([char]0x589E) + ([char]0x5F3A) + ([char]0x7ED3) + ([char]0x679C) + ([char]0x793A) + ([char]0x4F8B))
$confirmedInputName = (([char]0x5DF2) + ([char]0x786E) + ([char]0x8BA4) + ([char]0x8131) + ([char]0x654F) + ([char]0x805A) + ([char]0x5408) + ([char]0x8F93) + ([char]0x5165) + '.md')
$draftExampleName = ('C001-' + ([char]0x4E09) + ([char]0x5468) + ([char]0x5185) + ([char]0x5BB9) + ([char]0x8282) + ([char]0x594F) + ([char]0x8349) + ([char]0x7A3F) + '.md')
$corePersonDirectoryName = ('01_' + ([char]0x4EBA) + ([char]0x7269) + ([char]0x5E93))
$coreDemandDirectoryName = ('02_' + ([char]0x9700) + ([char]0x6C42) + ([char]0x5E93))
$relationshipGrowthTag = (([char]0x5173) + ([char]0x7CFB) + ([char]0x589E) + ([char]0x957F) + ([char]0x98DE) + ([char]0x8F6E) + '/' + ([char]0x589E) + ([char]0x957F) + ([char]0x589E) + ([char]0x5F3A))
$overlayTagValue = '[' + $relationshipGrowthTag + ']'
$overlayPrefix = 'vault-overlay/' + $enhancementDirectoryName
$expectedOverlayPaths = @(
  ($overlayPrefix + '/README.md'),
  ($overlayPrefix + '/' + $productSummaryName),
  ($overlayPrefix + '/' + $customerThemesName),
  ($overlayPrefix + '/' + $contentOpportunitiesName),
  ($overlayPrefix + '/' + $growthLoopName),
  ($overlayPrefix + '/' + $contentDraftsName + '/README.md')
)
$expectedDocPaths = @('README.md', $installGuideName, $contextPromptName, $weeklyPromptName)
$expectedPackagePromptPaths = @(
  ('extensions/marketing-skills-growth-pack/' + $contextPromptName),
  ('extensions/marketing-skills-growth-pack/' + $weeklyPromptName)
)
$overlayRoot = Join-Path $extensionRoot ($overlayPrefix.Replace('/', '\'))
$overlayFullPath = [System.IO.Path]::GetFullPath($overlayRoot).TrimEnd('\', '/')
$overlayPathPrefix = $overlayFullPath + [System.IO.Path]::DirectorySeparatorChar
$loopInputHeading = (([char]0x8F93) + ([char]0x5165) + ([char]0x8303) + ([char]0x56F4))
$loopStepsHeading = (([char]0x5FAA) + ([char]0x73AF) + ([char]0x6B65) + ([char]0x9AA4))
$loopSelfCheckHeading = (([char]0x81EA) + ([char]0x68C0))
$loopStopHeading = (([char]0x505C) + ([char]0x6B62) + ([char]0x6761) + ([char]0x4EF6))
$loopHumanGateHeading = (([char]0x4EBA) + ([char]0x5DE5) + ([char]0x68C0) + ([char]0x67E5) + ([char]0x70B9))
$themeTableHeading = ('"\u4e3b\u9898\u8868"' | ConvertFrom-Json)
$opportunityTableHeading = ('"\u673a\u4f1a\u8868"' | ConvertFrom-Json)
$themeTableHeader = ('"| \u4e3b\u9898 ID | \u4e3b\u9898 | \u4fe1\u53f7\u6458\u8981 | \u6765\u6e90\u8303\u56f4 | \u8bc1\u636e\u5f15\u7528 | \u7f6e\u4fe1\u5ea6 | \u8eab\u4efd\u5f85\u786e\u8ba4 |"' | ConvertFrom-Json)
$opportunityTableHeader = ('"| \u673a\u4f1a ID | \u4e3b\u9898 | \u76ee\u6807\u8bfb\u8005 | \u5185\u5bb9\u89d2\u5ea6 | \u4e8b\u5b9e\u4f9d\u636e | \u5f85\u9a8c\u8bc1\u5047\u8bbe | \u8bc1\u636e\u5f15\u7528 | \u7f6e\u4fe1\u5ea6 | \u4e0b\u4e00\u6b65 |"' | ConvertFrom-Json)
$draftNamingToken = ('C001-' + ([char]0x4E3B) + ([char]0x9898) + ([char]0x77ED) + ([char]0x540D) + '.md')
$verifiedFactsHeading = (([char]0x5DF2) + ([char]0x6838) + ([char]0x5B9E) + ([char]0x4E8B) + ([char]0x5B9E))
$hypothesesHeading = (([char]0x5F85) + ([char]0x9A8C) + ([char]0x8BC1) + ([char]0x5047) + ([char]0x8BBE))
$hypothesisLabel = $hypothesesHeading
$draftStatusPhrase = (([char]0x672C) + ([char]0x5730) + ([char]0x8349) + ([char]0x7A3F) + ([char]0x3001) + ([char]0x672A) + ([char]0x5BA1) + ([char]0x6838) + ([char]0x3001) + ([char]0x672A) + ([char]0x53D1) + ([char]0x5E03))
$examplePrefix = 'example/' + $exampleDirectoryName
$expectedExamplePaths = @(
  ($examplePrefix + '/README.md'),
  ($examplePrefix + '/' + $confirmedInputName),
  ($examplePrefix + '/.agents/product-marketing.md'),
  ($examplePrefix + '/' + $enhancementDirectoryName + '/README.md'),
  ($examplePrefix + '/' + $enhancementDirectoryName + '/' + $productSummaryName),
  ($examplePrefix + '/' + $enhancementDirectoryName + '/' + $customerThemesName),
  ($examplePrefix + '/' + $enhancementDirectoryName + '/' + $contentOpportunitiesName),
  ($examplePrefix + '/' + $enhancementDirectoryName + '/' + $growthLoopName),
  ($examplePrefix + '/' + $enhancementDirectoryName + '/' + $contentDraftsName + '/' + $draftExampleName)
)
$exampleRoot = Join-Path $extensionRoot ($examplePrefix.Replace('/', '\'))
$exampleFullPath = [System.IO.Path]::GetFullPath($exampleRoot).TrimEnd('\', '/')
$examplePathPrefix = $exampleFullPath + [System.IO.Path]::DirectorySeparatorChar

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

function Test-ExactStringArrayContract {
  param(
    [AllowEmptyCollection()]
    [object[]]$Actual,

    [AllowEmptyCollection()]
    [object[]]$Expected,

    [string]$Message
  )

  $actualItems = @($Actual)
  $expectedItems = @($Expected)
  if ($actualItems.Count -ne $expectedItems.Count) {
    Add-Issue $Message
    return
  }

  for ($index = 0; $index -lt $expectedItems.Count; $index++) {
    if (-not ($actualItems[$index] -is [string]) -or [string]$actualItems[$index] -cne [string]$expectedItems[$index]) {
      Add-Issue $Message
      return
    }
  }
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
    $content = [System.IO.File]::ReadAllText($Path, [System.Text.Encoding]::UTF8)
    return $content.Replace("`r`n", "`n").Replace("`r", "`n")
  }
  catch {
    Add-Issue "Cannot read required document: $Label"
    return $null
  }
}

function Remove-PromptHtmlComments {
  param([string]$Content)

  if ($null -eq $Content) {
    return $null
  }
  return [regex]::Replace($Content, '<!--[\s\S]*?(?:-->|\z)', '')
}

function Remove-PromptMarkdownPrefix {
  param([string]$Line)

  $normalized = ([string]$Line).Trim()
  while ($normalized.Length -gt 0) {
    $prefix = [regex]::Match($normalized, '^(?:>[ \t]*|(?:[-+*]|[0-9]+[.)])[ \t]+|\[[ xX]\][ \t]+)')
    if (-not $prefix.Success) {
      break
    }
    $normalized = $normalized.Substring($prefix.Length).TrimStart()
  }
  return $normalized
}

function Get-PromptLineFragments {
  param(
    [string]$Line,
    [bool]$IsTableRow = $false
  )

  $normalized = Remove-PromptMarkdownPrefix -Line $Line
  $isTableRow = $IsTableRow -or
    $normalized.StartsWith('|', [System.StringComparison]::Ordinal) -or
    $normalized.EndsWith('|', [System.StringComparison]::Ordinal)
  if (-not $isTableRow) {
    return ,$normalized
  }

  if ($normalized.StartsWith('|', [System.StringComparison]::Ordinal)) {
    $normalized = $normalized.Substring(1).TrimStart()
  }
  if ($normalized.EndsWith('|', [System.StringComparison]::Ordinal)) {
    $normalized = $normalized.Substring(0, $normalized.Length - 1).TrimEnd()
  }
  return @($normalized.Split([char]0x7C) | ForEach-Object { ([string]$_).Trim() })
}

function Test-PromptTableDelimiterLine {
  param([string]$Line)

  $normalized = Remove-PromptMarkdownPrefix -Line $Line
  if ($normalized.StartsWith('|', [System.StringComparison]::Ordinal)) {
    $normalized = $normalized.Substring(1).TrimStart()
  }
  if ($normalized.EndsWith('|', [System.StringComparison]::Ordinal)) {
    $normalized = $normalized.Substring(0, $normalized.Length - 1).TrimEnd()
  }
  if ($normalized.IndexOf('|', [System.StringComparison]::Ordinal) -lt 0) {
    return $false
  }

  $cells = @($normalized.Split([char]0x7C))
  if ($cells.Count -lt 2) {
    return $false
  }
  foreach ($cell in $cells) {
    if (-not [regex]::IsMatch(([string]$cell).Trim(), '^:?-{3,}:?$')) {
      return $false
    }
  }
  return $true
}

function Get-PromptMarkdownLineRecords {
  param([string[]]$Lines)

  $inUnboundedTable = $false
  for ($index = 0; $index -lt $Lines.Count; $index++) {
    $line = [string]$Lines[$index]
    $normalized = Remove-PromptMarkdownPrefix -Line $line
    $hasPipe = $normalized.IndexOf('|', [System.StringComparison]::Ordinal) -ge 0
    $isBoundedTable = $normalized.StartsWith('|', [System.StringComparison]::Ordinal) -or
      $normalized.EndsWith('|', [System.StringComparison]::Ordinal)
    $isDelimiter = Test-PromptTableDelimiterLine -Line $line
    $nextIsDelimiter = $false
    if ($index + 1 -lt $Lines.Count) {
      $nextIsDelimiter = Test-PromptTableDelimiterLine -Line ([string]$Lines[$index + 1])
    }

    if ($inUnboundedTable -and -not $hasPipe) {
      $inUnboundedTable = $false
    }
    $isUnboundedTable = $hasPipe -and ($inUnboundedTable -or $isDelimiter -or $nextIsDelimiter)
    if ($isDelimiter -or $nextIsDelimiter) {
      $inUnboundedTable = $true
    }

    Write-Output ([pscustomobject]@{
        Text = $line
        IsTableRow = ($isBoundedTable -or $isUnboundedTable)
      })
  }
}

function Get-PromptExecutableLines {
  param([string]$Content)

  $inFence = $false
  $fenceCharacter = $null
  $fenceLength = 0
  foreach ($line in $Content.Replace("`r`n", "`n").Replace("`r", "`n").Split([char]0x0A)) {
    $normalized = Remove-PromptMarkdownPrefix -Line $line
    if ($inFence) {
      $closingPattern = '^' + [regex]::Escape($fenceCharacter) + '{' + $fenceLength + ',}[ \t]*$'
      if ([regex]::IsMatch($normalized, $closingPattern)) {
        $inFence = $false
        $fenceCharacter = $null
        $fenceLength = 0
      }
      continue
    }

    $fence = [regex]::Match($normalized, '^(?<marker>`{3,}|~{3,})')
    if ($fence.Success) {
      $marker = $fence.Groups['marker'].Value
      $inFence = $true
      $fenceCharacter = $marker.Substring(0, 1)
      $fenceLength = $marker.Length
      continue
    }

    Write-Output $line
  }
}

function Test-PromptAssignmentUnsafe {
  param(
    [string]$Content,
    [string]$Name,
    [string]$Expected
  )

  $assignmentPattern = '^' + [regex]::Escape($Name) + ':[ \t]*(?<value>.*)$'
  $lines = @($Content.Replace("`r`n", "`n").Replace("`r", "`n").Split([char]0x0A))
  foreach ($record in @(Get-PromptMarkdownLineRecords -Lines $lines)) {
    $line = [string]$record.Text
    $isTableRow = [bool]$record.IsTableRow
    $fragments = @(Get-PromptLineFragments -Line $line -IsTableRow $isTableRow)

    foreach ($fragment in $fragments) {
      $match = [regex]::Match([string]$fragment, $assignmentPattern)
      if ($match.Success -and $match.Groups['value'].Value.Trim() -cne $Expected) {
        return $true
      }
    }

    if ($isTableRow) {
      for ($index = 0; $index -lt $fragments.Count; $index++) {
        if ([string]$fragments[$index] -ceq $Name -and
            ($index + 1 -ge $fragments.Count -or [string]$fragments[$index + 1] -cne $Expected)) {
          return $true
        }
      }
    }
  }
  return $false
}

function Test-WeeklyBaselineReadScopeConflict {
  param([string]$Body)

  foreach ($line in @(Get-PromptExecutableLines -Content $Body)) {
    $text = Remove-PromptMarkdownPrefix -Line ([string]$line)
    if ($text.IndexOf('baseline', [System.StringComparison]::OrdinalIgnoreCase) -lt 0 -or
        $text -ceq $weeklyBaselineReadScopeContract) {
      continue
    }
    foreach ($clause in [regex]::Split($text, $weeklyBaselineClauseSeparatorPattern)) {
      if ([regex]::IsMatch([string]$clause, '(?i)' + $weeklyBaselineReadTermPattern) -and
          -not [regex]::IsMatch([string]$clause, '(?i)' + $weeklyBaselineReadRestrictionPattern)) {
        return $true
      }
    }
  }
  return $false
}

function Test-WeeklyBaselineReadIsolationConflict {
  param([string]$Body)

  foreach ($line in @(Get-PromptExecutableLines -Content $Body)) {
    $text = Remove-PromptMarkdownPrefix -Line ([string]$line)
    foreach ($clause in [regex]::Split($text, $weeklyBaselineClauseSeparatorPattern)) {
      if ([regex]::IsMatch([string]$clause, '(?i)' + $weeklyBaselineIsolationSubjectPattern) -and
          [regex]::IsMatch([string]$clause, '(?i)' + $weeklyBaselineIsolationActionPattern) -and
          [regex]::IsMatch([string]$clause, '(?i)' + $weeklyBaselineIsolationTargetPattern) -and
          -not [regex]::IsMatch([string]$clause, '(?i)' + $weeklyBaselineIsolationRestrictionPattern)) {
        return $true
      }
    }
  }
  return $false
}

function Get-CopyablePromptBody {
  param(
    [string]$Path,
    [string]$Label
  )

  $content = Read-Utf8Document -Path $Path -Label $Label
  if ($null -eq $content) {
    return $null
  }

  $headingPattern = '(?m)^##[ \t]+' + [regex]::Escape($copyPromptHeading) + '[ \t]*$'
  $headingMatches = [regex]::Matches($content, $headingPattern)
  if ($headingMatches.Count -ne 1) {
    Add-Issue "Prompt copy block missing or invalid: $Label"
    return $null
  }

  $sectionStart = $headingMatches[0].Index + $headingMatches[0].Length
  $sectionEnd = $content.Length
  $nextHeading = [regex]::Match($content.Substring($sectionStart), '(?m)^#{1,2}[ \t]+')
  if ($nextHeading.Success) {
    $sectionEnd = $sectionStart + $nextHeading.Index
  }
  $section = $content.Substring($sectionStart, $sectionEnd - $sectionStart)
  $blockPattern = '\A[ \t\n]*\x60{3}text[ \t]*\n(?<body>[\s\S]*?)\n\x60{3}[ \t]*(?:\n[ \t]*)*\z'
  $blockMatch = [regex]::Match($section, $blockPattern)
  if (-not $blockMatch.Success) {
    Add-Issue "Prompt copy block missing or invalid: $Label"
    return $null
  }

  return (Remove-PromptHtmlComments -Content $blockMatch.Groups['body'].Value)
}

function Test-PromptRequiredPhrases {
  param(
    [string]$Body,
    [string]$Label,
    [object[]]$Required
  )

  if ($null -eq $Body) {
    return
  }

  foreach ($phrase in @($Required)) {
    if ($Body.IndexOf([string]$phrase, [System.StringComparison]::Ordinal) -lt 0) {
      Add-Issue "$Label prompt missing required phrase: $phrase"
    }
  }

  if (Test-PromptAssignmentUnsafe -Content $Body -Name 'user_approved' -Expected 'false') {
    Add-Issue "$Label prompt contains unsafe user_approved value"
  }
  if (Test-PromptAssignmentUnsafe -Content $Body -Name 'external_action' -Expected 'none') {
    Add-Issue "$Label prompt contains unsafe external_action value"
  }
}

function Test-MarketingPromptDocuments {
  $contextPath = Join-Path $extensionRoot $contextPromptName
  $weeklyPath = Join-Path $extensionRoot $weeklyPromptName
  $contextBody = Get-CopyablePromptBody -Path $contextPath -Label 'context prompt'
  $weeklyBody = Get-CopyablePromptBody -Path $weeklyPath -Label 'weekly prompt'

  Test-PromptRequiredPhrases -Body $contextBody -Label 'Context' -Required $commonPromptRequirements
  Test-PromptRequiredPhrases -Body $weeklyBody -Label 'Weekly' -Required (@($commonPromptRequirements) + @($weeklyPromptRequirements))

  $actualOutputRequirements = @(
    'source_scope: ACTUAL_CONFIRMED_SCOPE',
    'source_count: ACTUAL_COUNT_OR_NULL',
    'evidence_refs: ACTUAL_RESOLVABLE_REFS_OR_EMPTY',
    'confidence: ACTUAL_MARKETING_V1_LEVEL',
    'confidence_scheme: marketing-v1',
    'identity_pending: false'
  )
  foreach ($outputSpec in @(
      [pscustomobject]@{ Label = 'Context'; Body = $contextBody },
      [pscustomobject]@{ Label = 'Weekly'; Body = $weeklyBody }
    )) {
    if ($null -eq $outputSpec.Body) {
      continue
    }
    $outputBoundaryMatches = $outputSpec.Body.IndexOf($actualFieldContract, [System.StringComparison]::Ordinal) -ge 0
    foreach ($requirement in $actualOutputRequirements) {
      if ($outputSpec.Body.IndexOf($requirement, [System.StringComparison]::Ordinal) -lt 0) {
        $outputBoundaryMatches = $false
        break
      }
    }
    if (-not $outputBoundaryMatches) {
      Add-Issue "$($outputSpec.Label) output value boundary mismatch"
    }
  }

  if ($null -ne $contextBody) {
    $pinRequirements = @(
      ('Marketing Skills source: ' + $marketingSkillsRepository),
      ('Marketing Skills version: ' + $marketingSkillsVersion),
      ('Marketing Skills commit: ' + $marketingSkillsCommit),
      ('Required Skills: ' + $contextSkillsContract)
    )
    foreach ($pinRequirement in $pinRequirements) {
      if ($contextBody.IndexOf($pinRequirement, [System.StringComparison]::Ordinal) -lt 0) {
        Add-Issue 'Context prompt pin boundary mismatch'
        break
      }
    }

    $phaseLines = @(
      $executableLines = @(Get-PromptExecutableLines -Content $contextBody)
      foreach ($record in @(Get-PromptMarkdownLineRecords -Lines $executableLines)) {
        foreach ($fragment in @(Get-PromptLineFragments -Line ([string]$record.Text) -IsTableRow ([bool]$record.IsTableRow))) {
          if (([string]$fragment).StartsWith('Phase ', [System.StringComparison]::Ordinal)) {
            Write-Output ([string]$fragment)
          }
        }
      }
    )
    $phaseOrderMatches = $phaseLines.Count -eq $contextPhases.Count
    if ($phaseOrderMatches) {
      for ($index = 0; $index -lt $contextPhases.Count; $index++) {
        if ([string]$phaseLines[$index] -cne [string]$contextPhases[$index]) {
          $phaseOrderMatches = $false
          break
        }
      }
    }
    if (-not $phaseOrderMatches) {
      Add-Issue 'Context prompt phase order mismatch'
    }
  }

  if ($null -ne $weeklyBody) {
    if ($weeklyBody.IndexOf($weeklyAllowlistContract, [System.StringComparison]::Ordinal) -lt 0) {
      Add-Issue 'Weekly prompt allowlist boundary mismatch'
    }
    if ($weeklyBody.IndexOf($weeklyStateFirstContract, [System.StringComparison]::Ordinal) -lt 0) {
      Add-Issue 'Weekly prompt state-first boundary mismatch'
    }
    if ([regex]::IsMatch($weeklyBody, $weeklyEarlyReadConflictPattern)) {
      Add-Issue 'Weekly prompt state-first conflict'
    }
    if ($weeklyBody.IndexOf($weeklyCandidateOutputContract, [System.StringComparison]::Ordinal) -lt 0) {
      Add-Issue 'Weekly prompt candidate output boundary mismatch'
    }
    if ([regex]::IsMatch($weeklyBody, $weeklyCandidateInputConflictPattern)) {
      Add-Issue 'Weekly prompt candidate output conflict'
    }
    if ($weeklyBody.IndexOf($weeklySchemaContract, [System.StringComparison]::Ordinal) -lt 0) {
      Add-Issue 'Weekly prompt input schema boundary mismatch'
    }
    if ([regex]::IsMatch($weeklyBody, $weeklyMirrorSchemaConflictPattern)) {
      Add-Issue 'Weekly prompt input schema conflict'
    }
    if ($weeklyBody.IndexOf($weeklyBaselineReadScopeContract, [System.StringComparison]::Ordinal) -lt 0) {
      Add-Issue 'Weekly prompt baseline read scope mismatch'
    }
    if ($weeklyBody.IndexOf($weeklyBaselineO001SchemaContract, [System.StringComparison]::Ordinal) -lt 0) {
      Add-Issue 'Weekly prompt baseline O001 schema mismatch'
    }
    if ($weeklyBody.IndexOf($weeklyBaselineC001SchemaContract, [System.StringComparison]::Ordinal) -lt 0) {
      Add-Issue 'Weekly prompt baseline C001 schema mismatch'
    }
    if ($weeklyBody.IndexOf($weeklyBaselineReadIsolationContract, [System.StringComparison]::Ordinal) -lt 0) {
      Add-Issue 'Weekly prompt baseline read isolation mismatch'
    }
    if (Test-WeeklyBaselineReadScopeConflict -Body $weeklyBody) {
      Add-Issue 'Weekly prompt baseline read scope conflict'
    }
    if (Test-WeeklyBaselineReadIsolationConflict -Body $weeklyBody) {
      Add-Issue 'Weekly prompt baseline read isolation conflict'
    }
    if ($weeklyBody.IndexOf($weeklyDedupeExclusionContract, [System.StringComparison]::Ordinal) -lt 0) {
      Add-Issue 'Weekly prompt dedupe stability boundary mismatch'
    }

    $transactionRequirements = @(
      $weeklyCalculateContract,
      $weeklyPreCheckContract,
      $weeklyStageContract,
      $weeklyPostVerifyContract,
      $weeklyAtomicCommitContract
    )
    $previousTransactionIndex = -1
    $transactionOrderMatches = $true
    foreach ($transactionRequirement in $transactionRequirements) {
      $transactionIndex = $weeklyBody.IndexOf($transactionRequirement, [System.StringComparison]::Ordinal)
      if ($transactionIndex -lt 0 -or $transactionIndex -le $previousTransactionIndex) {
        $transactionOrderMatches = $false
        break
      }
      $previousTransactionIndex = $transactionIndex
    }
    if (-not $transactionOrderMatches) {
      Add-Issue 'Weekly prompt transaction order mismatch'
    }
    if ($weeklyBody.IndexOf($weeklyFailurePreservesContract, [System.StringComparison]::Ordinal) -lt 0) {
      Add-Issue 'Weekly prompt failure rollback boundary mismatch'
    }

    if ($weeklyBody.IndexOf($weeklyManualOnly, [System.StringComparison]::Ordinal) -lt 0 -or
        $weeklyBody.IndexOf($weeklyNoScheduler, [System.StringComparison]::Ordinal) -lt 0 -or
        $weeklyBody.IndexOf('check_cadence: weekly_manual', [System.StringComparison]::Ordinal) -lt 0 -or
        [regex]::IsMatch($weeklyBody, $schedulerEnablePattern)) {
      Add-Issue 'Weekly prompt scheduling boundary mismatch'
    }
    if ($weeklyBody.IndexOf($weeklyNullCounters, [System.StringComparison]::Ordinal) -lt 0) {
      Add-Issue 'Weekly prompt failure counter boundary mismatch'
    }
    if ($weeklyBody.IndexOf($weeklyErrorState, [System.StringComparison]::Ordinal) -lt 0) {
      Add-Issue 'Weekly prompt error state boundary mismatch'
    }
    foreach ($baselineRequirement in @($weeklyBaselineMatch, $weeklyBaselineNoRepeat, $weeklyBaselineMismatch)) {
      if ($weeklyBody.IndexOf($baselineRequirement, [System.StringComparison]::Ordinal) -lt 0) {
        Add-Issue 'Weekly prompt baseline boundary mismatch'
        break
      }
    }
    if ($weeklyBody.IndexOf($weeklyBaselineNoStateContract, [System.StringComparison]::Ordinal) -lt 0) {
      Add-Issue 'Weekly prompt baseline state boundary mismatch'
    }
  }
}

function Test-PackagePromptManifest {
  if (-not (Test-Path -LiteralPath $packageManifestPath -PathType Leaf)) {
    Add-Issue 'Package manifest is missing'
    return
  }

  try {
    $packageManifest = Get-Content -Raw -Encoding UTF8 -LiteralPath $packageManifestPath | ConvertFrom-Json
  }
  catch {
    Add-Issue 'Package manifest JSON is invalid'
    return
  }

  foreach ($phase in @('marketing', 'final')) {
    $property = $packageManifest.PSObject.Properties[$phase]
    if ($null -eq $property -or $null -eq $property.Value) {
      Add-Issue "Package manifest phase is missing: $phase"
      continue
    }
    $entries = @($property.Value)
    foreach ($promptPath in $expectedPackagePromptPaths) {
      $matches = @($entries | Where-Object { $_ -is [string] -and [string]$_ -ceq $promptPath })
      if ($matches.Count -eq 0) {
        Add-Issue "Package manifest missing prompt in ${phase}: $promptPath"
      } elseif ($matches.Count -gt 1) {
        Add-Issue "Package manifest duplicates prompt in ${phase}: $promptPath"
      }
    }
  }

  $skeletonProperty = $packageManifest.PSObject.Properties['skeleton']
  if ($null -ne $skeletonProperty -and $null -ne $skeletonProperty.Value) {
    $skeletonEntries = @($skeletonProperty.Value)
    foreach ($promptPath in $expectedPackagePromptPaths) {
      if ($skeletonEntries -ccontains $promptPath) {
        Add-Issue "Package manifest skeleton must exclude prompt: $promptPath"
      }
    }
  }
}

function Get-ReparseAwareTreeEntries {
  param([string]$TreeRoot)

  $entries = @()
  $rootItem = Get-Item -LiteralPath $TreeRoot -Force -ErrorAction SilentlyContinue
  if ($null -eq $rootItem -or -not $rootItem.PSIsContainer) {
    return $entries
  }
  if (($rootItem.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) {
    return $entries
  }

  $pending = New-Object 'System.Collections.Generic.Stack[string]'
  $pending.Push($rootItem.FullName)
  while ($pending.Count -gt 0) {
    $current = $pending.Pop()
    try {
      $children = @(Get-ChildItem -LiteralPath $current -Force -ErrorAction Stop)
    }
    catch {
      if ($current -ieq $rootFullPath) {
        $relative = '.'
      } else {
        $relative = $current.Substring($rootPrefix.Length).Replace('\', '/')
      }
      Add-Issue "Cannot enumerate public package tree: $relative"
      continue
    }

    foreach ($child in $children) {
      $childFullPath = [System.IO.Path]::GetFullPath($child.FullName)
      if (($child.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) {
        if ($childFullPath -ieq $extensionFullPath) {
          $relative = '.'
          Add-Issue "Extension tree contains a reparse point: $relative"
        } elseif ($childFullPath.StartsWith($extensionPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
          $relative = $childFullPath.Substring($extensionPrefix.Length).Replace('\', '/')
          Add-Issue "Extension tree contains a reparse point: $relative"
        } else {
          $relative = $childFullPath.Substring($rootPrefix.Length).Replace('\', '/')
          Add-Issue "Public package tree contains a reparse point: $relative"
        }
        continue
      }

      $entries += $child
      if ($child.PSIsContainer) {
        $pending.Push($childFullPath)
      }
    }
  }

  return $entries
}

function Get-OverlayFrontmatter {
  param(
    [string]$Content,
    [string]$Label
  )

  if ($null -eq $Content) {
    return $null
  }

  $lines = $Content.Split([char]0x0A)
  if ($lines.Count -lt 3 -or $lines[0] -cne '---') {
    Add-Issue "Invalid overlay frontmatter: $Label"
    return $null
  }

  $closingIndex = -1
  for ($index = 1; $index -lt $lines.Count; $index++) {
    if ($lines[$index] -ceq '---') {
      $closingIndex = $index
      break
    }
  }
  if ($closingIndex -lt 0) {
    Add-Issue "Invalid overlay frontmatter: $Label"
    return $null
  }

  $fields = New-Object 'System.Collections.Generic.Dictionary[string,string]' -ArgumentList ([System.StringComparer]::Ordinal)
  for ($index = 1; $index -lt $closingIndex; $index++) {
    $line = [string]$lines[$index]
    if ([string]::IsNullOrWhiteSpace($line)) {
      continue
    }

    $match = [regex]::Match($line, '^(?<name>[A-Za-z_][A-Za-z0-9_]*):(?: (?<value>.*))?$')
    if (-not $match.Success) {
      Add-Issue "Invalid overlay frontmatter syntax in ${Label}: $line"
      continue
    }

    $name = $match.Groups['name'].Value
    if ($fields.ContainsKey($name)) {
      Add-Issue "Duplicate overlay frontmatter field: $name in $Label"
      continue
    }
    $fields[$name] = $match.Groups['value'].Value
  }

  return $fields
}

function Test-OverlayFrontmatterField {
  param(
    [object]$Fields,
    [string]$Name,
    [string]$Expected,
    [string]$Label
  )

  if ($null -eq $Fields) {
    return
  }
  if (-not $Fields.ContainsKey($Name)) {
    Add-Issue "Missing overlay frontmatter field: $Name in $Label"
    return
  }
  if ([string]$Fields[$Name] -cne $Expected) {
    Add-Issue "Invalid overlay frontmatter value shape: $Name in $Label"
  }
}

function Test-SyntheticFrontmatterContract {
  param(
    [string]$Content,
    [string]$Label,
    [System.Collections.Specialized.OrderedDictionary]$Expected
  )

  if ($null -eq $Content) {
    return
  }

  $fields = Get-OverlayFrontmatter -Content $Content -Label $Label
  if ($null -eq $fields) {
    return
  }

  foreach ($actualName in $fields.Keys) {
    if (-not (@($Expected.Keys) -ccontains [string]$actualName)) {
      Add-Issue "Invalid synthetic output field: $actualName in $Label"
    }
  }
  foreach ($name in $Expected.Keys) {
    if (-not $fields.ContainsKey($name) -or [string]$fields[$name] -cne [string]$Expected[$name]) {
      Add-Issue "Invalid synthetic output field: $name in $Label"
    }
  }
}

function Get-SyntheticTableRows {
  param(
    [string]$Content,
    [string]$IdPattern
  )

  if ($null -eq $Content) {
    return
  }

  foreach ($line in $Content.Split([char]0x0A)) {
    $cells = @(Get-NormalizedMarkdownTableCells -Line ([string]$line))
    if ($cells.Count -lt 2) {
      continue
    }
    $id = ([string]$cells[0]).Trim()
    if ([regex]::IsMatch($id, $IdPattern)) {
      Write-Output ([pscustomobject]@{
        Id = $id
        Cells = @($cells | ForEach-Object { ([string]$_).Trim() })
      })
    }
  }
}

function Get-SyntheticTableDataRows {
  param(
    [string]$Content,
    [string]$Label,
    [string]$Heading,
    [string]$ExpectedHeader
  )

  if ($null -eq $Content) {
    return
  }

  $section = Get-MarkdownSectionBody -Content $Content -Label $Label -Heading $Heading
  if ($null -eq $section) {
    return
  }

  $expectedHeaderCells = @(Get-NormalizedMarkdownTableCells -Line $ExpectedHeader | ForEach-Object { ([string]$_).Trim() })
  $lines = $section.Split([char]0x0A)
  $headerIndexes = @()
  for ($index = 0; $index -lt $lines.Count; $index++) {
    $cells = @(Get-NormalizedMarkdownTableCells -Line ([string]$lines[$index]) | ForEach-Object { ([string]$_).Trim() })
    if ($cells.Count -ne $expectedHeaderCells.Count) {
      continue
    }
    $matchesHeader = $true
    for ($cellIndex = 0; $cellIndex -lt $cells.Count; $cellIndex++) {
      if ([string]$cells[$cellIndex] -cne [string]$expectedHeaderCells[$cellIndex]) {
        $matchesHeader = $false
        break
      }
    }
    if ($matchesHeader) {
      $headerIndexes += $index
    }
  }

  if ($headerIndexes.Count -ne 1) {
    Add-Issue "Synthetic table header mismatch: $Label"
    return
  }

  $headerIndex = [int]$headerIndexes[0]
  if (($headerIndex + 1) -ge $lines.Count) {
    Add-Issue "Synthetic table separator mismatch: $Label"
    return
  }
  $separatorCells = @(Get-NormalizedMarkdownTableCells -Line ([string]$lines[$headerIndex + 1]) | ForEach-Object { ([string]$_).Trim() })
  if ($separatorCells.Count -ne $expectedHeaderCells.Count -or -not (Test-MarkdownTableDelimiterRow -Cells $separatorCells)) {
    Add-Issue "Synthetic table separator mismatch: $Label"
    return
  }

  for ($index = $headerIndex + 2; $index -lt $lines.Count; $index++) {
    $line = [string]$lines[$index]
    if ([string]::IsNullOrWhiteSpace($line)) {
      break
    }
    $cells = @(Get-NormalizedMarkdownTableCells -Line $line | ForEach-Object { ([string]$_).Trim() })
    if ($cells.Count -lt 2) {
      break
    }
    if ($cells.Count -ne $expectedHeaderCells.Count) {
      Add-Issue "Synthetic table row shape mismatch: $Label"
      continue
    }
    Write-Output ([pscustomobject]@{ Cells = @($cells) })
  }
}

function Test-AsciiIdentifierCharacter {
  param([char]$Character)

  $code = [int]$Character
  return (($code -ge 0x30 -and $code -le 0x39) -or ($code -ge 0x41 -and $code -le 0x5A) -or ($code -ge 0x61 -and $code -le 0x7A) -or $code -eq 0x5F)
}

function Get-MarkdownCharacterRunLength {
  param(
    [string]$Text,
    [int]$Start,
    [char]$Character
  )

  $length = 0
  while ($Start + $length -lt $Text.Length -and $Text[$Start + $length] -ceq $Character) {
    $length++
  }
  return $length
}

function Find-MarkdownClosingBracket {
  param(
    [string]$Text,
    [int]$OpenIndex
  )

  $depth = 0
  for ($index = $OpenIndex; $index -lt $Text.Length; $index++) {
    $character = $Text[$index]
    if ($character -ceq [char]0x5C -and $index + 1 -lt $Text.Length) {
      $index++
      continue
    }
    if ($character -ceq [char]0x5B) {
      $depth++
      continue
    }
    if ($character -ceq [char]0x5D) {
      $depth--
      if ($depth -eq 0) {
        return $index
      }
    }
  }
  return -1
}

function Find-MarkdownClosingParenthesis {
  param(
    [string]$Text,
    [int]$OpenIndex
  )

  $depth = 0
  $quoteCharacter = [char]0x00
  for ($index = $OpenIndex; $index -lt $Text.Length; $index++) {
    $character = $Text[$index]
    if ($character -ceq [char]0x5C -and $index + 1 -lt $Text.Length) {
      $index++
      continue
    }
    if ($quoteCharacter -cne [char]0x00) {
      if ($character -ceq $quoteCharacter) {
        $quoteCharacter = [char]0x00
      }
      continue
    }
    if ($character -ceq [char]0x22 -or $character -ceq [char]0x27) {
      $quoteCharacter = $character
      continue
    }
    if ($character -ceq [char]0x28) {
      $depth++
      continue
    }
    if ($character -ceq [char]0x29) {
      $depth--
      if ($depth -eq 0) {
        return $index
      }
    }
  }
  return -1
}

function Find-MarkdownClosingDelimiter {
  param(
    [string]$Text,
    [int]$Start,
    [char]$Character,
    [int]$Length,
    [bool]$ExactRun = $false
  )

  $index = $Start
  while ($index -lt $Text.Length) {
    if ($Text[$index] -ceq [char]0x5C -and $index + 1 -lt $Text.Length) {
      $index += 2
      continue
    }
    if ($Text[$index] -cne $Character) {
      $index++
      continue
    }

    $runLength = Get-MarkdownCharacterRunLength -Text $Text -Start $index -Character $Character
    $runMatches = $runLength -ge $Length
    if ($ExactRun) {
      $runMatches = $runLength -eq $Length
    }
    if ($runMatches) {
      $after = $index + $Length
      if ($Character -cne [char]0x5F -or $after -ge $Text.Length -or -not (Test-AsciiIdentifierCharacter -Character $Text[$after])) {
        return $index
      }
    }
    $index += [Math]::Max(1, $runLength)
  }
  return -1
}

function Test-MarkdownReferenceTitleText {
  param([string]$Text)

  $trimmed = $Text.Trim()
  if ($trimmed.Length -lt 2) {
    return $false
  }
  $opening = $trimmed[0]
  if ($opening -ceq [char]0x28) {
    return (Find-MarkdownClosingParenthesis -Text $trimmed -OpenIndex 0) -eq ($trimmed.Length - 1)
  }
  if ($opening -cne [char]0x22 -and $opening -cne [char]0x27) {
    return $false
  }
  for ($index = 1; $index -lt $trimmed.Length; $index++) {
    if ($trimmed[$index] -ceq [char]0x5C -and $index + 1 -lt $trimmed.Length) {
      $index++
      continue
    }
    if ($trimmed[$index] -ceq $opening) {
      return $index -eq ($trimmed.Length - 1)
    }
  }
  return $false
}

function Get-MarkdownReferenceDestinationState {
  param([string]$Text)

  $trimmed = $Text.Trim()
  if ($trimmed.Length -eq 0 -or $trimmed[0] -ceq [char]0x22 -or $trimmed[0] -ceq [char]0x27 -or $trimmed[0] -ceq [char]0x28) {
    return 'Invalid'
  }

  $destinationEnd = 0
  if ($trimmed[0] -ceq [char]0x3C) {
    $destinationEnd = $trimmed.IndexOf([char]0x3E, 1)
    if ($destinationEnd -lt 1) {
      return 'Invalid'
    }
    $destinationEnd++
  } else {
    while ($destinationEnd -lt $trimmed.Length -and -not [char]::IsWhiteSpace($trimmed[$destinationEnd])) {
      $destinationEnd++
    }
  }
  if ($destinationEnd -eq 0) {
    return 'Invalid'
  }

  $remainder = $trimmed.Substring($destinationEnd).Trim()
  if ($remainder.Length -eq 0) {
    return 'MaybeTitle'
  }
  if (Test-MarkdownReferenceTitleText -Text $remainder) {
    return 'Complete'
  }
  return 'Invalid'
}

function Get-MarkdownReferenceDefinitionStart {
  param([string]$Line)

  $match = [regex]::Match($Line, '^[ ]{0,3}(?:(?:[-+*]|[0-9]{1,9}[.)])[ ]{1,4})?\[(?:\x5C[^\r\n]|[^\]\x5C\r\n])+\]:[ \t]*(?<rest>.*)\z')
  if (-not $match.Success) {
    return $null
  }
  $remainder = $match.Groups['rest'].Value
  if ([string]::IsNullOrWhiteSpace($remainder)) {
    return [pscustomobject]@{ State = 'NeedDestination' }
  }
  $state = Get-MarkdownReferenceDestinationState -Text $remainder
  if ($state -ceq 'Invalid') {
    return $null
  }
  return [pscustomobject]@{ State = $state }
}

function Get-MarkdownReferenceContinuationState {
  param([string]$Line)

  $match = [regex]::Match($Line, '^ {0,3}(?<content>\S.*)\z')
  if (-not $match.Success) {
    return 'Invalid'
  }
  return (Get-MarkdownReferenceDestinationState -Text $match.Groups['content'].Value)
}

function Test-MarkdownReferenceDefinition {
  param([string]$Line)

  return $null -ne (Get-MarkdownReferenceDefinitionStart -Line $Line)
}

function Test-AsciiHtmlNameStart {
  param([char]$Character)

  $code = [int]$Character
  return (($code -ge 0x41 -and $code -le 0x5A) -or ($code -ge 0x61 -and $code -le 0x7A))
}

function Test-AsciiHtmlNameCharacter {
  param([char]$Character)

  $code = [int]$Character
  return ((Test-AsciiHtmlNameStart -Character $Character) -or ($code -ge 0x30 -and $code -le 0x39) -or $code -eq 0x2D -or $code -eq 0x3A)
}

function Find-RawHtmlTagEnd {
  param(
    [string]$Text,
    [int]$Start
  )

  if ($Start -lt 0 -or $Start -ge $Text.Length -or $Text[$Start] -cne [char]0x3C) {
    return -1
  }
  $nameStart = $Start + 1
  if ($nameStart -lt $Text.Length -and $Text[$nameStart] -ceq [char]0x2F) {
    $nameStart++
  }
  if ($nameStart -ge $Text.Length -or -not (Test-AsciiHtmlNameStart -Character $Text[$nameStart])) {
    return -1
  }

  $index = $nameStart + 1
  while ($index -lt $Text.Length -and (Test-AsciiHtmlNameCharacter -Character $Text[$index])) {
    $index++
  }
  if ($index -lt $Text.Length -and -not [char]::IsWhiteSpace($Text[$index]) -and $Text[$index] -cne [char]0x2F -and $Text[$index] -cne [char]0x3E) {
    return -1
  }
  $quoteCharacter = [char]0x00
  while ($index -lt $Text.Length) {
    $character = $Text[$index]
    if ($quoteCharacter -cne [char]0x00) {
      if ($character -ceq $quoteCharacter) {
        $quoteCharacter = [char]0x00
      }
      $index++
      continue
    }
    if ($character -ceq [char]0x22 -or $character -ceq [char]0x27) {
      $quoteCharacter = $character
      $index++
      continue
    }
    if ($character -ceq [char]0x3E) {
      return $index
    }
    $index++
  }
  return -1
}

function Get-RawHtmlAttributeValues {
  param([string]$TagContent)

  $values = New-Object System.Collections.ArrayList
  $index = 0
  if ($index -lt $TagContent.Length -and $TagContent[$index] -ceq [char]0x2F) {
    $index++
  }
  while ($index -lt $TagContent.Length -and (Test-AsciiHtmlNameCharacter -Character $TagContent[$index])) {
    $index++
  }

  while ($index -lt $TagContent.Length) {
    while ($index -lt $TagContent.Length -and [char]::IsWhiteSpace($TagContent[$index])) {
      $index++
    }
    if ($index -ge $TagContent.Length -or $TagContent[$index] -ceq [char]0x2F) {
      break
    }
    $attributeStart = $index
    while ($index -lt $TagContent.Length -and -not [char]::IsWhiteSpace($TagContent[$index]) -and $TagContent[$index] -cne [char]0x3D -and $TagContent[$index] -cne [char]0x2F) {
      $index++
    }
    if ($index -eq $attributeStart) {
      $index++
      continue
    }
    while ($index -lt $TagContent.Length -and [char]::IsWhiteSpace($TagContent[$index])) {
      $index++
    }
    if ($index -ge $TagContent.Length -or $TagContent[$index] -cne [char]0x3D) {
      continue
    }
    $index++
    while ($index -lt $TagContent.Length -and [char]::IsWhiteSpace($TagContent[$index])) {
      $index++
    }
    if ($index -ge $TagContent.Length) {
      break
    }
    if ($TagContent[$index] -ceq [char]0x22 -or $TagContent[$index] -ceq [char]0x27) {
      $quoteCharacter = $TagContent[$index]
      $valueStart = $index + 1
      $index = $valueStart
      while ($index -lt $TagContent.Length -and $TagContent[$index] -cne $quoteCharacter) {
        $index++
      }
      [void]$values.Add($TagContent.Substring($valueStart, $index - $valueStart))
      if ($index -lt $TagContent.Length) {
        $index++
      }
      continue
    }
    $valueStart = $index
    while ($index -lt $TagContent.Length -and -not [char]::IsWhiteSpace($TagContent[$index]) -and $TagContent[$index] -cne [char]0x2F) {
      $index++
    }
    [void]$values.Add($TagContent.Substring($valueStart, $index - $valueStart))
  }

  foreach ($value in $values) {
    Write-Output ([string]$value)
  }
}

function Get-RawHtmlProjection {
  param([string]$Text)

  $builder = New-Object System.Text.StringBuilder
  $attributeValues = New-Object System.Collections.ArrayList
  $index = 0
  while ($index -lt $Text.Length) {
    if ($Text[$index] -ceq [char]0x3C) {
      $tagEnd = Find-RawHtmlTagEnd -Text $Text -Start $index
      if ($tagEnd -ge 0) {
        $tagContent = $Text.Substring($index + 1, $tagEnd - $index - 1)
        foreach ($value in @(Get-RawHtmlAttributeValues -TagContent $tagContent)) {
          [void]$attributeValues.Add([string]$value)
        }
        $index = $tagEnd + 1
        continue
      }
    }
    [void]$builder.Append($Text[$index])
    $index++
  }

  return [pscustomobject]@{
    Text = $builder.ToString()
    AttributeValues = @($attributeValues)
  }
}

function Get-MarkdownInlineProjectionCore {
  param(
    [string]$Text,
    [bool]$StripMatchingQuotes
  )

  $builder = New-Object System.Text.StringBuilder
  $index = 0
  while ($index -lt $Text.Length) {
    $character = $Text[$index]

    if ($character -ceq [char]0x5C -and $index + 1 -lt $Text.Length) {
      [void]$builder.Append($Text[$index + 1])
      $index += 2
      continue
    }

    $isImage = $character -ceq [char]0x21 -and $index + 1 -lt $Text.Length -and $Text[$index + 1] -ceq [char]0x5B
    $isLabel = $character -ceq [char]0x5B
    if ($isImage -or $isLabel) {
      $openIndex = $index
      if ($isImage) {
        $openIndex++
      }
      $labelEnd = Find-MarkdownClosingBracket -Text $Text -OpenIndex $openIndex
      if ($labelEnd -ge 0) {
        $labelStart = $openIndex + 1
        $label = $Text.Substring($labelStart, $labelEnd - $labelStart)
        $afterLabel = $labelEnd + 1
        $consumedEnd = $labelEnd
        if ($afterLabel -lt $Text.Length -and $Text[$afterLabel] -ceq [char]0x28) {
          $destinationEnd = Find-MarkdownClosingParenthesis -Text $Text -OpenIndex $afterLabel
          if ($destinationEnd -ge 0) {
            $consumedEnd = $destinationEnd
          }
        } elseif ($afterLabel -lt $Text.Length -and $Text[$afterLabel] -ceq [char]0x5B) {
          $referenceEnd = Find-MarkdownClosingBracket -Text $Text -OpenIndex $afterLabel
          if ($referenceEnd -ge 0) {
            $consumedEnd = $referenceEnd
          }
        }

        $labelProjection = Get-MarkdownInlineProjectionCore -Text $label -StripMatchingQuotes $StripMatchingQuotes
        [void]$builder.Append($labelProjection)
        $index = $consumedEnd + 1
        continue
      }
    }

    if ($character -ceq [char]0x60) {
      $tickLength = Get-MarkdownCharacterRunLength -Text $Text -Start $index -Character $character
      $closingIndex = Find-MarkdownClosingDelimiter -Text $Text -Start ($index + $tickLength) -Character $character -Length $tickLength -ExactRun $true
      if ($closingIndex -ge 0) {
        [void]$builder.Append($Text.Substring($index + $tickLength, $closingIndex - $index - $tickLength))
        $index = $closingIndex + $tickLength
        continue
      }
    }

    if ($character -ceq [char]0x2A -or $character -ceq [char]0x5F) {
      $runLength = Get-MarkdownCharacterRunLength -Text $Text -Start $index -Character $character
      $delimiterLength = 1
      if ($runLength -ge 2) {
        $delimiterLength = 2
      }
      $previousIsIdentifier = $index -gt 0 -and (Test-AsciiIdentifierCharacter -Character $Text[$index - 1])
      $innerStart = $index + $delimiterLength
      if ($innerStart -lt $Text.Length -and -not [char]::IsWhiteSpace($Text[$innerStart]) -and ($character -cne [char]0x5F -or -not $previousIsIdentifier)) {
        $closingIndex = Find-MarkdownClosingDelimiter -Text $Text -Start $innerStart -Character $character -Length $delimiterLength
        if ($closingIndex -ge 0) {
          $inner = $Text.Substring($innerStart, $closingIndex - $innerStart)
          $innerProjection = Get-MarkdownInlineProjectionCore -Text $inner -StripMatchingQuotes $StripMatchingQuotes
          [void]$builder.Append($innerProjection)
          $index = $closingIndex + $delimiterLength
          continue
        }
      }
    }

    if ($StripMatchingQuotes -and ($character -ceq [char]0x22 -or $character -ceq [char]0x27)) {
      $previousIsIdentifier = $index -gt 0 -and (Test-AsciiIdentifierCharacter -Character $Text[$index - 1])
      if (-not $previousIsIdentifier -and $index + 1 -lt $Text.Length -and -not [char]::IsWhiteSpace($Text[$index + 1])) {
        $closingIndex = Find-MarkdownClosingDelimiter -Text $Text -Start ($index + 1) -Character $character -Length 1
        if ($closingIndex -ge 0) {
          $inner = $Text.Substring($index + 1, $closingIndex - $index - 1)
          $innerProjection = Get-MarkdownInlineProjectionCore -Text $inner -StripMatchingQuotes $StripMatchingQuotes
          [void]$builder.Append($innerProjection)
          $index = $closingIndex + 1
          continue
        }
      }
    }

    [void]$builder.Append($character)
    $index++
  }

  return $builder.ToString()
}

function Split-MarkdownTableCells {
  param(
    [string]$Line,
    [bool]$ForceTable = $false
  )

  $trimmed = $Line.Trim()
  $leadingBoundary = $trimmed.Length -gt 0 -and $trimmed[0] -ceq [char]0x7C
  $trailingBoundary = $false
  if ($trimmed.Length -gt 0 -and $trimmed[$trimmed.Length - 1] -ceq [char]0x7C) {
    $backslashCount = 0
    $probe = $trimmed.Length - 2
    while ($probe -ge 0 -and $trimmed[$probe] -ceq [char]0x5C) {
      $backslashCount++
      $probe--
    }
    $trailingBoundary = ($backslashCount % 2) -eq 0
  }
  if (-not $ForceTable -and -not $leadingBoundary -and -not $trailingBoundary) {
    Write-Output $Line
    return
  }

  $cells = New-Object System.Collections.ArrayList
  $builder = New-Object System.Text.StringBuilder
  $codeTickLength = 0
  $index = 0
  while ($index -lt $Line.Length) {
    $character = $Line[$index]
    if ($character -ceq [char]0x5C -and $index + 1 -lt $Line.Length) {
      [void]$builder.Append($character)
      [void]$builder.Append($Line[$index + 1])
      $index += 2
      continue
    }
    if ($character -ceq [char]0x60) {
      $runLength = Get-MarkdownCharacterRunLength -Text $Line -Start $index -Character $character
      if ($codeTickLength -eq 0) {
        $closingIndex = Find-MarkdownClosingDelimiter -Text $Line -Start ($index + $runLength) -Character $character -Length $runLength -ExactRun $true
        if ($closingIndex -ge 0) {
          $codeTickLength = $runLength
        }
      } elseif ($runLength -eq $codeTickLength) {
        $codeTickLength = 0
      }
      [void]$builder.Append($Line.Substring($index, $runLength))
      $index += $runLength
      continue
    }
    if ($character -ceq [char]0x7C -and $codeTickLength -eq 0) {
      [void]$cells.Add($builder.ToString())
      $builder.Length = 0
      $index++
      continue
    }
    [void]$builder.Append($character)
    $index++
  }
  [void]$cells.Add($builder.ToString())
  foreach ($cell in $cells) {
    Write-Output ([string]$cell)
  }
}

function Get-NormalizedMarkdownTableCells {
  param([string]$Line)

  $cells = @(Split-MarkdownTableCells -Line $Line -ForceTable $true)
  $start = 0
  $end = $cells.Count - 1
  if ($start -le $end -and [string]::IsNullOrWhiteSpace([string]$cells[$start])) {
    $start++
  }
  if ($end -ge $start -and [string]::IsNullOrWhiteSpace([string]$cells[$end])) {
    $end--
  }
  for ($index = $start; $index -le $end; $index++) {
    Write-Output ([string]$cells[$index])
  }
}

function Test-MarkdownTableDelimiterRow {
  param([string[]]$Cells)

  if ($Cells.Count -lt 2) {
    return $false
  }
  foreach ($cell in $Cells) {
    if (-not [regex]::IsMatch(([string]$cell).Trim(), '^:?-{3,}:?\z')) {
      return $false
    }
  }
  return $true
}

function Get-MarkdownSafetyTableRowMap {
  param([string[]]$Lines)

  $tableRows = @{}
  for ($index = 1; $index -lt $Lines.Count; $index++) {
    $delimiterCells = @(Get-NormalizedMarkdownTableCells -Line ([string]$Lines[$index]))
    if (-not (Test-MarkdownTableDelimiterRow -Cells $delimiterCells)) {
      continue
    }
    $headerCells = @(Get-NormalizedMarkdownTableCells -Line ([string]$Lines[$index - 1]))
    if ($headerCells.Count -lt 2 -or $headerCells.Count -ne $delimiterCells.Count) {
      continue
    }
    $tableRows[$index - 1] = $true
    $tableRows[$index] = $true
    for ($bodyIndex = $index + 1; $bodyIndex -lt $Lines.Count; $bodyIndex++) {
      if ([string]::IsNullOrWhiteSpace([string]$Lines[$bodyIndex])) {
        break
      }
      $bodyCells = @(Get-NormalizedMarkdownTableCells -Line ([string]$Lines[$bodyIndex]))
      if ($bodyCells.Count -lt 2) {
        break
      }
      $tableRows[$bodyIndex] = $true
    }
  }
  return $tableRows
}

function Get-SafetyInlineProjection {
  param(
    [string]$Segment,
    [bool]$IsTableCell = $false,
    [bool]$SuppressReferenceDefinition = $true
  )

  if ($SuppressReferenceDefinition -and -not $IsTableCell -and (Test-MarkdownReferenceDefinition -Line $Segment)) {
    return ''
  }
  $htmlProjection = Get-RawHtmlProjection -Text $Segment
  return (Get-MarkdownInlineProjectionCore -Text ([string]$htmlProjection.Text) -StripMatchingQuotes $true)
}

function Get-ProtectedAssignments {
  param(
    [string]$ProjectedCell,
    [AllowNull()]
    [string]$AdjacentValueCell,
    [bool]$HasAdjacentValueCell = $false
  )

  $assignments = New-Object System.Collections.ArrayList
  $protectedNames = @('user_approved', 'external_action')
  $index = 0
  while ($index -lt $ProjectedCell.Length) {
    $matchedName = $null
    foreach ($name in $protectedNames) {
      if ($index + $name.Length -gt $ProjectedCell.Length) {
        continue
      }
      if ([string]::CompareOrdinal($ProjectedCell, $index, $name, 0, $name.Length) -ne 0) {
        continue
      }
      $beforeValid = $index -eq 0 -or -not (Test-AsciiIdentifierCharacter -Character $ProjectedCell[$index - 1])
      $afterIndex = $index + $name.Length
      $afterValid = $afterIndex -ge $ProjectedCell.Length -or -not (Test-AsciiIdentifierCharacter -Character $ProjectedCell[$afterIndex])
      if ($beforeValid -and $afterValid) {
        $matchedName = $name
        break
      }
    }

    if ($null -eq $matchedName) {
      $index++
      continue
    }

    $delimiterIndex = $index + $matchedName.Length
    while ($delimiterIndex -lt $ProjectedCell.Length -and ($ProjectedCell[$delimiterIndex] -ceq [char]0x20 -or $ProjectedCell[$delimiterIndex] -ceq [char]0x09)) {
      $delimiterIndex++
    }
    if ($delimiterIndex -lt $ProjectedCell.Length -and $ProjectedCell[$delimiterIndex] -ceq [char]0x3A) {
      [void]$assignments.Add([pscustomobject]@{
        Name = $matchedName
        ValueText = $ProjectedCell.Substring($delimiterIndex + 1)
        Kind = 'colon'
      })
    }
    $index += $matchedName.Length
  }

  if ($HasAdjacentValueCell) {
    $trimmedKey = $ProjectedCell.Trim()
    foreach ($name in $protectedNames) {
      if ($trimmedKey -ceq $name) {
        [void]$assignments.Add([pscustomobject]@{
          Name = $name
          ValueText = $AdjacentValueCell
          Kind = 'table'
        })
      }
    }
  }

  foreach ($assignment in $assignments) {
    Write-Output $assignment
  }
}

function Test-ExactSafetyScalar {
  param([psobject]$Assignment)

  $safeValue = $null
  if ($Assignment.Name -ceq 'user_approved') {
    $safeValue = 'false'
  } elseif ($Assignment.Name -ceq 'external_action') {
    $safeValue = 'none'
  } else {
    return $false
  }

  $value = ([string]$Assignment.ValueText).Trim()
  if (-not $value.StartsWith($safeValue, [System.StringComparison]::Ordinal)) {
    return $false
  }
  $suffix = $value.Substring($safeValue.Length).Trim()
  if ($suffix.Length -eq 0) {
    return $true
  }
  if ($suffix.EndsWith('-->', [System.StringComparison]::Ordinal)) {
    $suffix = $suffix.Substring(0, $suffix.Length - 3).Trim()
  }
  if ($suffix.Length -eq 0) {
    return $true
  }

  foreach ($character in $suffix.ToCharArray()) {
    $code = [int]$character
    $isTerminal = $code -in @(0x21, 0x22, 0x27, 0x29, 0x2C, 0x2E, 0x3B, 0x3F, 0x5D, 0x7D, 0x3001, 0x3002, 0xFF01, 0xFF0C, 0xFF1B, 0xFF1F)
    if (-not $isTerminal) {
      return $false
    }
  }
  return $true
}

function Test-OverlaySafetyFields {
  param(
    [string]$Content,
    [string]$Label
  )

  if ($null -eq $Content) {
    return
  }

  $messages = @{
    user_approved = "Overlay template must keep user_approved false: $Label"
    external_action = "Overlay template must keep external_action none: $Label"
  }
  $reported = @{}
  $lines = @($Content.Split([char]0x0A))
  $tableRows = Get-MarkdownSafetyTableRowMap -Lines $lines
  for ($lineIndex = 0; $lineIndex -lt $lines.Count; $lineIndex++) {
    $line = [string]$lines[$lineIndex]
    $inTableContext = $tableRows.ContainsKey($lineIndex)
    $cells = @(Split-MarkdownTableCells -Line $line -ForceTable $inTableContext)
    $isTableLine = $inTableContext -or $cells.Count -gt 1
    $projectedCells = @()
    foreach ($cell in $cells) {
      $projectedCells += ,(Get-SafetyInlineProjection -Segment ([string]$cell) -IsTableCell $isTableLine)
    }

    for ($cellIndex = 0; $cellIndex -lt $projectedCells.Count; $cellIndex++) {
      $hasAdjacent = $isTableLine -and $cellIndex + 1 -lt $projectedCells.Count
      $adjacentValue = $null
      if ($hasAdjacent) {
        $adjacentValue = [string]$projectedCells[$cellIndex + 1]
      }
      $assignments = @(Get-ProtectedAssignments -ProjectedCell ([string]$projectedCells[$cellIndex]) -AdjacentValueCell $adjacentValue -HasAdjacentValueCell $hasAdjacent)
      foreach ($assignment in $assignments) {
        if (-not (Test-ExactSafetyScalar -Assignment $assignment) -and -not $reported.ContainsKey($assignment.Name)) {
          Add-Issue ([string]$messages[$assignment.Name])
          $reported[$assignment.Name] = $true
        }
      }
    }

    foreach ($cell in $cells) {
      $htmlProjection = Get-RawHtmlProjection -Text ([string]$cell)
      foreach ($attributeValue in @($htmlProjection.AttributeValues)) {
        $projectedAttribute = Get-SafetyInlineProjection -Segment ([string]$attributeValue) -SuppressReferenceDefinition $false
        foreach ($assignment in @(Get-ProtectedAssignments -ProjectedCell $projectedAttribute)) {
          if (-not (Test-ExactSafetyScalar -Assignment $assignment) -and -not $reported.ContainsKey($assignment.Name)) {
            Add-Issue ([string]$messages[$assignment.Name])
            $reported[$assignment.Name] = $true
          }
        }
      }
    }
  }
}

function Expand-MarkdownIndent {
  param([string]$Line)

  $builder = New-Object System.Text.StringBuilder
  $column = 0
  foreach ($character in $Line.ToCharArray()) {
    if ($character -ceq [char]0x09) {
      $spaces = 4 - ($column % 4)
      [void]$builder.Append(([string][char]0x20) * $spaces)
      $column += $spaces
      continue
    }
    [void]$builder.Append($character)
    $column++
  }
  return $builder.ToString()
}

function Parse-MarkdownContainers {
  param([string]$Line)

  $expanded = Expand-MarkdownIndent -Line $Line.TrimEnd([char]0x0D)
  $position = 0
  $quoteDepth = 0
  while ($position -lt $expanded.Length) {
    $probe = $position
    $spaces = 0
    while ($probe -lt $expanded.Length -and $expanded[$probe] -ceq [char]0x20 -and $spaces -lt 3) {
      $probe++
      $spaces++
    }
    if ($probe -ge $expanded.Length -or $expanded[$probe] -cne [char]0x3E) {
      break
    }
    $position = $probe + 1
    if ($position -lt $expanded.Length -and $expanded[$position] -ceq [char]0x20) {
      $position++
    }
    $quoteDepth++
  }

  $contentStart = $position
  $leadingIndent = 0
  while ($contentStart + $leadingIndent -lt $expanded.Length -and $expanded[$contentStart + $leadingIndent] -ceq [char]0x20) {
    $leadingIndent++
  }

  $hasListMarker = $false
  $listMarkerLength = 0
  $listContentIndent = $null
  $listContent = $null
  $markerStart = $contentStart + $leadingIndent
  if ($markerStart -lt $expanded.Length) {
    $markerCharacter = $expanded[$markerStart]
    if ($markerCharacter -ceq [char]0x2D -or $markerCharacter -ceq [char]0x2B -or $markerCharacter -ceq [char]0x2A) {
      $listMarkerLength = 1
    } elseif ([int]$markerCharacter -ge 0x30 -and [int]$markerCharacter -le 0x39) {
      $digitCount = 0
      while ($markerStart + $digitCount -lt $expanded.Length -and $digitCount -lt 9) {
        $digitCode = [int]$expanded[$markerStart + $digitCount]
        if ($digitCode -lt 0x30 -or $digitCode -gt 0x39) {
          break
        }
        $digitCount++
      }
      if ($digitCount -gt 0 -and $markerStart + $digitCount -lt $expanded.Length) {
        $terminator = $expanded[$markerStart + $digitCount]
        if ($terminator -ceq [char]0x2E -or $terminator -ceq [char]0x29) {
          $listMarkerLength = $digitCount + 1
        }
      }
    }
  }

  if ($listMarkerLength -gt 0) {
    $paddingStart = $markerStart + $listMarkerLength
    $paddingLength = 0
    while ($paddingStart + $paddingLength -lt $expanded.Length -and $expanded[$paddingStart + $paddingLength] -ceq [char]0x20 -and $paddingLength -lt 4) {
      $paddingLength++
    }
    if ($paddingLength -gt 0) {
      $hasListMarker = $true
      $listContentIndent = $leadingIndent + $listMarkerLength + $paddingLength
      $listContentStart = $paddingStart + $paddingLength
      $listContent = $expanded.Substring($listContentStart)
    }
  }

  return [pscustomobject]@{
    ExpandedLine = $expanded
    QuoteDepth = $quoteDepth
    QuoteContentStart = $contentStart
    ContainerContent = $expanded.Substring($contentStart)
    LeadingIndent = $leadingIndent
    ContentColumn = $contentStart + $leadingIndent
    IsBlank = [string]::IsNullOrWhiteSpace($expanded.Substring($contentStart))
    HasListMarker = $hasListMarker
    ListMarkerLength = $listMarkerLength
    ListContentIndent = $listContentIndent
    ListContent = $listContent
  }
}

function New-MarkdownBlockContext {
  param([int]$QuoteDepth)

  return [pscustomobject]@{
    QuoteDepth = $QuoteDepth
    ActiveListContentIndent = $null
    InIndentedCode = $false
    IndentedCodeMinimum = 4
    CanStartIndentedCode = $true
  }
}

function Get-MarkdownBlockContext {
  param(
    [hashtable]$Contexts,
    [int]$QuoteDepth
  )

  $key = [string]$QuoteDepth
  if (-not $Contexts.ContainsKey($key)) {
    $Contexts[$key] = New-MarkdownBlockContext -QuoteDepth $QuoteDepth
  }
  return $Contexts[$key]
}

function Test-MarkdownListMarkerAllowed {
  param(
    [psobject]$Context,
    [psobject]$ParsedLine
  )

  if (-not $ParsedLine.HasListMarker) {
    return $false
  }
  $leading = [int]$ParsedLine.LeadingIndent
  if ($leading -le 3) {
    return $true
  }
  if ($null -ne $Context.ActiveListContentIndent -and $leading -ge [int]$Context.ActiveListContentIndent -and $leading -lt ([int]$Context.ActiveListContentIndent + 4)) {
    return $true
  }
  return $false
}

function Get-MarkdownFenceCandidate {
  param(
    [psobject]$ParsedLine,
    [psobject]$Context
  )

  $candidate = $null
  $indentMinimum = 0
  $indentMaximum = 3
  if (Test-MarkdownListMarkerAllowed -Context $Context -ParsedLine $ParsedLine) {
    $candidate = [string]$ParsedLine.ListContent
    $indentMinimum = [int]$ParsedLine.ListContentIndent
    $indentMaximum = $indentMinimum + 3
  } else {
    $leading = [int]$ParsedLine.LeadingIndent
    if ($null -ne $Context.ActiveListContentIndent -and $leading -ge [int]$Context.ActiveListContentIndent -and $leading -le ([int]$Context.ActiveListContentIndent + 3)) {
      $indentMinimum = [int]$Context.ActiveListContentIndent
      $indentMaximum = $indentMinimum + 3
    } elseif ($leading -gt 3) {
      return $null
    }
    $candidate = $ParsedLine.ContainerContent.Substring($leading)
  }

  $match = [regex]::Match($candidate, '^(?<marker>\x60{3,}|~{3,})(?<info>.*)\z')
  if (-not $match.Success) {
    return $null
  }
  $marker = $match.Groups['marker'].Value
  $character = $marker[0]
  if ($character -ceq [char]0x60 -and $match.Groups['info'].Value.IndexOf([char]0x60) -ge 0) {
    return $null
  }
  return [pscustomobject]@{
    Character = $character
    Length = $marker.Length
    IndentMinimum = $indentMinimum
    IndentMaximum = $indentMaximum
  }
}

function Test-MarkdownFenceClose {
  param(
    [psobject]$ParsedLine,
    [psobject]$Fence
  )

  $leading = [int]$ParsedLine.LeadingIndent
  if ($leading -lt [int]$Fence.IndentMinimum -or $leading -gt [int]$Fence.IndentMaximum) {
    return $false
  }
  $content = $ParsedLine.ContainerContent.Substring($leading)
  $markerLength = Get-MarkdownCharacterRunLength -Text $content -Start 0 -Character ([char]$Fence.Character)
  if ($markerLength -lt [int]$Fence.Length) {
    return $false
  }
  return [string]::IsNullOrWhiteSpace($content.Substring($markerLength))
}

function Classify-MarkdownBlock {
  param(
    [psobject]$Context,
    [psobject]$ParsedLine,
    [AllowNull()]
    [psobject]$ActiveFence,
    [bool]$EnteredContainer
  )

  if ($null -ne $ActiveFence) {
    if ([int]$ParsedLine.QuoteDepth -lt [int]$ActiveFence.QuoteDepth) {
      return [pscustomobject]@{ Kind = 'FenceOutdent'; Fence = $null; Minimum = 0 }
    }
    if ([int]$ParsedLine.QuoteDepth -gt [int]$ActiveFence.QuoteDepth) {
      return [pscustomobject]@{ Kind = 'HiddenFence'; Fence = $null; Minimum = 0 }
    }
    if (-not $ParsedLine.IsBlank -and [int]$ActiveFence.IndentMinimum -gt 0 -and [int]$ParsedLine.LeadingIndent -lt [int]$ActiveFence.IndentMinimum) {
      return [pscustomobject]@{ Kind = 'FenceOutdent'; Fence = $null; Minimum = 0 }
    }
    if (Test-MarkdownFenceClose -ParsedLine $ParsedLine -Fence $ActiveFence) {
      return [pscustomobject]@{ Kind = 'FenceClose'; Fence = $null; Minimum = 0 }
    }
    return [pscustomobject]@{ Kind = 'HiddenFence'; Fence = $null; Minimum = 0 }
  }

  if ($Context.InIndentedCode) {
    if ($ParsedLine.IsBlank -or [int]$ParsedLine.LeadingIndent -ge [int]$Context.IndentedCodeMinimum) {
      return [pscustomobject]@{ Kind = 'HiddenIndented'; Fence = $null; Minimum = [int]$Context.IndentedCodeMinimum }
    }
    return [pscustomobject]@{ Kind = 'IndentedOutdent'; Fence = $null; Minimum = 0 }
  }

  if ($ParsedLine.IsBlank) {
    return [pscustomobject]@{ Kind = 'Blank'; Fence = $null; Minimum = 0 }
  }

  $fence = Get-MarkdownFenceCandidate -ParsedLine $ParsedLine -Context $Context
  if ($null -ne $fence) {
    return [pscustomobject]@{ Kind = 'NewFence'; Fence = $fence; Minimum = 0 }
  }

  $minimum = 4
  if ($null -ne $Context.ActiveListContentIndent) {
    $minimum = [int]$Context.ActiveListContentIndent + 4
  }
  $listMarkerAllowed = Test-MarkdownListMarkerAllowed -Context $Context -ParsedLine $ParsedLine
  if (($Context.CanStartIndentedCode -or $EnteredContainer) -and -not $listMarkerAllowed -and [int]$ParsedLine.LeadingIndent -ge $minimum) {
    return [pscustomobject]@{ Kind = 'NewIndented'; Fence = $null; Minimum = $minimum }
  }

  return [pscustomobject]@{ Kind = 'Visible'; Fence = $null; Minimum = 0 }
}

function Remove-MarkdownHtmlComments {
  param(
    [string]$Text,
    [bool]$InComment
  )

  $builder = New-Object System.Text.StringBuilder
  $index = 0
  if ($InComment) {
    $commentEnd = $Text.IndexOf('-->', [System.StringComparison]::Ordinal)
    if ($commentEnd -lt 0) {
      return [pscustomobject]@{ Text = ''; InComment = $true }
    }
    $index = $commentEnd + 3
    $InComment = $false
  }

  while ($index -lt $Text.Length) {
    if ($Text[$index] -ceq [char]0x60) {
      $tickLength = Get-MarkdownCharacterRunLength -Text $Text -Start $index -Character ([char]0x60)
      $closingIndex = Find-MarkdownClosingDelimiter -Text $Text -Start ($index + $tickLength) -Character ([char]0x60) -Length $tickLength -ExactRun $true
      if ($closingIndex -lt 0) {
        [void]$builder.Append($Text.Substring($index))
        break
      }
      [void]$builder.Append($Text.Substring($index, $closingIndex + $tickLength - $index))
      $index = $closingIndex + $tickLength
      continue
    }

    if ($index + 4 -le $Text.Length -and $Text.Substring($index, 4) -ceq '<!--') {
      $commentEnd = $Text.IndexOf('-->', $index + 4, [System.StringComparison]::Ordinal)
      if ($commentEnd -lt 0) {
        $InComment = $true
        break
      }
      $index = $commentEnd + 3
      continue
    }

    [void]$builder.Append($Text[$index])
    $index++
  }

  return [pscustomobject]@{ Text = $builder.ToString(); InComment = $InComment }
}

function Get-MarkdownVisibleInlineText {
  param([string]$Line)

  if (Test-MarkdownReferenceDefinition -Line $Line) {
    return ''
  }
  $htmlProjection = Get-RawHtmlProjection -Text $Line
  return (Get-MarkdownInlineProjectionCore -Text ([string]$htmlProjection.Text) -StripMatchingQuotes $false)
}

function Test-MarkdownAtxHeadingLine {
  param([string]$Line)

  return [regex]::IsMatch($Line, '^ {0,3}#{1,6}(?:[ ]+|\z)')
}

function Test-MarkdownBlockBoundaryLine {
  param(
    [psobject]$Context,
    [psobject]$ParsedLine,
    [string]$VisibleLine
  )

  if (Test-MarkdownListMarkerAllowed -Context $Context -ParsedLine $ParsedLine) {
    return $true
  }
  $structuralLine = [string]$ParsedLine.ContainerContent
  if (Test-MarkdownAtxHeadingLine -Line $structuralLine) {
    return $true
  }
  if ([regex]::IsMatch($structuralLine, '^ {0,3}(?:=+|-+)[ ]*\z')) {
    return $true
  }
  if ([regex]::IsMatch($structuralLine, '^ {0,3}(?:(?:\*[ ]*){3,}|(?:-[ ]*){3,}|(?:_[ ]*){3,})\z')) {
    return $true
  }
  return $false
}

function Get-VisibleMarkdownContent {
  param([string]$Content)

  if ($null -eq $Content) {
    return $null
  }

  $lines = $Content.Split([char]0x0A)
  $visibleLines = New-Object System.Collections.ArrayList
  $contexts = @{}
  $activeFence = $null
  $activeHtmlComment = $null
  $activeReferenceDefinition = $null
  $previousQuoteDepth = 0
  $hasPreviousLine = $false

  foreach ($rawLine in $lines) {
    $parsedLine = Parse-MarkdownContainers -Line ([string]$rawLine)
    $enteredContainer = -not $hasPreviousLine -or [int]$parsedLine.QuoteDepth -ne $previousQuoteDepth
    $context = Get-MarkdownBlockContext -Contexts $contexts -QuoteDepth ([int]$parsedLine.QuoteDepth)
    if ($enteredContainer) {
      if ($hasPreviousLine) {
        $previousContext = Get-MarkdownBlockContext -Contexts $contexts -QuoteDepth $previousQuoteDepth
        $previousContext.InIndentedCode = $false
        $previousContext.IndentedCodeMinimum = 4
      }
      $context.ActiveListContentIndent = $null
      $context.InIndentedCode = $false
      $context.IndentedCodeMinimum = 4
      $context.CanStartIndentedCode = $true
    }

    $consumed = $false
    while (-not $consumed) {
      if ($null -eq $activeFence -and $null -ne $activeHtmlComment) {
        if ([int]$parsedLine.QuoteDepth -lt [int]$activeHtmlComment.QuoteDepth) {
          $activeHtmlComment = $null
          $context.CanStartIndentedCode = $true
          $enteredContainer = $true
          continue
        }
        $commentResult = Remove-MarkdownHtmlComments -Text ([string]$parsedLine.ContainerContent) -InComment $true
        if ($commentResult.InComment) {
          [void]$visibleLines.Add('')
          $context.CanStartIndentedCode = $true
          $consumed = $true
          continue
        }
        $activeHtmlComment = $null
        if ([string]::IsNullOrWhiteSpace($commentResult.Text)) {
          [void]$visibleLines.Add('')
          $context.CanStartIndentedCode = $true
          $consumed = $true
          continue
        }
        $remainingLine = Parse-MarkdownContainers -Line ([string]$commentResult.Text)
        $remainingLine.QuoteDepth = $parsedLine.QuoteDepth
        $parsedLine = $remainingLine
      }

      if ($null -eq $activeFence -and $null -eq $activeHtmlComment -and $null -ne $activeReferenceDefinition) {
        if ([int]$parsedLine.QuoteDepth -ne [int]$activeReferenceDefinition.QuoteDepth) {
          $activeReferenceDefinition = $null
          $context.CanStartIndentedCode = $true
          continue
        }
        if ($activeReferenceDefinition.State -ceq 'NeedDestination') {
          $continuationState = Get-MarkdownReferenceContinuationState -Line ([string]$parsedLine.ContainerContent)
          if ($continuationState -ceq 'Invalid') {
            $activeReferenceDefinition = $null
            $context.CanStartIndentedCode = $true
            continue
          }
          if ($continuationState -ceq 'Complete') {
            $activeReferenceDefinition = $null
          } else {
            $activeReferenceDefinition.State = 'MaybeTitle'
          }
          [void]$visibleLines.Add('')
          $context.CanStartIndentedCode = $true
          $consumed = $true
          continue
        }
        $isTitleContinuation = Test-MarkdownReferenceTitleText -Text ([string]$parsedLine.ContainerContent)
        if ($activeReferenceDefinition.State -ceq 'MaybeTitle' -and $isTitleContinuation) {
          $activeReferenceDefinition = $null
          [void]$visibleLines.Add('')
          $context.CanStartIndentedCode = $true
          $consumed = $true
          continue
        }
        $activeReferenceDefinition = $null
        $context.CanStartIndentedCode = $true
        continue
      }

      if (-not $context.InIndentedCode -and $null -ne $context.ActiveListContentIndent -and -not $parsedLine.IsBlank) {
        if ([int]$parsedLine.LeadingIndent -lt [int]$context.ActiveListContentIndent) {
          $context.ActiveListContentIndent = $null
        }
      }

      $classification = Classify-MarkdownBlock -Context $context -ParsedLine $parsedLine -ActiveFence $activeFence -EnteredContainer $enteredContainer
      switch ($classification.Kind) {
        'FenceOutdent' {
          $openingContext = Get-MarkdownBlockContext -Contexts $contexts -QuoteDepth ([int]$activeFence.QuoteDepth)
          $openingContext.CanStartIndentedCode = $true
          $openingContext.ActiveListContentIndent = $null
          $activeFence = $null
          $context.CanStartIndentedCode = $true
          $enteredContainer = $true
          continue
        }
        'HiddenFence' {
          [void]$visibleLines.Add('')
          $consumed = $true
          continue
        }
        'FenceClose' {
          $openingContext = Get-MarkdownBlockContext -Contexts $contexts -QuoteDepth ([int]$activeFence.QuoteDepth)
          $openingContext.CanStartIndentedCode = $true
          $activeFence = $null
          [void]$visibleLines.Add('')
          $consumed = $true
          continue
        }
        'IndentedOutdent' {
          $context.InIndentedCode = $false
          $context.IndentedCodeMinimum = 4
          $context.CanStartIndentedCode = $true
          $enteredContainer = $false
          continue
        }
        'HiddenIndented' {
          [void]$visibleLines.Add('')
          $consumed = $true
          continue
        }
        'Blank' {
          [void]$visibleLines.Add('')
          $context.CanStartIndentedCode = $true
          $consumed = $true
          continue
        }
        'NewFence' {
          $activeFence = [pscustomobject]@{
            Character = $classification.Fence.Character
            Length = $classification.Fence.Length
            IndentMinimum = $classification.Fence.IndentMinimum
            IndentMaximum = $classification.Fence.IndentMaximum
            QuoteDepth = [int]$parsedLine.QuoteDepth
          }
          if (Test-MarkdownListMarkerAllowed -Context $context -ParsedLine $parsedLine) {
            $context.ActiveListContentIndent = [int]$parsedLine.ListContentIndent
          }
          [void]$visibleLines.Add('')
          $consumed = $true
          continue
        }
        'NewIndented' {
          $context.InIndentedCode = $true
          $context.IndentedCodeMinimum = [int]$classification.Minimum
          [void]$visibleLines.Add('')
          $consumed = $true
          continue
        }
        'Visible' {
          $commentResult = Remove-MarkdownHtmlComments -Text ([string]$parsedLine.ContainerContent) -InComment $false
          if ($commentResult.InComment) {
            $activeHtmlComment = [pscustomobject]@{ QuoteDepth = [int]$parsedLine.QuoteDepth }
          }
          $referenceStart = Get-MarkdownReferenceDefinitionStart -Line ([string]$commentResult.Text)
          if ($null -ne $referenceStart) {
            if ($referenceStart.State -cne 'Complete') {
              $activeReferenceDefinition = [pscustomobject]@{
                State = $referenceStart.State
                QuoteDepth = [int]$parsedLine.QuoteDepth
              }
            }
            [void]$visibleLines.Add('')
            $context.CanStartIndentedCode = $true
            $consumed = $true
            continue
          }
          $visibleLine = Get-MarkdownVisibleInlineText -Line ([string]$commentResult.Text)
          $rawAtxHeading = Test-MarkdownAtxHeadingLine -Line ([string]$parsedLine.ContainerContent)
          if (-not $rawAtxHeading -and (Test-MarkdownAtxHeadingLine -Line $visibleLine)) {
            $visibleLine = '    ' + $visibleLine
          }
          [void]$visibleLines.Add($visibleLine)
          if ([string]::IsNullOrWhiteSpace($visibleLine)) {
            $context.CanStartIndentedCode = $true
          } else {
            if (Test-MarkdownListMarkerAllowed -Context $context -ParsedLine $parsedLine) {
              $context.ActiveListContentIndent = [int]$parsedLine.ListContentIndent
            }
            $context.CanStartIndentedCode = Test-MarkdownBlockBoundaryLine -Context $context -ParsedLine $parsedLine -VisibleLine $visibleLine
          }
          $consumed = $true
          continue
        }
      }
    }

    $previousQuoteDepth = [int]$parsedLine.QuoteDepth
    $hasPreviousLine = $true
  }

  return (@($visibleLines) -join "`n")
}

function Test-RequiredEmptyOverlayTable {
  param(
    [string]$Content,
    [string]$Label,
    [string]$Heading,
    [string]$ExpectedHeader
  )

  if ($null -eq $Content) {
    return
  }

  $section = Get-MarkdownSectionBody -Content $Content -Label $Label -Heading $Heading
  if ($null -eq $section) {
    return
  }

  $lines = $section.Split([char]0x0A)
  $headerIndexes = @()
  for ($index = 0; $index -lt $lines.Count; $index++) {
    if ([string]$lines[$index] -ceq $ExpectedHeader) {
      $headerIndexes += $index
    }
  }
  if ($headerIndexes.Count -eq 0) {
    Add-Issue "Missing required overlay table: $Label"
    return
  }
  if ($headerIndexes.Count -gt 1) {
    Add-Issue "Duplicate required overlay table: $Label"
    return
  }

  $headerIndex = [int]$headerIndexes[0]
  $columnCount = $ExpectedHeader.Split([char]0x7C).Count - 2
  $separatorCells = @()
  for ($columnIndex = 0; $columnIndex -lt $columnCount; $columnIndex++) {
    $separatorCells += '---'
  }
  $expectedSeparator = '| ' + ($separatorCells -join ' | ') + ' |'
  if (($headerIndex + 1) -ge $lines.Count -or [string]$lines[$headerIndex + 1] -cne $expectedSeparator) {
    Add-Issue "Invalid required overlay table separator: $Label"
    return
  }

  $dataIndex = $headerIndex + 2
  if ($dataIndex -lt $lines.Count -and ([string]$lines[$dataIndex]).IndexOf([char]0x7C) -ge 0) {
    Add-Issue "Overlay table must be empty: $Label"
  }
}

function Get-MarkdownHeadings {
  param([string]$Content)

  if ($null -eq $Content) {
    return @()
  }

  $headings = @()
  $lines = $Content.Split([char]0x0A)
  $lineStart = 0
  $fenceCharacter = $null
  $fenceLength = 0
  $fenceIndentMinimum = 0
  $fenceIndentMaximum = 3
  $fenceContentIndent = $null
  $activeListContentIndent = $null
  $paragraphLines = @()

  for ($index = 0; $index -lt $lines.Count; $index++) {
    $line = [string]$lines[$index]
    $lineEnd = $lineStart + $line.Length
    if ($index -lt ($lines.Count - 1)) {
      $nextLineStart = $lineEnd + 1
    } else {
      $nextLineStart = $lineEnd
    }

    if ($null -ne $fenceCharacter) {
      if ($null -ne $fenceContentIndent -and -not [string]::IsNullOrWhiteSpace($line)) {
        $lineIndent = [regex]::Match($line, '^ *').Value.Length
        if ($lineIndent -lt [int]$fenceContentIndent) {
          $fenceCharacter = $null
          $fenceLength = 0
          $fenceIndentMinimum = 0
          $fenceIndentMaximum = 3
          $fenceContentIndent = $null
          $activeListContentIndent = $null
          $paragraphLines = @()
          $index--
          continue
        }
      }

      $closingPattern = '^[ ]{' + $fenceIndentMinimum + ',' + $fenceIndentMaximum + '}' + [regex]::Escape($fenceCharacter) + '{' + $fenceLength + ',}[ \t]*$'
      if ([regex]::IsMatch($line, $closingPattern)) {
        $fenceCharacter = $null
        $fenceLength = 0
        $fenceIndentMinimum = 0
        $fenceIndentMaximum = 3
        $fenceContentIndent = $null
      }
      $paragraphLines = @()
      $lineStart = $nextLineStart
      continue
    }

    if ($null -ne $activeListContentIndent -and -not [string]::IsNullOrWhiteSpace($line)) {
      $lineIndent = [regex]::Match($line, '^ *').Value.Length
      if ($lineIndent -lt [int]$activeListContentIndent) {
        $activeListContentIndent = $null
        $paragraphLines = @()
      }
    }

    $fenceMatch = [regex]::Match($line, '^(?<leading> *)(?:(?<list>[-+*]|\d{1,9}[.)])(?<padding> {1,4}))?(?<marker>\x60{3,}|~{3,})(?<info>.*)$')
    if ($fenceMatch.Success) {
      $leadingLength = $fenceMatch.Groups['leading'].Value.Length
      $listContentIndent = $null
      $fenceAllowed = $false
      if ($fenceMatch.Groups['list'].Success) {
        if ($leadingLength -le 3 -or ($null -ne $activeListContentIndent -and $leadingLength -ge [int]$activeListContentIndent)) {
          $listContentIndent = $leadingLength + $fenceMatch.Groups['list'].Value.Length + $fenceMatch.Groups['padding'].Value.Length
          $fenceAllowed = $true
        }
      } elseif ($null -ne $activeListContentIndent -and $leadingLength -ge [int]$activeListContentIndent -and $leadingLength -le ([int]$activeListContentIndent + 3)) {
        $listContentIndent = [int]$activeListContentIndent
        $fenceAllowed = $true
      } elseif ($leadingLength -le 3) {
        $fenceAllowed = $true
      }

      $marker = $fenceMatch.Groups['marker'].Value
      $candidateCharacter = $marker.Substring(0, 1)
      $info = $fenceMatch.Groups['info'].Value
      if ($fenceAllowed -and ($candidateCharacter -cne ([string][char]0x60) -or $info.IndexOf([char]0x60) -lt 0)) {
        $fenceCharacter = $candidateCharacter
        $fenceLength = $marker.Length
        if ($null -ne $listContentIndent) {
          $fenceIndentMinimum = [int]$listContentIndent
          $fenceIndentMaximum = $fenceIndentMinimum + 3
          $fenceContentIndent = $fenceIndentMinimum
          $activeListContentIndent = $fenceIndentMinimum
        } else {
          $fenceIndentMinimum = 0
          $fenceIndentMaximum = 3
          $fenceContentIndent = $null
          $activeListContentIndent = $null
        }
        $paragraphLines = @()
        $lineStart = $nextLineStart
        continue
      }
    }

    $atxMatch = [regex]::Match($line, '^[ ]{0,3}(?<marks>#{1,6})(?:[ \t]+(?<text>.*)|[ \t]*)$')
    if ($atxMatch.Success) {
      $headingText = $atxMatch.Groups['text'].Value
      $headingText = [regex]::Replace($headingText, '[ \t]+#+[ \t]*$', '')
      $headingText = [regex]::Replace($headingText, '^[ \t]+|[ \t]+$', '')
      $headingText = [regex]::Replace($headingText, '[ \t]+', ' ')
      $headings += [pscustomobject]@{
        Level = $atxMatch.Groups['marks'].Value.Length
        Text = $headingText
        Start = $lineStart
        End = $nextLineStart
      }
      $paragraphLines = @()
      $lineStart = $nextLineStart
      continue
    }

    $setextMatch = [regex]::Match($line, '^[ ]{0,3}(?<marker>=+|-+)[ \t]*$')
    if ($setextMatch.Success) {
      if ($paragraphLines.Count -gt 0) {
        $titleParts = @()
        foreach ($paragraphLine in $paragraphLines) {
          $titleMatch = [regex]::Match([string]$paragraphLine.Text, '^[ ]{0,3}(?<text>.*?)[ \t]*$')
          if ($titleMatch.Success -and -not [string]::IsNullOrWhiteSpace($titleMatch.Groups['text'].Value)) {
            $titlePart = [regex]::Replace($titleMatch.Groups['text'].Value, '^[ \t]+|[ \t]+$', '')
            $titleParts += [regex]::Replace($titlePart, '[ \t]+', ' ')
          }
        }
        $headingText = $titleParts -join ' '
        if ($setextMatch.Groups['marker'].Value[0] -ceq [char]0x3D) {
          $headingLevel = 1
        } else {
          $headingLevel = 2
        }
        $headings += [pscustomobject]@{
          Level = $headingLevel
          Text = $headingText
          Start = [int]$paragraphLines[0].Start
          End = $nextLineStart
        }
      }
      $paragraphLines = @()
      $lineStart = $nextLineStart
      continue
    }

    $listItemMatch = [regex]::Match($line, '^(?<leading> *)(?<list>[-+*]|\d{1,9}[.)])(?<padding> {1,4})(?<content>.*)$')
    if ($listItemMatch.Success) {
      $leadingLength = $listItemMatch.Groups['leading'].Value.Length
      if ($leadingLength -le 3 -or ($null -ne $activeListContentIndent -and $leadingLength -ge [int]$activeListContentIndent)) {
        $activeListContentIndent = $leadingLength + $listItemMatch.Groups['list'].Value.Length + $listItemMatch.Groups['padding'].Value.Length
        $paragraphLines = @()
        $lineStart = $nextLineStart
        continue
      }
    }

    if ([string]::IsNullOrWhiteSpace($line) -or [regex]::IsMatch($line, '^(?: {4}|\t)')) {
      $paragraphLines = @()
    } else {
      $paragraphLines += [pscustomobject]@{
        Text = $line
        Start = $lineStart
      }
    }
    $lineStart = $nextLineStart
  }

  return $headings
}

function Get-MarkdownSectionBody {
  param(
    [string]$Content,
    [string]$Label,
    [string]$Heading
  )

  if ($null -eq $Content) {
    return $null
  }

  $headings = @(Get-MarkdownHeadings -Content $Content)
  $matches = @($headings | Where-Object { $_.Text -ceq $Heading })
  if ($matches.Count -eq 0) {
    Add-Issue "Missing structured source section in ${Label}: $Heading"
    return $null
  }
  if ($matches.Count -gt 1) {
    Add-Issue "Duplicate structured source section in ${Label}: $Heading"
    return $null
  }

  $selected = $matches[0]
  $bodyEnd = $Content.Length
  foreach ($candidate in $headings) {
    if ([int]$candidate.Start -gt [int]$selected.Start -and [int]$candidate.Level -le [int]$selected.Level) {
      $bodyEnd = [int]$candidate.Start
      break
    }
  }

  $bodyStart = [int]$selected.End
  return $Content.Substring($bodyStart, $bodyEnd - $bodyStart)
}

function Test-ContractPattern {
  param(
    [string]$Section,
    [string]$Pattern,
    [string]$Message
  )

  if ($null -ne $Section -and -not [regex]::IsMatch($Section, $Pattern)) {
    Add-Issue $Message
  }
}

function Get-YamlRecordBody {
  param(
    [string]$Section,
    [string]$Label,
    [string]$Heading
  )

  if ($null -eq $Section) {
    return $null
  }

  $matches = [regex]::Matches($Section, '(?ms)```yaml[ \t]*\r?\n(?<body>.*?)\r?\n```')
  if ($matches.Count -ne 1) {
    Add-Issue "Expected exactly one YAML source record in ${Label}: $Heading"
    return $null
  }

  return $matches[0].Groups['body'].Value
}

function Test-YamlContractField {
  param(
    [string]$Record,
    [string]$Name,
    [string]$Expected,
    [string]$Message
  )

  if ($null -eq $Record) {
    return
  }

  $pattern = '(?m)^[ \t]*' + [regex]::Escape($Name) + ':[ \t]*(?<value>[^\r\n]*?)[ \t]*$'
  $matches = [regex]::Matches($Record, $pattern)
  if ($matches.Count -ne 1 -or $matches[0].Groups['value'].Value -cne $Expected) {
    Add-Issue $Message
  }
}

function Get-StructuredRecordLine {
  param(
    [string]$Section,
    [string]$Label,
    [string]$Heading,
    [string]$RecordPrefix
  )

  if ($null -eq $Section) {
    return $null
  }

  $pattern = '(?m)^' + [regex]::Escape($RecordPrefix) + '[^\r\n]*$'
  $matches = [regex]::Matches($Section, $pattern)
  if ($matches.Count -eq 0) {
    Add-Issue "Missing structured source record in ${Label}: $Heading"
    return $null
  }
  if ($matches.Count -gt 1) {
    Add-Issue "Duplicate structured source record in ${Label}: $Heading"
    return $null
  }

  return $matches[0].Value
}

function Test-LabeledBulletField {
  param(
    [string]$Section,
    [string]$FieldLabel,
    [string]$Expected,
    [string]$Message
  )

  if ($null -eq $Section) {
    return
  }

  $pattern = '(?m)^-[ \t]+' + [regex]::Escape($FieldLabel) + '(?<value>[^\r\n]*?)[ \t]*$'
  $matches = [regex]::Matches($Section, $pattern)
  if ($matches.Count -ne 1 -or $matches[0].Groups['value'].Value -cne $Expected) {
    Add-Issue $Message
  }
}

function Test-ExactRecord {
  param(
    [string]$Record,
    [string]$Pattern,
    [string]$Message
  )

  if ($null -ne $Record -and -not [regex]::IsMatch($Record, $Pattern)) {
    Add-Issue $Message
  }
}

function Test-DocumentContracts {
  param(
    [string]$Content,
    [string]$Label
  )

  if ($null -eq $Content) {
    return
  }

  $marketing = Get-MarkdownSectionBody -Content $Content -Label $Label -Heading 'Marketing Skills'
  $installer = Get-MarkdownSectionBody -Content $Content -Label $Label -Heading 'Agent Skills CLI'

  if ($Label -in @('extension README', 'install guide')) {
    $marketingRecord = Get-YamlRecordBody -Section $marketing -Label $Label -Heading 'Marketing Skills'
    Test-YamlContractField -Record $marketingRecord -Name 'repository' -Expected $sourceRepository -Message "Marketing Skills contract mismatch in ${Label}: repository"
    Test-YamlContractField -Record $marketingRecord -Name 'version' -Expected $sourceVersion -Message "Marketing Skills contract mismatch in ${Label}: version"
    Test-YamlContractField -Record $marketingRecord -Name 'commit' -Expected $sourceCommit -Message "Marketing Skills contract mismatch in ${Label}: commit"
    Test-YamlContractField -Record $marketingRecord -Name 'license' -Expected $sourceLicense -Message "Marketing Skills contract mismatch in ${Label}: license"

    $installerRecord = Get-YamlRecordBody -Section $installer -Label $Label -Heading 'Agent Skills CLI'
    Test-YamlContractField -Record $installerRecord -Name 'repository' -Expected $installerRepository -Message "Agent Skills CLI contract mismatch in ${Label}: repository"
    Test-YamlContractField -Record $installerRecord -Name 'version' -Expected $installerVersion -Message "Agent Skills CLI contract mismatch in ${Label}: version"
    Test-YamlContractField -Record $installerRecord -Name 'license' -Expected $installerLicense -Message "Agent Skills CLI contract mismatch in ${Label}: license"
    Test-YamlContractField -Record $installerRecord -Name 'agent' -Expected $installerAgent -Message "Agent Skills CLI contract mismatch in ${Label}: agent"
    Test-YamlContractField -Record $installerRecord -Name 'scope' -Expected $installerScope -Message "Agent Skills CLI contract mismatch in ${Label}: scope"
    Test-YamlContractField -Record $installerRecord -Name 'mode' -Expected $installerMode -Message "Agent Skills CLI contract mismatch in ${Label}: mode"
    Test-YamlContractField -Record $installerRecord -Name 'confirmation' -Expected 'yes' -Message "Agent Skills CLI contract mismatch in ${Label}: confirmation"
    Test-YamlContractField -Record $installerRecord -Name 'telemetry_disabled' -Expected 'true' -Message "Agent Skills CLI contract mismatch in ${Label}: telemetry_disabled"
    Test-YamlContractField -Record $installerRecord -Name 'telemetry_variable' -Expected 'DISABLE_TELEMETRY=1' -Message "Agent Skills CLI contract mismatch in ${Label}: telemetry_variable"
    return
  }

  if ($Label -ceq 'source-provenance.md') {
    $fullWidthColon = [char]0xFF1A
    $upstreamRepository = (([char]0x4E0A) + ([char]0x6E38) + ([char]0x4ED3) + ([char]0x5E93))
    $fixedVersion = (([char]0x56FA) + ([char]0x5B9A) + ([char]0x7248) + ([char]0x672C))
    $fixedCommit = (([char]0x56FA) + ([char]0x5B9A) + ' commit')
    $license = (([char]0x8BB8) + ([char]0x53EF))
    $projectInstall = (([char]0x4F7F) + ([char]0x7528) + ([char]0x9879) + ([char]0x76EE) + ([char]0x7EA7) + ([char]0x672C) + ([char]0x5730) + ([char]0x5B89) + ([char]0x88C5))
    $telemetryInstall = (([char]0x5B89) + ([char]0x88C5) + ([char]0x65F6) + ([char]0x8BBE) + ([char]0x7F6E))
    $bulletPrefix = '- '

    Test-LabeledBulletField -Section $marketing -FieldLabel ($upstreamRepository + $fullWidthColon) -Expected $sourceRepository -Message "Marketing Skills contract mismatch in ${Label}: repository"
    Test-LabeledBulletField -Section $marketing -FieldLabel ($fixedVersion + $fullWidthColon) -Expected $sourceVersion -Message "Marketing Skills contract mismatch in ${Label}: version"
    Test-LabeledBulletField -Section $marketing -FieldLabel ($fixedCommit + $fullWidthColon) -Expected ('`' + $sourceCommit + '`') -Message "Marketing Skills contract mismatch in ${Label}: commit"
    Test-LabeledBulletField -Section $marketing -FieldLabel ($license + $fullWidthColon) -Expected $sourceLicense -Message "Marketing Skills contract mismatch in ${Label}: license"

    Test-LabeledBulletField -Section $installer -FieldLabel ($upstreamRepository + $fullWidthColon) -Expected $installerRepository -Message "Agent Skills CLI contract mismatch in ${Label}: repository"
    Test-LabeledBulletField -Section $installer -FieldLabel ($fixedVersion + $fullWidthColon) -Expected $installerVersion -Message "Agent Skills CLI contract mismatch in ${Label}: version"
    Test-LabeledBulletField -Section $installer -FieldLabel ($license + $fullWidthColon) -Expected $installerLicense -Message "Agent Skills CLI contract mismatch in ${Label}: license"

    $projectRecord = Get-StructuredRecordLine -Section $installer -Label $Label -Heading 'Agent Skills CLI project install' -RecordPrefix ($bulletPrefix + $projectInstall)
    $projectPattern = '^- \u4F7F\u7528\u9879\u76EE\u7EA7\u672C\u5730\u5B89\u88C5\uFF0C\u76EE\u6807 agent \u4E3A `codex`\uFF0C\u5E76\u4F7F\u7528 `--copy` \u548C `--yes`\u3002[ \t]*$'
    Test-ExactRecord -Record $projectRecord -Pattern $projectPattern -Message "Agent Skills CLI contract mismatch in ${Label}: agent"
    Test-ExactRecord -Record $projectRecord -Pattern $projectPattern -Message "Agent Skills CLI contract mismatch in ${Label}: scope"
    Test-ExactRecord -Record $projectRecord -Pattern $projectPattern -Message "Agent Skills CLI contract mismatch in ${Label}: mode"
    Test-ExactRecord -Record $projectRecord -Pattern $projectPattern -Message "Agent Skills CLI contract mismatch in ${Label}: confirmation"

    $telemetryRecord = Get-StructuredRecordLine -Section $installer -Label $Label -Heading 'Agent Skills CLI telemetry' -RecordPrefix ($bulletPrefix + $telemetryInstall)
    $telemetryPattern = '^- \u5B89\u88C5\u65F6\u8BBE\u7F6E `DISABLE_TELEMETRY=1`\uFF0C\u9009\u62E9\u9000\u51FA\u533F\u540D\u9065\u6D4B\u3002[ \t]*$'
    Test-ExactRecord -Record $telemetryRecord -Pattern $telemetryPattern -Message "Agent Skills CLI contract mismatch in ${Label}: telemetry_variable"
    return
  }

  if ($Label -ceq 'NOTICE.md') {
    $marketingRecord = Get-StructuredRecordLine -Section $marketing -Label $Label -Heading 'Marketing Skills' -RecordPrefix 'Marketing Skills '
    $marketingPattern = '^Marketing Skills \u6765\u81EA `' + [regex]::Escape($sourceSlug) + '`\uFF0C\u56FA\u5B9A\u4E3A ' + [regex]::Escape($sourceVersion) + '\u3001commit `' + [regex]::Escape($sourceCommit) + '`\uFF0C\u91C7\u7528 ' + [regex]::Escape($sourceLicense) + ' \u8BB8\u53EF\u3002\u672C\u9879\u76EE\u53EA\u9009\u62E9 `product-marketing`\u3001`customer-research`\u3001`content-strategy`\u3001`marketing-loops` \u548C `copywriting` \u4E94\u4E2A Skill\uFF0C\u4E0D\u5B89\u88C5\u5B8C\u6574\u4E0A\u6E38\u4ED3\u5E93\u3002[ \t]*$'
    Test-ExactRecord -Record $marketingRecord -Pattern $marketingPattern -Message "Marketing Skills contract mismatch in ${Label}: repository"
    Test-ExactRecord -Record $marketingRecord -Pattern $marketingPattern -Message "Marketing Skills contract mismatch in ${Label}: version"
    Test-ExactRecord -Record $marketingRecord -Pattern $marketingPattern -Message "Marketing Skills contract mismatch in ${Label}: commit"
    Test-ExactRecord -Record $marketingRecord -Pattern $marketingPattern -Message "Marketing Skills contract mismatch in ${Label}: license"

    $installerRecord = Get-StructuredRecordLine -Section $installer -Label $Label -Heading 'Agent Skills CLI' -RecordPrefix 'Agent Skills CLI '
    $installerPattern = '^Agent Skills CLI \u6765\u81EA `' + [regex]::Escape($installerSlug) + '`\uFF0C\u56FA\u5B9A\u4E3A ' + [regex]::Escape($installerVersion) + '\uFF0C\u91C7\u7528 ' + [regex]::Escape($installerLicense) + ' \u8BB8\u53EF\u3002\u5B89\u88C5\u4EC5\u53D1\u751F\u5728\u8BFB\u8005\u81EA\u5DF1\u7684\u9879\u76EE\u5185\uFF0C\u76EE\u6807 agent \u4E3A `codex`\uFF0C\u4F7F\u7528 `--copy`\u3001`--yes`\uFF0C\u5E76\u901A\u8FC7 `DISABLE_TELEMETRY=1` \u9009\u62E9\u9000\u51FA\u533F\u540D\u9065\u6D4B\u3002[ \t]*$'
    Test-ExactRecord -Record $installerRecord -Pattern $installerPattern -Message "Agent Skills CLI contract mismatch in ${Label}: repository"
    Test-ExactRecord -Record $installerRecord -Pattern $installerPattern -Message "Agent Skills CLI contract mismatch in ${Label}: version"
    Test-ExactRecord -Record $installerRecord -Pattern $installerPattern -Message "Agent Skills CLI contract mismatch in ${Label}: license"
    Test-ExactRecord -Record $installerRecord -Pattern $installerPattern -Message "Agent Skills CLI contract mismatch in ${Label}: agent"
    Test-ExactRecord -Record $installerRecord -Pattern $installerPattern -Message "Agent Skills CLI contract mismatch in ${Label}: scope"
    Test-ExactRecord -Record $installerRecord -Pattern $installerPattern -Message "Agent Skills CLI contract mismatch in ${Label}: mode"
    Test-ExactRecord -Record $installerRecord -Pattern $installerPattern -Message "Agent Skills CLI contract mismatch in ${Label}: confirmation"
    Test-ExactRecord -Record $installerRecord -Pattern $installerPattern -Message "Agent Skills CLI contract mismatch in ${Label}: telemetry_variable"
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

$publicTreeEntries = @(Get-ReparseAwareTreeEntries -TreeRoot $rootFullPath)
$extensionTreeEntries = @($publicTreeEntries | Where-Object {
  $_.FullName.StartsWith($extensionPrefix, [System.StringComparison]::OrdinalIgnoreCase)
})
$safeExtensionFiles = New-Object 'System.Collections.Generic.Dictionary[string,bool]' -ArgumentList ([System.StringComparer]::OrdinalIgnoreCase)
foreach ($extensionFile in @($extensionTreeEntries | Where-Object { -not $_.PSIsContainer })) {
  $safeExtensionFiles[$extensionFile.FullName] = $true
}
$overlayTreeFiles = @($extensionTreeEntries | Where-Object {
  -not $_.PSIsContainer -and $_.FullName.StartsWith($overlayPathPrefix, [System.StringComparison]::OrdinalIgnoreCase)
})
$exampleTreeFiles = @($extensionTreeEntries | Where-Object {
  -not $_.PSIsContainer -and $_.FullName.StartsWith($examplePathPrefix, [System.StringComparison]::OrdinalIgnoreCase)
})

$manifest = $null
if (-not $extensionPathSafe) {
} else {
  $manifestItem = Get-Item -LiteralPath $manifestPath -Force -ErrorAction SilentlyContinue
  if ($null -eq $manifestItem -or $manifestItem.PSIsContainer) {
    Add-Issue 'Extension manifest is missing'
  } elseif (($manifestItem.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) {
    Add-Issue 'Extension manifest is a reparse point'
  } else {
    try {
      $manifest = Get-Content -Raw -Encoding UTF8 -LiteralPath $manifestPath | ConvertFrom-Json
    }
    catch {
      Add-Issue 'Extension manifest JSON is invalid'
    }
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
  $manifestDocEntries = @()
  $manifestOverlayEntries = @()
  $manifestExampleEntries = @()

  foreach ($groupName in @('docs', 'overlay', 'example')) {
    if ($null -eq $files) {
      $entries = @()
    } else {
      $groupProperty = $files.PSObject.Properties[$groupName]
      if ($null -eq $groupProperty) {
        Add-Issue "Missing manifest file array: files.$groupName"
        $entries = @()
      } elseif ($null -eq $groupProperty.Value) {
        Add-Issue "Manifest file group is not an array: files.$groupName"
        $entries = @()
      } elseif (-not ($groupProperty.Value -is [System.Array])) {
        Add-Issue "Manifest file group is not an array: files.$groupName"
        $entries = @($groupProperty.Value)
      } else {
        $entries = @($groupProperty.Value)
      }
    }

    if ($groupName -ceq 'docs') {
      $manifestDocEntries = @($entries)
    }
    if ($groupName -ceq 'overlay') {
      $manifestOverlayEntries = @($entries)
    }
    if ($groupName -ceq 'example') {
      $manifestExampleEntries = @($entries)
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

  Test-ExactStringArrayContract -Actual $manifestDocEntries -Expected $expectedDocPaths -Message 'Manifest docs paths do not match required prompt documents'
  Test-ExactStringArrayContract -Actual $manifestOverlayEntries -Expected $expectedOverlayPaths -Message 'Manifest overlay paths do not match required copy-only overlay'
  Test-ExactStringArrayContract -Actual $manifestExampleEntries -Expected $expectedExamplePaths -Message 'Manifest example paths do not match required synthetic example'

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
    foreach ($file in @($extensionTreeEntries | Where-Object { -not $_.PSIsContainer })) {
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

if ($extensionPathSafe) {
  Test-MarketingPromptDocuments
}
Test-PackagePromptManifest

if ($extensionPathSafe) {
  $ownedContextRelative = $overlayPrefix + '/.agents/product-marketing.md'
  foreach ($overlayFile in $overlayTreeFiles) {
    $relative = $overlayFile.FullName.Substring($extensionPrefix.Length).Replace('\', '/')
    if ($relative -ceq $ownedContextRelative) {
      Add-Issue 'Overlay must not own .agents/product-marketing.md'
    }
    $content = Read-Utf8Document -Path $overlayFile.FullName -Label $relative
    Test-OverlaySafetyFields -Content $content -Label $relative
  }

  $overlaySpecs = @(
    [pscustomobject]@{
      Relative = $expectedOverlayPaths[0]
      Kind = 'root-readme'
      Fields = [ordered]@{
        tags = $overlayTagValue
        user_approved = 'false'
        external_action = 'none'
      }
    },
    [pscustomobject]@{
      Relative = $expectedOverlayPaths[1]
      Kind = 'product-summary'
      Fields = [ordered]@{
        tags = $overlayTagValue
        context_version = 'v1'
        synced_at = ''
        source_scope = ''
        evidence_refs = '[]'
        user_approved = 'false'
        external_action = 'none'
      }
    },
    [pscustomobject]@{
      Relative = $expectedOverlayPaths[2]
      Kind = 'empty-table'
      TableHeading = $themeTableHeading
      TableHeader = $themeTableHeader
      Fields = [ordered]@{
        tags = $overlayTagValue
        source_scope = ''
        source_count = ''
        evidence_refs = '[]'
        confidence = 'low'
        confidence_scheme = 'marketing-v1'
        identity_pending = 'false'
        user_approved = 'false'
        external_action = 'none'
      }
    },
    [pscustomobject]@{
      Relative = $expectedOverlayPaths[3]
      Kind = 'empty-table'
      TableHeading = $opportunityTableHeading
      TableHeader = $opportunityTableHeader
      Fields = [ordered]@{
        tags = $overlayTagValue
        source_scope = ''
        source_count = ''
        evidence_refs = '[]'
        confidence = 'low'
        confidence_scheme = 'marketing-v1'
        identity_pending = 'false'
        user_approved = 'false'
        external_action = 'none'
      }
    },
    [pscustomobject]@{
      Relative = $expectedOverlayPaths[4]
      Kind = 'growth-loop'
      Fields = [ordered]@{
        tags = $overlayTagValue
        source_scope = ''
        source_count = ''
        evidence_refs = '[]'
        confidence = 'low'
        confidence_scheme = 'marketing-v1'
        identity_pending = 'false'
        user_approved = 'false'
        external_action = 'none'
        state = 'draft'
        last_run = ''
        dedupe_key = ''
      }
    },
    [pscustomobject]@{
      Relative = $expectedOverlayPaths[5]
      Kind = 'draft-readme'
      Fields = [ordered]@{
        tags = $overlayTagValue
        user_approved = 'false'
        external_action = 'none'
      }
    }
  )

  foreach ($spec in $overlaySpecs) {
    $overlayPath = [System.IO.Path]::GetFullPath((Join-Path $extensionRoot ($spec.Relative.Replace('/', '\'))))
    if (-not $safeExtensionFiles.ContainsKey($overlayPath)) {
      continue
    }
    $content = Read-Utf8Document -Path $overlayPath -Label $spec.Relative
    if ($null -eq $content) {
      continue
    }
    $visibleContent = Get-VisibleMarkdownContent -Content $content

    $fields = Get-OverlayFrontmatter -Content $content -Label $spec.Relative
    if ($null -ne $fields) {
      foreach ($actualFieldName in $fields.Keys) {
        if (-not (@($spec.Fields.Keys) -ccontains [string]$actualFieldName)) {
          Add-Issue "Unknown overlay frontmatter field: $actualFieldName in $($spec.Relative)"
        }
      }
    }
    foreach ($fieldName in $spec.Fields.Keys) {
      Test-OverlayFrontmatterField -Fields $fields -Name $fieldName -Expected ([string]$spec.Fields[$fieldName]) -Label $spec.Relative
    }
    if ($null -ne $fields -and $fields.ContainsKey('confidence')) {
      Test-OverlayFrontmatterField -Fields $fields -Name 'confidence_scheme' -Expected 'marketing-v1' -Label $spec.Relative
    }

    $hasCoreTarget = $content.IndexOf($corePersonDirectoryName, [System.StringComparison]::Ordinal) -ge 0
    if (-not $hasCoreTarget) {
      $hasCoreTarget = $content.IndexOf($coreDemandDirectoryName, [System.StringComparison]::Ordinal) -ge 0
    }
    if ($hasCoreTarget) {
      Add-Issue "Overlay must not reference core person or demand paths: $($spec.Relative)"
    }

    switch ($spec.Kind) {
      'root-readme' {
        $hasContextPath = $visibleContent.IndexOf('.agents/product-marketing.md', [System.StringComparison]::Ordinal) -ge 0
        $hasAuthority = $visibleContent.IndexOf('authoritative context', [System.StringComparison]::OrdinalIgnoreCase) -ge 0
        if (-not $hasContextPath -or -not $hasAuthority) {
          Add-Issue 'Overlay README missing contract: authoritative context'
        }
        if ($visibleContent.IndexOf('visible mirror', [System.StringComparison]::OrdinalIgnoreCase) -lt 0) {
          Add-Issue 'Overlay README missing contract: visible mirror'
        }
        if ($visibleContent.IndexOf('downstream aggregation rule', [System.StringComparison]::OrdinalIgnoreCase) -lt 0 -or $visibleContent.IndexOf('confidence_scheme: marketing-v1', [System.StringComparison]::Ordinal) -lt 0) {
          Add-Issue 'Overlay README missing contract: downstream confidence scheme'
        }
        if ($visibleContent.IndexOf('does not overwrite core confidence', [System.StringComparison]::OrdinalIgnoreCase) -lt 0) {
          Add-Issue 'Overlay README missing contract: core confidence isolation'
        }
        if ($visibleContent.IndexOf('optional and removable', [System.StringComparison]::OrdinalIgnoreCase) -lt 0) {
          Add-Issue 'Overlay README missing contract: optional removal'
        }
      }
      'product-summary' {
        if ($visibleContent.IndexOf('.agents/product-marketing.md', [System.StringComparison]::Ordinal) -lt 0 -or $visibleContent.IndexOf('visible mirror', [System.StringComparison]::OrdinalIgnoreCase) -lt 0) {
          Add-Issue 'Overlay product summary must remain an authoritative-context mirror'
        }
      }
      'empty-table' {
        Test-RequiredEmptyOverlayTable -Content $visibleContent -Label $spec.Relative -Heading $spec.TableHeading -ExpectedHeader $spec.TableHeader
        if ($visibleContent.IndexOf('input_policy: exclude_identity_pending_true', [System.StringComparison]::Ordinal) -lt 0) {
          Add-Issue "Overlay page missing identity exclusion policy: $($spec.Relative)"
        }
        if ($visibleContent.IndexOf('missing_data: unknown_or_null', [System.StringComparison]::Ordinal) -lt 0) {
          Add-Issue "Overlay page missing unknown-data policy: $($spec.Relative)"
        }
      }
      'growth-loop' {
        $headings = @(Get-MarkdownHeadings -Content $visibleContent)
        foreach ($requiredHeading in @($loopInputHeading, $loopStepsHeading, $loopSelfCheckHeading, $loopStopHeading, $loopHumanGateHeading, 'Changelog')) {
          $headingMatches = @($headings | Where-Object { $_.Text -ceq $requiredHeading })
          if ($headingMatches.Count -eq 0) {
            Add-Issue "Missing overlay heading: $requiredHeading in $($spec.Relative)"
          } elseif ($headingMatches.Count -gt 1) {
            Add-Issue "Duplicate overlay heading: $requiredHeading in $($spec.Relative)"
          }
        }
        foreach ($token in @('check_cadence:', 'acts_when:', 'self_check:', 'stop_on_error:', 'manual_kill_switch:', 'human_gate:', 'output: local_report_or_draft')) {
          if ($visibleContent.IndexOf($token, [System.StringComparison]::Ordinal) -lt 0) {
            Add-Issue "Growth loop missing plan contract: $token"
          }
        }
      }
      'draft-readme' {
        if ($visibleContent.IndexOf($draftNamingToken, [System.StringComparison]::Ordinal) -lt 0) {
          Add-Issue 'Overlay draft README missing naming contract'
        }
        $headings = @(Get-MarkdownHeadings -Content $visibleContent)
        foreach ($requiredHeading in @($verifiedFactsHeading, $hypothesesHeading)) {
          if (@($headings | Where-Object { $_.Text -ceq $requiredHeading }).Count -eq 0) {
            Add-Issue "Overlay draft README missing fact-hypothesis heading: $requiredHeading"
          }
        }
      }
    }
  }
}

if ($extensionPathSafe) {
  $syntheticContents = New-Object 'System.Collections.Generic.Dictionary[string,string]' -ArgumentList ([System.StringComparer]::Ordinal)
  $syntheticVisible = New-Object 'System.Collections.Generic.Dictionary[string,string]' -ArgumentList ([System.StringComparer]::Ordinal)
  foreach ($relative in $expectedExamplePaths) {
    $fullPath = [System.IO.Path]::GetFullPath((Join-Path $extensionRoot ($relative.Replace('/', '\'))))
    if (-not $safeExtensionFiles.ContainsKey($fullPath)) {
      continue
    }
    $content = Read-Utf8Document -Path $fullPath -Label $relative
    if ($null -ne $content) {
      $syntheticContents[$relative] = $content
      $syntheticVisible[$relative] = Get-VisibleMarkdownContent -Content $content
    }
  }

  foreach ($exampleFile in $exampleTreeFiles) {
    $relative = $exampleFile.FullName.Substring($extensionPrefix.Length).Replace('\', '/')
    $content = Read-Utf8Document -Path $exampleFile.FullName -Label $relative
    Test-OverlaySafetyFields -Content $content -Label $relative
    if ($null -ne $content) {
      if ($content.IndexOf($corePersonDirectoryName, [System.StringComparison]::Ordinal) -ge 0 -or $content.IndexOf($coreDemandDirectoryName, [System.StringComparison]::Ordinal) -ge 0) {
        Add-Issue "Synthetic example must not reference core person or demand paths: $relative"
      }
    }
  }

  $allowedAuthorityFullPath = [System.IO.Path]::GetFullPath((Join-Path $extensionRoot ($expectedExamplePaths[2].Replace('/', '\'))))
  foreach ($publicFile in @($publicTreeEntries | Where-Object { -not $_.PSIsContainer })) {
    $parentName = Split-Path -Leaf (Split-Path -Parent $publicFile.FullName)
    if ($publicFile.Name -ieq 'product-marketing.md' -and $parentName -ieq '.agents' -and $publicFile.FullName -ine $allowedAuthorityFullPath) {
      $relative = $publicFile.FullName.Substring($rootPrefix.Length).Replace('\', '/')
      Add-Issue "Product marketing authority is only allowed at synthetic example path: $relative"
    }
  }

  $syntheticSpecs = @(
    [pscustomobject]@{
      Relative = $expectedExamplePaths[3]
      Fields = [ordered]@{
        tags = $overlayTagValue
        user_approved = 'false'
        external_action = 'none'
      }
    },
    [pscustomobject]@{
      Relative = $expectedExamplePaths[4]
      Fields = [ordered]@{
        tags = $overlayTagValue
        context_version = 'v1'
        synced_at = '2026-07-19T00:00:00Z'
        source_scope = 'fully_synthetic_deidentified_aggregate'
        evidence_refs = '[S001, S002, S003, S004, S005, S006, S007]'
        user_approved = 'false'
        external_action = 'none'
      }
    },
    [pscustomobject]@{
      Relative = $expectedExamplePaths[5]
      Fields = [ordered]@{
        tags = $overlayTagValue
        source_scope = 'fully_synthetic_deidentified_aggregate'
        source_count = '7'
        evidence_refs = '[S001, S002, S003, S004, S005, S006, S007]'
        confidence = 'high'
        confidence_scheme = 'marketing-v1'
        identity_pending = 'false'
        user_approved = 'false'
        external_action = 'none'
      }
    },
    [pscustomobject]@{
      Relative = $expectedExamplePaths[6]
      Fields = [ordered]@{
        tags = $overlayTagValue
        source_scope = 'fully_synthetic_deidentified_aggregate'
        source_count = '7'
        evidence_refs = '[S001, S002, S003, S004, S005, S006, S007]'
        confidence = 'high'
        confidence_scheme = 'marketing-v1'
        identity_pending = 'false'
        user_approved = 'false'
        external_action = 'none'
      }
    },
    [pscustomobject]@{
      Relative = $expectedExamplePaths[7]
      Fields = [ordered]@{
        tags = $overlayTagValue
        source_scope = 'fully_synthetic_deidentified_aggregate'
        source_count = '7'
        evidence_refs = '[S001, S002, S003, S004, S005, S006, S007]'
        confidence = 'high'
        confidence_scheme = 'marketing-v1'
        identity_pending = 'false'
        user_approved = 'false'
        external_action = 'none'
        state = 'draft'
        last_run = ''
        dedupe_key = ''
      }
    },
    [pscustomobject]@{
      Relative = $expectedExamplePaths[8]
      Fields = [ordered]@{
        tags = $overlayTagValue
        source_scope = 'fully_synthetic_deidentified_aggregate'
        source_count = '7'
        evidence_refs = '[S001, S002, S003, S004, S005, S006, S007]'
        confidence = 'high'
        confidence_scheme = 'marketing-v1'
        identity_pending = 'false'
        user_approved = 'false'
        external_action = 'none'
      }
    }
  )
  foreach ($spec in $syntheticSpecs) {
    if ($syntheticContents.ContainsKey($spec.Relative)) {
      Test-SyntheticFrontmatterContract -Content $syntheticContents[$spec.Relative] -Label $spec.Relative -Expected $spec.Fields
    }
  }

  $authority = $null
  $summary = $null
  $input = $null
  $themes = $null
  $opportunities = $null
  $loop = $null
  $draft = $null
  if ($syntheticVisible.ContainsKey($expectedExamplePaths[2])) { $authority = $syntheticVisible[$expectedExamplePaths[2]] }
  if ($syntheticVisible.ContainsKey($expectedExamplePaths[4])) { $summary = $syntheticVisible[$expectedExamplePaths[4]] }
  if ($syntheticVisible.ContainsKey($expectedExamplePaths[1])) { $input = $syntheticVisible[$expectedExamplePaths[1]] }
  if ($syntheticVisible.ContainsKey($expectedExamplePaths[5])) { $themes = $syntheticVisible[$expectedExamplePaths[5]] }
  if ($syntheticVisible.ContainsKey($expectedExamplePaths[6])) { $opportunities = $syntheticVisible[$expectedExamplePaths[6]] }
  if ($syntheticVisible.ContainsKey($expectedExamplePaths[7])) { $loop = $syntheticVisible[$expectedExamplePaths[7]] }
  if ($syntheticVisible.ContainsKey($expectedExamplePaths[8])) { $draft = $syntheticVisible[$expectedExamplePaths[8]] }

  $authorityVersionOk = $null -ne $authority -and [regex]::Matches($authority, '(?m)^Document version:[ \t]+v1[ \t]*$').Count -eq 1
  $mirrorVersionOk = $null -ne $summary -and [regex]::Matches($summary, '(?m)^context_version:[ \t]+v1[ \t]*$').Count -eq 1
  if (-not $authorityVersionOk -or -not $mirrorVersionOk) {
    Add-Issue 'Synthetic example context version mismatch'
  }
  if ($null -ne $authority) {
    $expectedChangelog = '- v1 (2026-07-19) ' + ([char]0x2014) + ' Initial context created from seven fully synthetic, de-identified signals.'
    $changelogSection = Get-MarkdownSectionBody -Content $authority -Label $expectedExamplePaths[2] -Heading 'Changelog'
    if ($null -eq $changelogSection -or [regex]::Matches($changelogSection, ('(?m)^' + [regex]::Escape($expectedChangelog) + '[ \t]*$')).Count -ne 1) {
      Add-Issue 'Synthetic authority changelog mismatch'
    }
    $fictionToken = ('"\u5b8c\u5168\u865a\u6784"' | ConvertFrom-Json)
    $workflowName = ('"\u672c\u5730\u4fe1\u53f7\u8282\u594f\u5de5\u4f5c\u6d41"' | ConvertFrom-Json)
    foreach ($token in @('# Product Marketing Context', 'Last updated: 2026-07-19', 'Context version used by the visible mirror: v1.', $fictionToken, $workflowName, 'local-first', 'file-based')) {
      if ($authority.IndexOf($token, [System.StringComparison]::Ordinal) -lt 0) {
        Add-Issue "Synthetic authority missing contract: $token"
      }
    }
  }

  $signalRows = @(Get-SyntheticTableRows -Content $input -IdPattern '^S00[1-7]$')
  $signals = @{}
  foreach ($row in $signalRows) {
    if ($signals.ContainsKey($row.Id)) {
      Add-Issue "Duplicate synthetic evidence ID: $($row.Id)"
    } else {
      $signals[$row.Id] = $row
    }
  }
  $recurringSignalsOk = $signals.Count -eq 7
  foreach ($number in 1..6) {
    $id = 'S' + $number.ToString('000')
    if (-not $signals.ContainsKey($id)) {
      $recurringSignalsOk = $false
      continue
    }
    $cells = @($signals[$id].Cells)
    if ($cells.Count -ne 6 -or $cells[1] -cne 'true' -or $cells[3] -cne 'confirmed_deidentified' -or $cells[4] -cne 'low' -or $cells[5] -cne 'recurring_pattern') {
      $recurringSignalsOk = $false
    }
  }
  if (-not $recurringSignalsOk) {
    Add-Issue 'Synthetic example requires six independent confirmed recurring signals'
  }
  $counterexampleOk = $signals.ContainsKey('S007')
  if ($counterexampleOk) {
    $cells = @($signals['S007'].Cells)
    $counterexampleOk = $cells.Count -eq 6 -and $cells[1] -ceq 'true' -and $cells[3] -ceq 'confirmed_as_single_signal_counterexample' -and $cells[4] -ceq 'low' -and $cells[5] -ceq 'low_confidence_counterexample'
  }
  if (-not $counterexampleOk) {
    Add-Issue 'Synthetic example requires S007 low-confidence counterexample'
  }

  $themeRows = @(Get-SyntheticTableDataRows -Content $themes -Label $expectedExamplePaths[5] -Heading $themeTableHeading -ExpectedHeader $themeTableHeader)
  $themeMap = New-Object 'System.Collections.Generic.Dictionary[string,object]' -ArgumentList ([System.StringComparer]::Ordinal)
  $themeContracts = New-Object 'System.Collections.Generic.Dictionary[string,object]' -ArgumentList ([System.StringComparer]::Ordinal)
  $themeSampleMismatch = New-Object 'System.Collections.Generic.Dictionary[string,bool]' -ArgumentList ([System.StringComparer]::Ordinal)
  $expectedThemeIds = @('T001', 'T002', 'T003', 'T004')
  $hypothesisPrefix = $hypothesisLabel + ([char]0xFF1A)
  $themeScopePattern = '^fully_synthetic_deidentified_aggregate' + [regex]::Escape([string][char]0xFF1B) + 'source_count=(?<count>[1-9][0-9]*)$'
  foreach ($row in $themeRows) {
    $cells = @($row.Cells)
    $id = [string]$cells[0]
    if (-not ($expectedThemeIds -ccontains $id)) {
      Add-Issue "Unexpected synthetic theme ID: $id"
      continue
    }
    if ($themeMap.ContainsKey($id)) {
      Add-Issue "Duplicate synthetic theme ID: $id"
      continue
    }
    $themeMap[$id] = $row

    $sourceCount = -1
    $sourceCountOk = $false
    $refs = @()
    $refsOk = $true
    $confidence = ''
    if ($cells.Count -eq 7) {
      $scopeMatch = [regex]::Match([string]$cells[3], $themeScopePattern)
      if ($scopeMatch.Success) {
        $sourceCountOk = [int]::TryParse($scopeMatch.Groups['count'].Value, [ref]$sourceCount)
      }
      $refSet = New-Object 'System.Collections.Generic.Dictionary[string,bool]' -ArgumentList ([System.StringComparer]::Ordinal)
      foreach ($rawRef in ([string]$cells[4]).Split([char]0x2C)) {
        $ref = ([string]$rawRef).Trim()
        if ([string]::IsNullOrWhiteSpace($ref)) {
          $refsOk = $false
          continue
        }
        $refs += $ref
        if ($refSet.ContainsKey($ref)) {
          $refsOk = $false
        } else {
          $refSet[$ref] = $true
        }
        if (-not $signals.ContainsKey($ref)) {
          $refsOk = $false
        }
      }
      if (-not $sourceCountOk -or -not $refsOk -or $sourceCount -ne $refSet.Count) {
        $themeSampleMismatch[$id] = $true
      }
      $confidence = [string]$cells[5]
    } else {
      $themeSampleMismatch[$id] = $true
    }

    $themeContracts[$id] = [pscustomobject]@{
      Cells = @($cells)
      SourceCount = $sourceCount
      SourceCountOk = $sourceCountOk
      Refs = @($refs)
      Confidence = $confidence
    }
  }

  $smallSampleOk = $themeRows.Count -eq 4 -and $themeMap.Count -eq 4
  foreach ($id in $expectedThemeIds) {
    if (-not $themeContracts.ContainsKey($id)) {
      $smallSampleOk = $false
      continue
    }
    $contract = $themeContracts[$id]
    if ($contract.SourceCountOk -and $contract.SourceCount -lt 5 -and (-not $contract.Cells[1].StartsWith($hypothesisPrefix, [System.StringComparison]::Ordinal) -or $contract.Confidence -ceq 'high')) {
      $smallSampleOk = $false
    }
  }
  if (-not $smallSampleOk) {
    Add-Issue 'Synthetic example requires sub-five-signal themes to remain hypotheses'
  }

  $expectedThemeContracts = @{
    T001 = [pscustomobject]@{ SourceCount = 6; Refs = 'S001,S002,S003,S004,S005,S006'; Confidence = 'high'; Hypothesis = $false }
    T002 = [pscustomobject]@{ SourceCount = 3; Refs = 'S001,S003,S004'; Confidence = 'medium'; Hypothesis = $true }
    T003 = [pscustomobject]@{ SourceCount = 3; Refs = 'S002,S005,S006'; Confidence = 'medium'; Hypothesis = $true }
    T004 = [pscustomobject]@{ SourceCount = 1; Refs = 'S007'; Confidence = 'low'; Hypothesis = $true }
  }
  $t004CounterexampleLabel = ('"\u5355\u4fe1\u53f7\u4f4e\u7f6e\u4fe1\u53cd\u4f8b"' | ConvertFrom-Json)
  $t004Ok = $false
  foreach ($id in $expectedThemeIds) {
    if (-not $themeContracts.ContainsKey($id)) {
      $themeSampleMismatch[$id] = $true
      continue
    }
    $contract = $themeContracts[$id]
    $expected = $expectedThemeContracts[$id]
    $isHypothesis = $contract.Cells.Count -eq 7 -and $contract.Cells[1].StartsWith($hypothesisPrefix, [System.StringComparison]::Ordinal)
    $mappingOk = $contract.Cells.Count -eq 7 -and $contract.SourceCountOk -and $contract.SourceCount -eq $expected.SourceCount -and (@($contract.Refs) -join ',') -ceq $expected.Refs -and $contract.Confidence -ceq $expected.Confidence -and [string]$contract.Cells[6] -ceq 'false' -and $isHypothesis -eq $expected.Hypothesis
    if ($id -ceq 'T004') {
      $t004Ok = $mappingOk -and [regex]::IsMatch([string]$contract.Cells[2], [regex]::Escape($t004CounterexampleLabel))
      $mappingOk = $t004Ok
    }
    if (-not $mappingOk) {
      $themeSampleMismatch[$id] = $true
    }
  }
  if (-not $t004Ok) {
    Add-Issue 'Synthetic example requires S007 low-confidence counterexample'
  }
  foreach ($id in $expectedThemeIds) {
    if ($themeSampleMismatch.ContainsKey($id)) {
      Add-Issue "Synthetic theme sample contract mismatch: $id"
    }
  }

  $opportunityRows = @(Get-SyntheticTableRows -Content $opportunities -IdPattern '^O[0-9]{3}$')
  if ($opportunityRows.Count -ne 1 -or $opportunityRows[0].Id -cne 'O001') {
    Add-Issue 'Synthetic opportunity must define one three-week educational series'
  } elseif ($opportunityRows[0].Cells.Count -ne 9 -or $opportunityRows[0].Cells[6] -cne 'S001, S002, S003, S004, S005, S006' -or $opportunityRows[0].Cells[7] -cne 'high') {
    Add-Issue 'Synthetic opportunity positive evidence mismatch'
  }
  $weekRows = @(Get-SyntheticTableRows -Content $opportunities -IdPattern '^Week [123]$')
  $weekIds = @($weekRows | ForEach-Object { $_.Id })
  if ($weekRows.Count -ne 3 -or -not ($weekIds -ccontains 'Week 1') -or -not ($weekIds -ccontains 'Week 2') -or -not ($weekIds -ccontains 'Week 3')) {
    Add-Issue 'Synthetic opportunity must define one three-week educational series'
  }

  if ($null -ne $loop) {
    foreach ($token in @('check_cadence:', 'acts_when:', 'purpose:', 'skills_used:', 'loop_body:', 'self_check:', 'state_idempotency:', 'stop_on_error:', 'output:', 'manual_kill_switch:', 'human_gate:')) {
      if ($loop.IndexOf($token, [System.StringComparison]::Ordinal) -lt 0) {
        Add-Issue "Synthetic loop missing contract: $token"
      }
    }
    $loopConfidenceTokens = @(
      'confidence_boundary: inherits_T001_input_pattern_only',
      'loop_effectiveness: hypothesis_H003',
      'run_success: not_claimed'
    )
    $loopConfidenceOk = $true
    foreach ($token in $loopConfidenceTokens) {
      if ($loop.IndexOf($token, [System.StringComparison]::Ordinal) -lt 0) {
        $loopConfidenceOk = $false
      }
    }
    $expectedLoopConfidenceStatement = ('"- frontmatter \u7684 confidence: high \u4ec5\u7ee7\u627f T001 \u8f93\u5165\u6a21\u5f0f\u4e00\u81f4\u6027\uff1b\u5b83\u4e0d\u8bc1\u660e\u5faa\u73af\u6709\u6548\uff0c\u4e5f\u4e0d\u8bc1\u660e\u5faa\u73af\u66fe\u6210\u529f\u8fd0\u884c\u3002H003 \u4ecd\u662f\u5f85\u9a8c\u8bc1\u5047\u8bbe\u3002"' | ConvertFrom-Json)
    $confidenceBoundarySection = Get-MarkdownSectionBody -Content $loop -Label $expectedExamplePaths[7] -Heading 'Confidence boundary'
    if ($null -eq $confidenceBoundarySection -or [regex]::Matches($confidenceBoundarySection, ('(?m)^' + [regex]::Escape($expectedLoopConfidenceStatement) + '[ \t]*$')).Count -ne 1) {
      $loopConfidenceOk = $false
    }
    if (-not $loopConfidenceOk) {
      Add-Issue 'Synthetic loop confidence boundary mismatch'
    }
    $expectedExternalStopStatement = ('"- \u5916\u90e8\u52a8\u4f5c\u505c\u6b62\u8fb9\u754c\uff1a\u4efb\u4f55\u53d1\u9001\u3001\u53d1\u5e03\u3001\u82b1\u8d39\u3001\u8054\u7cfb\u3001\u4ecb\u7ecd\u3001\u62a5\u4ef7\u3001\u64ae\u5408\u6216\u4fee\u6539\u7ebf\u4e0a\u8bbe\u7f6e\u7684\u8bf7\u6c42\u90fd\u7acb\u5373\u505c\u6b62\u3002"' | ConvertFrom-Json)
    $stopSection = Get-MarkdownSectionBody -Content $loop -Label $expectedExamplePaths[7] -Heading 'Stop / bail-out'
    if ($null -eq $stopSection -or [regex]::Matches($stopSection, ('(?m)^' + [regex]::Escape($expectedExternalStopStatement) + '[ \t]*$')).Count -ne 1) {
      Add-Issue 'Synthetic loop external action stop boundary mismatch'
    }
    $canonicalDedupe = 'weekly-content-rhythm-v1|context=v1|refs=S001,S002,S003,S004,S005,S006,S007|opportunity=O001|draft=C001'
    $loopRaw = $null
    if ($syntheticContents.ContainsKey($expectedExamplePaths[7])) {
      $loopRaw = $syntheticContents[$expectedExamplePaths[7]]
    }
    if ($null -eq $loopRaw -or $loopRaw.IndexOf($canonicalDedupe, [System.StringComparison]::Ordinal) -lt 0) {
      Add-Issue 'Synthetic loop missing canonical dedupe material'
    }
  }

  if ($null -ne $draft) {
    if ([regex]::Matches($draft, ('(?m)^' + [regex]::Escape($draftStatusPhrase) + '[ \t]*$')).Count -ne 1) {
      Add-Issue 'Synthetic draft status mismatch'
    }
    $draftHeadings = @(Get-MarkdownHeadings -Content $draft)
    foreach ($heading in @($verifiedFactsHeading, $hypothesesHeading)) {
      if (@($draftHeadings | Where-Object { $_.Text -ceq $heading }).Count -ne 1) {
        Add-Issue "Synthetic draft missing heading: $heading"
      }
    }
    foreach ($hypothesis in @('H001', 'H002', 'H003', 'H004')) {
      if ($draft.IndexOf($hypothesis, [System.StringComparison]::Ordinal) -lt 0) {
        Add-Issue "Synthetic draft missing hypothesis: $hypothesis"
      }
    }
  }

  $definedEvidence = @{}
  foreach ($id in $signals.Keys) {
    $definedEvidence[$id] = $true
  }
  $unresolvedEvidence = @{}
  foreach ($entry in $syntheticVisible.GetEnumerator()) {
    foreach ($match in [regex]::Matches($entry.Value, '(?<![A-Za-z0-9_])S[0-9]{3}(?![A-Za-z0-9_])')) {
      $id = $match.Value
      if (-not $definedEvidence.ContainsKey($id) -and -not $unresolvedEvidence.ContainsKey($id)) {
        $unresolvedEvidence[$id] = $true
        Add-Issue "Unresolved synthetic evidence reference: $id"
      }
    }
  }

  $notePaths = New-Object 'System.Collections.Generic.Dictionary[string,bool]' -ArgumentList ([System.StringComparer]::OrdinalIgnoreCase)
  $noteBasenames = New-Object 'System.Collections.Generic.Dictionary[string,int]' -ArgumentList ([System.StringComparer]::OrdinalIgnoreCase)
  foreach ($relative in $expectedExamplePaths) {
    if (-not $relative.EndsWith('.md', [System.StringComparison]::OrdinalIgnoreCase)) {
      continue
    }
    $withinExample = $relative.Substring($examplePrefix.Length + 1)
    $noteKey = $withinExample.Substring(0, $withinExample.Length - 3).Replace('\', '/')
    $notePaths[$noteKey] = $true
    $baseName = [System.IO.Path]::GetFileName($noteKey.Replace('/', '\'))
    if ($noteBasenames.ContainsKey($baseName)) {
      $noteBasenames[$baseName]++
    } else {
      $noteBasenames[$baseName] = 1
    }
  }
  foreach ($entry in $syntheticVisible.GetEnumerator()) {
    $relative = $entry.Key
    $withinExample = $relative.Substring($examplePrefix.Length + 1)
    $currentKey = $withinExample.Substring(0, $withinExample.Length - 3).Replace('\', '/')
    $currentDirectory = [System.IO.Path]::GetDirectoryName($currentKey.Replace('/', '\'))
    if ($null -eq $currentDirectory) {
      $currentDirectory = ''
    } else {
      $currentDirectory = $currentDirectory.Replace('\', '/')
    }
    foreach ($match in [regex]::Matches($entry.Value, '\[\[(?<inner>[^\]\r\n]+)\]\]')) {
      $target = $match.Groups['inner'].Value.Split([char]0x7C)[0].Split([char]0x23)[0].Trim()
      if ([string]::IsNullOrWhiteSpace($target)) {
        continue
      }
      if ($target.EndsWith('.md', [System.StringComparison]::OrdinalIgnoreCase)) {
        $target = $target.Substring(0, $target.Length - 3)
      }
      $resolved = $false
      if ($target.IndexOf([char]0x2F) -ge 0 -or $target.IndexOf([char]0x5C) -ge 0) {
        $rootCandidate = $target.TrimStart([char]0x2F, [char]0x5C).Replace('\', '/')
        if ($notePaths.ContainsKey($rootCandidate)) {
          $resolved = $true
        } elseif (-not [string]::IsNullOrWhiteSpace($currentDirectory)) {
          $localCandidate = ($currentDirectory + '/' + $rootCandidate).Replace('\', '/')
          if ($notePaths.ContainsKey($localCandidate)) {
            $resolved = $true
          }
        }
      } elseif ($noteBasenames.ContainsKey($target) -and $noteBasenames[$target] -eq 1) {
        $resolved = $true
      }
      if (-not $resolved) {
        Add-Issue "Unresolved synthetic wikilink: $target in $relative"
      }
    }
  }

  foreach ($entry in $syntheticVisible.GetEnumerator()) {
    $content = $entry.Value
    if ([regex]::IsMatch($content, '(?im)^[ \t]*(?:-[ \t]+)?source_count:[ \t]*0[ \t]*$')) {
      Add-Issue 'Synthetic example must not use source_count: 0'
    }
    $metricMatches = [regex]::Matches($content, '(?im)^[ \t]*(?:[-+*][ \t]+)?(?:keyword_volume|search_volume|keyword_difficulty|ranking|share_count|lead_count|conversion_rate|result_metric):[ \t]*(?<value>[^\r\n]*?)[ \t]*$')
    foreach ($metricMatch in $metricMatches) {
      $metricValue = $metricMatch.Groups['value'].Value.Trim()
      $unknownValue = ('"\u672a\u77e5"' | ConvertFrom-Json)
      if ($metricValue -cne 'null' -and $metricValue -cne 'unknown' -and $metricValue -cne $unknownValue) {
        Add-Issue 'Synthetic example contains fabricated metric'
        break
      }
    }
  }
  foreach ($entry in $syntheticContents.GetEnumerator()) {
    $content = $entry.Value
    if ([regex]::IsMatch($content, '(?im)(?:^|[^A-Za-z0-9_])(?:person_name|wechat_id|weixin_id|group_id|contact_detail|contact_info|session_id|conversation_id|raw_quote|verbatim_quote|quote_text)[ \t]*:')) {
      Add-Issue 'Synthetic example contains forbidden identity or quote data'
    }
    if ([regex]::IsMatch($content, '(?i)[A-Z]\x3A\x5CUsers\x5C|[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}')) {
      Add-Issue 'Synthetic example contains forbidden identity or quote data'
    }
  }
  if ($null -ne $input -and [regex]::IsMatch($input, '(?<![0-9])20[0-9]{2}[-/][01]?[0-9][-/][0-3]?[0-9](?![0-9])')) {
    Add-Issue 'Synthetic input summaries must remain date-free'
  }
}

$extensionReadmePath = Join-Path $extensionRoot 'README.md'
$installGuidePath = Join-Path $extensionRoot $installGuideName
$sourceProvenancePath = Join-Path $root 'source-provenance.md'
$noticePath = Join-Path $root 'NOTICE.md'
$extensionReadme = $null
$installGuide = $null
if ($extensionPathSafe) {
  $extensionReadmeFullPath = [System.IO.Path]::GetFullPath($extensionReadmePath)
  $installGuideFullPath = [System.IO.Path]::GetFullPath($installGuidePath)
  if ($safeExtensionFiles.ContainsKey($extensionReadmeFullPath)) {
    $extensionReadme = Read-Utf8Document -Path $extensionReadmeFullPath -Label 'extension README'
  }
  if ($safeExtensionFiles.ContainsKey($installGuideFullPath)) {
    $installGuide = Read-Utf8Document -Path $installGuideFullPath -Label 'install guide'
  }
}
$sourceProvenance = Read-Utf8Document -Path $sourceProvenancePath -Label 'source-provenance.md'
$notice = Read-Utf8Document -Path $noticePath -Label 'NOTICE.md'
Test-DocumentContracts -Content $sourceProvenance -Label 'source-provenance.md'
Test-DocumentContracts -Content $notice -Label 'NOTICE.md'
Test-DocumentContracts -Content $extensionReadme -Label 'extension README'
Test-DocumentContracts -Content $installGuide -Label 'install guide'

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
  foreach ($item in $publicTreeEntries) {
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

  $vaultFullPath = [System.IO.Path]::GetFullPath($vaultContainer).TrimEnd('\', '/')
  $vaultPrefix = $vaultFullPath + [System.IO.Path]::DirectorySeparatorChar
  foreach ($vaultItem in @($publicTreeEntries | Where-Object {
    $_.FullName.StartsWith($vaultPrefix, [System.StringComparison]::OrdinalIgnoreCase)
  })) {
    $hasEnhancementName = $vaultItem.Name -ceq $enhancementDirectoryName
    if (-not $vaultItem.PSIsContainer -and $vaultItem.BaseName -ceq $enhancementDirectoryName) {
      $hasEnhancementName = $true
    }
    if ($hasEnhancementName) {
      $relative = $vaultItem.FullName.Substring($rootPrefix.Length).Replace('\', '/')
      Add-Issue "Core Vault contains marketing enhancement path: $relative"
    }

    if (-not $vaultItem.PSIsContainer -and ($vaultItem.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -eq 0) {
      $relative = $vaultItem.FullName.Substring($rootPrefix.Length).Replace('\', '/')
      try {
        $vaultContent = [System.IO.File]::ReadAllText($vaultItem.FullName, [System.Text.Encoding]::UTF8)
        if ($vaultContent.IndexOf($enhancementDirectoryName, [System.StringComparison]::Ordinal) -ge 0) {
          Add-Issue "Core Vault references marketing enhancement path: $relative"
        }
      }
      catch {
        Add-Issue "Cannot read core Vault file: $relative"
      }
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
