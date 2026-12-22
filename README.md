<div align="center">

<strong>简体中文</strong> · <a href="README.en.md">English</a>

<img src="assets/relationship-growth-flywheel-logo.png" width="168" alt="关系增长飞轮 Logo">

# 关系增长飞轮

### Relationship Growth Flywheel

**把好友会话里有价值的人与项目，一键整理成本地、可验证的关系知识库。**

基于 Codex、Moect 与 Obsidian 的本地关系知识库工作流。

[![GitHub Stars](https://img.shields.io/github/stars/rfdiosuao/relationship-growth-flywheel?style=flat&logo=github&label=Stars)](https://github.com/rfdiosuao/relationship-growth-flywheel/stargazers)
[![Last Commit](https://img.shields.io/github/last-commit/rfdiosuao/relationship-growth-flywheel?label=Last%20commit)](https://github.com/rfdiosuao/relationship-growth-flywheel/commits/main)
[![Windows](https://img.shields.io/badge/Windows_10%2F11-x64-0078D4?logo=windows11&logoColor=white)](wechat-growth-flywheel-tutorial/tested-environment.json)
[![Obsidian](https://img.shields.io/badge/Obsidian-1.12.7-7C3AED?logo=obsidian&logoColor=white)](https://obsidian.md/)
[![Moect](https://img.shields.io/badge/Moect-MCP-2F81F7)](wechat-growth-flywheel-tutorial/Moect.md)
[![Local First](https://img.shields.io/badge/data-local--first-198754)](#安全边界)
[![Human Approval](https://img.shields.io/badge/external_actions-human_approval-F59E0B)](#安全边界)
[![License](https://img.shields.io/badge/license-MIT-24292F)](LICENSE)

[官方网站](https://rfdiosuao.github.io/relationship-growth-flywheel/) · [完整教程](wechat-growth-flywheel-tutorial/微信增长飞轮保姆级教程.md) · [安装验收](wechat-growth-flywheel-tutorial/安装与验收清单.md) · [空白模板库](wechat-growth-flywheel-tutorial/starter-vault/微信增长飞轮/README.md) · [虚构示例库](wechat-growth-flywheel-tutorial/example-vault/微信增长飞轮示例/README.md) · [加入交流群](#加入交流群) · [飞书阅读版](https://my.feishu.cn/wiki/EiOZwHuIziQjsVkf17pc6a9TnGg)

[屿 Isle · 关系量化与决策辅助设计稿](design/isle/README.md)

</div>

![关系增长飞轮总控](wechat-growth-flywheel-tutorial/screenshots/00-最终总控.png)

> [!NOTE]
> 上图及仓库中的演示人物、关系、需求、机会和数字均为完全虚构的合成示例，不对应任何真实联系人或业务机会。

## 这是什么

聊天记录里经常同时藏着四类信号：某个人能提供什么、正在寻找什么、谁与谁可能互补，以及下一步该验证什么。问题是，这些信号通常散落在不同会话里，靠印象记忆，难以追溯，也很难形成持续行动。

关系增长飞轮提供一条可验收的本地工作流：

| 环节 | 做什么 |
| --- | --- |
| 输入 | 通过 Moect MCP 或本地 JSON 读取好友会话 |
| 校准 | 区分事实、转发、推测、身份歧义与未知项，保留证据范围和置信度 |
| 结构化 | 在 Obsidian 中形成人物、需求、供给、机会和跟进记录 |
| 行动 | 只生成待确认的下一步，不自动联系、介绍、报价或撮合 |
| 复盘 | 每周检查新增信号、验证结果、失败原因和后续动作 |

它不是群发工具、自动销售工具或联系人抓取器，也不承诺收入。它的目标是让每一个判断都能回到证据，让每一个外部动作都经过本人批准。

## 飞轮如何运转

```mermaid
flowchart LR
    A["本人有权处理的关系信号"] --> B["安全预检与范围确认"]
    B --> C["候选与身份校准"]
    C --> D["人物 / 需求 / 供给"]
    D --> E["机会匹配与风险检查"]
    E --> F["人工批准的本周行动"]
    F --> G["结果记录与周复盘"]
    G --> C
```

整个流程默认停在本地分析与草稿阶段。失败、超时、权限不足或证据不完整会被记录为失败或 `NEEDS_REVIEW`，不会被改写成“零结果”或“已验证”。

## 你最终会得到什么

| 产物 | 用途 | 示例 |
| --- | --- | --- |
| 飞轮总控 | 汇总已验证人物、供需、机会、安全门和本周入口 | [查看截图](wechat-growth-flywheel-tutorial/screenshots/00-最终总控.png) |
| 人物库 | 保存稳定人物 ID、证据摘要、能力、需求和跟进状态 | [总览](wechat-growth-flywheel-tutorial/screenshots/01-精选人物总览.png) · [人物卡](wechat-growth-flywheel-tutorial/screenshots/02-人物卡.png) |
| 需求与供给库 | 分开记录已确认、待确认和未知的关系信号 | [查看截图](wechat-growth-flywheel-tutorial/screenshots/03-供给与需求.png) |
| 机会看板 | 展示互补关系、验证条件、风险与 `user_approved` 状态 | [查看截图](wechat-growth-flywheel-tutorial/screenshots/04-机会看板.png) |
| 本周行动 | 把分析结果收敛成少量、可验证、仍需批准的动作 | [查看截图](wechat-growth-flywheel-tutorial/screenshots/05-本周行动.png) |
| 增长增强包 | 将已确认、已脱敏的聚合结论转为内容机会和本地草稿 | [查看说明](wechat-growth-flywheel-tutorial/extensions/marketing-skills-growth-pack/README.md) |

<p align="center">
  <img src="wechat-growth-flywheel-tutorial/screenshots/01-精选人物总览.png" width="49%" alt="精选人物总览">
  <img src="wechat-growth-flywheel-tutorial/screenshots/04-机会看板.png" width="49%" alt="机会看板">
</p>

## 适合谁

- 联系人与聊天很多，但重要线索经常停留在记忆里的人；
- 独立开发者、顾问、内容创作者、社群组织者或小团队负责人；
- 希望梳理关系、供需与合作机会，同时要求证据可追溯的人；
- 愿意在任何外部联系前亲自复核和批准的人。

以下情况不适合使用：你无权处理相关数据、希望自动群发或自动撮合、需要绕过平台权限，或者把“可能的机会”直接当成收入证明。

## 快速开始

[对话式客户跟进](followup/README.md) · 让 Codex 定时检查未答问题、生成个性化草稿。逐条确认后才可发送。

[Moect 同步指南](wechat-growth-flywheel-tutorial/Moect.md)提供两种入口，直连本地 MCP 或读取已导出的 JSON。先预览统计，再写入 Obsidian。

### 1. 确认环境

**关系增长飞轮：微信实战版**面向 Windows 10/11 x64。同步脚本仅处理好友会话，群聊和朋友圈不在自动采集范围内。

| 组件 | 参考版本或要求 |
| --- | --- |
| Windows | Windows 10/11 x64 |
| 微信 | Weixin 4.1.11.54 |
| Moect | 支持 MoectMCP.exe 的版本，脚本需 Python 3.8+ |
| Obsidian | 1.12.7 |
| Codex Desktop | 26.707.9981.0 |

参考环境与迁移状态见 [`tested-environment.json`](wechat-growth-flywheel-tutorial/tested-environment.json)。macOS、Linux、Windows ARM 与其他微信版本目前未完成实测。

### 2. 先看虚构示例

从[完全虚构的示例 Vault](wechat-growth-flywheel-tutorial/example-vault/微信增长飞轮示例/README.md)进入，先理解人物、需求、供给和机会之间如何链接。示例不含真实联系人，可以安全浏览。

### 3. 完成安装与真实读取验收

严格按照[安装与验收清单](wechat-growth-flywheel-tutorial/安装与验收清单.md)完成以下检查：

- 从[Moect 发布页](https://github.com/mofan6/Moect/releases/latest)安装桌面版，确认能查看目标好友会话；
- 预览会话和消息数量，再通过 Codex 复核必要片段；
- 验证 Obsidian CLI 指向正确 Vault；
- 运行 starter Vault 隐私扫描；
- 明确数据授权范围和人工停止门。

```powershell
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Privacy.ps1
```

只有脚本输出 `PRIVACY_OK`，且真实读取与 Vault 路径均通过验收后，才进入下一步。

### 4. 复制空白库并运行总提示词

1. 复制 [`starter-vault/微信增长飞轮`](wechat-growth-flywheel-tutorial/starter-vault/微信增长飞轮/README.md) 到自己的私密目录；
2. 使用 Obsidian 打开复制后的 Vault；
3. 新建 Codex 任务，粘贴[一键建库总提示词](wechat-growth-flywheel-tutorial/Codex一键建库总提示词.md)；
4. 只修改教程标出的七组读者参数；
5. 按阶段检查结果，在锁定人物 ID、建立机会卡和任何外部动作前分别确认。

第一次使用建议只运行 10 人最小版。遇到工具、分页、身份或证据问题时，按[常见故障与降级方案](wechat-growth-flywheel-tutorial/常见故障与降级方案.md)处理，不要跳过失败项继续补数。

### 5. 可选安装增长增强包

核心关系库完成最终验收后，再选择安装 [Marketing Skills 增长增强包](wechat-growth-flywheel-tutorial/extensions/marketing-skills-growth-pack/README.md)。增强包只读取本人明确选择的、已确认且已脱敏的聚合结论，用于生成客户信号主题、内容机会、增长循环和本地草稿；跳过它不影响核心关系库使用。

## Bonjour 双向交换扩展

- [系统设计：Bonjour 双向交换引擎](docs/superpowers/specs/2026-07-31-bonjour-bilateral-exchange-engine-design.md)
- [实施计划与验收命令](docs/superpowers/plans/2026-07-31-bonjour-bilateral-exchange-engine.md)

公开文档只包含结构模板、审批状态机和验收规则；运行前需要把 `<VaultRoot>` 替换为自己确认的 Obsidian Vault 路径。不要把真实账号、联系人、聊天、朋友圈、微信内部 ID 或本地绝对路径提交到公开仓库。

## 安全边界

- 只处理本人有权使用的数据，不读取他人账号或未经授权的会话；
- Moect 与微信侧保持本地只读，只向本人确认的 Vault 写入最小化 Markdown 产物；
- 不公开真实联系人、群名、微信 ID、聊天原句、原始数据库、密钥或本地绝对路径；
- 不自动外联、发布、投放、转发、拉群、介绍、报价、承诺、撮合或花费预算；
- 所有外部动作都需要针对该动作的明确人工批准，沉默不等于批准；
- 身份未确认、来源归属不清或证据不足时保留 `identity_pending`、未知或待确认状态；
- 机会卡和内容草稿默认使用 `user_approved: false` 与 `external_action: none`；
- 不承诺收入，草稿、机会和匹配不等于成交或付费验证。

## 仓库导航

```text
relationship-growth-flywheel/
├─ README.md                         # 项目入口
├─ tests/                            # 品牌、来源与安全契约测试
└─ wechat-growth-flywheel-tutorial/
   ├─ 微信增长飞轮保姆级教程.md       # 完整主教程
   ├─ Codex一键建库总提示词.md        # 12 阶段执行提示词
   ├─ 安装与验收清单.md               # 环境与停止门
   ├─ 常见故障与降级方案.md           # 错误分支和手工降级
   ├─ starter-vault/                  # 空白模板库
   ├─ example-vault/                  # 完全虚构示例库
   ├─ extensions/                     # 可选增长增强包
   ├─ screenshots/                    # 完全虚构的演示截图
   └─ scripts/                        # 隐私与包完整性检查
```

## 验证仓库

在仓库根目录执行：

```powershell
powershell -ExecutionPolicy Bypass -File tests/Test-BrandingAndProvenance.ps1
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Package.ps1 -Phase skeleton
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Package.ps1 -Phase marketing
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Privacy.ps1
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Vault.ps1 -Mode starter
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Vault.ps1 -Mode example
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Prompt.ps1
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-MarketingPack.ps1 -Mode repository
```

`Test-Package.ps1 -Phase final` 是真实环境最终验收门：只有完成端到端实测并生成真实的 `dry-run-log.md` 后才应通过。请勿用虚构日志绕过它。

## 加入交流群

欢迎加入「微信增长飞轮」交流群，讨论安装使用、关系知识库搭建、数据源接入和合作实践。

<p align="center">
  <img src="assets/wechat-growth-flywheel-community-qr.jpg" width="360" alt="微信增长飞轮交流群二维码，有效期至 2026 年 8 月 7 日">
</p>

<p align="center">
  微信扫码加入「微信增长飞轮」交流群。当前二维码有效期至 <strong>2026 年 8 月 7 日</strong>；过期后会在此位置替换为新二维码。
</p>

> [!IMPORTANT]
> 请勿在群内或公开仓库上传未经授权的联系人、聊天记录、微信内部 ID 或其他敏感信息。

## 第三方、许可与贡献

本项目自身采用 [MIT License](LICENSE)。Moect、Marketing Skills、Agent Skills CLI、Obsidian、Codex、Windows 和微信继续适用各自许可与条款。固定版本、上游 commit 与分发边界见[来源与实测版本](wechat-growth-flywheel-tutorial/source-provenance.md)和[第三方说明](wechat-growth-flywheel-tutorial/NOTICE.md)。本项目与微信、腾讯及其他第三方产品不存在官方隶属或背书关系。

发现教程错误、安全边界缺口或版本兼容问题时，请提交 Issue，并附上脱敏后的环境、步骤和错误现象，不要上传真实联系人、聊天原文、账号信息、密钥或本地路径。

如果这个工作流对你有帮助，可以点一个 Star，让更多需要“证据化关系管理”的人找到它。
