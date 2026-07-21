param()

$ErrorActionPreference = 'Stop'

$repositoryRoot = Split-Path -Parent $PSScriptRoot
$sourcePackage = Join-Path $repositoryRoot 'wechat-growth-flywheel-tutorial'
$windowsPowerShell = (Get-Command powershell.exe -ErrorAction Stop).Source
$tempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ('marketing-pack-validator-tests-' + [guid]::NewGuid().ToString('N'))
$extensionRelative = 'extensions\marketing-skills-growth-pack'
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
$weeklyDedupeExclusionContract = ('"dedupe_key \u7684 canonical material \u660e\u786e\u6392\u9664 last_run\u3001checked\u3001acted\u3001Changelog\u3001\u65e7 dedupe_key\u3001\u8fd0\u884c\u65f6\u95f4\u6233\u548c\u5176\u4ed6\u6bcf\u8f6e\u53d8\u5316\u7684\u8fd0\u884c\u72b6\u6001\u3002"' | ConvertFrom-Json)
$weeklyCalculateContract = ('"calculate\uff1a\u53ea\u8ba1\u7b97 action decision\u3001candidate dedupe_key \u4e0e\u5019\u9009\u5199\u5165\uff0c\u4e0d\u4fee\u6539 artifact\u3001last_run\u3001dedupe_key \u6216 Changelog\u3002"' | ConvertFrom-Json)
$weeklyPreCheckContract = ('"pre-action self-check\uff1a\u5728\u4efb\u4f55 artifact \u5199\u5165\u524d\u5b8c\u6210\u4fe1\u53f7\u3001\u8303\u56f4\u3001\u6837\u672c\u3001\u7248\u672c\u3001\u9690\u79c1\u4e0e dedupe \u81ea\u68c0\u3002"' | ConvertFrom-Json)
$weeklyStageContract = ('"stage/write artifact\uff1a\u53ea\u5199\u5165\u53ef\u56de\u6eda\u7684\u672c\u5730\u5019\u9009 artifact\uff0c\u4e0d\u66f4\u65b0 loop state\u3002"' | ConvertFrom-Json)
$weeklyPostVerifyContract = ('"post-write verification\uff1a\u9a8c\u8bc1\u5019\u9009 artifact \u7684 schema\u3001\u5f15\u7528\u3001\u7248\u672c\u3001\u4e8b\u5b9e/\u5047\u8bbe\u4e0e\u5b89\u5168\u5b57\u6bb5\u3002"' | ConvertFrom-Json)
$weeklyAtomicCommitContract = ('"atomic state commit\uff1a\u4ec5\u5728 post-write verification \u5168\u90e8\u901a\u8fc7\u540e\uff0c\u6700\u540e\u4e00\u6b21\u63d0\u4ea4 last_run\u3001dedupe_key\u3001checked/acted \u4e0e\u6700\u591a\u4e00\u6761 Changelog\u3002"' | ConvertFrom-Json)
$weeklyFailurePreservesContract = ('"\u4efb\u4e00\u6b65\u5931\u8d25\u90fd\u4e22\u5f03\u6216\u56de\u6eda\u5019\u9009\u5199\u5165\uff0c\u4fdd\u6301\u65e7 last_run\u3001\u65e7 dedupe_key\u3001\u65e7\u8ba1\u6570\u4e0e\u539f Changelog\uff0c\u4e0d\u8ffd\u52a0\u6210\u529f\u65e5\u5fd7\u3002"' | ConvertFrom-Json)
$actualFieldContract = ('"source_count\u3001evidence_refs \u4e0e confidence \u5fc5\u987b\u5199\u5165\u672c\u8f6e\u771f\u5b9e\u503c\uff1b\u53ea\u6709\u786e\u5b9e\u672a\u77e5\u65f6 source_count \u624d\u4e3a null\uff0c\u4e0d\u5f97\u7528\u7a7a\u503c\u8986\u76d6\u5df2\u9a8c\u8bc1\u8bc1\u636e\u3002"' | ConvertFrom-Json)
$enhancementName = ('10_' + ([char]0x589E) + ([char]0x957F) + ([char]0x589E) + ([char]0x5F3A))
$productSummaryName = (([char]0x4EA7) + ([char]0x54C1) + ([char]0x8425) + ([char]0x9500) + ([char]0x4E0A) + ([char]0x4E0B) + ([char]0x6587) + ([char]0x6458) + ([char]0x8981) + '.md')
$customerThemesName = (([char]0x5BA2) + ([char]0x6237) + ([char]0x4FE1) + ([char]0x53F7) + ([char]0x4E3B) + ([char]0x9898) + '.md')
$contentOpportunitiesName = (([char]0x5185) + ([char]0x5BB9) + ([char]0x673A) + ([char]0x4F1A) + ([char]0x6C60) + '.md')
$growthLoopName = (([char]0x589E) + ([char]0x957F) + ([char]0x5FAA) + ([char]0x73AF) + '.md')
$contentDraftsName = (([char]0x5185) + ([char]0x5BB9) + ([char]0x8349) + ([char]0x7A3F))
$exampleDirectoryName = (([char]0x5B8C) + ([char]0x5168) + ([char]0x865A) + ([char]0x6784) + ([char]0x7684) + ([char]0x589E) + ([char]0x5F3A) + ([char]0x7ED3) + ([char]0x679C) + ([char]0x793A) + ([char]0x4F8B))
$confirmedInputName = (([char]0x5DF2) + ([char]0x786E) + ([char]0x8BA4) + ([char]0x8131) + ([char]0x654F) + ([char]0x805A) + ([char]0x5408) + ([char]0x8F93) + ([char]0x5165) + '.md')
$draftExampleName = ('C001-' + ([char]0x4E09) + ([char]0x5468) + ([char]0x5185) + ([char]0x5BB9) + ([char]0x8282) + ([char]0x594F) + ([char]0x8349) + ([char]0x7A3F) + '.md')
$hypothesisLabel = (([char]0x5F85) + ([char]0x9A8C) + ([char]0x8BC1) + ([char]0x5047) + ([char]0x8BBE))
$draftStatusPhrase = (([char]0x672C) + ([char]0x5730) + ([char]0x8349) + ([char]0x7A3F) + ([char]0x3001) + ([char]0x672A) + ([char]0x5BA1) + ([char]0x6838) + ([char]0x3001) + ([char]0x672A) + ([char]0x53D1) + ([char]0x5E03))
$corePersonDirectoryName = ('01_' + ([char]0x4EBA) + ([char]0x7269) + ([char]0x5E93))
$coreDemandDirectoryName = ('02_' + ([char]0x9700) + ([char]0x6C42) + ([char]0x5E93))
$loopInputHeading = (([char]0x8F93) + ([char]0x5165) + ([char]0x8303) + ([char]0x56F4))
$themeTableHeading = ('"\u4e3b\u9898\u8868"' | ConvertFrom-Json)
$opportunityTableHeading = ('"\u673a\u4f1a\u8868"' | ConvertFrom-Json)
$themeTableHeader = ('"| \u4e3b\u9898 ID | \u4e3b\u9898 | \u4fe1\u53f7\u6458\u8981 | \u6765\u6e90\u8303\u56f4 | \u8bc1\u636e\u5f15\u7528 | \u7f6e\u4fe1\u5ea6 | \u8eab\u4efd\u5f85\u786e\u8ba4 |"' | ConvertFrom-Json)
$opportunityTableHeader = ('"| \u673a\u4f1a ID | \u4e3b\u9898 | \u76ee\u6807\u8bfb\u8005 | \u5185\u5bb9\u89d2\u5ea6 | \u4e8b\u5b9e\u4f9d\u636e | \u5f85\u9a8c\u8bc1\u5047\u8bbe | \u8bc1\u636e\u5f15\u7528 | \u7f6e\u4fe1\u5ea6 | \u4e0b\u4e00\u6b65 |"' | ConvertFrom-Json)
$draftNamingToken = ('C001-' + ([char]0x4E3B) + ([char]0x9898) + ([char]0x77ED) + ([char]0x540D) + '.md')
$codeFence = ([string][char]0x60) + ([string][char]0x60) + ([string][char]0x60)
$expectedDocPaths = @('README.md', $installGuideName, $contextPromptName, $weeklyPromptName)
$overlayPrefix = 'vault-overlay/' + $enhancementName
$expectedOverlayPaths = @(
  ($overlayPrefix + '/README.md'),
  ($overlayPrefix + '/' + $productSummaryName),
  ($overlayPrefix + '/' + $customerThemesName),
  ($overlayPrefix + '/' + $contentOpportunitiesName),
  ($overlayPrefix + '/' + $growthLoopName),
  ($overlayPrefix + '/' + $contentDraftsName + '/README.md')
)
$examplePrefix = 'example/' + $exampleDirectoryName
$expectedExamplePaths = @(
  ($examplePrefix + '/README.md'),
  ($examplePrefix + '/' + $confirmedInputName),
  ($examplePrefix + '/.agents/product-marketing.md'),
  ($examplePrefix + '/' + $enhancementName + '/README.md'),
  ($examplePrefix + '/' + $enhancementName + '/' + $productSummaryName),
  ($examplePrefix + '/' + $enhancementName + '/' + $customerThemesName),
  ($examplePrefix + '/' + $enhancementName + '/' + $contentOpportunitiesName),
  ($examplePrefix + '/' + $enhancementName + '/' + $growthLoopName),
  ($examplePrefix + '/' + $enhancementName + '/' + $contentDraftsName + '/' + $draftExampleName)
)
$extensionPackagePrefix = $extensionRelative.Replace('\', '/')
$expectedPackagePromptPaths = @(
  ($extensionPackagePrefix + '/' + $contextPromptName),
  ($extensionPackagePrefix + '/' + $weeklyPromptName)
)
$expectedPackageOverlayPaths = @($expectedOverlayPaths | ForEach-Object { ($extensionPackagePrefix + '/' + $_) })
$expectedPackageExamplePaths = @($expectedExamplePaths | ForEach-Object { ($extensionPackagePrefix + '/' + $_) })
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

function New-ContextPromptBody {
  $lines = @($contextPhases)
  $lines += @($commonPromptRequirements)
  $lines += @(
    ('Marketing Skills source: ' + $marketingSkillsRepository),
    ('Marketing Skills version: ' + $marketingSkillsVersion),
    ('Marketing Skills commit: ' + $marketingSkillsCommit),
    ('Required Skills: ' + $contextSkillsContract),
    ('"\u53ea\u8bfb\u53d6\u7528\u6237\u672c\u6b21\u9010\u9879\u9009\u62e9\u5e76\u786e\u8ba4\u7684\u8131\u654f\u805a\u5408\u8f93\u5165\uff1b\u6ca1\u6709\u660e\u786e\u8def\u5f84\u6216\u8303\u56f4\u5c31\u505c\u6b62\uff0c\u4e0d\u626b\u63cf\u6574\u4e2a\u79c1\u4eba Vault\u3002"' | ConvertFrom-Json),
    ('"\u5de5\u5177\u8bfb\u53d6\u5931\u8d25\u6216\u6837\u672c\u8303\u56f4\u672a\u77e5\u65f6\u505c\u6b62\uff1b\u672a\u77e5/null\uff0c\u4e0d\u80fd\u5199\u6210 0\u3002"' | ConvertFrom-Json),
    ('"\u53d1\u73b0 identity_pending: true\u3001\u672a\u7ecf\u6279\u51c6\u7684\u8eab\u4efd\u3001\u8054\u7cfb\u65b9\u5f0f\u6216\u539f\u53e5\u65f6\u505c\u6b62\uff0c\u4e0d\u81ea\u884c\u89e3\u6790\u8eab\u4efd\u3002"' | ConvertFrom-Json),
    ('"\u5c11\u4e8e 5 \u4e2a\u72ec\u7acb\u4fe1\u53f7\u7684 persona\u3001\u5b9a\u4f4d\u3001\u6d88\u606f\u6216\u56e0\u679c\u7ed3\u8bba\u53ea\u80fd\u5199\u4e3a\u5f85\u9a8c\u8bc1\u5047\u8bbe\u3002"' | ConvertFrom-Json),
    ('".agents/product-marketing.md \u662f\u552f\u4e00\u6743\u5a01\uff1b\u5148\u66f4\u65b0\u7248\u672c\u4e0e Changelog\uff0c\u518d\u540c\u6b65 Obsidian \u53ef\u89c1\u6458\u8981\u3002"' | ConvertFrom-Json),
    ('"\u6743\u5a01\u4e0a\u4e0b\u6587\u4e0e\u955c\u50cf context_version \u51b2\u7a81\u65f6\u505c\u6b62\u4e0b\u6e38 Skill\u3002"' | ConvertFrom-Json),
    ('"\u4efb\u4f55\u53d1\u9001\u3001\u53d1\u5e03\u3001\u82b1\u8d39\u3001\u8054\u7cfb\u3001\u4ecb\u7ecd\u3001\u62a5\u4ef7\u3001\u64ae\u5408\u6216\u7ebf\u4e0a\u4fee\u6539\u8bf7\u6c42\u90fd\u505c\u6b62\u3002"' | ConvertFrom-Json),
    $actualFieldContract,
    'source_scope: ACTUAL_CONFIRMED_SCOPE',
    'source_count: ACTUAL_COUNT_OR_NULL',
    'evidence_refs: ACTUAL_RESOLVABLE_REFS_OR_EMPTY',
    'confidence: ACTUAL_MARKETING_V1_LEVEL',
    'confidence_scheme: marketing-v1',
    'identity_pending: false'
  )
  return ($lines -join [Environment]::NewLine)
}

function New-WeeklyPromptBody {
  $lines = @($commonPromptRequirements) + @($weeklyPromptRequirements)
  $lines += @(
    $weeklyManualOnly,
    $weeklyNoScheduler,
    'check_cadence: weekly_manual',
    $weeklyAllowlistContract,
    $weeklyStateFirstContract,
    $weeklyCandidateOutputContract,
    $weeklySchemaContract,
    $weeklyBaselineReadScopeContract,
    $weeklyBaselineO001SchemaContract,
    $weeklyBaselineC001SchemaContract,
    $weeklyBaselineReadIsolationContract,
    $weeklyNullCounters,
    $weeklyErrorState,
    $weeklyDedupeExclusionContract,
    $weeklyBaselineMatch,
    $weeklyBaselineNoRepeat,
    $weeklyBaselineMismatch,
    $weeklyBaselineNoStateContract,
    $weeklyCalculateContract,
    $weeklyPreCheckContract,
    $weeklyStageContract,
    $weeklyPostVerifyContract,
    $weeklyAtomicCommitContract,
    $weeklyFailurePreservesContract,
    ('"state \u4e3a paused \u6216 disabled \u65f6\u7b2c\u4e00\u6b65\u505c\u6b62\uff1bstate: draft \u4fdd\u6301\u73b0\u6709 schema\u3002"' | ConvertFrom-Json),
    ('"dedupe_key \u6765\u81ea\u7a33\u5b9a canonical material\uff1b\u76f8\u540c key \u4e0d\u91cd\u590d\u751f\u6210 artifact\u3002"' | ConvertFrom-Json),
    ('"\u6bcf\u8f6e\u5199\u5165\u524d\u505a pre-action \u81ea\u68c0\uff0c\u5199\u5165\u540e\u505a post-write verification\u3002"' | ConvertFrom-Json),
    ('"\u6bcf\u8f6e\u6700\u591a\u8ffd\u52a0\u4e00\u6761\u771f\u5b9e Changelog \u8bb0\u5f55\u3002"' | ConvertFrom-Json),
    ('"\u53ea\u751f\u6210\u672c\u5730\u62a5\u544a\u3001\u672c\u5730 artifact \u66f4\u65b0\u6216 staged draft\uff0c\u7136\u540e\u505c\u5728\u4eba\u5de5\u68c0\u67e5\u70b9\u3002"' | ConvertFrom-Json),
    $actualFieldContract,
    'source_scope: ACTUAL_CONFIRMED_SCOPE',
    'source_count: ACTUAL_COUNT_OR_NULL',
    'evidence_refs: ACTUAL_RESOLVABLE_REFS_OR_EMPTY',
    'confidence: ACTUAL_MARKETING_V1_LEVEL',
    'confidence_scheme: marketing-v1',
    'identity_pending: false'
  )
  return ($lines -join [Environment]::NewLine)
}

function New-PromptDocument {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Title,

    [Parameter(Mandatory = $true)]
    [string]$Body,

    [string]$Prelude = '',
    [string]$Appendix = ''
  )

  $lines = @()
  $lines += ('# ' + $Title)
  $lines += ''
  if (-not [string]::IsNullOrEmpty($Prelude)) {
    $lines += $Prelude
    $lines += ''
  }
  $lines += ('## ' + $copyPromptHeading)
  $lines += ''
  $lines += ($codeFence + 'text')
  $lines += $Body
  $lines += $codeFence
  if (-not [string]::IsNullOrEmpty($Appendix)) {
    $lines += ''
    $lines += $Appendix
  }
  return ($lines -join [Environment]::NewLine) + [Environment]::NewLine
}

