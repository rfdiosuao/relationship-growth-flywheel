
---
title: 实施计划-Bonjour双向交换引擎
type: implementation-plan
status: implemented
created: 2026-07-31
updated: 2026-07-31
send_approved: false
related_design: "[[系统设计-Bonjour双向交换引擎-2026-07-31]]"
tags:
  - 微信增长飞轮/系统设计
  - 微信增长飞轮/Bonjour
  - 微信增长飞轮/实施计划
---

> [!note] 公开仓库版本
> 运行命令前，请把 `<VaultRoot>` 替换为你已确认的 Obsidian Vault 根目录。本公开版本保留空模板和验收规则，不包含真实 Bonjour 账号、联系人、聊天、朋友圈、微信内部 ID 或本地绝对路径。

# Bonjour 双向交换引擎 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 在不自动登录、不遍历 Bonjour 全站、不自动合并身份和不执行任何外联的前提下，为微信增长飞轮增加 Bonjour 独立身份、公开项目证据、我方供需底盘和双向公平交换工作台。

**Architecture:** 采用纯 Obsidian Markdown 分层：规则层定义允许使用的数据与身份边界，身份层保存独立 Bonjour 账号，匹配层连接双方供需，执行层只保留最多 5 个已满足 `ready` 条件的建联方向。所有真实账号先作为独立记录存在，只有经用户复核才映射到微信本地伪匿名人物 ID。

**Tech Stack:** Obsidian Markdown、YAML frontmatter、Obsidian wikilinks、Mermaid、PowerShell、ripgrep (`rg`)；不增加 Dataview、数据库或网络爬取依赖。

## Global Constraints

- 第一版只处理用户主动提供的 Bonjour 昵称、短标识或公开主页线索，不遍历全站。
- Bonjour 账号默认独立存在；同名、相似头像和模糊职业描述都不能自动合并身份。
- `identity_status` 仅允许 `unmatched`、`candidate`、`confirmed`、`rejected`。
- `confirmed` 必须经过用户复核；`wechat_local_id` 只允许保存 Vault 内的伪匿名人物 ID。
- Bonjour `confidence` 只允许 `低`、`中`、`高`；`confirmed` 只用于 `identity_status`。
- 只保存公开简介、项目、供给、诉求和合作意愿的必要摘要，不保存完整帖子或完整 Bonjour URL。
- 不保存微信 `contactId`、`sessionId`、OpenIM ID、手机号、原始 XML、完整私聊或私密评论。
- 只有对方资源而没有明确诉求时进入 `observe`；只有我方请求而没有我方贡献时不得进入主动建联。
- 每条 `ready` 交换必须包含 `their_offer`、`their_ask`、`my_offer_to_them`、`my_ask_from_them`、`fair_first_move`。
- `my_ask_from_them` 必须通过 `my_ask_id` 引用状态为 `confirmed` 且有用户确认日期的我方请求。
- 生命周期统一为 `observe`、`ready`、`validated`、`sent`、`active`、`closed`。
- 每条新记录默认 `send_approved: false`、`draft_version: 1`；用户只批准当前版本，任何实质改稿都必须递增版本、重置批准并清空 `approved_at`。
- 一级工作台按项目、资源和交换方向组织；人名只出现在执行层。
- `Bonjour本周可聊5人` 最多 5 条；每条只有一个真问题和一个最小公平交换。
- 所有新建文件和文案默认 `send_approved: false`。
- 不自动关注、点赞、评论、私信、添加微信、发消息、拉群或撮合；任何外联都需逐人逐条确认。
- Vault `<VaultRoot>` 不是 Git 仓库；每个任务以文件级验收记录代替 Git commit，不执行或伪造提交。

---

## File Structure

### 修改文件

| 文件 | 单一职责 |
| --- | --- |
| `00_飞轮总控/01-商务建联工作台.md` | 显示 Bonjour 汇总指标、5 个交换方向和异常提醒，不显示具体人名。 |
| `09_数据源与规则/规则-数据来源.md` | 把“用户指定账号的 Bonjour 公开信息”登记为第五类允许来源。 |
| `09_数据源与规则/规则-证据与置信度.md` | 定义 Bonjour 身份、公开信号、时效和冲突处理规则。 |
| `09_数据源与规则/规则-隐私与外联边界.md` | 固化最小化保存、第三方引荐同意和禁止自动外联。 |

### 新建文件

| 文件 | 单一职责 |
| --- | --- |
| `03_供给库/双向交换-我的供需底盘.md` | 区分我方可直接提供、需第三方同意的引荐、当前诉求和禁止承诺。 |
| `08_模板/Bonjour账号卡模板.md` | 定义单个 Bonjour 账号的固定字段和进入 `ready` 的检查项。 |
| `01_人物库/Bonjour账号/Bonjour账号-总览.md` | 说明目录结构、状态流转和入口。 |
| `01_人物库/Bonjour账号/Bonjour账号-待匹配.md` | 汇总 `unmatched`、`candidate` 与身份冲突，不自动合并。 |
| `01_人物库/Bonjour账号/Bonjour账号-已确认.md` | 汇总经用户复核的 `confirmed` 映射。 |
| `04_机会撮合/商务建联/Bonjour项目雷达.md` | 按项目与合作方向汇总近期公开信号。 |
| `04_机会撮合/商务建联/Bonjour双向供需矩阵.md` | 把对方供需与我方供需组合成带请求来源、版本审批和完整生命周期的可审计交换记录。 |
| `04_机会撮合/商务建联/Bonjour本周可聊5人.md` | 最多收录 5 条 `ready` 候选；真正发送前必须为当前版本已批准的 `validated`。 |

