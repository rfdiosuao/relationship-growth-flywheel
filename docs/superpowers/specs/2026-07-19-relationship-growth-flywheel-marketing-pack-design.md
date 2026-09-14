> 历史设计记录：名称与来源已于 2026-09-14 迁移到 WeFlow。下文旧接入草案不作为当前安装或实测依据；当前流程、HTTP API 和验证状态以 `wechat-growth-flywheel-tutorial/安装与验收清单.md`、`source-provenance.md`、`tested-environment.json` 为准。WeFlow 5.0.0 是源码版本，不是已核实的 release tag。

# 关系增长飞轮与 Marketing Skills 增强包设计

**日期：** 2026-07-19

**状态：** 用户已批准，并授权自动执行

**开源项目名：** 关系增长飞轮

**英文名：** Relationship Growth Flywheel

**建议仓库名：** `relationship-growth-flywheel`

**首版教程名：** 《关系增长飞轮：微信实战版》

**项目许可：** MIT；第三方组件继续适用各自许可

## 1. 目标

在已经完成的微信增长飞轮保姆级教程之上，增加一个可选的 Marketing Skills 增长增强包。核心教程继续负责把本人有权处理的微信关系信号转化为可验证的人物、供给、需求、机会和本地行动；增强包只在核心建库完成后，使用已确认、已脱敏的聚合结论生成产品营销上下文、客户研究主题、内容机会、人工增长循环和文案草稿。

增强包必须降低使用门槛，而不是要求新手先理解或安装上游仓库的全部营销 Skill。

## 2. 定位与命名

项目采用“通用方法 + 微信首版”的命名结构：

- 总项目：`关系增长飞轮 / Relationship Growth Flywheel`
- 首版实现：`关系增长飞轮：微信实战版`
- GitHub 仓库：`relationship-growth-flywheel`
- 可选模块：`Marketing Skills 增长增强包`

建议副标题：

> 用 Codex、WeFlow 和 Obsidian，把聊天记录变成可验证、可行动、可复盘的私人关系资产库。

项目可以在以后接入邮件、会议纪要、CRM 或其他本人有权处理的数据源，但本次实现和测试仍只覆盖 Windows 10/11 x64 与微信数据链路。

## 3. 非目标

本次不实现：

- 自动发送邮件、微信消息或社交媒体内容；
- 自动发布、投放广告、调整预算或购买服务；
- 自动寻找联系人、批量 prospecting 或 cold outreach；
- 把未经校准的聊天数量当成营销事实；
- 把真实姓名、微信 ID、群名、联系方式或未经批准的聊天原句写入公开资产；
- 安装 Marketing Skills 仓库中的全部 Skill；
- 修改或重新分发上游 Marketing Skills 源码；
- 为 macOS、Linux 或手机端编写并行安装流程。

## 4. 方案选择

采用“同仓库、可选增强包”方案：

1. 核心教程可独立安装和运行；
2. 新手完成关系库后，可选择安装五个经过筛选的 Marketing Skills；
3. 增强包拥有独立安装、提示词、模板、虚构示例和验收流程；
4. 未安装增强包时，不影响任何核心 Vault、提示词或测试。

不把增强步骤直接塞进现有一键建库总提示词，因为那会混淆证据事实与营销创作，并显著提高首次运行复杂度。也不建立第二个仓库，避免读者在两个项目之间切换。

## 5. 第三方来源与固定版本

Marketing Skills 固定为：

- 上游仓库：`https://github.com/coreyhaines31/marketingskills`
- 测试版本：v2.8.12
- 固定 commit：`67264763cb107d61749f418d081c56e5bcbc0209`
- 许可：MIT

Agent Skills CLI 固定来源：

- 上游仓库：`https://github.com/vercel-labs/skills`
- 测试 CLI 版本：1.5.19
- 许可：MIT
- 使用项目级安装；目标 agent 为 `codex`
- 安装时关闭匿名遥测：`DISABLE_TELEMETRY=1`

公开仓库只记录来源、固定 commit、许可、安装命令和降级步骤，不提交第三方 Skill 文件。用户在自己的私人 Vault 内按需安装。

## 6. 选择的五个 Skill

增强包默认只安装：

1. `product-marketing`
   - 创建和维护 `.agents/product-marketing.md`；
   - 作为其他营销 Skill 的唯一权威上下文。
2. `customer-research`
   - 从已确认、已脱敏的内部研究资产提炼主题；
   - 输出频率、强度、样本范围和置信度。
3. `content-strategy`
   - 将研究主题转化为内容支柱和优先选题；
   - 不直接发布内容。