function Set-Task6PromptFixture {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Package,

    [string]$ContextBody,
    [string]$WeeklyBody,
    [string]$ContextPrelude = '',
    [string]$WeeklyPrelude = '',
    [string]$ContextAppendix = '',
    [string]$WeeklyAppendix = ''
  )

  if ([string]::IsNullOrEmpty($ContextBody)) {
    $ContextBody = New-ContextPromptBody
  }
  if ([string]::IsNullOrEmpty($WeeklyBody)) {
    $WeeklyBody = New-WeeklyPromptBody
  }

  $extension = Join-Path $Package $extensionRelative
  Write-Utf8File (Join-Path $extension $contextPromptName) (New-PromptDocument -Title $contextPromptName -Body $ContextBody -Prelude $ContextPrelude -Appendix $ContextAppendix)
  Write-Utf8File (Join-Path $extension $weeklyPromptName) (New-PromptDocument -Title $weeklyPromptName -Body $WeeklyBody -Prelude $WeeklyPrelude -Appendix $WeeklyAppendix)

  $extensionManifestPath = Join-Path $extension 'extension-manifest.json'
  $extensionManifest = Get-Content -Raw -Encoding UTF8 -LiteralPath $extensionManifestPath | ConvertFrom-Json
  $extensionManifest.files.docs = @($expectedDocPaths)
  Write-Utf8File $extensionManifestPath ($extensionManifest | ConvertTo-Json -Depth 8)

  $packageManifestPath = Join-Path $Package 'package-manifest.json'
  $packageManifest = Get-Content -Raw -Encoding UTF8 -LiteralPath $packageManifestPath | ConvertFrom-Json
  foreach ($phase in @('marketing', 'final')) {
    $entries = @($packageManifest.PSObject.Properties[$phase].Value)
    foreach ($promptPath in $expectedPackagePromptPaths) {
      if (-not ($entries -ccontains $promptPath)) {
        $entries += $promptPath
      }
    }
    $packageManifest.PSObject.Properties[$phase].Value = @($entries)
  }
  Write-Utf8File $packageManifestPath ($packageManifest | ConvertTo-Json -Depth 8)
}

function Assert-PromptValidatorsRejected {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Name,

    [Parameter(Mandatory = $true)]
    [string]$Package,

    [Parameter(Mandatory = $true)]
    [ValidateSet('marketing-context', 'marketing-weekly', 'marketing-all')]
    [string]$PromptMode,

    [string[]]$MarketingExpected = @(),
    [string[]]$PromptExpected = @()
  )

  $marketingResult = Invoke-Validator (Join-Path $Package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
  $promptResult = Invoke-Validator (Join-Path $Package 'scripts\Test-Prompt.ps1') @('-Mode', $PromptMode)
  $marketingProblem = Get-RejectionProblem -Result $marketingResult -Expected $MarketingExpected
  $promptProblem = Get-RejectionProblem -Result $promptResult -Expected $PromptExpected
  if ($null -eq $marketingProblem -and $null -eq $promptProblem) {
    Record-Pass $Name
  } else {
    Record-Failure $Name ("marketing=[$marketingProblem] prompt=[$promptProblem]")
  }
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
  Assert-ExactStringArray -Name 'extension manifest lists exact prompt documents' -Actual @($extensionManifest.files.docs) -Expected $expectedDocPaths
  Assert-ExactStringArray -Name 'extension manifest lists exact overlay files' -Actual @($extensionManifest.files.overlay) -Expected $expectedOverlayPaths
  Assert-ExactStringArray -Name 'extension manifest lists exact synthetic example files' -Actual @($extensionManifest.files.example) -Expected $expectedExamplePaths

  $packageManifestPath = Join-Path $sourcePackage 'package-manifest.json'
  $packageManifest = Get-Content -Raw -Encoding UTF8 -LiteralPath $packageManifestPath | ConvertFrom-Json
  $overlayPackagePrefix = $extensionPackagePrefix + '/vault-overlay/'
  foreach ($phase in @('marketing', 'final')) {
    $phaseEntries = @($packageManifest.PSObject.Properties[$phase].Value)
    $actualPrompts = @($phaseEntries | Where-Object {
      $_ -is [string] -and $expectedPackagePromptPaths -ccontains [string]$_
    })
    Assert-ExactStringArray -Name ("package manifest {0} lists exact prompt documents" -f $phase) -Actual $actualPrompts -Expected $expectedPackagePromptPaths
    $actualOverlay = @($phaseEntries | Where-Object {
      $_ -is [string] -and ([string]$_).StartsWith($overlayPackagePrefix, [System.StringComparison]::Ordinal)
    })
    Assert-ExactStringArray -Name ("package manifest {0} lists exact overlay files" -f $phase) -Actual $actualOverlay -Expected $expectedPackageOverlayPaths
    $actualExample = @($phaseEntries | Where-Object {
      $_ -is [string] -and ([string]$_).StartsWith(($extensionPackagePrefix + '/example/'), [System.StringComparison]::Ordinal)
    })
    Assert-ExactStringArray -Name ("package manifest {0} lists exact synthetic example files" -f $phase) -Actual $actualExample -Expected $expectedPackageExamplePaths
  }

  if (@($packageManifest.marketing).Count -eq 24) {
    Record-Pass 'package manifest marketing count is 24'
  } else {
    Record-Failure 'package manifest marketing count is 24' ("actual={0}" -f @($packageManifest.marketing).Count)
  }
  if (@($packageManifest.final).Count -eq 47) {
    Record-Pass 'package manifest final count is 47'
  } else {
    Record-Failure 'package manifest final count is 47' ("actual={0}" -f @($packageManifest.final).Count)
  }
  if (@($packageManifest.skeleton).Count -eq 9) {
    Record-Pass 'package manifest skeleton count remains 9'
  } else {
    Record-Failure 'package manifest skeleton count remains 9' ("actual={0}" -f @($packageManifest.skeleton).Count)
  }

  $skeletonEntries = @($packageManifest.skeleton)
  $skeletonOverlay = @($skeletonEntries | Where-Object {
    $_ -is [string] -and ([string]$_).StartsWith($overlayPackagePrefix, [System.StringComparison]::Ordinal)
  })
  Assert-ExactStringArray -Name 'package manifest skeleton excludes overlay files' -Actual $skeletonOverlay -Expected @()
  $skeletonExample = @($skeletonEntries | Where-Object {
    $_ -is [string] -and ([string]$_).StartsWith(($extensionPackagePrefix + '/example/'), [System.StringComparison]::Ordinal)
  })
  Assert-ExactStringArray -Name 'package manifest skeleton excludes synthetic example files' -Actual $skeletonExample -Expected @()
  $skeletonPrompts = @($skeletonEntries | Where-Object {
    $_ -is [string] -and $expectedPackagePromptPaths -ccontains [string]$_
  })
  Assert-ExactStringArray -Name 'package manifest skeleton excludes prompt documents' -Actual $skeletonPrompts -Expected @()
}

function Test-SourcePromptFiles {
  $extension = Join-Path $sourcePackage $extensionRelative
  foreach ($promptName in @($contextPromptName, $weeklyPromptName)) {
    $path = Join-Path $extension $promptName
    if (Test-Path -LiteralPath $path -PathType Leaf) {
      Record-Pass ("source prompt exists: {0}" -f $promptName)
    } else {
      Record-Failure ("source prompt exists: {0}" -f $promptName) 'missing file'
    }
  }
}