### 目录约定

- 单账号卡保存到 `01_人物库/Bonjour账号/账号卡/`。
- 文件名使用 `BJR-YYYYMMDD-NNN-短标识.md`，避免只靠显示名识别。
- 账号卡通过 `bonjour_handle` 与短标识定位，不保存完整 URL。
- 当前实施只搭建结构和空状态；没有用户提供的账号证据时，不创建真实账号卡，不制造示例人物。

---

### Task 1: 固化 Bonjour 数据、证据与隐私规则

**Files:**
- Modify: `09_数据源与规则/规则-数据来源.md`
- Modify: `09_数据源与规则/规则-证据与置信度.md`
- Modify: `09_数据源与规则/规则-隐私与外联边界.md`

**Interfaces:**
- Consumes: `[[系统设计-Bonjour双向交换引擎-2026-07-31]]` 第 3、4、7、8、13、14、17 节。
- Produces: 后续所有账号卡和交换记录共同引用的来源、置信度、时效与外联规则。

- [x] **Step 1: 运行修改前检查**

```powershell
rg -n "Bonjour|identity_status|profile_checked_at" "<VaultRoot>\09_数据源与规则\规则-数据来源.md" "<VaultRoot>\09_数据源与规则\规则-证据与置信度.md" "<VaultRoot>\09_数据源与规则\规则-隐私与外联边界.md"
```

Expected: 三个文件尚无 Bonjour 专用规则，命令无匹配或只出现已有的普通说明。

- [x] **Step 2: 在数据来源规则中新增 `## Bonjour 公开信息`**

在 `## 必要聊天上下文` 前插入以下完整内容：

```markdown
## Bonjour 公开信息

仅处理用户主动提供昵称、短标识或主页线索的账号。允许读取本人公开简介、`NowBuilding`、`寻求合作`、`Coffee Chat`、`! Event`、`Side Project`、`We are Hiring!`、`Open to Work`、`Hackathon 组队`及本人公开发布的项目、供给和诉求。

- 只保存完成身份复核与供需判断所需的摘要、证据类型、证据日期和核验日期。
- 不保存完整主页 URL、完整帖子、完整页面、私人评论或非公开好友列表。
- 第三方评论、转述和模糊标签只能作为低置信度线索，不能形成确定供需。
- Bonjour 没有聊天或朋友圈证据时仍可独立存在，不强制映射到微信人物。
```

同时把开头“以下四种来源”改为“以下五种来源”。

- [x] **Step 3: 在证据规则中新增身份、时效与冲突规则**

在 `## 记录规则` 后追加：

```markdown
## Bonjour 身份与时效

- Bonjour `confidence` 只允许 `低`、`中`、`高`；`confirmed` 只用于 `identity_status`，不得作为 `confidence` 值。
- Bonjour 账号默认 `identity_status: unmatched`。
- 昵称一致且存在第二条独立证据时可标记 `candidate`，仍需用户复核。
- 只有用户复核后才能标记 `confirmed` 并填写微信本地伪匿名人物 ID。
- 用户否认映射后标记 `rejected`，避免重复建议。
- 本人 30 天内公开表达的明确项目或诉求为高时效信号；31–90 天为待确认；超过 90 天标记“已过期待复核”。
- 页面不可访问、账号改名、帖子删除或微信与 Bonjour 信息冲突时，不覆盖旧记录；分别保留摘要并降为待复核。
- 同一诉求重复出现时合并为一项，只更新最近证据日期。
```

- [x] **Step 4: 在隐私规则中新增 Bonjour 与外联边界**

在 `## 用户确认要求` 前插入：

```markdown
## Bonjour 与跨平台边界

- 不自动登录 Bonjour，不绕过验证，不读取私密好友列表，不遍历全站建库。
- 不因同名、头像相似或职业描述相似自动合并 Bonjour 与微信身份。
- 不保存完整 Bonjour URL、完整帖子、完整页面、手机号或内部平台标识。
- 不自动关注、点赞、评论、私信、添加微信、发消息、拉群或撮合。
- 任何第三方引荐必须分别获得双方同意；未经第三方同意只能写“可申请引荐”。
- 所有 Bonjour 执行卡默认 `send_approved: false`，必须逐人逐条确认。
- 发送批准按交换记录和 `draft_version` 逐条审计；批准当前版本后才能进入 `validated`。
- 草稿发生实质变化时必须递增 `draft_version`，重置 `send_approved: false` 并清空 `approved_at`；旧批准不得沿用。
- 只有实际发送后才能进入 `sent` 并记录 `sent_at`。
```

- [x] **Step 5: 验证三类规则均已出现且没有改写旧规则**

```powershell
rg -n "以下五种来源|Bonjour 公开信息|confidence.*低.*中.*高|identity_status: unmatched|超过 90 天|Bonjour 与跨平台边界|draft_version|send_approved: false|sent_at" "<VaultRoot>\09_数据源与规则"
```

Expected: 数据来源、三档置信度、身份状态、时效、隐私边界、逐版本审批与发送时间约束均有匹配；原有联系人、会话、朋友圈、必要聊天上下文和用户确认要求仍然存在。

- [x] **Step 6: 记录任务验收**