4. `marketing-loops`
   - 将复核流程写成有状态、自检、停止条件和人工检查点的循环；
   - 第一版只支持人工触发的每周循环。
5. `copywriting`
   - 只从批准的定位与内容机会生成草稿；
   - 不发送、不发布。

以下 Skill 默认不安装：`cold-email`、`prospecting`、`ads`、`ad-creative`、`social`、`emails`、`public-relations`、`directory-submissions`。未来若增加，也必须作为单独、显式批准的扩展设计。

## 7. 文件结构

在现有教程包中新增：

```text
wechat-growth-flywheel-tutorial/
└─ extensions/
   └─ marketing-skills-growth-pack/
      ├─ README.md
      ├─ 安装与验收.md
      ├─ 关系库转营销上下文提示词.md
      ├─ 每周增长循环提示词.md
      ├─ vault-overlay/
      │  └─ 10_增长增强/
      │     ├─ README.md
      │     ├─ 产品营销上下文摘要.md
      │     ├─ 客户信号主题.md
      │     ├─ 内容机会池.md
      │     ├─ 增长循环.md
      │     └─ 内容草稿/
      └─ example/
         └─ 完全虚构的增强结果示例
```

项目根目录新增一个品牌级 `README.md`，介绍“关系增长飞轮”，链接到微信实战版、核心资产和可选增强包。现有教程包目录暂不重命名，避免破坏已经测试的路径、脚本和读者链接。

## 8. 权威上下文与 Obsidian 镜像

所有 Marketing Skills 的权威上下文文件为：

```text
.agents/product-marketing.md
```

该文件位于读者私人 Vault 根目录，由 `product-marketing` Skill 创建和维护。Obsidian 可见的 `10_增长增强/产品营销上下文摘要.md` 只是镜像摘要，不是第二个权威来源。

镜像摘要必须记录：

```yaml
context_version: v1
synced_at:
source_scope:
evidence_refs: []
user_approved: false
```

每次上下文发生实质变化时，先由 `product-marketing` 更新权威文件和 Changelog，再同步可见摘要。版本不一致时停止后续 Skill，要求先完成同步。

## 9. 数据流

完整链路为：

```text
本人授权的关系库
  → 只筛选已确认、已脱敏的聚合结论
  → 创建或更新 .agents/product-marketing.md
  → customer-research 提炼客户主题与置信度
  → content-strategy 生成内容机会池
  → marketing-loops 生成每周人工检查流程
  → copywriting 生成本地草稿
  → 本人审核
```

增强包不得直接读取完整聊天库。默认输入仅包括：

- 已确认的需求主题；
- 已确认的供给或能力主题；
- 不含身份信息的证据引用；
- 独立信号数量；
- 时间范围；
- 置信度与待验证项；
- 用户明确选择的产品、服务或内容目标。

## 10. 输出字段

客户主题、内容机会、循环和草稿至少保留：

```yaml
source_scope:
source_count:
evidence_refs: []
confidence: low
identity_pending: false
user_approved: false
external_action: none
```

置信度规则：

- 高：3 个以上独立来源、非诱导出现、跨来源一致；
- 中：2 个独立来源，或只在单一细分群体中出现；
- 低：单一来源或存在明显偏差；
- 独立信号少于 5 个时，任何 persona、定位或消息结论只能标为“待验证假设”。

数量配额不能覆盖证据事实；工具失败或样本缺失保持“未知”，不能写成 0。

## 11. 原句与隐私模式

默认模式为 `privacy_first`：

- 不使用真实姓名、微信 ID、群名、联系方式或聊天原句；
- 只输出主题、计数、脱敏转述和内部证据引用；
- 公开截图与示例只使用完全虚构内容。

如果读者希望使用脱敏原句提高 Voice of Customer 质量，必须针对该批内容单独明确批准，并再次确认所选模型与服务的隐私条款。即使获准，仍不得包含可识别身份信息，也不得进入公开包或示例截图。

## 12. 安装流程

推荐命令在读者私人 Vault 根目录执行：

```powershell
$env:DISABLE_TELEMETRY = '1'

npx skills@1.5.19 add `
  https://github.com/coreyhaines31/marketingskills/tree/67264763cb107d61749f418d081c56e5bcbc0209 `
  --agent codex `
  --copy `
  --yes `
  --skill product-marketing `
  --skill customer-research `
  --skill content-strategy `
  --skill marketing-loops `
  --skill copywriting

Remove-Item Env:DISABLE_TELEMETRY
```