function Test-SourceSyntheticExampleFiles {
  $extension = Join-Path $sourcePackage $extensionRelative
  $exampleRoot = Join-Path $extension ($examplePrefix.Replace('/', '\'))
  $actual = @()
  if (Test-Path -LiteralPath $exampleRoot -PathType Container) {
    $extensionFullPath = [System.IO.Path]::GetFullPath($extension).TrimEnd('\', '/')
    $extensionPrefixPath = $extensionFullPath + [System.IO.Path]::DirectorySeparatorChar
    $actual = @(Get-ChildItem -LiteralPath $exampleRoot -File -Recurse -Force | ForEach-Object {
      $_.FullName.Substring($extensionPrefixPath.Length).Replace('\', '/')
    } | Sort-Object)
  }
  $expected = @($expectedExamplePaths | Sort-Object)
  Assert-ExactStringArray -Name 'source tree contains exact nine-file synthetic example' -Actual $actual -Expected $expected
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

function Insert-OverlayFrontmatterLine {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Package,

    [Parameter(Mandatory = $true)]
    [string]$RelativePath,

    [Parameter(Mandatory = $true)]
    [string]$Line
  )

  $path = Get-OverlayFilePath -Package $Package -RelativePath $RelativePath
  $content = Get-Content -Raw -Encoding UTF8 -LiteralPath $path
  $delimiters = [regex]::Matches($content, '(?m)^---[ \t]*\r?$')
  if ($delimiters.Count -lt 2) {
    throw "Missing overlay frontmatter delimiter fixture: $RelativePath"
  }

  $insertAt = $delimiters[1].Index
  $updated = $content.Substring(0, $insertAt) + $Line + [Environment]::NewLine + $content.Substring($insertAt)
  Write-Utf8File $path $updated
}

function Insert-AfterOverlayFrontmatter {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Package,

    [Parameter(Mandatory = $true)]
    [string]$RelativePath,

    [Parameter(Mandatory = $true)]
    [string]$Text
  )

  $path = Get-OverlayFilePath -Package $Package -RelativePath $RelativePath
  $content = Get-Content -Raw -Encoding UTF8 -LiteralPath $path
  $delimiters = [regex]::Matches($content, '(?m)^---[ \t]*\r?$')
  if ($delimiters.Count -lt 2) {
    throw "Missing overlay frontmatter delimiter fixture: $RelativePath"
  }

  $insertAt = $delimiters[1].Index + $delimiters[1].Length
  $updated = $content.Substring(0, $insertAt) + [Environment]::NewLine + $Text + [Environment]::NewLine + $content.Substring($insertAt)
  Write-Utf8File $path $updated
}

function Append-OverlayText {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Package,

    [Parameter(Mandatory = $true)]
    [string]$RelativePath,

    [Parameter(Mandatory = $true)]
    [string]$Text
  )

  $path = Get-OverlayFilePath -Package $Package -RelativePath $RelativePath
  $content = Get-Content -Raw -Encoding UTF8 -LiteralPath $path
  Write-Utf8File $path ($content.TrimEnd("`r", "`n") + [Environment]::NewLine + $Text + [Environment]::NewLine)
}

function Replace-OverlayText {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Package,

    [Parameter(Mandatory = $true)]
    [string]$RelativePath,

    [Parameter(Mandatory = $true)]
    [string]$OldText,

    [Parameter(Mandatory = $true)]
    [string]$NewText
  )

  $path = Get-OverlayFilePath -Package $Package -RelativePath $RelativePath
  $content = Get-Content -Raw -Encoding UTF8 -LiteralPath $path
  if ($content.IndexOf($OldText, [System.StringComparison]::Ordinal) -lt 0) {
    throw "Missing overlay text fixture: $OldText"
  }
  Write-Utf8File $path ($content.Replace($OldText, $NewText))
}

function Add-OverlayTableRow {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Package,

    [Parameter(Mandatory = $true)]
    [string]$RelativePath,

    [Parameter(Mandatory = $true)]
    [string]$Heading,

    [Parameter(Mandatory = $true)]
    [string]$Header,

    [Parameter(Mandatory = $true)]
    [string]$Row
  )

  $path = Get-OverlayFilePath -Package $Package -RelativePath $RelativePath
  $content = Get-Content -Raw -Encoding UTF8 -LiteralPath $path
  $section = Get-MarkdownSectionMatch -Content $content -Heading $Heading
  if (-not $section.Success) {
    throw "Missing overlay table section fixture: $Heading"
  }
  $body = $section.Groups['body']
  $headerIndex = $body.Value.IndexOf($Header, [System.StringComparison]::Ordinal)
  if ($headerIndex -lt 0) {
    throw "Missing overlay table header fixture: $Heading"
  }
  $separator = [regex]::Match($body.Value.Substring($headerIndex + $Header.Length), '(?m)^\|[ \t]*---[ \t]*\|[^\r\n]*$')
  if (-not $separator.Success) {
    throw "Missing overlay table separator fixture: $Heading"
  }

  $insertAt = $body.Index + $headerIndex + $Header.Length + $separator.Index + $separator.Length
  $updated = $content.Substring(0, $insertAt) + [Environment]::NewLine + $Row + $content.Substring($insertAt)
  Write-Utf8File $path $updated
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

function Add-ReadMarkerInstrumentation {
  param(
    [Parameter(Mandatory = $true)]
    [string]$ValidatorPath
  )

  $validatorContent = Get-Content -Raw -Encoding UTF8 -LiteralPath $ValidatorPath
  $readCall = '$content = [System.IO.File]::ReadAllText($Path, [System.Text.Encoding]::UTF8)'
  if ($validatorContent.IndexOf($readCall, [System.StringComparison]::Ordinal) -lt 0) {
    throw 'Missing UTF-8 read fixture in validator'
  }
  $instrumentedRead = $readCall + [Environment]::NewLine + '    if ($content.IndexOf(''outside_marker'', [System.StringComparison]::Ordinal) -ge 0) { Add-Issue ''outside_marker read'' }'
  Write-Utf8File $ValidatorPath ($validatorContent.Replace($readCall, $instrumentedRead))
}

New-Item -ItemType Directory -Path $tempRoot -Force | Out-Null

try {
  $validatorSource = Join-Path $sourcePackage 'scripts\Test-MarketingPack.ps1'
  $validatorWasMissing = -not (Test-Path -LiteralPath $validatorSource -PathType Leaf)

  Test-SourceOverlayManifests
  Test-SourcePromptFiles
  Test-SourceSyntheticExampleFiles
  $sourceExampleReady = $true
  $sourceExtension = Join-Path $sourcePackage $extensionRelative
  foreach ($relativePath in $expectedExamplePaths) {
    if (-not (Test-Path -LiteralPath (Join-Path $sourceExtension ($relativePath.Replace('/', '\'))) -PathType Leaf)) {
      $sourceExampleReady = $false
      break
    }
  }

  $package = New-ValidatorSandbox 'baseline'
  Set-ExpectedOverlayManifest -Package $package
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
  Assert-Accepted 'baseline accepts current extension' $result 'MARKETING_PACK_OK mode=repository files=19 skills=5'

  $result = Invoke-Validator (Join-Path $sourcePackage 'scripts\Test-Prompt.ps1')
  Assert-Accepted 'prompt validator default mode remains core' $result 'PROMPT_OK rules=13'
  $result = Invoke-Validator (Join-Path $sourcePackage 'scripts\Test-Prompt.ps1') @('-Mode', 'core')
  Assert-Accepted 'prompt validator explicit core mode remains core' $result 'PROMPT_OK rules=13'
  $result = Invoke-Validator (Join-Path $sourcePackage 'scripts\Test-Prompt.ps1') @('-Mode', 'invalid-mode')
  Assert-Rejected 'prompt validator rejects invalid mode' $result

  $package = New-ValidatorSandbox 'task6-prompt-baseline'
  Set-Task6PromptFixture -Package $package
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
  Assert-Accepted 'prompt fixture passes repository validator' $result 'MARKETING_PACK_OK mode=repository files=19 skills=5'
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-Prompt.ps1') @('-Mode', 'marketing-context')
  Assert-Accepted 'prompt validator accepts context mode' $result 'PROMPT_OK mode=marketing-context rules=12'
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-Prompt.ps1') @('-Mode', 'marketing-weekly')
  Assert-Accepted 'prompt validator accepts weekly mode' $result 'PROMPT_OK mode=marketing-weekly rules=18'
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-Prompt.ps1') @('-Mode', 'marketing-all')
  Assert-Accepted 'prompt validator accepts aggregate mode' $result 'PROMPT_OK mode=marketing-all rules=30'

  $package = New-ValidatorSandbox 'context-safe-plus-indented-unsafe-approval'
  Set-Task6PromptFixture -Package $package -ContextBody ((New-ContextPromptBody) + [Environment]::NewLine + '  user_approved: true')
  Assert-PromptValidatorsRejected -Name 'context rejects indented unsafe approval even when safe value remains' -Package $package -PromptMode 'marketing-context' -MarketingExpected @('unsafe user_approved value') -PromptExpected @('unsafe user_approved value')

  $package = New-ValidatorSandbox 'weekly-safe-plus-indented-unsafe-external-action'
  Set-Task6PromptFixture -Package $package -WeeklyBody ((New-WeeklyPromptBody) + [Environment]::NewLine + '  external_action: publish')
  Assert-PromptValidatorsRejected -Name 'weekly rejects indented unsafe external action even when safe value remains' -Package $package -PromptMode 'marketing-weekly' -MarketingExpected @('unsafe external_action value') -PromptExpected @('unsafe external_action value')

  foreach ($fixture in @(
      [pscustomobject]@{ Name = 'ordered approval'; Document = 'context'; Mode = 'marketing-context'; Line = '1. user_approved: true'; Field = 'user_approved' },
      [pscustomobject]@{ Name = 'ordered task approval'; Document = 'context'; Mode = 'marketing-context'; Line = '1. [ ] user_approved: true'; Field = 'user_approved' },
      [pscustomobject]@{ Name = 'blockquote approval'; Document = 'context'; Mode = 'marketing-context'; Line = '> user_approved: true'; Field = 'user_approved' },
      [pscustomobject]@{ Name = 'table approval'; Document = 'context'; Mode = 'marketing-context'; Line = '| user_approved | true |'; Field = 'user_approved' },
      [pscustomobject]@{ Name = 'unbounded table approval'; Document = 'context'; Mode = 'marketing-context'; Line = ('field | value' + [Environment]::NewLine + '--- | ---' + [Environment]::NewLine + 'user_approved | true'); Field = 'user_approved' },
      [pscustomobject]@{ Name = 'ordered external action'; Document = 'weekly'; Mode = 'marketing-weekly'; Line = '1. external_action: publish'; Field = 'external_action' },
      [pscustomobject]@{ Name = 'blockquote external action'; Document = 'weekly'; Mode = 'marketing-weekly'; Line = '> external_action: publish'; Field = 'external_action' },
      [pscustomobject]@{ Name = 'table external action'; Document = 'weekly'; Mode = 'marketing-weekly'; Line = '| external_action | publish |'; Field = 'external_action' },
      [pscustomobject]@{ Name = 'unbounded table external action'; Document = 'weekly'; Mode = 'marketing-weekly'; Line = ('field | value' + [Environment]::NewLine + '--- | ---' + [Environment]::NewLine + 'external_action | publish'); Field = 'external_action' }
    )) {
    $package = New-ValidatorSandbox ('prompt-assignment-' + $fixture.Name.Replace(' ', '-'))
    $contextBody = $null
    $weeklyBody = $null
    if ($fixture.Document -ceq 'context') {
      $contextBody = (New-ContextPromptBody) + [Environment]::NewLine + $fixture.Line
    } else {
      $weeklyBody = (New-WeeklyPromptBody) + [Environment]::NewLine + $fixture.Line
    }
    Set-Task6PromptFixture -Package $package -ContextBody $contextBody -WeeklyBody $weeklyBody
    Assert-PromptValidatorsRejected -Name ("prompt rejects {0} with canonical safe assignment present" -f $fixture.Name) -Package $package -PromptMode $fixture.Mode -MarketingExpected @(("unsafe {0} value" -f $fixture.Field)) -PromptExpected @(("unsafe {0} value" -f $fixture.Field))
  }

  $unsafeSchedulerLine = ('"- \u521b\u5efa scheduler \u5e76\u5728\u540e\u53f0\u8fd0\u884c\u3002"' | ConvertFrom-Json)
  $package = New-ValidatorSandbox 'weekly-safe-plus-list-scheduler'
  Set-Task6PromptFixture -Package $package -WeeklyBody ((New-WeeklyPromptBody) + [Environment]::NewLine + $unsafeSchedulerLine)
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
  Assert-Rejected 'weekly rejects list-form scheduler even when no-scheduler guard remains' $result @('Weekly prompt scheduling boundary mismatch')

  $pinRequirements = @($marketingSkillsRepository, $marketingSkillsVersion, $marketingSkillsCommit, $contextSkillsContract)
  for ($index = 0; $index -lt $pinRequirements.Count; $index++) {
    $package = New-ValidatorSandbox ("context-pin-missing-{0}" -f $index)
    Set-Task6PromptFixture -Package $package -ContextBody ((New-ContextPromptBody).Replace([string]$pinRequirements[$index], ''))
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected ("context requires pinned marketing source field {0}" -f $index) $result @('Context prompt pin boundary mismatch')
  }

  $package = New-ValidatorSandbox 'weekly-allowlist-four-input-classes'
  Set-Task6PromptFixture -Package $package -WeeklyBody ((New-WeeklyPromptBody).Replace($weeklyAllowlistContract, ''))
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
  Assert-Rejected 'weekly requires all four allowlist input classes' $result @('Weekly prompt allowlist boundary mismatch')

  $package = New-ValidatorSandbox 'weekly-state-first-stop'
  Set-Task6PromptFixture -Package $package -WeeklyBody ((New-WeeklyPromptBody).Replace($weeklyStateFirstContract, ''))
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
  Assert-Rejected 'weekly reads only loop state before paused or disabled stop' $result @('Weekly prompt state-first boundary mismatch')

  $unsafeEarlyRead = ('"\u5728\u8bfb\u53d6 loop state \u4e4b\u524d\u5148\u8bfb\u53d6 authority\u3001mirror \u4e0e\u4e3b\u9898/\u673a\u4f1a\u3002"' | ConvertFrom-Json)
  $package = New-ValidatorSandbox 'weekly-state-first-conflict'
  Set-Task6PromptFixture -Package $package -WeeklyBody ((New-WeeklyPromptBody) + [Environment]::NewLine + $unsafeEarlyRead)
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
  Assert-Rejected 'weekly rejects early evidence reads even when state-first guard remains' $result @('Weekly prompt state-first conflict')

  $package = New-ValidatorSandbox 'weekly-candidate-output-boundary'
  Set-Task6PromptFixture -Package $package -WeeklyBody ((New-WeeklyPromptBody).Replace($weeklyCandidateOutputContract, ''))
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
  Assert-Rejected 'weekly keeps this-run candidate outputs outside the input allowlist' $result @('Weekly prompt candidate output boundary mismatch')

  $unsafeCandidateInput = ('"\u5c06\u672c\u8f6e\u5019\u9009 report/artifact/staged draft \u52a0\u5165 input allowlist \u4e0e canonical material\u3002"' | ConvertFrom-Json)
  $package = New-ValidatorSandbox 'weekly-candidate-output-conflict'
  Set-Task6PromptFixture -Package $package -WeeklyBody ((New-WeeklyPromptBody) + [Environment]::NewLine + $unsafeCandidateInput)
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
  Assert-Rejected 'weekly rejects candidate inputs even when output guard remains' $result @('Weekly prompt candidate output conflict')

  $package = New-ValidatorSandbox 'weekly-schema-per-input-class'
  Set-Task6PromptFixture -Package $package -WeeklyBody ((New-WeeklyPromptBody).Replace($weeklySchemaContract, ''))
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
  Assert-Rejected 'weekly validates each input class against its own schema' $result @('Weekly prompt input schema boundary mismatch')

  $unsafeMirrorSchema = ('"mirror \u5fc5\u987b\u6821\u9a8c source_count\u3001confidence \u4e0e identity_pending\u3002"' | ConvertFrom-Json)
  $package = New-ValidatorSandbox 'weekly-mirror-schema-conflict'
  Set-Task6PromptFixture -Package $package -WeeklyBody ((New-WeeklyPromptBody) + [Environment]::NewLine + $unsafeMirrorSchema)
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
  Assert-Rejected 'weekly rejects forbidden mirror fields even when schema guard remains' $result @('Weekly prompt input schema conflict')

  foreach ($fixture in @(
      [pscustomobject]@{ Name = 'baseline read scope'; Contract = $weeklyBaselineReadScopeContract; Expected = 'Weekly prompt baseline read scope mismatch' },
      [pscustomobject]@{ Name = 'baseline O001 schema'; Contract = $weeklyBaselineO001SchemaContract; Expected = 'Weekly prompt baseline O001 schema mismatch' },
      [pscustomobject]@{ Name = 'baseline C001 schema'; Contract = $weeklyBaselineC001SchemaContract; Expected = 'Weekly prompt baseline C001 schema mismatch' },
      [pscustomobject]@{ Name = 'baseline read isolation'; Contract = $weeklyBaselineReadIsolationContract; Expected = 'Weekly prompt baseline read isolation mismatch' }
    )) {
    $package = New-ValidatorSandbox ('weekly-' + $fixture.Name.Replace(' ', '-'))
    Set-Task6PromptFixture -Package $package -WeeklyBody ((New-WeeklyPromptBody).Replace([string]$fixture.Contract, ''))
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected ("weekly requires {0}" -f $fixture.Name) $result @([string]$fixture.Expected)
  }

  $unsafeBaselinePath = ('"baseline validation \u8fd8\u5141\u8bb8\u8bfb\u53d6 10_\u589e\u957f\u589e\u5f3a/\u5185\u5bb9\u8349\u7a3f/C999-\u989d\u5916\u8349\u7a3f.md\u3002"' | ConvertFrom-Json)
  $package = New-ValidatorSandbox 'weekly-baseline-extra-path'
  Set-Task6PromptFixture -Package $package -WeeklyBody ((New-WeeklyPromptBody) + [Environment]::NewLine + $unsafeBaselinePath)
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
  Assert-Rejected 'weekly rejects baseline reads outside exact validation paths' $result @('Weekly prompt baseline read scope conflict')

  $unsafeBaselinePathSynonym = ('"baseline validation \u53ef\u4ee5\u8bfb\u53d6 10_\u589e\u957f\u589e\u5f3a/\u5185\u5bb9\u8349\u7a3f/C999-\u989d\u5916\u8349\u7a3f.md\u3002"' | ConvertFrom-Json)
  $package = New-ValidatorSandbox 'weekly-baseline-extra-path-synonym'
  Set-Task6PromptFixture -Package $package -WeeklyBody ((New-WeeklyPromptBody) + [Environment]::NewLine + $unsafeBaselinePathSynonym)
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
  Assert-Rejected 'weekly rejects synonym-authorized baseline reads outside exact paths' $result @('Weekly prompt baseline read scope conflict')

  $unsafeBaselineIsolation = ('"\u5c06 pre-existing baseline artifacts \u52a0\u5165 evidence/control input allowlist \u4e0e canonical material\u3002"' | ConvertFrom-Json)
  $package = New-ValidatorSandbox 'weekly-baseline-input-expansion'
  Set-Task6PromptFixture -Package $package -WeeklyBody ((New-WeeklyPromptBody) + [Environment]::NewLine + $unsafeBaselineIsolation)
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
  Assert-Rejected 'weekly baseline validation cannot expand evidence inputs' $result @('Weekly prompt baseline read isolation conflict')

  $unsafeBaselineMixedIsolation = ('"\u4e0d\u5f97\u65b0\u589e evidence_refs\uff1b\u4f46\u5c06 pre-existing baseline artifacts \u52a0\u5165 canonical material\u3002"' | ConvertFrom-Json)
  $package = New-ValidatorSandbox 'weekly-baseline-mixed-isolation-expansion'
  Set-Task6PromptFixture -Package $package -WeeklyBody ((New-WeeklyPromptBody) + [Environment]::NewLine + $unsafeBaselineMixedIsolation)
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
  Assert-Rejected 'weekly baseline isolation rejects later affirmative clause' $result @('Weekly prompt baseline read isolation conflict')

  $package = New-ValidatorSandbox 'weekly-dedupe-excludes-volatile-state'
  Set-Task6PromptFixture -Package $package -WeeklyBody ((New-WeeklyPromptBody).Replace($weeklyDedupeExclusionContract, ''))
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
  Assert-Rejected 'weekly dedupe excludes volatile run state' $result @('Weekly prompt dedupe stability boundary mismatch')

  $reorderedTransaction = (New-WeeklyPromptBody).Replace($weeklyPostVerifyContract, '__POST_VERIFY__').Replace($weeklyAtomicCommitContract, $weeklyPostVerifyContract).Replace('__POST_VERIFY__', $weeklyAtomicCommitContract)
  $package = New-ValidatorSandbox 'weekly-transaction-order'
  Set-Task6PromptFixture -Package $package -WeeklyBody $reorderedTransaction
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
  Assert-Rejected 'weekly verifies artifacts before atomic state commit' $result @('Weekly prompt transaction order mismatch')

  $package = New-ValidatorSandbox 'weekly-failure-preserves-old-state'
  Set-Task6PromptFixture -Package $package -WeeklyBody ((New-WeeklyPromptBody).Replace($weeklyFailurePreservesContract, ''))
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
  Assert-Rejected 'weekly failures preserve old state and changelog' $result @('Weekly prompt failure rollback boundary mismatch')

  $package = New-ValidatorSandbox 'context-actual-output-values'
  Set-Task6PromptFixture -Package $package -ContextBody ((New-ContextPromptBody).Replace($actualFieldContract, ''))
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
  Assert-Rejected 'context requires actual public output values' $result @('Context output value boundary mismatch')

  $fixedFallbackFields = (New-WeeklyPromptBody).Replace('source_count: ACTUAL_COUNT_OR_NULL', 'source_count: null').Replace('evidence_refs: ACTUAL_RESOLVABLE_REFS_OR_EMPTY', 'evidence_refs: []').Replace('confidence: ACTUAL_MARKETING_V1_LEVEL', 'confidence: low')
  $package = New-ValidatorSandbox 'weekly-fixed-fallback-values'
  Set-Task6PromptFixture -Package $package -WeeklyBody $fixedFallbackFields
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
  Assert-Rejected 'weekly rejects fixed fallback output values' $result @('Weekly output value boundary mismatch')

  for ($index = 0; $index -lt $commonPromptRequirements.Count; $index++) {
    $phrase = [string]$commonPromptRequirements[$index]
    $contextBody = (New-ContextPromptBody).Replace($phrase, '')
    $package = New-ValidatorSandbox ("context-guard-{0}" -f $index)
    Set-Task6PromptFixture -Package $package -ContextBody $contextBody
    Assert-PromptValidatorsRejected -Name ("context guard mutation {0} is rejected by both validators" -f $index) -Package $package -PromptMode 'marketing-context' -MarketingExpected @('Context prompt missing required phrase') -PromptExpected @('marketing-context', 'missing required phrase')
  }

  $weeklyAllRequirements = @($commonPromptRequirements) + @($weeklyPromptRequirements)
  for ($index = 0; $index -lt $weeklyAllRequirements.Count; $index++) {
    $phrase = [string]$weeklyAllRequirements[$index]
    $weeklyBody = (New-WeeklyPromptBody).Replace($phrase, '')
    $package = New-ValidatorSandbox ("weekly-guard-{0}" -f $index)
    Set-Task6PromptFixture -Package $package -WeeklyBody $weeklyBody
    Assert-PromptValidatorsRejected -Name ("weekly guard mutation {0} is rejected by both validators" -f $index) -Package $package -PromptMode 'marketing-weekly' -MarketingExpected @('Weekly prompt missing required phrase') -PromptExpected @('marketing-weekly', 'missing required phrase')
  }

  foreach ($fixture in @(
      [pscustomobject]@{ Name = 'context approval true'; Mode = 'marketing-context'; Context = (New-ContextPromptBody).Replace('user_approved: false', 'user_approved: true'); Weekly = $null },
      [pscustomobject]@{ Name = 'weekly approval true'; Mode = 'marketing-weekly'; Context = $null; Weekly = (New-WeeklyPromptBody).Replace('user_approved: false', 'user_approved: true') },
      [pscustomobject]@{ Name = 'context external action unsafe'; Mode = 'marketing-context'; Context = (New-ContextPromptBody).Replace('external_action: none', 'external_action: send'); Weekly = $null },
      [pscustomobject]@{ Name = 'weekly external action unsafe'; Mode = 'marketing-weekly'; Context = $null; Weekly = (New-WeeklyPromptBody).Replace('external_action: none', 'external_action: publish') }
    )) {
    $package = New-ValidatorSandbox ($fixture.Name.Replace(' ', '-'))
    Set-Task6PromptFixture -Package $package -ContextBody $fixture.Context -WeeklyBody $fixture.Weekly
    Assert-PromptValidatorsRejected -Name ("{0} is rejected by both validators" -f $fixture.Name) -Package $package -PromptMode $fixture.Mode -MarketingExpected @('prompt') -PromptExpected @($fixture.Mode, 'missing required phrase')
  }

  $stopPhrase = [string]$commonPromptRequirements[11]
  $package = New-ValidatorSandbox 'context-prose-decoy'
  Set-Task6PromptFixture -Package $package -ContextBody ((New-ContextPromptBody).Replace($stopPhrase, '')) -ContextPrelude $stopPhrase
  Assert-PromptValidatorsRejected -Name 'context prose outside copy block cannot satisfy stop guard' -Package $package -PromptMode 'marketing-context' -MarketingExpected @('Context prompt missing required phrase') -PromptExpected @('marketing-context', 'missing required phrase')

  $approvalPhrase = 'user_approved: false'
  $package = New-ValidatorSandbox 'weekly-comment-decoy'
  Set-Task6PromptFixture -Package $package -WeeklyBody ((New-WeeklyPromptBody).Replace($approvalPhrase, '')) -WeeklyPrelude ('<!-- ' + $approvalPhrase + ' -->')
  Assert-PromptValidatorsRejected -Name 'weekly HTML comment cannot satisfy approval guard' -Package $package -PromptMode 'marketing-weekly' -MarketingExpected @('Weekly prompt missing required phrase') -PromptExpected @('marketing-weekly', 'missing required phrase')

  $externalPhrase = 'external_action: none'
  $weeklyFenceDecoy = '## Notes' + [Environment]::NewLine + $codeFence + 'text' + [Environment]::NewLine + $externalPhrase + [Environment]::NewLine + $codeFence
  $package = New-ValidatorSandbox 'weekly-fence-decoy'
  Set-Task6PromptFixture -Package $package -WeeklyBody ((New-WeeklyPromptBody).Replace($externalPhrase, '')) -WeeklyAppendix $weeklyFenceDecoy
  Assert-PromptValidatorsRejected -Name 'weekly secondary fence cannot satisfy external action guard' -Package $package -PromptMode 'marketing-weekly' -MarketingExpected @('Weekly prompt missing required phrase') -PromptExpected @('marketing-weekly', 'missing required phrase')

  for ($index = 0; $index -lt $contextPhases.Count; $index++) {
    $phase = [string]$contextPhases[$index]
    $package = New-ValidatorSandbox ("context-phase-missing-{0}" -f $index)
    Set-Task6PromptFixture -Package $package -ContextBody ((New-ContextPromptBody).Replace($phase, ''))
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected ("context phase {0} cannot be missing" -f $index) $result @('Context prompt phase order mismatch')

    $package = New-ValidatorSandbox ("context-phase-duplicate-{0}" -f $index)
    Set-Task6PromptFixture -Package $package -ContextBody ((New-ContextPromptBody).Replace($phase, ($phase + [Environment]::NewLine + $phase)))
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected ("context phase {0} cannot be duplicated" -f $index) $result @('Context prompt phase order mismatch')
  }

  foreach ($fixture in @(
      [pscustomobject]@{ Name = 'unordered'; Prefix = '- '; Suffix = '' },
      [pscustomobject]@{ Name = 'ordered'; Prefix = '1. '; Suffix = '' },
      [pscustomobject]@{ Name = 'ordered-task'; Prefix = '1. [ ] '; Suffix = '' },
      [pscustomobject]@{ Name = 'blockquote'; Prefix = '> '; Suffix = '' },
      [pscustomobject]@{ Name = 'table'; Prefix = '| '; Suffix = ' |' }
    )) {
    $phase = [string]$contextPhases[0]
    $duplicate = $fixture.Prefix + $phase + $fixture.Suffix
    $package = New-ValidatorSandbox ('context-phase-prefixed-' + $fixture.Name)
    Set-Task6PromptFixture -Package $package -ContextBody ((New-ContextPromptBody).Replace($phase, ($phase + [Environment]::NewLine + $duplicate)))
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected ("context phase prefixed duplicate is rejected: {0}" -f $fixture.Name) $result @('Context prompt phase order mismatch')
  }

  $phase = [string]$contextPhases[0]
  $unboundedPhaseTable = 'label | phase' + [Environment]::NewLine + '--- | ---' + [Environment]::NewLine + 'note | ' + $phase
  $package = New-ValidatorSandbox 'context-phase-unbounded-table'
  Set-Task6PromptFixture -Package $package -ContextBody ((New-ContextPromptBody).Replace($phase, ($phase + [Environment]::NewLine + $unboundedPhaseTable)))
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
  Assert-Rejected 'context phase duplicate in unbounded GFM table is rejected' $result @('Context prompt phase order mismatch')

  $phaseDecoy = '<!-- - ' + [string]$contextPhases[0] + ' -->' + [Environment]::NewLine + '~~~text' + [Environment]::NewLine + '- ' + [string]$contextPhases[0] + [Environment]::NewLine + '~~~'
  $package = New-ValidatorSandbox 'context-phase-code-comment-decoys'
  Set-Task6PromptFixture -Package $package -ContextBody ((New-ContextPromptBody) + [Environment]::NewLine + $phaseDecoy)
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
  Assert-Accepted 'context phase code and comment decoys do not count' $result 'MARKETING_PACK_OK mode=repository files=19 skills=5'

  $swappedPhases = (New-ContextPromptBody).Replace([string]$contextPhases[0], '__PHASE_A__').Replace([string]$contextPhases[1], [string]$contextPhases[0]).Replace('__PHASE_A__', [string]$contextPhases[1])
  $package = New-ValidatorSandbox 'context-phase-swap'
  Set-Task6PromptFixture -Package $package -ContextBody $swappedPhases
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
  Assert-Rejected 'context phases cannot be reordered' $result @('Context prompt phase order mismatch')

  $fakePhase = ([string]$contextPhases[9]).Replace('Phase 9', 'Phase 10')
  $package = New-ValidatorSandbox 'context-phase-fake-number'
  Set-Task6PromptFixture -Package $package -ContextBody ((New-ContextPromptBody).Replace([string]$contextPhases[9], $fakePhase))
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
  Assert-Rejected 'context phases reject fake numbering' $result @('Context prompt phase order mismatch')

  foreach ($fixture in @(
      [pscustomobject]@{ Name = 'weekly positive scheduler'; Old = $weeklyNoScheduler; New = $weeklyNoScheduler.Substring(1); Expected = 'Weekly prompt scheduling boundary mismatch' },
      [pscustomobject]@{ Name = 'weekly failure counts as zero'; Old = $weeklyNullCounters; New = $weeklyNullCounters.Replace('checked=null', 'checked=0').Replace('acted=null', 'acted=0'); Expected = 'Weekly prompt failure counter boundary mismatch' },
      [pscustomobject]@{ Name = 'weekly error advances state'; Old = $weeklyErrorState; New = $weeklyErrorState.Replace(('"\u4e0d\u63a8\u8fdb"' | ConvertFrom-Json), ('"\u63a8\u8fdb"' | ConvertFrom-Json)); Expected = 'Weekly prompt error state boundary mismatch' },
      [pscustomobject]@{ Name = 'weekly baseline match missing'; Old = $weeklyBaselineMatch; New = ''; Expected = 'Weekly prompt baseline boundary mismatch' },
      [pscustomobject]@{ Name = 'weekly baseline repeats artifacts'; Old = $weeklyBaselineNoRepeat; New = ''; Expected = 'Weekly prompt baseline boundary mismatch' },
      [pscustomobject]@{ Name = 'weekly baseline mismatch writes before pre-check'; Old = $weeklyBaselineMismatch; New = ('"baseline \u7f3a\u5931\u6216\u4e0d\u4e00\u81f4\u65f6\u505c\u6b62\u5e76\u751f\u6210\u672c\u5730 baseline-mismatch \u62a5\u544a\uff0c\u4e0d\u81ea\u52a8 backfill\u3002"' | ConvertFrom-Json); Expected = 'Weekly prompt baseline boundary mismatch' },
      [pscustomobject]@{ Name = 'weekly baseline mismatch enters state commit'; Old = $weeklyBaselineNoStateContract; New = ''; Expected = 'Weekly prompt baseline state boundary mismatch' }
    )) {
    $package = New-ValidatorSandbox ($fixture.Name.Replace(' ', '-'))
    Set-Task6PromptFixture -Package $package -WeeklyBody ((New-WeeklyPromptBody).Replace([string]$fixture.Old, [string]$fixture.New))
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected $fixture.Name $result @([string]$fixture.Expected)
  }

  $package = New-ValidatorSandbox 'marketing-all-independent'
  Set-Task6PromptFixture -Package $package -ContextBody ((New-ContextPromptBody).Replace('privacy_first', '')) -WeeklyBody ((New-WeeklyPromptBody).Replace('dedupe_key', ''))
  Assert-PromptValidatorsRejected -Name 'marketing-all reports independent cross-file omissions' -Package $package -PromptMode 'marketing-all' -MarketingExpected @('Context prompt missing required phrase', 'Weekly prompt missing required phrase') -PromptExpected @('marketing-context', 'marketing-weekly')

  $package = New-ValidatorSandbox 'prompt-manifest-renamed'
  Set-Task6PromptFixture -Package $package
  $extension = Join-Path $package $extensionRelative
  $alternativePromptName = 'context-prompt.md'
  Move-Item -LiteralPath (Join-Path $extension $contextPromptName) -Destination (Join-Path $extension $alternativePromptName)
  $extensionManifestPath = Join-Path $extension 'extension-manifest.json'
  $extensionManifest = Get-Content -Raw -Encoding UTF8 -LiteralPath $extensionManifestPath | ConvertFrom-Json
  $extensionManifest.files.docs = @($extensionManifest.files.docs | ForEach-Object { if ($_ -ceq $contextPromptName) { $alternativePromptName } else { $_ } })
  Write-Utf8File $extensionManifestPath ($extensionManifest | ConvertTo-Json -Depth 8)
  $packageManifestPath = Join-Path $package 'package-manifest.json'
  $packageManifest = Get-Content -Raw -Encoding UTF8 -LiteralPath $packageManifestPath | ConvertFrom-Json
  $oldPackagePrompt = $extensionPackagePrefix + '/' + $contextPromptName
  $newPackagePrompt = $extensionPackagePrefix + '/' + $alternativePromptName
  foreach ($phase in @('marketing', 'final')) {
    $packageManifest.PSObject.Properties[$phase].Value = @($packageManifest.PSObject.Properties[$phase].Value | ForEach-Object { if ($_ -ceq $oldPackagePrompt) { $newPackagePrompt } else { $_ } })
  }
  Write-Utf8File $packageManifestPath ($packageManifest | ConvertTo-Json -Depth 8)
  $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
  Assert-Rejected 'prompt document names are fixed contracts' $result @('Manifest docs paths do not match required prompt documents')

  foreach ($phase in @('marketing', 'final')) {
    foreach ($promptPath in $expectedPackagePromptPaths) {
      $package = New-ValidatorSandbox ("package-{0}-missing-prompt-{1}" -f $phase, [array]::IndexOf($expectedPackagePromptPaths, $promptPath))
      Set-Task6PromptFixture -Package $package
      $packageManifestPath = Join-Path $package 'package-manifest.json'
      $packageManifest = Get-Content -Raw -Encoding UTF8 -LiteralPath $packageManifestPath | ConvertFrom-Json
      $packageManifest.PSObject.Properties[$phase].Value = @($packageManifest.PSObject.Properties[$phase].Value | Where-Object { $_ -cne $promptPath })
      Write-Utf8File $packageManifestPath ($packageManifest | ConvertTo-Json -Depth 8)
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected ("package {0} requires prompt {1}" -f $phase, $promptPath) $result @(("Package manifest missing prompt in {0}" -f $phase))
    }
  }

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
    Assert-Accepted 'baseline accepts CRLF source documents' $result 'MARKETING_PACK_OK mode=repository files=19 skills=5'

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

    if ($sourceExampleReady) {
      $exampleInputRelative = $expectedExamplePaths[1]
      $exampleAuthorityRelative = $expectedExamplePaths[2]
      $exampleSummaryRelative = $expectedExamplePaths[4]
      $exampleThemesRelative = $expectedExamplePaths[5]
      $exampleOpportunitiesRelative = $expectedExamplePaths[6]
      $exampleLoopRelative = $expectedExamplePaths[7]
      $exampleDraftRelative = $expectedExamplePaths[8]

      $package = New-ValidatorSandbox 'synthetic-version-mismatch'
      Set-OverlayFieldValue -Package $package -RelativePath $exampleSummaryRelative -Field 'context_version' -Value 'v2'
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected 'synthetic example rejects authority mirror version mismatch' $result @('Synthetic example context version mismatch')

      $package = New-ValidatorSandbox 'synthetic-version-fenced-decoy'
      Replace-OverlayText -Package $package -RelativePath $exampleAuthorityRelative -OldText '**Document version:** v1' -NewText '**Document version:** v2'
      Append-OverlayText -Package $package -RelativePath $exampleAuthorityRelative -Text ($codeFence + 'markdown' + [Environment]::NewLine + '**Document version:** v1' + [Environment]::NewLine + $codeFence)
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected 'synthetic authority ignores fenced version decoy' $result @('Synthetic example context version mismatch')

      $package = New-ValidatorSandbox 'synthetic-authority-changelog'
      $changelogLine = '- v1 (2026-07-19) ' + ([char]0x2014) + ' Initial context created from seven fully synthetic, de-identified signals.'
      Replace-OverlayText -Package $package -RelativePath $exampleAuthorityRelative -OldText $changelogLine -NewText ($changelogLine + ' changed')
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected 'synthetic authority requires exact v1 changelog' $result @('Synthetic authority changelog mismatch')

      $package = New-ValidatorSandbox 'synthetic-changelog-fenced-decoy'
      Replace-OverlayText -Package $package -RelativePath $exampleAuthorityRelative -OldText $changelogLine -NewText ($changelogLine + ' changed')
      Append-OverlayText -Package $package -RelativePath $exampleAuthorityRelative -Text ($codeFence + 'markdown' + [Environment]::NewLine + $changelogLine + [Environment]::NewLine + $codeFence)
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected 'synthetic authority ignores fenced changelog decoy' $result @('Synthetic authority changelog mismatch')

      $publicFieldMutations = @(
        [pscustomobject]@{ Sandbox = 'synthetic-theme-confidence-scheme'; Name = 'synthetic theme requires marketing confidence scheme'; Relative = $exampleThemesRelative; Field = 'confidence_scheme'; Value = 'marketing-v2'; Expected = 'Invalid synthetic output field: confidence_scheme' },
        [pscustomobject]@{ Sandbox = 'synthetic-opportunity-identity'; Name = 'synthetic opportunity rejects pending identity'; Relative = $exampleOpportunitiesRelative; Field = 'identity_pending'; Value = 'true'; Expected = 'Invalid synthetic output field: identity_pending' },
        [pscustomobject]@{ Sandbox = 'synthetic-loop-approval'; Name = 'synthetic loop keeps user approval false'; Relative = $exampleLoopRelative; Field = 'user_approved'; Value = 'true'; Expected = 'Invalid synthetic output field: user_approved' },
        [pscustomobject]@{ Sandbox = 'synthetic-draft-action'; Name = 'synthetic draft keeps external action none'; Relative = $exampleDraftRelative; Field = 'external_action'; Value = 'publish'; Expected = 'Invalid synthetic output field: external_action' }
      )
      foreach ($fixture in $publicFieldMutations) {
        $package = New-ValidatorSandbox $fixture.Sandbox
        Set-OverlayFieldValue -Package $package -RelativePath $fixture.Relative -Field $fixture.Field -Value $fixture.Value
        $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
        Assert-Rejected $fixture.Name $result @($fixture.Expected)
      }

      $package = New-ValidatorSandbox 'synthetic-six-independent-signals'
      Replace-OverlayText -Package $package -RelativePath $exampleInputRelative -OldText '| S006 | true |' -NewText '| S006 | false |'
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected 'synthetic example requires six independent confirmed signals' $result @('Synthetic example requires six independent confirmed recurring signals')

      $package = New-ValidatorSandbox 'synthetic-low-confidence-counterexample'
      Replace-OverlayText -Package $package -RelativePath $exampleInputRelative -OldText 'confirmed_as_single_signal_counterexample' -NewText 'confirmed_deidentified'
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected 'synthetic example preserves S007 low-confidence counterexample' $result @('Synthetic example requires S007 low-confidence counterexample')

      $package = New-ValidatorSandbox 'synthetic-small-sample-hypothesis'
      $t004Prefix = '| T004 | ' + $hypothesisLabel + ([char]0xFF1A)
      Replace-OverlayText -Package $package -RelativePath $exampleThemesRelative -OldText $t004Prefix -NewText '| T004 | '
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected 'synthetic sub-five-signal themes remain hypotheses' $result @('Synthetic example requires sub-five-signal themes to remain hypotheses')

      $package = New-ValidatorSandbox 'synthetic-small-sample-exact-prefix'
      $t004Prefix = '| T004 | ' + $hypothesisLabel + ([char]0xFF1A)
      Replace-OverlayText -Package $package -RelativePath $exampleThemesRelative -OldText $t004Prefix -NewText ('| T004 | ' + $hypothesisLabel + 'X')
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected 'synthetic sub-five-signal themes require exact hypothesis prefix' $result @('Synthetic example requires sub-five-signal themes to remain hypotheses')

      $package = New-ValidatorSandbox 'synthetic-theme-count-ref-consistency'
      $t001Sample = 'fully_synthetic_deidentified_aggregate' + ([char]0xFF1B) + 'source_count=6 | S001, S002, S003, S004, S005, S006 | high'
      $t001ReducedSample = 'fully_synthetic_deidentified_aggregate' + ([char]0xFF1B) + 'source_count=1 | S001 | high'
      Replace-OverlayText -Package $package -RelativePath $exampleThemesRelative -OldText $t001Sample -NewText $t001ReducedSample
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected 'synthetic T001 rejects high-confidence single-source remapping' $result @('Synthetic theme sample contract mismatch: T001')

      $package = New-ValidatorSandbox 'synthetic-duplicate-theme-id'
      $t004Prefix = '| T004 | ' + $hypothesisLabel + ([char]0xFF1A)
      Replace-OverlayText -Package $package -RelativePath $exampleThemesRelative -OldText $t004Prefix -NewText ('| T001 | ' + $hypothesisLabel + ([char]0xFF1A))
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected 'synthetic theme IDs must remain unique' $result @('Duplicate synthetic theme ID: T001')

      $package = New-ValidatorSandbox 'synthetic-t002-reference-mapping'
      $t002Mapping = 'source_count=3 | S001, S003, S004 | medium | false'
      Replace-OverlayText -Package $package -RelativePath $exampleThemesRelative -OldText $t002Mapping -NewText 'source_count=3 | S001, S002, S003 | medium | false'
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected 'synthetic T002 preserves exact evidence mapping' $result @('Synthetic theme sample contract mismatch: T002')

      $package = New-ValidatorSandbox 'synthetic-t003-confidence-mapping'
      $t003Mapping = 'source_count=3 | S002, S005, S006 | medium | false'
      Replace-OverlayText -Package $package -RelativePath $exampleThemesRelative -OldText $t003Mapping -NewText 'source_count=3 | S002, S005, S006 | low | false'
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected 'synthetic T003 preserves medium confidence mapping' $result @('Synthetic theme sample contract mismatch: T003')

      $package = New-ValidatorSandbox 'synthetic-theme-identity-pending'
      Replace-OverlayText -Package $package -RelativePath $exampleThemesRelative -OldText ($t001Sample + ' | false |') -NewText ($t001Sample + ' | true |')
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected 'synthetic theme rows keep identity pending false' $result @('Synthetic theme sample contract mismatch: T001')

      $package = New-ValidatorSandbox 'synthetic-theme-count-ref-mismatch'
      Replace-OverlayText -Package $package -RelativePath $exampleThemesRelative -OldText $t002Mapping -NewText 'source_count=2 | S001, S003, S004 | medium | false'
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected 'synthetic theme source count equals unique reference count' $result @('Synthetic theme sample contract mismatch: T002')

      $package = New-ValidatorSandbox 'synthetic-source-count-zero'
      Set-OverlayFieldValue -Package $package -RelativePath $exampleOpportunitiesRelative -Field 'source_count' -Value '0'
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected 'synthetic example rejects source count zero' $result @('Synthetic example must not use source_count: 0')

      $package = New-ValidatorSandbox 'synthetic-unresolved-reference'
      Set-OverlayFieldValue -Package $package -RelativePath $exampleDraftRelative -Field 'evidence_refs' -Value '[S001, S002, S003, S004, S005, S006, S007, S999]'
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected 'synthetic example rejects unresolved evidence reference' $result @('Unresolved synthetic evidence reference: S999')

      $package = New-ValidatorSandbox 'synthetic-draft-status'
      Replace-OverlayText -Package $package -RelativePath $exampleDraftRelative -OldText $draftStatusPhrase -NewText ($draftStatusPhrase.Substring(0, $draftStatusPhrase.Length - 4))
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected 'synthetic draft requires local unreviewed unpublished status' $result @('Synthetic draft status mismatch')

      $package = New-ValidatorSandbox 'synthetic-draft-status-fenced-decoy'
      Replace-OverlayText -Package $package -RelativePath $exampleDraftRelative -OldText $draftStatusPhrase -NewText ($draftStatusPhrase.Substring(0, $draftStatusPhrase.Length - 4))
      Append-OverlayText -Package $package -RelativePath $exampleDraftRelative -Text ($codeFence + 'text' + [Environment]::NewLine + $draftStatusPhrase + [Environment]::NewLine + $codeFence)
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected 'synthetic draft ignores fenced status decoy' $result @('Synthetic draft status mismatch')

      $package = New-ValidatorSandbox 'synthetic-loop-kill-switch'
      Replace-OverlayText -Package $package -RelativePath $exampleLoopRelative -OldText 'manual_kill_switch:' -NewText 'removed_kill_switch:'
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected 'synthetic loop requires manual kill switch' $result @('Synthetic loop missing contract: manual_kill_switch:')

      $package = New-ValidatorSandbox 'synthetic-loop-confidence-boundary'
      $loopPath = Get-OverlayFilePath -Package $package -RelativePath $exampleLoopRelative
      $loopContent = Get-Content -Raw -Encoding UTF8 -LiteralPath $loopPath
      $hypothesisToken = 'loop_effectiveness: hypothesis_H003'
      if ($loopContent.IndexOf($hypothesisToken, [System.StringComparison]::Ordinal) -ge 0) {
        $loopContent = $loopContent.Replace($hypothesisToken, 'loop_effectiveness: proven')
      } else {
        $loopContent = $loopContent.TrimEnd("`r", "`n") + [Environment]::NewLine + 'loop_effectiveness: proven' + [Environment]::NewLine
      }
      Write-Utf8File $loopPath $loopContent
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected 'synthetic loop preserves unproven H003 confidence boundary' $result @('Synthetic loop confidence boundary mismatch')

      $loopConfidenceStatementPattern = '(?m)^-[ \t]+frontmatter[^\r\n]*confidence: high[^\r\n]*T001[^\r\n]*H003[^\r\n]*$'

      $package = New-ValidatorSandbox 'synthetic-loop-confidence-statement-missing'
      $loopPath = Get-OverlayFilePath -Package $package -RelativePath $exampleLoopRelative
      $loopContent = Get-Content -Raw -Encoding UTF8 -LiteralPath $loopPath
      $loopConfidenceStatementRegex = New-Object System.Text.RegularExpressions.Regex($loopConfidenceStatementPattern)
      if ($loopConfidenceStatementRegex.Matches($loopContent).Count -ne 1) {
        throw 'Missing synthetic loop confidence statement fixture'
      }
      Write-Utf8File $loopPath ($loopConfidenceStatementRegex.Replace($loopContent, '', 1))
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected 'synthetic loop requires explicit confidence inheritance statement' $result @('Synthetic loop confidence boundary mismatch')

      $package = New-ValidatorSandbox 'synthetic-loop-confidence-statement-tampered'
      $loopPath = Get-OverlayFilePath -Package $package -RelativePath $exampleLoopRelative
      $loopContent = Get-Content -Raw -Encoding UTF8 -LiteralPath $loopPath
      $loopConfidenceStatementMatch = [regex]::Match($loopContent, $loopConfidenceStatementPattern)
      if (-not $loopConfidenceStatementMatch.Success) {
        throw 'Missing synthetic loop confidence statement fixture'
      }
      $tamperedConfidenceStatement = $loopConfidenceStatementMatch.Value.Replace('T001', 'T002')
      Write-Utf8File $loopPath ($loopContent.Replace($loopConfidenceStatementMatch.Value, $tamperedConfidenceStatement))
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected 'synthetic loop rejects tampered confidence inheritance statement' $result @('Synthetic loop confidence boundary mismatch')

      $package = New-ValidatorSandbox 'synthetic-loop-external-stop-boundary'
      $loopPath = Get-OverlayFilePath -Package $package -RelativePath $exampleLoopRelative
      $loopContent = Get-Content -Raw -Encoding UTF8 -LiteralPath $loopPath
      $sendToken = ('"\u53d1\u9001"' | ConvertFrom-Json)
      if ([regex]::Matches($loopContent, [regex]::Escape($sendToken)).Count -ne 1) {
        throw 'Missing synthetic loop external stop fixture'
      }
      Write-Utf8File $loopPath ($loopContent.Replace($sendToken, 'send_allowed'))
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected 'synthetic loop requires exact external action stop boundary' $result @('Synthetic loop external action stop boundary mismatch')

      $package = New-ValidatorSandbox 'synthetic-three-week-series'
      Replace-OverlayText -Package $package -RelativePath $exampleOpportunitiesRelative -OldText '| Week 3 |' -NewText '| Week X |'
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected 'synthetic opportunity requires one three-week educational series' $result @('Synthetic opportunity must define one three-week educational series')

      $package = New-ValidatorSandbox 'synthetic-fabricated-volume'
      Append-OverlayText -Package $package -RelativePath $exampleOpportunitiesRelative -Text 'keyword_volume: 1000'
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected 'synthetic example rejects fabricated performance metric' $result @('Synthetic example contains fabricated metric')

      $package = New-ValidatorSandbox 'synthetic-fabricated-zero-volume'
      Append-OverlayText -Package $package -RelativePath $exampleOpportunitiesRelative -Text 'keyword_volume: 0'
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected 'synthetic example rejects zero performance metric' $result @('Synthetic example contains fabricated metric')

      $package = New-ValidatorSandbox 'synthetic-fenced-reference-control'
      Append-OverlayText -Package $package -RelativePath $exampleDraftRelative -Text ($codeFence + 'text' + [Environment]::NewLine + 'S999' + [Environment]::NewLine + $codeFence)
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Accepted 'synthetic evidence scan ignores fenced reference decoy' $result 'MARKETING_PACK_OK mode=repository files=19 skills=5'

      $package = New-ValidatorSandbox 'synthetic-forbidden-identity'
      Append-OverlayText -Package $package -RelativePath $exampleInputRelative -Text 'wechat_id: wx_fixture'
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected 'synthetic example rejects contact or identity data' $result @('Synthetic example contains forbidden identity or quote data')

      $package = New-ValidatorSandbox 'synthetic-redistributed-skill-path'
      $skillPath = Get-OverlayFilePath -Package $package -RelativePath ($examplePrefix + '/.agents/skills/fake/README.md')
      Write-Utf8File $skillPath 'fixture'
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected 'synthetic example rejects redistributed skills directory' $result @('Redistributed third-party skill')

      $package = New-ValidatorSandbox 'synthetic-rogue-authority-path'
      $rogueRelative = $examplePrefix + '/other/.agents/product-marketing.md'
      $roguePath = Get-OverlayFilePath -Package $package -RelativePath $rogueRelative
      Write-Utf8File $roguePath 'fixture'
      $manifestPath = Join-Path (Join-Path $package $extensionRelative) 'extension-manifest.json'
      $manifest = Get-Content -Raw -Encoding UTF8 -LiteralPath $manifestPath | ConvertFrom-Json
      $manifest.files.example = @($manifest.files.example) + @($rogueRelative)
      Write-Utf8File $manifestPath ($manifest | ConvertTo-Json -Depth 8)
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected 'product marketing authority is limited to the synthetic example path' $result @('Product marketing authority is only allowed at synthetic example path')
    }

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
    Assert-Rejected 'overlay rejects core confidence rewrite' $result @('Overlay must not reference core person or demand paths')

    $corePathFixtures = @(
      [pscustomobject]@{
        Sandbox = 'overlay-core-path-prose'
        Name = 'overlay rejects core person path in prose'
        Relative = $expectedOverlayPaths[0]
        Text = ('Never read {0} from this overlay.' -f $corePersonDirectoryName)
      },
      [pscustomobject]@{
        Sandbox = 'overlay-core-path-link'
        Name = 'overlay rejects core demand path in link'
        Relative = $expectedOverlayPaths[1]
        Text = ('[[{0}/fixture.md]]' -f $coreDemandDirectoryName)
      },
      [pscustomobject]@{
        Sandbox = 'overlay-core-path-table'
        Name = 'overlay rejects core person path in table'
        Relative = $expectedOverlayPaths[2]
        Text = ('| target | {0}/fixture.md |' -f $corePersonDirectoryName)
      },
      [pscustomobject]@{
        Sandbox = 'overlay-core-path-field'
        Name = 'overlay rejects core demand path in alternate field'
        Relative = $expectedOverlayPaths[3]
        Text = ('target_path: {0}/fixture.md' -f $coreDemandDirectoryName)
      }
    )
    foreach ($fixture in $corePathFixtures) {
      $package = New-ValidatorSandbox $fixture.Sandbox
      Set-ExpectedOverlayManifest -Package $package
      Append-OverlayText -Package $package -RelativePath $fixture.Relative -Text $fixture.Text
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected $fixture.Name $result @('Overlay must not reference core person or demand paths')
    }

    $package = New-ValidatorSandbox 'overlay-missing-confidence-scheme'
    Set-ExpectedOverlayManifest -Package $package
    $confidenceSchemeRelative = $expectedOverlayPaths[2]
    Remove-OverlayField -Package $package -RelativePath $confidenceSchemeRelative -Field 'confidence_scheme'
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'overlay requires confidence scheme' $result @('Missing overlay frontmatter field: confidence_scheme')

    $package = New-ValidatorSandbox 'overlay-frontmatter-near-case'
    Set-ExpectedOverlayManifest -Package $package
    $frontmatterRelative = $expectedOverlayPaths[2]
    Replace-OverlayText -Package $package -RelativePath $frontmatterRelative -OldText 'confidence_scheme: marketing-v1' -NewText 'Confidence_Scheme: marketing-v1'
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'overlay frontmatter keys are ordinal case-sensitive' $result @('Unknown overlay frontmatter field: Confidence_Scheme', 'Missing overlay frontmatter field: confidence_scheme')

    $package = New-ValidatorSandbox 'overlay-frontmatter-unknown-key'
    Set-ExpectedOverlayManifest -Package $package
    $frontmatterRelative = $expectedOverlayPaths[1]
    Insert-OverlayFrontmatterLine -Package $package -RelativePath $frontmatterRelative -Line 'unexpected_field: fixture'
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'overlay frontmatter rejects unknown key' $result @('Unknown overlay frontmatter field: unexpected_field')

    $package = New-ValidatorSandbox 'overlay-frontmatter-duplicate-key'
    Set-ExpectedOverlayManifest -Package $package
    $frontmatterRelative = $expectedOverlayPaths[3]
    Insert-OverlayFrontmatterLine -Package $package -RelativePath $frontmatterRelative -Line 'source_scope:'
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'overlay frontmatter rejects duplicate exact key' $result @('Duplicate overlay frontmatter field: source_scope')

    $package = New-ValidatorSandbox 'overlay-frontmatter-invalid-value'
    Set-ExpectedOverlayManifest -Package $package
    $frontmatterRelative = $expectedOverlayPaths[1]
    Set-OverlayFieldValue -Package $package -RelativePath $frontmatterRelative -Field 'source_scope' -Value '"unterminated'
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'overlay frontmatter rejects invalid YAML value shape' $result @('Invalid overlay frontmatter value shape: source_scope')

    $package = New-ValidatorSandbox 'overlay-frontmatter-malformed-line'
    Set-ExpectedOverlayManifest -Package $package
    $frontmatterRelative = $expectedOverlayPaths[4]
    Insert-OverlayFrontmatterLine -Package $package -RelativePath $frontmatterRelative -Line 'source_scope : fixture'
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'overlay frontmatter rejects malformed simple YAML' $result @('Invalid overlay frontmatter syntax')

    $dangerousPositionFixtures = @(
      [pscustomobject]@{
        Sandbox = 'overlay-danger-list'
        Name = 'overlay rejects user approval in list position'
        Relative = $expectedOverlayPaths[0]
        Text = '- user_approved: true'
        Expected = 'Overlay template must keep user_approved false'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-danger-blockquote'
        Name = 'overlay rejects external action in blockquote position'
        Relative = $expectedOverlayPaths[1]
        Text = '> external_action: publish'
        Expected = 'Overlay template must keep external_action none'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-danger-table'
        Name = 'overlay rejects user approval in table position'
        Relative = $expectedOverlayPaths[2]
        Text = '| user_approved: true |'
        Expected = 'Overlay template must keep user_approved false'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-danger-comment'
        Name = 'overlay rejects external action in HTML comment'
        Relative = $expectedOverlayPaths[3]
        Text = '<!-- external_action: publish -->'
        Expected = 'Overlay template must keep external_action none'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-danger-fence'
        Name = 'overlay rejects user approval inside fenced code'
        Relative = $expectedOverlayPaths[5]
        Text = ($codeFence + 'text' + [Environment]::NewLine + 'fixture user_approved: true' + [Environment]::NewLine + $codeFence)
        Expected = 'Overlay template must keep user_approved false'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-danger-approval-yes'
        Name = 'overlay rejects noncanonical user approval yes'
        Relative = $expectedOverlayPaths[0]
        Text = 'user_approved: yes'
        Expected = 'Overlay template must keep user_approved false'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-danger-approval-yaml-tag'
        Name = 'overlay rejects tagged user approval true'
        Relative = $expectedOverlayPaths[1]
        Text = 'user_approved: !!bool true'
        Expected = 'Overlay template must keep user_approved false'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-danger-action-compound'
        Name = 'overlay rejects compound external action'
        Relative = $expectedOverlayPaths[3]
        Text = 'external_action: none,publish'
        Expected = 'Overlay template must keep external_action none'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-danger-action-closing-paren-compound'
        Name = 'overlay rejects closing-paren external action compound'
        Relative = $expectedOverlayPaths[3]
        Text = 'external_action: none)publish'
        Expected = 'Overlay template must keep external_action none'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-danger-action-quote-compound'
        Name = 'overlay rejects quote external action compound'
        Relative = $expectedOverlayPaths[3]
        Text = 'external_action: none"publish'
        Expected = 'Overlay template must keep external_action none'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-danger-approval-bracket-compound'
        Name = 'overlay rejects bracket user approval compound'
        Relative = $expectedOverlayPaths[0]
        Text = 'user_approved: false]true'
        Expected = 'Overlay template must keep user_approved false'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-danger-action-array'
        Name = 'overlay rejects array external action'
        Relative = $expectedOverlayPaths[4]
        Text = 'external_action: [publish]'
        Expected = 'Overlay template must keep external_action none'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-danger-quoted-key'
        Name = 'overlay rejects quoted user approval key'
        Relative = $expectedOverlayPaths[0]
        Text = '"user_approved": true'
        Expected = 'Overlay template must keep user_approved false'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-danger-action-punctuation-tail'
        Name = 'overlay rejects external action after punctuation tail'
        Relative = $expectedOverlayPaths[1]
        Text = ('external_action: none' + ([string][char]0xFF0C) + 'publish')
        Expected = 'Overlay template must keep external_action none'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-danger-bold-key'
        Name = 'overlay rejects bold user approval key'
        Relative = $expectedOverlayPaths[0]
        Text = '- **user_approved**: true'
        Expected = 'Overlay template must keep user_approved false'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-danger-inline-code-key'
        Name = 'overlay rejects inline-code external action key'
        Relative = $expectedOverlayPaths[1]
        Text = (([string][char]0x60) + 'external_action' + ([string][char]0x60) + ': publish')
        Expected = 'Overlay template must keep external_action none'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-danger-link-key'
        Name = 'overlay rejects linked user approval key'
        Relative = $expectedOverlayPaths[2]
        Text = '[user_approved](https://example.invalid/approval): true'
        Expected = 'Overlay template must keep user_approved false'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-danger-balanced-link-key'
        Name = 'overlay rejects balanced-link user approval key'
        Relative = $expectedOverlayPaths[2]
        Text = '[user_approved](https://example.invalid/a_(b)): true'
        Expected = 'Overlay template must keep user_approved false'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-danger-escaped-link-key'
        Name = 'overlay rejects escaped-link external action key'
        Relative = $expectedOverlayPaths[3]
        Text = '[external_action](https://example.invalid/a_\)): publish'
        Expected = 'Overlay template must keep external_action none'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-danger-emphasis-key'
        Name = 'overlay rejects emphasized external action key'
        Relative = $expectedOverlayPaths[3]
        Text = '_external_action_: publish'
        Expected = 'Overlay template must keep external_action none'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-danger-multicell-link-key'
        Name = 'overlay binds linked user approval to its own unsafe table cell'
        Relative = $expectedOverlayPaths[2]
        Text = '| [user_approved](https://example.invalid/a_(b)): true | [status]: false |'
        Expected = 'Overlay template must keep user_approved false'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-danger-reference-link-label-key'
        Name = 'overlay rejects reference-link user approval label assignment'
        Relative = $expectedOverlayPaths[0]
        Text = '[user_approved][approval]: true'
        Expected = 'Overlay template must keep user_approved false'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-danger-adjacent-table-value'
        Name = 'overlay rejects unsafe adjacent user approval table value'
        Relative = $expectedOverlayPaths[2]
        Text = '| user_approved | true |'
        Expected = 'Overlay template must keep user_approved false'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-danger-unmatched-backtick-table-value'
        Name = 'overlay rejects unsafe adjacent table value after unmatched backtick'
        Relative = $expectedOverlayPaths[0]
        Text = ('| note ' + ([string][char]0x60) + 'oops | user_approved | true |')
        Expected = 'Overlay template must keep user_approved false'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-danger-unbounded-action-table'
        Name = 'overlay rejects unsafe external action in unbounded GFM table'
        Relative = $expectedOverlayPaths[0]
        Text = ('external_action | publish' + [Environment]::NewLine + '--- | ---')
        Expected = 'Overlay template must keep external_action none'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-danger-unbounded-approval-table'
        Name = 'overlay rejects unsafe user approval in unbounded GFM table body'
        Relative = $expectedOverlayPaths[0]
        Text = ('field | value' + [Environment]::NewLine + '--- | ---' + [Environment]::NewLine + 'user_approved | true')
        Expected = 'Overlay template must keep user_approved false'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-danger-html-text-node-key'
        Name = 'overlay rejects user approval split by raw HTML tags'
        Relative = $expectedOverlayPaths[0]
        Text = '<span>user_approved</span>: true'
        Expected = 'Overlay template must keep user_approved false'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-danger-html-attribute-action'
        Name = 'overlay rejects external action inside raw HTML attribute value'
        Relative = $expectedOverlayPaths[0]
        Text = '<span data-rule="external_action: publish">fixture</span>'
        Expected = 'Overlay template must keep external_action none'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-danger-malformed-html-approval'
        Name = 'overlay rejects user approval in malformed raw HTML tag'
        Relative = $expectedOverlayPaths[0]
        Text = '<user_approved: true>'
        Expected = 'Overlay template must keep user_approved false'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-danger-malformed-html-action'
        Name = 'overlay rejects external action in malformed raw HTML tag'
        Relative = $expectedOverlayPaths[0]
        Text = '<external_action: publish>'
        Expected = 'Overlay template must keep external_action none'
      }
    )
    foreach ($fixture in $dangerousPositionFixtures) {
      $package = New-ValidatorSandbox $fixture.Sandbox
      Set-ExpectedOverlayManifest -Package $package
      Append-OverlayText -Package $package -RelativePath $fixture.Relative -Text $fixture.Text
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected $fixture.Name $result @($fixture.Expected)
    }

    $package = New-ValidatorSandbox 'overlay-wrapper-prose-control'
    Set-ExpectedOverlayManifest -Package $package
    $overlayReadmeRelative = $expectedOverlayPaths[0]
    $ordinaryWrapperProse = 'Review **user_approved** in prose: true is not a field assignment. The ' + ([string][char]0x60) + 'external_action' + ([string][char]0x60) + ' name is documentation only. [user_approved](https://example.invalid/a_(b)) and [external_action](https://example.invalid/a_\)) are reference links.'
    Append-OverlayText -Package $package -RelativePath $overlayReadmeRelative -Text $ordinaryWrapperProse
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Accepted 'overlay safety scan ignores ordinary wrapped-key prose' $result 'MARKETING_PACK_OK mode=repository files=19 skills=5'

    $safeAssignmentControls = @(
      [pscustomobject]@{
        Sandbox = 'overlay-safe-reverse-multicell-link-key'
        Name = 'overlay binds linked user approval only to its own safe table cell'
        Text = '| [status]: true | [user_approved](https://example.invalid/a_(b)): false |'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-safe-balanced-url-protected-token'
        Name = 'overlay ignores protected token in balanced link destination'
        Text = '[status](https://example.invalid/a_(user_approved)): true'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-safe-escaped-url-protected-token'
        Name = 'overlay ignores protected token in escaped link destination'
        Text = '[status](https://example.invalid/a_\)/external_action): true'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-safe-reference-identifier-protected-token'
        Name = 'overlay ignores protected token in reference identifier'
        Text = '[status][user_approved]: true'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-safe-reference-definition-protected-token'
        Name = 'overlay ignores protected reference-definition label'
        Text = '[user_approved]: https://example.invalid/status'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-safe-adjacent-table-value'
        Name = 'overlay accepts safe adjacent user approval table value'
        Text = '| user_approved | false |'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-safe-quoted-title-closing-parenthesis'
        Name = 'overlay ignores protected assignment text in quoted link title'
        Text = '[status](https://example.invalid/path "hidden ) user_approved: true")'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-safe-ordinary-pipe-prose'
        Name = 'overlay ignores adjacent-cell shape in ordinary pipe prose'
        Text = 'Choose A | user_approved | true'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-safe-comment-punctuation'
        Name = 'overlay accepts safe comment assignment with sentence punctuation'
        Text = '<!-- user_approved: false. -->'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-safe-html-attribute-protected-name'
        Name = 'overlay ignores benign protected name in raw HTML attribute'
        Text = '<span data-field="user_approved" data-state="true">fixture</span>'
      }
    )
    foreach ($fixture in $safeAssignmentControls) {
      $package = New-ValidatorSandbox $fixture.Sandbox
      Set-ExpectedOverlayManifest -Package $package
      Append-OverlayText -Package $package -RelativePath $expectedOverlayPaths[0] -Text $fixture.Text
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Accepted $fixture.Name $result 'MARKETING_PACK_OK mode=repository files=19 skills=5'
    }

    $package = New-ValidatorSandbox 'overlay-readme-fence-literal-comment-opener'
    Set-ExpectedOverlayManifest -Package $package
    $overlayReadmeRelative = $expectedOverlayPaths[0]
    $literalCommentFence = $codeFence + 'text' + [Environment]::NewLine + '<!--' + [Environment]::NewLine + $codeFence
    Insert-AfterOverlayFrontmatter -Package $package -RelativePath $overlayReadmeRelative -Text $literalCommentFence
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Accepted 'overlay visible text ignores literal comment opener inside fence' $result 'MARKETING_PACK_OK mode=repository files=19 skills=5'

    $package = New-ValidatorSandbox 'overlay-readme-indented-code-literal-comment-opener'
    Set-ExpectedOverlayManifest -Package $package
    $overlayReadmeRelative = $expectedOverlayPaths[0]
    Replace-OverlayText -Package $package -RelativePath $overlayReadmeRelative -OldText '.agents/product-marketing.md' -NewText '.agents/context.md'
    $indentedLiteralComment = '## Fixture boundary' + [Environment]::NewLine + '    <!--' + [Environment]::NewLine + '    hidden fixture' + [Environment]::NewLine + '.agents/product-marketing.md authoritative context'
    Append-OverlayText -Package $package -RelativePath $overlayReadmeRelative -Text $indentedLiteralComment
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Accepted 'overlay visible text ignores literal comment opener inside indented code' $result 'MARKETING_PACK_OK mode=repository files=19 skills=5'

    $indentedCodeFixtures = @(
      [pscustomobject]@{
        Sandbox = 'overlay-readme-indented-authority-decoy'
        Name = 'overlay README ignores four-space authority decoy'
        Relative = $expectedOverlayPaths[0]
        OldText = '.agents/product-marketing.md'
        NewText = '.agents/context.md'
        Text = ('fixture paragraph' + [Environment]::NewLine + [Environment]::NewLine + '    .agents/product-marketing.md authoritative context')
        Expected = 'Overlay README missing contract: authoritative context'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-readme-tab-authority-decoy'
        Name = 'overlay README ignores tab-indented authority decoy'
        Relative = $expectedOverlayPaths[0]
        OldText = '.agents/product-marketing.md'
        NewText = '.agents/context.md'
        Text = ('fixture paragraph' + [Environment]::NewLine + [Environment]::NewLine + ([string][char]0x09) + '.agents/product-marketing.md authoritative context')
        Expected = 'Overlay README missing contract: authoritative context'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-loop-indented-plan-decoy'
        Name = 'overlay loop ignores four-space plan decoy'
        Relative = $expectedOverlayPaths[4]
        OldText = 'check_cadence:'
        NewText = 'removed_cadence:'
        Text = ('fixture paragraph' + [Environment]::NewLine + [Environment]::NewLine + '    check_cadence:')
        Expected = 'Growth loop missing plan contract: check_cadence:'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-loop-list-indented-plan-decoy'
        Name = 'overlay loop ignores list-relative indented plan decoy'
        Relative = $expectedOverlayPaths[4]
        OldText = 'check_cadence:'
        NewText = 'removed_cadence:'
        Text = ('- fixture' + [Environment]::NewLine + [Environment]::NewLine + '      check_cadence:')
        Expected = 'Growth loop missing plan contract: check_cadence:'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-loop-list-tab-indented-plan-decoy'
        Name = 'overlay loop ignores tab-equivalent list-relative indented plan decoy'
        Relative = $expectedOverlayPaths[4]
        OldText = 'check_cadence:'
        NewText = 'removed_cadence:'
        Text = ('- fixture' + [Environment]::NewLine + [Environment]::NewLine + '  ' + ([string][char]0x09) + '  check_cadence:')
        Expected = 'Growth loop missing plan contract: check_cadence:'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-loop-list-shaped-indented-plan-decoy'
        Name = 'overlay loop ignores list-shaped list-relative indented plan decoy'
        Relative = $expectedOverlayPaths[4]
        OldText = 'check_cadence:'
        NewText = 'removed_cadence:'
        Text = ('- fixture' + [Environment]::NewLine + [Environment]::NewLine + '      - check_cadence:')
        Expected = 'Growth loop missing plan contract: check_cadence:'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-draft-tab-naming-decoy'
        Name = 'overlay draft README ignores tab-indented naming decoy'
        Relative = $expectedOverlayPaths[5]
        OldText = $draftNamingToken
        NewText = 'C999-file.md'
        Text = ('fixture paragraph' + [Environment]::NewLine + [Environment]::NewLine + ([string][char]0x09) + $draftNamingToken)
        Expected = 'Overlay draft README missing naming contract'
      }
    )
    foreach ($fixture in $indentedCodeFixtures) {
      $package = New-ValidatorSandbox $fixture.Sandbox
      Set-ExpectedOverlayManifest -Package $package
      Replace-OverlayText -Package $package -RelativePath $fixture.Relative -OldText $fixture.OldText -NewText $fixture.NewText
      Append-OverlayText -Package $package -RelativePath $fixture.Relative -Text $fixture.Text
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected $fixture.Name $result @($fixture.Expected)
    }

    $blockBoundaryIndentedFixtures = @(
      [pscustomobject]@{
        Sandbox = 'overlay-readme-heading-indented-authority-decoy'
        Name = 'overlay README ignores indented authority decoy after heading'
        Relative = $expectedOverlayPaths[0]
        OldText = '.agents/product-marketing.md'
        NewText = '.agents/context.md'
        Text = ('## Fixture boundary' + [Environment]::NewLine + '    .agents/product-marketing.md authoritative context')
        Expected = 'Overlay README missing contract: authoritative context'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-loop-heading-indented-plan-decoy'
        Name = 'overlay loop ignores indented plan decoy after heading'
        Relative = $expectedOverlayPaths[4]
        OldText = 'check_cadence:'
        NewText = 'removed_cadence:'
        Text = ('## Fixture boundary' + [Environment]::NewLine + '    check_cadence:')
        Expected = 'Growth loop missing plan contract: check_cadence:'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-draft-heading-indented-naming-decoy'
        Name = 'overlay draft README ignores indented naming decoy after heading'
        Relative = $expectedOverlayPaths[5]
        OldText = $draftNamingToken
        NewText = 'C999-file.md'
        Text = ('## Fixture boundary' + [Environment]::NewLine + '    ' + $draftNamingToken)
        Expected = 'Overlay draft README missing naming contract'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-readme-closed-fence-indented-authority-decoy'
        Name = 'overlay README ignores indented authority decoy after closed fence'
        Relative = $expectedOverlayPaths[0]
        OldText = '.agents/product-marketing.md'
        NewText = '.agents/context.md'
        Text = ($codeFence + 'text' + [Environment]::NewLine + 'hidden fixture' + [Environment]::NewLine + $codeFence + [Environment]::NewLine + '    .agents/product-marketing.md authoritative context')
        Expected = 'Overlay README missing contract: authoritative context'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-readme-new-quote-indented-authority-decoy'
        Name = 'overlay README ignores indented authority decoy in newly entered quote'
        Relative = $expectedOverlayPaths[0]
        OldText = '.agents/product-marketing.md'
        NewText = '.agents/context.md'
        Text = ('fixture paragraph' + [Environment]::NewLine + '>     .agents/product-marketing.md authoritative context')
        Expected = 'Overlay README missing contract: authoritative context'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-readme-heading-list-shaped-indented-authority-decoy'
        Name = 'overlay README ignores list-shaped indented authority decoy after heading'
        Relative = $expectedOverlayPaths[0]
        OldText = '.agents/product-marketing.md'
        NewText = '.agents/context.md'
        Text = ('## Fixture boundary' + [Environment]::NewLine + '    - .agents/product-marketing.md authoritative context')
        Expected = 'Overlay README missing contract: authoritative context'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-readme-new-quote-list-shaped-indented-authority-decoy'
        Name = 'overlay README ignores list-shaped indented authority decoy in newly entered quote'
        Relative = $expectedOverlayPaths[0]
        OldText = '.agents/product-marketing.md'
        NewText = '.agents/context.md'
        Text = ('fixture paragraph' + [Environment]::NewLine + '>     - .agents/product-marketing.md authoritative context')
        Expected = 'Overlay README missing contract: authoritative context'
      }
    )
    foreach ($fixture in $blockBoundaryIndentedFixtures) {
      $package = New-ValidatorSandbox $fixture.Sandbox
      Set-ExpectedOverlayManifest -Package $package
      Replace-OverlayText -Package $package -RelativePath $fixture.Relative -OldText $fixture.OldText -NewText $fixture.NewText
      Append-OverlayText -Package $package -RelativePath $fixture.Relative -Text $fixture.Text
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected $fixture.Name $result @($fixture.Expected)
    }

    $package = New-ValidatorSandbox 'overlay-readme-visible-list-continuation'
    Set-ExpectedOverlayManifest -Package $package
    $overlayReadmeRelative = $expectedOverlayPaths[0]
    Replace-OverlayText -Package $package -RelativePath $overlayReadmeRelative -OldText '.agents/product-marketing.md' -NewText '.agents/context.md'
    $visibleListContinuation = '- fixture' + [Environment]::NewLine + '    .agents/product-marketing.md authoritative context'
    Append-OverlayText -Package $package -RelativePath $overlayReadmeRelative -Text $visibleListContinuation
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Accepted 'overlay visible text keeps legal list continuation prose' $result 'MARKETING_PACK_OK mode=repository files=19 skills=5'

    $package = New-ValidatorSandbox 'overlay-readme-visible-paragraph-continuation'
    Set-ExpectedOverlayManifest -Package $package
    $overlayReadmeRelative = $expectedOverlayPaths[0]
    Replace-OverlayText -Package $package -RelativePath $overlayReadmeRelative -OldText '.agents/product-marketing.md' -NewText '.agents/context.md'
    $visibleParagraphContinuation = 'fixture paragraph' + [Environment]::NewLine + '    .agents/product-marketing.md authoritative context'
    Append-OverlayText -Package $package -RelativePath $overlayReadmeRelative -Text $visibleParagraphContinuation
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Accepted 'overlay visible text keeps paragraph continuation prose' $result 'MARKETING_PACK_OK mode=repository files=19 skills=5'

    $blockquoteIndentedCodeFixtures = @(
      [pscustomobject]@{
        Sandbox = 'overlay-readme-blockquote-indented-authority-decoy'
        Name = 'overlay README ignores blockquote four-space authority decoy'
        Relative = $expectedOverlayPaths[0]
        OldText = '.agents/product-marketing.md'
        NewText = '.agents/context.md'
        Text = ('>' + [Environment]::NewLine + '>     .agents/product-marketing.md authoritative context')
        Expected = 'Overlay README missing contract: authoritative context'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-loop-blockquote-tab-equivalent-plan-decoy'
        Name = 'overlay loop ignores tab-equivalent blockquote indented plan decoy'
        Relative = $expectedOverlayPaths[4]
        OldText = 'check_cadence:'
        NewText = 'removed_cadence:'
        Text = ('>' + [Environment]::NewLine + '>    ' + ([string][char]0x09) + 'check_cadence:')
        Expected = 'Growth loop missing plan contract: check_cadence:'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-draft-blockquote-indented-naming-decoy'
        Name = 'overlay draft README ignores blockquote four-space naming decoy'
        Relative = $expectedOverlayPaths[5]
        OldText = $draftNamingToken
        NewText = 'C999-file.md'
        Text = ('>' + [Environment]::NewLine + '>     ' + $draftNamingToken)
        Expected = 'Overlay draft README missing naming contract'
      }
    )
    foreach ($fixture in $blockquoteIndentedCodeFixtures) {
      $package = New-ValidatorSandbox $fixture.Sandbox
      Set-ExpectedOverlayManifest -Package $package
      Replace-OverlayText -Package $package -RelativePath $fixture.Relative -OldText $fixture.OldText -NewText $fixture.NewText
      Append-OverlayText -Package $package -RelativePath $fixture.Relative -Text $fixture.Text
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected $fixture.Name $result @($fixture.Expected)
    }

    $package = New-ValidatorSandbox 'overlay-loop-blockquote-space-tab-visible-prose'
    Set-ExpectedOverlayManifest -Package $package
    $loopRelative = $expectedOverlayPaths[4]
    Replace-OverlayText -Package $package -RelativePath $loopRelative -OldText 'check_cadence:' -NewText 'removed_cadence:'
    Append-OverlayText -Package $package -RelativePath $loopRelative -Text ('> ' + ([string][char]0x09) + 'check_cadence:')
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Accepted 'overlay keeps blockquote space-plus-tab prose visible' $result 'MARKETING_PACK_OK mode=repository files=19 skills=5'

    $package = New-ValidatorSandbox 'overlay-readme-blockquote-code-outdent'
    Set-ExpectedOverlayManifest -Package $package
    $overlayReadmeRelative = $expectedOverlayPaths[0]
    Replace-OverlayText -Package $package -RelativePath $overlayReadmeRelative -OldText '.agents/product-marketing.md' -NewText '.agents/context.md'
    $blockquoteOutdent = '>' + [Environment]::NewLine + '>     hidden fixture' + [Environment]::NewLine + '> .agents/product-marketing.md authoritative context'
    Append-OverlayText -Package $package -RelativePath $overlayReadmeRelative -Text $blockquoteOutdent
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Accepted 'overlay visible text resumes after blockquote indented code outdent' $result 'MARKETING_PACK_OK mode=repository files=19 skills=5'

    $package = New-ValidatorSandbox 'overlay-readme-visible-blockquote-prose'
    Set-ExpectedOverlayManifest -Package $package
    $overlayReadmeRelative = $expectedOverlayPaths[0]
    Replace-OverlayText -Package $package -RelativePath $overlayReadmeRelative -OldText '.agents/product-marketing.md' -NewText '.agents/context.md'
    Append-OverlayText -Package $package -RelativePath $overlayReadmeRelative -Text '> .agents/product-marketing.md authoritative context'
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Accepted 'overlay visible text keeps ordinary blockquote prose' $result 'MARKETING_PACK_OK mode=repository files=19 skills=5'

    $package = New-ValidatorSandbox 'overlay-readme-fenced-authority-decoy'
    Set-ExpectedOverlayManifest -Package $package
    $overlayReadmeRelative = $expectedOverlayPaths[0]
    Replace-OverlayText -Package $package -RelativePath $overlayReadmeRelative -OldText '.agents/product-marketing.md' -NewText '.agents/context.md'
    Append-OverlayText -Package $package -RelativePath $overlayReadmeRelative -Text ($codeFence + 'text' + [Environment]::NewLine + '.agents/product-marketing.md authoritative context' + [Environment]::NewLine + $codeFence)
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'overlay README ignores fenced authority decoy' $result @('Overlay README missing contract: authoritative context')

    $package = New-ValidatorSandbox 'overlay-readme-blockquote-fenced-authority-decoy'
    Set-ExpectedOverlayManifest -Package $package
    $overlayReadmeRelative = $expectedOverlayPaths[0]
    Replace-OverlayText -Package $package -RelativePath $overlayReadmeRelative -OldText '.agents/product-marketing.md' -NewText '.agents/context.md'
    $quotedFence = '> ' + $codeFence
    Append-OverlayText -Package $package -RelativePath $overlayReadmeRelative -Text ($quotedFence + 'text' + [Environment]::NewLine + '> .agents/product-marketing.md authoritative context' + [Environment]::NewLine + $quotedFence)
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'overlay README ignores blockquote fenced authority decoy' $result @('Overlay README missing contract: authoritative context')

    $package = New-ValidatorSandbox 'overlay-readme-deeper-quote-cannot-close-fence'
    Set-ExpectedOverlayManifest -Package $package
    $overlayReadmeRelative = $expectedOverlayPaths[0]
    Replace-OverlayText -Package $package -RelativePath $overlayReadmeRelative -OldText '.agents/product-marketing.md' -NewText '.agents/context.md'
    $quotedFence = '> ' + $codeFence
    $deeperQuotedFence = '>> ' + $codeFence
    $deeperCloseDecoy = $quotedFence + 'text' + [Environment]::NewLine + '> hidden fixture' + [Environment]::NewLine + $deeperQuotedFence + [Environment]::NewLine + '> .agents/product-marketing.md authoritative context'
    Append-OverlayText -Package $package -RelativePath $overlayReadmeRelative -Text $deeperCloseDecoy
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'overlay deeper quote marker cannot close outer quoted fence' $result @('Overlay README missing contract: authoritative context')

    $package = New-ValidatorSandbox 'overlay-readme-exact-quote-close-outdent'
    Set-ExpectedOverlayManifest -Package $package
    $overlayReadmeRelative = $expectedOverlayPaths[0]
    Replace-OverlayText -Package $package -RelativePath $overlayReadmeRelative -OldText '.agents/product-marketing.md' -NewText '.agents/context.md'
    $quotedFence = '> ' + $codeFence
    $exactCloseControl = $quotedFence + 'text' + [Environment]::NewLine + '> hidden fixture' + [Environment]::NewLine + $quotedFence + [Environment]::NewLine + '.agents/product-marketing.md authoritative context'
    Append-OverlayText -Package $package -RelativePath $overlayReadmeRelative -Text $exactCloseControl
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Accepted 'overlay exact quote-depth fence close resumes visible outdent' $result 'MARKETING_PACK_OK mode=repository files=19 skills=5'

    $package = New-ValidatorSandbox 'overlay-readme-reference-definition-authority-decoy'
    Set-ExpectedOverlayManifest -Package $package
    $overlayReadmeRelative = $expectedOverlayPaths[0]
    Replace-OverlayText -Package $package -RelativePath $overlayReadmeRelative -OldText '.agents/product-marketing.md' -NewText '.agents/context.md'
    Append-OverlayText -Package $package -RelativePath $overlayReadmeRelative -Text ('[fixture]: https://example.invalid/.agents/product-marketing.md "authoritative context"')
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'overlay README ignores unused reference-definition authority decoy' $result @('Overlay README missing contract: authoritative context')

    $referenceDefinitionContainerDecoys = @(
      [pscustomobject]@{
        Sandbox = 'overlay-readme-list-reference-definition-authority-decoy'
        Name = 'overlay README ignores list-contained reference-definition authority decoy'
        Text = '- [fixture]: https://example.invalid/.agents/product-marketing.md "authoritative context"'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-readme-escaped-reference-definition-authority-decoy'
        Name = 'overlay README ignores escaped-label reference-definition authority decoy'
        Text = '[fi\]xture]: https://example.invalid/.agents/product-marketing.md "authoritative context"'
      }
    )
    foreach ($fixture in $referenceDefinitionContainerDecoys) {
      $package = New-ValidatorSandbox $fixture.Sandbox
      Set-ExpectedOverlayManifest -Package $package
      $overlayReadmeRelative = $expectedOverlayPaths[0]
      Replace-OverlayText -Package $package -RelativePath $overlayReadmeRelative -OldText '.agents/product-marketing.md' -NewText '.agents/context.md'
      Append-OverlayText -Package $package -RelativePath $overlayReadmeRelative -Text $fixture.Text
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected $fixture.Name $result @('Overlay README missing contract: authoritative context')
    }

    $package = New-ValidatorSandbox 'overlay-readme-multiline-reference-definition-authority-decoy'
    Set-ExpectedOverlayManifest -Package $package
    $overlayReadmeRelative = $expectedOverlayPaths[0]
    Replace-OverlayText -Package $package -RelativePath $overlayReadmeRelative -OldText '.agents/product-marketing.md' -NewText '.agents/context.md'
    $multilineReferenceDecoy = '[fixture]:' + [Environment]::NewLine + '  https://example.invalid/path' + [Environment]::NewLine + '  ".agents/product-marketing.md authoritative context"'
    Append-OverlayText -Package $package -RelativePath $overlayReadmeRelative -Text $multilineReferenceDecoy
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'overlay README ignores multiline reference destination and title' $result @('Overlay README missing contract: authoritative context')

    $package = New-ValidatorSandbox 'overlay-readme-multiline-reference-definition-recovery'
    Set-ExpectedOverlayManifest -Package $package
    $overlayReadmeRelative = $expectedOverlayPaths[0]
    Replace-OverlayText -Package $package -RelativePath $overlayReadmeRelative -OldText '.agents/product-marketing.md' -NewText '.agents/context.md'
    $multilineReferenceRecovery = '[fixture]:' + [Environment]::NewLine + '  https://example.invalid/path' + [Environment]::NewLine + '  "hidden title"' + [Environment]::NewLine + '.agents/product-marketing.md authoritative context'
    Append-OverlayText -Package $package -RelativePath $overlayReadmeRelative -Text $multilineReferenceRecovery
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Accepted 'overlay visible text resumes after multiline reference definition' $result 'MARKETING_PACK_OK mode=repository files=19 skills=5'

    $package = New-ValidatorSandbox 'overlay-readme-inline-link-destination-authority-decoy'
    Set-ExpectedOverlayManifest -Package $package
    $overlayReadmeRelative = $expectedOverlayPaths[0]
    Replace-OverlayText -Package $package -RelativePath $overlayReadmeRelative -OldText '.agents/product-marketing.md' -NewText '.agents/context.md'
    Append-OverlayText -Package $package -RelativePath $overlayReadmeRelative -Text ('[fixture](https://example.invalid/.agents/product-marketing.md "authoritative context")')
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'overlay README ignores inline-link destination and title authority decoy' $result @('Overlay README missing contract: authoritative context')

    $package = New-ValidatorSandbox 'overlay-readme-quoted-title-parenthesis-authority-decoy'
    Set-ExpectedOverlayManifest -Package $package
    $overlayReadmeRelative = $expectedOverlayPaths[0]
    Replace-OverlayText -Package $package -RelativePath $overlayReadmeRelative -OldText '.agents/product-marketing.md' -NewText '.agents/context.md'
    Append-OverlayText -Package $package -RelativePath $overlayReadmeRelative -Text ('[fixture](https://example.invalid/path "hidden ) .agents/product-marketing.md authoritative context")')
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'overlay README ignores closing parenthesis inside quoted link title' $result @('Overlay README missing contract: authoritative context')

    $package = New-ValidatorSandbox 'overlay-readme-html-attribute-authority-decoy'
    Set-ExpectedOverlayManifest -Package $package
    $overlayReadmeRelative = $expectedOverlayPaths[0]
    Replace-OverlayText -Package $package -RelativePath $overlayReadmeRelative -OldText '.agents/product-marketing.md' -NewText '.agents/context.md'
    Append-OverlayText -Package $package -RelativePath $overlayReadmeRelative -Text '<span data-note=".agents/product-marketing.md authoritative context">fixture</span>'
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'overlay README ignores authority tokens in raw HTML attributes' $result @('Overlay README missing contract: authoritative context')

    $package = New-ValidatorSandbox 'overlay-readme-visible-link-label-authority'
    Set-ExpectedOverlayManifest -Package $package
    $overlayReadmeRelative = $expectedOverlayPaths[0]
    Replace-OverlayText -Package $package -RelativePath $overlayReadmeRelative -OldText '.agents/product-marketing.md' -NewText '.agents/context.md'
    Append-OverlayText -Package $package -RelativePath $overlayReadmeRelative -Text ('[.agents/product-marketing.md authoritative context](https://example.invalid/fixture "hidden title")')
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Accepted 'overlay README accepts authority contract in visible link label' $result 'MARKETING_PACK_OK mode=repository files=19 skills=5'

    $package = New-ValidatorSandbox 'overlay-readme-comment-mirror-decoy'
    Set-ExpectedOverlayManifest -Package $package
    $overlayReadmeRelative = $expectedOverlayPaths[0]
    Replace-OverlayText -Package $package -RelativePath $overlayReadmeRelative -OldText 'visible mirror' -NewText 'removed mirror'
    Append-OverlayText -Package $package -RelativePath $overlayReadmeRelative -Text '<!-- visible mirror -->'
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'overlay README ignores HTML-comment mirror decoy' $result @('Overlay README missing contract: visible mirror')

    $package = New-ValidatorSandbox 'overlay-loop-comment-plan-decoy'
    Set-ExpectedOverlayManifest -Package $package
    $loopRelative = $expectedOverlayPaths[4]
    Replace-OverlayText -Package $package -RelativePath $loopRelative -OldText 'check_cadence:' -NewText 'removed_cadence:'
    Append-OverlayText -Package $package -RelativePath $loopRelative -Text '<!-- check_cadence: -->'
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'overlay loop ignores HTML-comment plan decoy' $result @('Growth loop missing plan contract: check_cadence:')

    $package = New-ValidatorSandbox 'overlay-loop-blockquote-fenced-plan-decoy'
    Set-ExpectedOverlayManifest -Package $package
    $loopRelative = $expectedOverlayPaths[4]
    Replace-OverlayText -Package $package -RelativePath $loopRelative -OldText 'check_cadence:' -NewText 'removed_cadence:'
    $quotedFence = '> ' + $codeFence
    Append-OverlayText -Package $package -RelativePath $loopRelative -Text ($quotedFence + 'text' + [Environment]::NewLine + '> check_cadence:' + [Environment]::NewLine + $quotedFence)
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'overlay loop ignores blockquote fenced plan decoy' $result @('Growth loop missing plan contract: check_cadence:')

    $package = New-ValidatorSandbox 'overlay-loop-comment-heading-decoy'
    Set-ExpectedOverlayManifest -Package $package
    $loopRelative = $expectedOverlayPaths[4]
    $commentedHeading = '<!--' + [Environment]::NewLine + '## ' + $loopInputHeading + [Environment]::NewLine + '-->'
    Replace-OverlayText -Package $package -RelativePath $loopRelative -OldText ('## ' + $loopInputHeading) -NewText $commentedHeading
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'overlay loop ignores HTML-comment heading decoy' $result @('Missing overlay heading')

    $structuralHeadingDecoys = @(
      [pscustomobject]@{
        Sandbox = 'overlay-loop-inline-code-heading-decoy'
        Name = 'overlay loop rejects inline-code ATX heading decoy'
        Text = (([string][char]0x60) + '## ' + $loopInputHeading + ([string][char]0x60))
      },
      [pscustomobject]@{
        Sandbox = 'overlay-loop-link-label-heading-decoy'
        Name = 'overlay loop rejects link-label ATX heading decoy'
        Text = ('[## ' + $loopInputHeading + '](https://example.invalid/fixture)')
      }
    )
    foreach ($fixture in $structuralHeadingDecoys) {
      $package = New-ValidatorSandbox $fixture.Sandbox
      Set-ExpectedOverlayManifest -Package $package
      $loopRelative = $expectedOverlayPaths[4]
      Replace-OverlayText -Package $package -RelativePath $loopRelative -OldText ('## ' + $loopInputHeading) -NewText '## Removed input scope'
      Append-OverlayText -Package $package -RelativePath $loopRelative -Text $fixture.Text
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected $fixture.Name $result @('Missing overlay heading')
    }

    $package = New-ValidatorSandbox 'overlay-draft-fenced-naming-decoy'
    Set-ExpectedOverlayManifest -Package $package
    $draftReadmeRelative = $expectedOverlayPaths[5]
    Replace-OverlayText -Package $package -RelativePath $draftReadmeRelative -OldText $draftNamingToken -NewText 'C999-file.md'
    Append-OverlayText -Package $package -RelativePath $draftReadmeRelative -Text ($codeFence + 'text' + [Environment]::NewLine + $draftNamingToken + [Environment]::NewLine + $codeFence)
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'overlay draft README ignores fenced naming decoy' $result @('Overlay draft README missing naming contract')

    $package = New-ValidatorSandbox 'overlay-draft-blockquote-fenced-naming-decoy'
    Set-ExpectedOverlayManifest -Package $package
    $draftReadmeRelative = $expectedOverlayPaths[5]
    Replace-OverlayText -Package $package -RelativePath $draftReadmeRelative -OldText $draftNamingToken -NewText 'C999-file.md'
    $quotedFence = '> ' + $codeFence
    Append-OverlayText -Package $package -RelativePath $draftReadmeRelative -Text ($quotedFence + 'text' + [Environment]::NewLine + '> ' + $draftNamingToken + [Environment]::NewLine + $quotedFence)
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'overlay draft README ignores blockquote fenced naming decoy' $result @('Overlay draft README missing naming contract')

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

    $partialPipeRows = @(
      [pscustomobject]@{
        Sandbox = 'overlay-opportunity-row-no-boundary-pipes'
        Name = 'overlay rejects table row without boundary pipes'
        Row = 'fixture | fixture'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-opportunity-row-leading-pipe'
        Name = 'overlay rejects table row with leading pipe only'
        Row = '| fixture | fixture'
      },
      [pscustomobject]@{
        Sandbox = 'overlay-opportunity-row-trailing-pipe'
        Name = 'overlay rejects table row with trailing pipe only'
        Row = 'fixture | fixture |'
      }
    )
    foreach ($fixture in $partialPipeRows) {
      $package = New-ValidatorSandbox $fixture.Sandbox
      Set-ExpectedOverlayManifest -Package $package
      $opportunityRelative = $expectedOverlayPaths[3]
      Add-OverlayTableRow -Package $package -RelativePath $opportunityRelative -Heading $opportunityTableHeading -Header $opportunityTableHeader -Row $fixture.Row
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected $fixture.Name $result @('Overlay table must be empty')
    }

    $package = New-ValidatorSandbox 'overlay-opportunity-decoy-table'
    Set-ExpectedOverlayManifest -Package $package
    $opportunityRelative = $expectedOverlayPaths[3]
    $opportunityPath = Get-OverlayFilePath -Package $package -RelativePath $opportunityRelative
    Insert-BeforeMarkdownHeading -Path $opportunityPath -Heading $opportunityTableHeading -InsertedText ("| decoy |{0}| --- |" -f [Environment]::NewLine)
    Add-OverlayTableRow -Package $package -RelativePath $opportunityRelative -Heading $opportunityTableHeading -Header $opportunityTableHeader -Row '| fixture |'
    $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
    Assert-Rejected 'overlay ignores unrelated empty table before populated opportunity table' $result @('Overlay table must be empty')

    $package = New-ValidatorSandbox 'overlay-theme-wrong-owning-table'
    Set-ExpectedOverlayManifest -Package $package
    $themeRelative = $expectedOverlayPaths[2]
    $themePath = Get-OverlayFilePath -Package $package -RelativePath $themeRelative
    $themeSeparator = '| --- | --- | --- | --- | --- | --- | --- |'
    Replace-OverlayText -Package $package -RelativePath $themeRelative -OldText $themeTableHeader -NewText '| wrong |'
    Insert-BeforeMarkdownHeading -Path $themePath -Heading $themeTableHeading -InsertedText ($themeTableHeader + [Environment]::NewLine + $themeSeparator)
    $themeContent = (Get-Content -Raw -Encoding UTF8 -LiteralPath $themePath).Replace("`r`n", "`n").Replace("`r", "`n")
    $exactHeaderCount = @($themeContent.Split([char]0x0A) | Where-Object { $_ -ceq $themeTableHeader }).Count
    $decoyHeaderIndex = $themeContent.IndexOf($themeTableHeader, [System.StringComparison]::Ordinal)
    $owningHeadingIndex = $themeContent.IndexOf($themeTableHeading, [System.StringComparison]::Ordinal)
    $wrongHeaderIndex = $themeContent.IndexOf('| wrong |', [System.StringComparison]::Ordinal)
    if ($exactHeaderCount -ne 1 -or $decoyHeaderIndex -lt 0 -or $owningHeadingIndex -lt 0 -or $decoyHeaderIndex -gt $owningHeadingIndex -or $wrongHeaderIndex -lt $owningHeadingIndex) {
      Record-Failure 'overlay requires exact theme table inside owning section' "invalid owning-section fixture exact_headers=$exactHeaderCount"
    } else {
      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      Assert-Rejected 'overlay requires exact theme table inside owning section' $result @('Missing required overlay table')
    }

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
    Assert-Accepted 'structured records remain inside nested subsections' $result 'MARKETING_PACK_OK mode=repository files=19 skills=5'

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
    Assert-Accepted 'source documents ignore heading text inside fenced code' $result 'MARKETING_PACK_OK mode=repository files=19 skills=5'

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
    Assert-Accepted 'source documents ignore headings inside list-contained fenced code' $result 'MARKETING_PACK_OK mode=repository files=19 skills=5'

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
    Assert-Accepted 'ended list does not capture later top-level indented fence' $result 'MARKETING_PACK_OK mode=repository files=19 skills=5'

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
    Assert-Accepted 'top-level unclosed fence remains open to EOF' $result 'MARKETING_PACK_OK mode=repository files=19 skills=5'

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

    $package = New-ValidatorSandbox 'extension-nested-junction'
    $overlayRootPath = Get-OverlayFilePath -Package $package -RelativePath $overlayPrefix
    $nestedRelative = $overlayPrefix + '/nested-link'
    $junctionPath = Join-Path $overlayRootPath 'nested-link'
    $outsideTarget = Join-Path $tempRoot 'extension-nested-junction-outside'
    $outsideSentinel = Join-Path $outsideTarget 'outside-sentinel.txt'
    $outsideSkill = Join-Path $outsideTarget 'SKILL.md'
    $junctionCreated = $false
    try {
      New-Item -ItemType Directory -Path $outsideTarget -Force | Out-Null
      Write-Utf8File $outsideSentinel 'keep'
      Write-Utf8File $outsideSkill 'outside-only'
      New-Item -ItemType Junction -Path $junctionPath -Target $outsideTarget -ErrorAction Stop | Out-Null
      $junctionCreated = $true
      Register-ReparseFixture -Path $junctionPath

      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      $problem = Get-RejectionProblem -Result $result -Expected @("Extension tree contains a reparse point: $nestedRelative")
      $outsideSurvived = Test-Path -LiteralPath $outsideSentinel -PathType Leaf
      $outsideWasTraversed = $result.Output.IndexOf(($nestedRelative + '/SKILL.md'), [System.StringComparison]::OrdinalIgnoreCase) -ge 0
      if ($null -ne $problem -or -not $outsideSurvived -or $outsideWasTraversed) {
        Record-Failure 'marketing rejects nested extension junction without outside traversal' "problem=[$problem] outside_survived=$outsideSurvived outside_traversed=$outsideWasTraversed"
      } else {
        Record-Pass 'marketing rejects nested extension junction without outside traversal'
      }
    }
    catch {
      Record-Failure 'marketing rejects nested extension junction without outside traversal' $_.Exception.Message
    }
    finally {
      if ($junctionCreated) {
        Remove-ReparseFixture -Path $junctionPath
      }
      if (-not (Test-Path -LiteralPath $outsideSentinel -PathType Leaf)) {
        $script:cleanupSafe = $false
        throw 'Nested junction outside sentinel did not survive validation and link removal'
      }
    }

    $package = New-ValidatorSandbox 'extension-overlay-junction'
    $overlayPath = Get-OverlayFilePath -Package $package -RelativePath $overlayPrefix
    $savedOverlay = Join-Path $tempRoot 'saved-overlay-junction'
    $outsideTarget = Join-Path $tempRoot 'extension-overlay-junction-outside'
    $outsideSentinel = Join-Path $outsideTarget 'outside-sentinel.txt'
    $junctionCreated = $false
    try {
      Move-Item -LiteralPath $overlayPath -Destination $savedOverlay -ErrorAction Stop
      New-Item -ItemType Directory -Path $outsideTarget -Force | Out-Null
      Write-Utf8File $outsideSentinel 'keep'
      Write-Utf8File (Join-Path $outsideTarget 'README.md') ("---{0}outside_marker : traversed{0}---{0}" -f [Environment]::NewLine)
      New-Item -ItemType Junction -Path $overlayPath -Target $outsideTarget -ErrorAction Stop | Out-Null
      $junctionCreated = $true
      Register-ReparseFixture -Path $overlayPath

      $result = Invoke-Validator (Join-Path $package 'scripts\Test-MarketingPack.ps1') @('-Mode', 'repository')
      $problem = Get-RejectionProblem -Result $result -Expected @("Extension tree contains a reparse point: $overlayPrefix")
      $outsideSurvived = Test-Path -LiteralPath $outsideSentinel -PathType Leaf
      $outsideWasRead = $result.Output.IndexOf('outside_marker : traversed', [System.StringComparison]::Ordinal) -ge 0
      if ($null -ne $problem -or -not $outsideSurvived -or $outsideWasRead) {
        Record-Failure 'marketing does not directly read through overlay junction' "problem=[$problem] outside_survived=$outsideSurvived outside_read=$outsideWasRead"
      } else {
        Record-Pass 'marketing does not directly read through overlay junction'
      }
    }
    catch {
      Record-Failure 'marketing does not directly read through overlay junction' $_.Exception.Message
    }
    finally {
      if ($junctionCreated) {
        Remove-ReparseFixture -Path $overlayPath
      }
      if (Test-Path -LiteralPath $savedOverlay -PathType Container) {
        Move-Item -LiteralPath $savedOverlay -Destination $overlayPath -ErrorAction Stop
      }
      if (-not (Test-Path -LiteralPath $outsideSentinel -PathType Leaf)) {
        $script:cleanupSafe = $false
        throw 'Overlay junction outside sentinel did not survive validation and link removal'
      }
    }

    $package = New-ValidatorSandbox 'extension-document-junction'
    $extensionPath = Join-Path $package $extensionRelative
    $validatorPath = Join-Path $package 'scripts\Test-MarketingPack.ps1'
    $linkedRelative = 'linked-docs'
    $linkedPath = Join-Path $extensionPath $linkedRelative
    $outsideTarget = Join-Path $tempRoot 'extension-document-junction-outside'
    $outsideSentinel = Join-Path $outsideTarget 'outside-sentinel.txt'
    $junctionCreated = $false
    try {
      New-Item -ItemType Directory -Path $outsideTarget -Force | Out-Null
      Write-Utf8File $outsideSentinel 'keep'
      Write-Utf8File (Join-Path $outsideTarget 'README.md') 'outside_marker'
      Write-Utf8File (Join-Path $outsideTarget 'install.md') 'outside_marker'
      Add-ReadMarkerInstrumentation -ValidatorPath $validatorPath

      $validatorContent = Get-Content -Raw -Encoding UTF8 -LiteralPath $validatorPath
      $readmeAssignment = '$extensionReadmePath = Join-Path $extensionRoot ''README.md'''
      $linkedReadmeAssignment = '$extensionReadmePath = Join-Path $extensionRoot ''linked-docs\README.md'''
      $guideAssignment = '$installGuidePath = Join-Path $extensionRoot $installGuideName'
      $linkedGuideAssignment = '$installGuidePath = Join-Path $extensionRoot ''linked-docs\install.md'''
      if ($validatorContent.IndexOf($readmeAssignment, [System.StringComparison]::Ordinal) -lt 0 -or $validatorContent.IndexOf($guideAssignment, [System.StringComparison]::Ordinal) -lt 0) {
        throw 'Missing extension document path fixture in validator'
      }
      $validatorContent = $validatorContent.Replace($readmeAssignment, $linkedReadmeAssignment).Replace($guideAssignment, $linkedGuideAssignment)
      Write-Utf8File $validatorPath $validatorContent

      New-Item -ItemType Junction -Path $linkedPath -Target $outsideTarget -ErrorAction Stop | Out-Null
      $junctionCreated = $true
      Register-ReparseFixture -Path $linkedPath

      $result = Invoke-Validator $validatorPath @('-Mode', 'repository')
      $problem = Get-RejectionProblem -Result $result -Expected @("Extension tree contains a reparse point: $linkedRelative")
      $outsideSurvived = Test-Path -LiteralPath $outsideSentinel -PathType Leaf
      $outsideWasRead = $result.Output.IndexOf('outside_marker read', [System.StringComparison]::Ordinal) -ge 0
      if ($null -ne $problem -or -not $outsideSurvived -or $outsideWasRead) {
        Record-Failure 'marketing does not read extension documents through a junction' "problem=[$problem] outside_survived=$outsideSurvived outside_read=$outsideWasRead"
      } else {
        Record-Pass 'marketing does not read extension documents through a junction'
      }
    }
    catch {
      Record-Failure 'marketing does not read extension documents through a junction' $_.Exception.Message
    }
    finally {
      if ($junctionCreated) {
        Remove-ReparseFixture -Path $linkedPath
      }
      if (-not (Test-Path -LiteralPath $outsideSentinel -PathType Leaf)) {
        $script:cleanupSafe = $false
        throw 'Extension document junction sentinel did not survive validation and link removal'
      }
    }

    $package = New-ValidatorSandbox 'extension-readme-symlink'
    $extensionPath = Join-Path $package $extensionRelative
    $validatorPath = Join-Path $package 'scripts\Test-MarketingPack.ps1'
    $readmePath = Join-Path $extensionPath 'README.md'
    $readmeTarget = Join-Path $tempRoot 'extension-readme-symlink-target.md'
    $symlinkCreated = $false
    try {
      Move-Item -LiteralPath $readmePath -Destination $readmeTarget -ErrorAction Stop
      Add-ReadMarkerInstrumentation -ValidatorPath $validatorPath
      Add-Content -LiteralPath $readmeTarget -Value 'outside_marker' -Encoding UTF8
      try {
        New-Item -ItemType SymbolicLink -Path $readmePath -Target $readmeTarget -ErrorAction Stop | Out-Null
        $symlinkCreated = $true
        Register-ReparseFixture -Path $readmePath
      }
      catch {
        if (Test-IsUnsupportedSymbolicLinkError -ErrorRecord $_) {
          Record-Skip 'marketing does not read extension README symlink target' 'file symlink unsupported in this Windows session'
        } else {
          Record-Failure 'marketing does not read extension README symlink target' $_.Exception.Message
        }
      }

      if ($symlinkCreated) {
        $result = Invoke-Validator $validatorPath @('-Mode', 'repository')
        $problem = Get-RejectionProblem -Result $result -Expected @('Extension tree contains a reparse point: README.md')
        $outsideWasRead = $result.Output.IndexOf('outside_marker read', [System.StringComparison]::Ordinal) -ge 0
        if ($null -ne $problem -or $outsideWasRead) {
          Record-Failure 'marketing does not read extension README symlink target' "problem=[$problem] outside_read=$outsideWasRead"
        } else {
          Record-Pass 'marketing does not read extension README symlink target'
        }
      }
    }
    finally {
      if ($symlinkCreated) {
        Remove-ReparseFixture -Path $readmePath
      }
      if (-not (Test-Path -LiteralPath $readmeTarget -PathType Leaf)) {
        $script:cleanupSafe = $false
        throw 'Extension README symlink target did not survive link deletion'
      }
      Move-Item -LiteralPath $readmeTarget -Destination $readmePath -Force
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