在本计划的 Task 1 六个复选框全部勾选，并把 frontmatter 的 `updated` 保持为实际执行日期；本任务不产生任何外部动作。

---

### Task 2: 建立我方真实供需底盘

**Files:**
- Create: `03_供给库/双向交换-我的供需底盘.md`
- Read-only reference: `03_供给库/供给-能力与资源清单.md`

**Interfaces:**
- Consumes: 现有联系人资源清单与用户已表达的“寻找可交换、可合作、可变现的真实方向”。
- Produces: `my_offer_to_them` 与 `my_ask_from_them` 的唯一我方来源；未启用或需第三方同意的资源不能让匹配进入 `ready`。

- [x] **Step 1: 创建带边界的供需底盘**

写入以下结构：

```markdown
---
title: 双向交换-我的供需底盘
type: bilateral-exchange-base
status: active
updated: 2026-07-31
send_approved: false
tags:
  - 微信增长飞轮/供给
  - 微信增长飞轮/Bonjour
  - 微信增长飞轮/双向交换
---

# 双向交换：我的供需底盘

> [!warning] 这不是“我认识谁”的清单
> [[供给-能力与资源清单]] 记录联系人资源；本页只记录我方当前真实、可调用、可承诺的供给和具体诉求。未经第三方同意的资源只能申请引荐。

## 我能直接提供

| 编号 | 可交付价值 | 最小交付形式 | 当前状态 | 使用边界 | 证据 |
| --- | --- | --- | --- | --- | --- |
| MY-OFFER-01 | [填写已有证据支持的直接供给] | [填写最小交付形式] | 待用户启用 | [填写不承诺的边界] | [填写证据链接] |

## 可申请引荐

| 编号 | 方向 | 必要前提 | 当前状态 | 证据 |
| --- | --- | --- | --- | --- |
| MY-INTRO-01 | [填写引荐方向 1] | 先确认双方需求，再分别征得双方同意 | 未获双边同意 | [填写证据链接] |
| MY-INTRO-02 | [填写引荐方向 2] | 先确认双方需求，再分别征得双方同意 | 未获双边同意 | [填写证据链接] |
| MY-INTRO-03 | [填写引荐方向 3] | 先确认双方需求，再分别征得双方同意 | 未获双边同意 | [填写证据链接] |

## 我当前正在寻找

当前没有经用户确认、可直接用于 Bonjour 匹配的具体请求。任何 `my_ask_from_them` 必须在进入 `ready` 前由用户逐条确认，不用“想认识资源”代替明确请求。

| ask_id | 具体请求 | 状态 | 用户确认日期 | 使用边界 | 证据 |
| --- | --- | --- | --- | --- | --- |

状态只允许 `draft`、`confirmed`、`paused`、`closed`。当前表保持为空；只有状态为 `confirmed` 且填写了用户确认日期的请求，才能被 [[Bonjour双向供需矩阵]] 通过 `my_ask_id` 引用。矩阵中的 `my_ask_from_them` 必须与所引用请求一致。

## 时间与交换边界

- 单次首次交换必须足够小，默认只围绕一个真问题。
- 未经用户启用的供给不能写入 `my_offer_to_them`。
- 未经第三方同意，不承诺引荐、合作、报价、采购、背书或公开案例。
- 对方没有明确诉求时只进入观察池，不设计单向索取。

## 禁止承诺

- 不承诺“我什么人都认识”或“我一定能帮你对接”。
- 不把联系人资源写成我方自有资源。
- 不在需求不清楚时承诺撮合、收费或分佣。
- 不代替第三方同意，不泄露私人聊天和联系人隐私。
```

- [x] **Step 2: 验证直接供给与引荐资源没有混写**

```powershell
rg -n "我能直接提供|可申请引荐|待用户启用|未获双边同意|我当前正在寻找|禁止承诺" "<VaultRoot>\03_供给库\双向交换-我的供需底盘.md"
```

Expected: 六类边界均出现；只有 `MY-OFFER-01` 位于“我能直接提供”，三个引荐方向全部标为“未获双边同意”。

- [x] **Step 3: 验证供需底盘不会误触发 `ready`**

```powershell
rg -n "待用户启用|当前没有经用户确认|ask_id|具体请求|用户确认日期|draft.*confirmed.*paused.*closed|必须在进入" "<VaultRoot>\03_供给库\双向交换-我的供需底盘.md"
```

Expected: 供给启用约束、空请求表六字段、四种请求状态和引用条件全部匹配；在用户确认具体供给与请求前，任何账号都只能保持 `observe`。

- [x] **Step 4: 记录任务验收**

勾选本任务四个复选框；不向联系人请求授权，不代表第三方作出承诺。

---

### Task 3: 建立 Bonjour 身份层与账号卡模板

**Files:**
- Create: `08_模板/Bonjour账号卡模板.md`
- Create: `01_人物库/Bonjour账号/Bonjour账号-总览.md`
- Create: `01_人物库/Bonjour账号/Bonjour账号-待匹配.md`
- Create: `01_人物库/Bonjour账号/Bonjour账号-已确认.md`
- Create directory when the first real account is supplied: `01_人物库/Bonjour账号/账号卡/`

**Interfaces:**
- Consumes: Task 1 的身份与证据规则。
- Produces: 标准账号卡身份字段、`readiness`、`my_ask_id`、`send_approved`、`draft_version`、`approved_at`、`sent_at`，供 Task 4 读取。

- [x] **Step 1: 创建账号卡模板**

写入以下内容；空字符串表示尚无证据，不得由执行者猜测补齐：