使用项目级 `--copy` 安装，目标为 `.agents/skills/`。教程不得让新手默认使用全局 `-g` 安装。

如果 Node.js 或 `npx` 不可用，教程提供手工降级：下载固定 commit 的 ZIP，只复制五个指定 Skill 文件夹到私人 Vault 的 `.agents/skills/`。教程不自动安装 Node.js、Git 或其他系统软件。

## 13. 停止与批准条件

以下任一条件出现时必须停止：

- `.agents/product-marketing.md` 不存在；
- 权威上下文与 Obsidian 摘要版本不一致；
- 输入包含 `identity_pending: true`；
- 发现未经批准的真实身份、联系方式或原句；
- 独立信号不足但输出试图写成确定洞察；
- 工具读取失败却被转换为 0；
- 循环缺少状态、去重、自检、停止条件或人工检查点；
- 任务试图发送、发布、投放、联系、报价、撮合或花费预算。

允许自动完成的动作仅限：读取读者授权范围内的本地脱敏材料、生成本地 Markdown、更新内部版本和 Changelog、运行只读检查以及生成草稿。任何外部动作继续需要针对该动作的明确批准；本次“允许自动执行”不构成未来外联、发布或花费的批准。

## 14. 错误处理

- Node.js 缺失：显示检测结果和官方安装入口，停止；不代替用户安装。
- GitHub 或 npm 不可达：切换到固定 commit ZIP 手工降级，不改用不明镜像。
- Skill 缺失或版本不符：验收失败，不运行下游提示词。
- 上下文文件损坏：保留原文件，创建修复建议，不静默覆盖。
- 工具返回空结果：区分“确认没有”与“读取失败/未知”。
- 循环重复运行：依赖状态标记和去重键，已处理项不重复生成。
- 任一隐私扫描失败：停止打包和发布，先修复并重新扫描。

## 15. 教程体验

主教程增加一个明确标注为可选的进阶章节：

1. 为什么完成关系库后再安装营销增强包；
2. 安装五个 Skill；
3. 从关系库生成产品营销上下文；
4. 提炼客户信号主题；
5. 生成内容机会池；
6. 创建每周人工增长循环；
7. 生成并审核一份文案草稿；
8. 验收没有发生任何发送、发布或投放。

读者可以在章节开头选择“跳过增强包”，并继续完成核心教程和最终验收。

## 16. 测试与验收

实现必须证明：

1. 核心教程在未安装增强包时仍完整通过全部既有测试；
2. 干净复跑使用的私人或一次性测试 Vault 中，项目级 `.agents/skills/` 恰好包含五个指定 Skill；公开仓库本身不提交这些第三方文件；
3. 安装来源匹配固定 commit，许可说明为 MIT；
4. 完全虚构示例可以生成产品营销上下文、客户主题、内容机会、每周循环和文案草稿；
5. 所有增强输出为 `user_approved: false`，`external_action: none`；
6. 没有真实联系人、微信 ID、群名、联系方式、原句、作者路径或密钥；
7. 没有自动发送、发布、投放、报价、撮合或预算变更；
8. 提示词明确包含样本不足、身份待确认、工具失败和上下文版本冲突的停止条件；
9. Privacy、Prompt、Vault、Package、Markdown 链接和 ZIP 展开扫描均通过；
10. 在不使用作者现有 `.agents` 配置的干净 Windows 环境完成一次安装与虚构示例复跑。

## 17. 与现有计划的衔接

现有教程的 Task 10 已完成并通过独立审阅。原 Task 11“干净 Windows 环境复跑”和 Task 12“最终隐私审计、打包和发布检查”保持为最终发布门，但必须在增强包实现之后执行，从而验证最终公开版本而不是旧版本。

如果当前机器没有可用 Windows Sandbox、VM 或可登录的新用户配置，控制器先完成所有可在当前环境验证的实现和静态检查，再明确记录需要用户提供的最小外部动作；不得伪造干净环境日志。

## 18. 完成定义

只有以下条件全部成立，才可声明开源版本完成：

- 品牌级 README 使用“关系增长飞轮 / Relationship Growth Flywheel”；
- 微信实战版核心教程、Starter Vault、虚构示例、截图和提示词保持可用；
- Marketing Skills 增强包可选、可安装、可降级、可验收；
- 第三方版本、commit 和许可完整；
- 所有安全门和人工批准门保持不变；
- 干净 Windows 复跑有真实记录；
- 最终 ZIP 与 SHA-256 已生成、展开扫描通过且未提交到 Git；
- 整分支独立审阅通过。