```markdown
---
title: Bonjour账号-新记录
type: bonjour-profile
bonjour_handle: ""
display_name: ""
identity_status: unmatched
wechat_local_id: ""
source_context: ""
match_evidence: ""
profile_checked_at: ""
current_project: ""
can_offer: ""
is_seeking: ""
collaboration_mode: ""
evidence_type: ""
evidence_date: ""
confidence: 低
freshness: 待核验
readiness: observe
my_ask_id: ""
send_approved: false
draft_version: 1
approved_at: ""
sent_at: ""
tags:
  - 微信增长飞轮/Bonjour/账号
---

# Bonjour 账号：未命名

## 身份状态

- **短标识**：尚未提供
- **当前显示名**：尚未核验
- **状态**：unmatched
- **微信映射**：无
- **相识来源**：尚未提供
- **匹配证据**：无
- **最近核验**：未核验

## 本人公开信号

| 当前项目 | 可提供 | 正在寻找 | 合作方式 | 证据类型 | 证据日期 | 置信度 | 时效 |
| --- | --- | --- | --- | --- | --- | --- | --- |

## 身份复核记录

| 日期 | 原状态 | 新状态 | 复核依据 | 用户确认 |
| --- | --- | --- | --- | --- |

## 双向交换候选

- **their_offer**：无明确证据
- **their_ask**：无明确证据
- **my_offer_to_them**：未确认
- **my_ask_id**：未引用
- **my_ask_from_them**：未确认
- **shared_context**：未确认
- **fair_first_move**：未形成
- **desired_outcome**：未确认
- **readiness**：observe
- **send_approved**：false
- **draft_version**：1
- **approved_at**：未批准
- **sent_at**：未发送

## 进入 ready 前检查

- [ ] 身份已经用户复核，或 Bonjour 平台内存在明确联系路径
- [ ] `their_offer` 有本人公开证据
- [ ] `their_ask` 有本人明确表达
- [ ] `my_offer_to_them` 来自已启用的 [[双向交换-我的供需底盘]]
- [ ] `my_ask_from_them` 具体、不过度，并与所引用请求一致
- [ ] `fair_first_move` 足够小、具体、对等
- [ ] `my_ask_id` 引用状态为 `confirmed` 且有用户确认日期的请求
- [ ] 对方供需证据未过期

只有 [[Bonjour双向供需矩阵]] 的全部 `ready` 门槛通过，本卡 `readiness` 才能改为 `ready`。

## 审批与生命周期

- `observe`：供需或身份／证据不完整。
- `ready`：全部门槛通过，但当前版本尚未批准。
- `validated`：用户批准当前版本草稿，尚未发送。
- `sent`：已实际发送并记录 `sent_at`，等待回复。
- `active`：已收到回复，进入跟进。
- `closed`：结束、拒绝、不匹配或用户停止。

用户只批准当前 `draft_version`。草稿发生任何实质变化时，必须递增版本、重置 `send_approved: false` 并清空 `approved_at`；旧批准不得沿用。
```

- [x] **Step 2: 创建账号总览**

写入以下完整内容：

```markdown
---
title: Bonjour账号-总览
type: bonjour-profile-index
status: active
updated: 2026-07-31
send_approved: false
tags:
  - 微信增长飞轮/Bonjour/账号
---

# Bonjour 账号总览

> [!warning] 先分离，后确认
> Bonjour 账号默认独立存在。同名、相似头像或相似职业描述都不能自动合并到微信人物；只有经过用户复核才可建立映射。

[[Bonjour账号-待匹配]] · [[Bonjour账号-已确认]] · [[Bonjour账号卡模板]] · [[Bonjour项目雷达]] · [[Bonjour双向供需矩阵]]

## 状态流

```mermaid
flowchart LR
    unmatched["unmatched：独立账号"] --> candidate["candidate：存在第二条独立证据"]
    candidate -->|用户确认| confirmed["confirmed：建立伪匿名映射"]
    candidate -->|用户否认| rejected["rejected：避免重复建议"]
    unmatched -->|无法确认| unmatched
```

## 目录规则

- 单账号卡保存到 `01_人物库/Bonjour账号/账号卡/`。
- 文件名使用 `BJR-YYYYMMDD-NNN-短标识.md`，不只靠显示名识别。
- 只保存短标识，不保存完整 Bonjour URL。
- 没有用户提供的账号线索时不创建真实账号卡。
- 人名只允许出现在账号卡和执行层，不进入一级工作台。

## 当前状态

| 状态 | 数量 | 入口 |
| --- | ---: | --- |
| unmatched／candidate | 0 | [[Bonjour账号-待匹配]] |
| confirmed | 0 | [[Bonjour账号-已确认]] |
| rejected | 0 | [[Bonjour账号-待匹配#已否认映射]] |
```

- [x] **Step 3: 创建待匹配索引**

写入以下完整内容：

```markdown
---
title: Bonjour账号-待匹配
type: bonjour-identity-queue
status: active
updated: 2026-07-31
send_approved: false
tags:
  - 微信增长…1223 tokens truncated…记录默认 `send_approved: false`，`draft_version` 从正整数 `1` 开始，`approved_at` 与 `sent_at` 留空。

## 状态规则

- `observe`：供需或身份／证据不完整，不主动建联。
- `ready`：全部 `ready` 门槛通过，但当前版本尚未批准。
- `validated`：用户批准当前版本草稿，尚未发送，并记录 `approved_at`。
- `sent`：已实际发送并记录 `sent_at`，等待回复。
- `active`：已收到回复，进入跟进。
- `closed`：结束、拒绝、不匹配或用户停止。

## 逐记录审批审计

- 用户只批准当前 `draft_version` 的草稿；`send_approved: true`、当前版本的 `approved_at` 已记录后，记录才能从 `ready` 进入 `validated`。
- 草稿发生任何实质变化时，必须递增 `draft_version`，把 `send_approved` 重置为 `false` 并清空 `approved_at`；旧批准不得沿用。
- 未实际发送不得填写 `sent_at` 或进入 `sent`；未收到回复不得进入 `active`。

## ready 验收

- [ ] 身份已经用户复核，或 Bonjour 平台内存在明确联系路径
- [ ] `their_offer` 有本人公开证据
- [ ] `their_ask` 有本人明确表达
- [ ] `my_offer_to_them` 来自已启用的 [[双向交换-我的供需底盘]]
- [ ] `my_ask_from_them` 具体、不过度，并与所引用请求一致
- [ ] `fair_first_move` 足够小、具体、对等
- [ ] `my_ask_id` 引用状态为 `confirmed` 且有用户确认日期的请求
- [ ] 对方供需证据未过期

只有全部门槛通过，账号卡 `readiness` 才能改为 `ready`。
```

- [x] **Step 3: 创建 Bonjour 本周可聊 5 人执行页**

写入以下完整内容：

```markdown
---
title: Bonjour本周可聊5人
type: bonjour-weekly-outreach
status: active
updated: 2026-07-31
send_approved: false
tags:
  - 微信增长飞轮/Bonjour
  - 微信增长飞轮/商务建联/执行
---

# Bonjour 本周可聊 5 人

> [!warning] 这是执行层
> 人名只在这里或单账号卡出现。每张卡只有一个真问题和一个最小公平交换；所有消息必须逐人逐条确认。

当前：0/5。没有满足 `ready` 条件的记录，不用低置信度线索补足人数。

[[Bonjour项目雷达]] · [[Bonjour双向供需矩阵]] · [[双向交换-我的供需底盘]]

## 收录规则

- 只收录 `readiness: ready` 且证据未过期的记录。
- 上限 5 条，不为凑数加入观察对象。
- 每条真实卡使用三级标题格式 `BJ-WEEK-01｜显示名`，编号依次递增。
- 每张卡必须包含：真实观察、当前项目、对方供给、对方诉求、我方先给、我方请求、一个真问题、最小公平交换、理想结果、证据日期、`my_ask_id`、`send_approved`、`draft_version`、`approved_at`、`sent_at`。
- 每张新卡默认 `send_approved: false`、`draft_version: 1`，`approved_at` 与 `sent_at` 留空。
- `ready` 可进入候选；真正发送前必须为 `validated`，且当前 `draft_version` 已批准。
- 草稿实质变化时递增版本、重置批准并清空 `approved_at`；实际发送后记录 `sent_at` 并进入 `sent`。
- 建联文字必须基于具体观察和真问题，不做批量关键词替换。

## 本周执行卡

当前无满足条件的执行卡。
```

- [x] **Step 4: 验证矩阵字段与状态机一致**

```powershell
rg -n "their_offer|their_ask|my_offer_to_them|my_ask_id|my_ask_from_them|fair_first_move|send_approved|draft_version|approved_at|sent_at|observe|ready|validated|sent|active|closed" "<VaultRoot>\04_机会撮合\商务建联\Bonjour双向供需矩阵.md"
```

Expected: 五个必填交换字段、我方请求来源、四个审批审计字段和六个状态全部出现。

- [x] **Step 5: 验证本周列表上限和默认未批准**

```powershell
$path = '<VaultRoot>\04_机会撮合\商务建联\Bonjour本周可聊5人.md'
$count = (Select-String -LiteralPath $path -Pattern '^### BJ-WEEK-' -Encoding UTF8).Count
if ($count -gt 5) { throw "Bonjour 本周可聊记录超过 5 条：$count" }
if (-not (Select-String -LiteralPath $path -SimpleMatch 'send_approved: false' -Encoding UTF8)) { throw '缺少 send_approved: false' }
$content = Get-Content -Raw -Encoding UTF8 $path
$required = @('my_ask_id','send_approved','draft_version','approved_at','sent_at','validated')
$missing = $required | Where-Object { $content -notmatch [regex]::Escape($_) }
if ($missing) { throw "周执行卡规则缺少字段：$($missing -join ', ')" }
"PASS: weekly_count=$count; send_approved=false; audit_fields=$($required.Count)"
```

Expected: `PASS: weekly_count=0; send_approved=false; audit_fields=6`。

- [x] **Step 6: 记录任务验收**

勾选本任务六个复选框；空状态不生成建联文案，也不执行外部发送。

---

### Task 5: 将 Bonjour 汇总接入商务建联工作台

**Files:**
- Modify: `00_飞轮总控/01-商务建联工作台.md`

**Interfaces:**
- Consumes: Task 2–4 的索引、雷达和执行页。
- Produces: 不展示人名的一级入口、当前 0 数据状态和异常提醒。

- [x] **Step 1: 更新工作台日期并新增 Bonjour 区块**

把 frontmatter 的 `updated` 改为实际执行日期；在“本周只做三件事”之前插入：

```markdown
## Bonjour 双向交换

> [!info] 当前为结构就绪、数据待导入
> 只接收你主动提供的 Bonjour 账号线索。账号先独立保存，经你复核后才与微信人物映射；这里不显示人名。

| 指标 | 当前 | 入口／处理 |
| --- | ---: | --- |
| 待匹配账号 | 0 | [[Bonjour账号-待匹配]] |
| 已确认账号 | 0 | [[Bonjour账号-已确认]] |
| 最近 30 天项目与诉求 | 0 | [[Bonjour项目雷达]] |
| 本周公平交换方向 | 0/5 | [[Bonjour本周可聊5人]] |
| 身份冲突 | 0 | 留在待匹配池，不自动合并 |
| 过期证据 | 0 | 移出本周可聊，等待复核 |

交换入口：[[Bonjour双向供需矩阵]] · [[双向交换-我的供需底盘]] · [[系统设计-Bonjour双向交换引擎-2026-07-31]]
```

- [x] **Step 2: 修正“我现在真正能提供什么”的边界**

保留现有五类资源描述，在段尾追加：

```markdown
> [!warning] 联系人资源不等于我方已获授权的供给
> 是否可以直接提供、是否需要第三方同意，以及我方当前具体诉求，以 [[双向交换-我的供需底盘]] 为准。未启用的供给和未确认的请求不能进入主动建联。
```

- [x] **Step 3: 验证一级工作台没有出现执行层人名**

```powershell
rg -n "Bonjour 双向交换|待匹配账号|已确认账号|最近 30 天项目与诉求|本周公平交换方向|身份冲突|过期证据|双向交换-我的供需底盘" "<VaultRoot>\00_飞轮总控\01-商务建联工作台.md"
```

Expected: 八项内容均有匹配；Bonjour 区块只显示计数、方向和入口。

- [x] **Step 4: 验证原有工作台没有被替换**

```powershell
rg -n "本周只做三件事|机会雷达|建联漏斗|工作原则|建联执行-首批8人" "<VaultRoot>\00_飞轮总控\01-商务建联工作台.md"
```

Expected: 五个原有区块或入口全部保留。

- [x] **Step 5: 记录任务验收**

勾选本任务五个复选框；不把任何真实账号、人名或私人资料复制到一级工作台。

---

### Task 6: 执行全局验收并形成首批导入入口

**Files:**
- Verify: `00_飞轮总控/01-商务建联工作台.md`
- Verify: `01_人物库/Bonjour账号/*.md`
- Verify: `03_供给库/双向交换-我的供需底盘.md`
- Verify: `04_机会撮合/商务建联/Bonjour*.md`
- Verify: `08_模板/Bonjour账号卡模板.md`
- Verify: `09_数据源与规则/*.md`
- Modify: `00_系统设计/实施计划-Bonjour双向交换引擎-2026-07-31.md`

**Interfaces:**
- Consumes: Task 1–5 的全部产物。
- Produces: 结构完整、字段一致、无真实账号数据、无外联动作的第一版空工作台；下一步只需用户提供首批 Bonjour 账号线索。

- [x] **Step 1: 验证所有计划文件存在**

```powershell
$root = '<VaultRoot>'
$required = @(
  '00_飞轮总控\01-商务建联工作台.md',
  '01_人物库\Bonjour账号\Bonjour账号-总览.md',
  '01_人物库\Bonjour账号\Bonjour账号-待匹配.md',
  '01_人物库\Bonjour账号\Bonjour账号-已确认.md',
  '03_供给库\双向交换-我的供需底盘.md',
  '04_机会撮合\商务建联\Bonjour项目雷达.md',
  '04_机会撮合\商务建联\Bonjour双向供需矩阵.md',
  '04_机会撮合\商务建联\Bonjour本周可聊5人.md',
  '08_模板\Bonjour账号卡模板.md',
  '09_数据源与规则\规则-数据来源.md',
  '09_数据源与规则\规则-证据与置信度.md',
  '09_数据源与规则\规则-隐私与外联边界.md'
)
$missing = $required | Where-Object { -not (Test-Path -LiteralPath (Join-Path $root $_)) }
if ($missing) { throw "缺少文件：$($missing -join ', ')" }
"PASS: required_files=$($required.Count)"
```

Expected: `PASS: required_files=12`。

- [x] **Step 2: 验证核心字段拼写一致**

```powershell
$root = '<VaultRoot>'
$fields = @('bonjour_handle','display_name','identity_status','wechat_local_id','profile_checked_at','their_offer','their_ask','my_offer_to_them','my_ask_id','my_ask_from_them','fair_first_move','send_approved','draft_version','approved_at','sent_at')
$states = @('observe','ready','validated','sent','active','closed')
$all = @(
  Get-Content -Raw -Encoding UTF8 (Join-Path $root '08_模板\Bonjour账号卡模板.md')
  Get-Content -Raw -Encoding UTF8 (Join-Path $root '04_机会撮合\商务建联\Bonjour双向供需矩阵.md')
) -join "`n"
$missing = $fields | Where-Object { $all -notmatch [regex]::Escape($_) }
if ($missing) { throw "缺少字段：$($missing -join ', ')" }
$missingStates = $states | Where-Object { $all -notmatch [regex]::Escape($_) }
if ($missingStates) { throw "缺少状态：$($missingStates -join ', ')" }
"PASS: fields=$($fields.Count); states=$($states.Count)"
```

Expected: `PASS: fields=15; states=6`。

- [x] **Step 3: 扫描实际数据页中的禁止保存内容**

```powershell
$files = @(
  Get-ChildItem '<VaultRoot>\01_人物库\Bonjour账号' -Filter '*.md' -File -Recurse
  Get-Item '<VaultRoot>\03_供给库\双向交换-我的供需底盘.md'
  Get-Item '<VaultRoot>\04_机会撮合\商务建联\Bonjour项目雷达.md'
  Get-Item '<VaultRoot>\04_机会撮合\商务建联\Bonjour双向供需矩阵.md'
  Get-Item '<VaultRoot>\04_机会撮合\商务建联\Bonjour本周可聊5人.md'
  Get-Item '<VaultRoot>\08_模板\Bonjour账号卡模板.md'
)
$hits = Select-String -LiteralPath $files.FullName -Pattern 'https?://|contactId|sessionId|OpenIM|(?<!\d)1[3-9]\d{9}(?!\d)' -Encoding UTF8
if ($hits) { $hits | Format-Table Path,LineNumber,Line -AutoSize; throw '发现禁止保存内容' }
'PASS: no prohibited data in Bonjour data pages'
```

Expected: `PASS: no prohibited data in Bonjour data pages`。规则说明和系统设计不参与此扫描，因为它们会以禁止性语句提到字段名称。

- [x] **Step 4: 验证所有 Bonjour 业务页默认未批准发送**

```powershell
$files = @(
  Get-ChildItem '<VaultRoot>\01_人物库\Bonjour账号' -Filter '*.md' -File -Recurse
  Get-ChildItem '<VaultRoot>\04_机会撮合\商务建联' -Filter 'Bonjour*.md' -File
  Get-Item '<VaultRoot>\03_供给库\双向交换-我的供需底盘.md'
  Get-Item '<VaultRoot>\08_模板\Bonjour账号卡模板.md'
  Get-Item '<VaultRoot>\00_飞轮总控\01-商务建联工作台.md'
)
$bad = $files | Where-Object { (Get-Content -Raw -Encoding UTF8 $_.FullName) -notmatch 'send_approved:\s*false' }
if ($bad) { throw "缺少默认未批准标记：$($bad.FullName -join ', ')" }
"PASS: send_approved=false on $($files.Count) files"
```

Expected: 当前空状态为 `PASS: send_approved=false on 9 files`；未来 `01_人物库/Bonjour账号/账号卡/` 中新增的账号卡也会被递归检查。

- [x] **Step 5: 验证本周上限与真实数据空状态**

```powershell
$weekly = '<VaultRoot>\04_机会撮合\商务建联\Bonjour本周可聊5人.md'
$weeklyCount = (Select-String -LiteralPath $weekly -Pattern '^### BJ-WEEK-' -Encoding UTF8).Count
$cards = Get-ChildItem '<VaultRoot>\01_人物库\Bonjour账号\账号卡' -Filter '*.md' -File -ErrorAction SilentlyContinue
if ($weeklyCount -gt 5) { throw "本周可聊超过 5：$weeklyCount" }
if ($cards.Count -ne 0) { throw "未收到用户账号线索前不应存在真实账号卡：$($cards.Count)" }
"PASS: weekly_count=$weeklyCount; account_cards=0"
```

Expected: `PASS: weekly_count=0; account_cards=0`。

- [x] **Step 6: 验证我方请求表与空状态**

```powershell
$path = '<VaultRoot>\03_供给库\双向交换-我的供需底盘.md'
$content = Get-Content -Raw -Encoding UTF8 $path
$section = [regex]::Match($content, '(?ms)^## 我当前正在寻找\s*(.*?)(?=^## )').Groups[1].Value
$headers = @('ask_id','具体请求','状态','用户确认日期','使用边界','证据')
$missing = $headers | Where-Object { $section -notmatch [regex]::Escape($_) }
if ($missing) { throw "请求表缺少字段：$($missing -join ', ')" }
$rows = $section -split '\r?\n' | Where-Object { $_ -match '^\|' -and $_ -notmatch '^\|\s*ask_id\s*\|' -and $_ -notmatch '^\|\s*:?-+' }
$confirmed = @($rows | Where-Object { $_ -match '\|\s*confirmed\s*\|' }).Count
if ($confirmed -ne 0) { throw "未收到用户确认前不应存在 confirmed 请求：$confirmed" }
"PASS: ask_table_fields=$($headers.Count); confirmed_asks=$confirmed"
```

Expected: `PASS: ask_table_fields=6; confirmed_asks=0`。

- [x] **Step 7: 验证模板与矩阵的五字段 ready 门槛一致**

```powershell
$template = Get-Content -Raw -Encoding UTF8 '<VaultRoot>\08_模板\Bonjour账号卡模板.md'
$matrix = Get-Content -Raw -Encoding UTF8 '<VaultRoot>\04_机会撮合\商务建联\Bonjour双向供需矩阵.md'
$templateReady = [regex]::Match($template, '(?ms)^## 进入 ready 前检查\s*(.*?)(?=^## )').Groups[1].Value
$matrixReady = [regex]::Match($matrix, '(?ms)^## ready 验收\s*(.*)$').Groups[1].Value
$fields = @('their_offer','their_ask','my_offer_to_them','my_ask_from_them','fair_first_move')
$missing = $fields | Where-Object { $templateReady -notmatch [regex]::Escape($_) -or $matrixReady -notmatch [regex]::Escape($_) }
if ($missing) { throw "ready 门槛不一致：$($missing -join ', ')" }
"PASS: ready_gate_fields=$($fields.Count)"
```

Expected: `PASS: ready_gate_fields=5`。

- [x] **Step 8: 验证 Bonjour confidence 未使用身份状态值**

```powershell
$files = @(
  Get-Item '<VaultRoot>\08_模板\Bonjour账号卡模板.md'
  Get-ChildItem '<VaultRoot>\01_人物库\Bonjour账号\账号卡' -Filter '*.md' -File -Recurse -ErrorAction SilentlyContinue
)
$bad = Select-String -LiteralPath $files.FullName -Pattern '^\s*confidence:\s*(已确认|confirmed)\s*$' -Encoding UTF8
if ($bad) { $bad | Format-Table Path,LineNumber,Line -AutoSize; throw 'Bonjour confidence 使用了身份状态值' }
$rule = Get-Content -Raw -Encoding UTF8 '<VaultRoot>\09_数据源与规则\规则-证据与置信度.md'
foreach ($level in @('低','中','高')) {
  if ($rule -notmatch ('\|\s*' + $level + '\s*\|')) { throw "置信度表缺少：$level" }
}
'PASS: confidence_levels=低,中,高; invalid_values=0'
```

Expected: `PASS: confidence_levels=低,中,高; invalid_values=0`。

- [x] **Step 9: 验证计划状态与终审记录**

```powershell
$plan = Get-Content -Raw -Encoding UTF8 '<VaultRoot>\00_系统设计\实施计划-Bonjour双向交换引擎-2026-07-31.md'
if ($plan -notmatch '(?m)^status:\s*implemented\s*$') { throw '计划状态不是 implemented' }
if ($plan -notmatch '(?m)^## 终审修复记录\s*$') { throw '缺少终审修复记录' }
'PASS: status=implemented; final_fix_record=present'
```

Expected: `PASS: status=implemented; final_fix_record=present`。

- [x] **Step 10: 在 Obsidian 可用时做渲染检查**

```powershell
obsidian vault="微信增长飞轮" read file="实施计划-Bonjour双向交换引擎-2026-07-31"
obsidian vault="微信增长飞轮" read file="01-商务建联工作台"
obsidian vault="微信增长飞轮" backlinks file="Bonjour账号-总览"
```

Expected: 两个文件可读取，Bonjour 总览能看到来自工作台或相关页的反向链接。若 Obsidian 应用未运行，只记录“应用内渲染待打开后复核”，Task 1–5 的文件级验收仍需全部通过。

- [x] **Step 11: 标记计划完成并交付首批导入格式**

全部验收通过后，把本计划 frontmatter 的 `status` 改为 `implemented`，并向用户索取首批 1–5 个账号，接受以下任一形式：Bonjour 昵称、短标识、公开主页线索、相识活动／场景。收到线索后仍逐个核验、逐个询问身份映射，不进行全站抓取或任何外联。

---

## Definition of Done

- 12 个计划文件全部存在，旧工作台、旧联系人资源清单和旧建联执行页未被覆盖。
- Bonjour 身份记录可独立存在，四种身份状态与复核路径明确。
- 规则、模板、矩阵使用一致字段；超过 90 天的信号不能进入本周可聊。
- 五个 `ready` 字段逐项通过；无有效 `my_ask_id` 时不能进入 `ready`。
- 我方请求表六字段完整，状态仅允许 `draft`、`confirmed`、`paused`、`closed`；当前 `confirmed` 请求为 0。
- 交换记录包含 `send_approved`、`draft_version`、`approved_at`、`sent_at`，并使用六状态生命周期。
- 草稿发生实质变化后旧批准失效；真正发送前必须为当前版本已批准的 `validated`。
- 我方直接供给、待启用供给和需双边同意的第三方引荐清楚分离。
- 本周可聊上限为 5；没有账号线索时保持 0，不用虚构样本填充。
- 所有 Bonjour 业务页、商务建联工作台和未来账号卡递归范围都包含 `send_approved: false`。
- Bonjour `confidence` 仅使用 `低`、`中`、`高`，不混用 `confirmed`。
- 禁止数据扫描通过，没有完整 Bonjour URL、微信内部 ID 或手机号进入业务数据页。
- 没有执行任何关注、点赞、评论、私信、加微信、发送消息、拉群或撮合。

## 终审修复记录

日期：2026-07-31。计划状态保持 `implemented`；以下终审项均在不创建真实账号、人物、请求或发送记录的前提下完成。

- [x] 收紧模板与矩阵 `ready` 门槛，五个交换字段逐项验证，并补齐身份、时效、已启用我方供给和有效 `my_ask_id` 条件。
- [x] 增加逐记录 `send_approved`、`draft_version`、`approved_at`、`sent_at`，补齐 `sent` 与六状态生命周期。
- [x] 在我方供需底盘建立空请求主表，限定四种状态和可引用条件；当前 `confirmed` 请求数保持 0。
- [x] 将 Bonjour `confidence` 统一为 `低`、`中`、`高`，`confirmed` 仅保留给 `identity_status`。
- [x] 同步系统设计、模板代码片段、验收命令、预期字段数、递归发送批准范围与 Definition of Done。

## Execution Handoff

计划执行时二选一：

1. **Subagent-Driven（推荐）**：使用 `superpowers:subagent-driven-development`，逐任务执行并在任务之间复核。
2. **Inline Execution**：使用 `superpowers:executing-plans`，在当前任务内分批执行并设置检查点。
