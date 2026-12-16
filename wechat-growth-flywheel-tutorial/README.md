# 关系增长飞轮：微信实战版

本教程包沿用“微信增长飞轮保姆级教程包”作为兼容与搜索名称，帮助 Windows 10/11 用户把本人有权处理的微信关系信号整理为可检索、可验证、可跟进和可复盘的 Obsidian 资源库。

迁移日期：2026-09-14 / WeFlow 源码 5.0.0 / HTTP API 接入尚待真实环境验收；Obsidian 1.12.7 为既有参考版本。

## 从这里开始

使用 Moect 时，可直接按 [Moect 好友会话同步](Moect.md) 生成本地候选清单。下方为 WeFlow 主流程。

1. 阅读[微信增长飞轮保姆级教程](微信增长飞轮保姆级教程.md)，先确认适用平台、权限、隐私和停止门；
2. 按[安装与验收清单](安装与验收清单.md)完成固定版本、真实最小读取和 Obsidian CLI 检查；
3. 复制 [starter-vault 空白库](starter-vault/微信增长飞轮/README.md)，用 Obsidian 打开复制后的文件夹；
4. 在新的 Codex 任务中整段粘贴[Codex一键建库总提示词](Codex一键建库总提示词.md)，只修改教程说明的七组读者参数；
5. 在锁号、建机会卡和任何外部动作前分别给出明确人工批准，最后按主教程验收结果。

### 可选：完成核心关系库后再安装增长增强包

核心 Phase 11 通过后，可以进入 [Marketing Skills 增长增强包](extensions/marketing-skills-growth-pack/README.md)，把已确认、已脱敏的关系库聚合结论继续加工为客户主题、内容机会、每周增长循环和本地内容草稿。跳过这个可选模块不影响核心教程验收。

## 全部资产

- [微信增长飞轮保姆级教程](微信增长飞轮保姆级教程.md)：从安装、接入、复制 Vault 到最终验收的完整主线。
- [Codex一键建库总提示词](Codex一键建库总提示词.md)：带证据、隐私、停止条件和人工批准门的 12 阶段执行提示词。
- [安装与验收清单](安装与验收清单.md)：逐项记录软件来源、版本、HTTP API 真实读取和 Obsidian CLI 结果。
- [常见故障与降级方案](常见故障与降级方案.md)：按现象定位的故障锚点，以及无法使用 WeFlow 时的手工降级。
- [starter-vault/微信增长飞轮/README.md](starter-vault/微信增长飞轮/README.md)：只含模板、规则和空容器的起始 Vault。
- [example-vault/微信增长飞轮示例/README.md](example-vault/微信增长飞轮示例/README.md)：完全虚构、脱敏的示例 Vault，不含真实联系人。
- [screenshots/README.md](screenshots/README.md)：截图文件名、用途和后续生成说明。
- [source-provenance.md](source-provenance.md)：上游来源、固定版本、commit、许可与分发边界。
- [NOTICE.md](NOTICE.md)：许可证与第三方声明摘要。

### 可选增强包

- [Marketing Skills 增长增强包](extensions/marketing-skills-growth-pack/README.md)：增强路线、固定五 Skill 与安全边界。
- [安装与验收](extensions/marketing-skills-growth-pack/安装与验收.md)：固定版本安装、五目录验收、ZIP 降级与回滚。
- [关系库转营销上下文提示词](extensions/marketing-skills-growth-pack/关系库转营销上下文提示词.md)：先把关系库聚合结论转换为权威营销上下文。
- [每周增长循环提示词](extensions/marketing-skills-growth-pack/每周增长循环提示词.md)：每次人工触发一轮本地增长循环。
- [10_增长增强 overlay](extensions/marketing-skills-growth-pack/vault-overlay/10_增长增强/README.md)：复制到已完成验收的私人 Vault。
- [完全虚构的增强结果示例](extensions/marketing-skills-growth-pack/example/完全虚构的增强结果示例/README.md)：查看最终目录与产物效果。

## 重要边界

- Codex 不直接读取微信，数据通过 WeFlow HTTP API 本地只读接口提供；
- 不自动发送消息、介绍联系人或报价；
- 所有联系、转发、介绍、报价和撮合都需要针对该动作的明确人工批准，沉默不等于批准；
- 示例 Vault 和截图完全虚构、脱敏，不公开真实人物库、群、ID、聊天原话或本地路径；
- 不承诺收入；机会卡和外联草稿不是成交或付费验证。
- 增强包只读取读者明确选择的已确认、已脱敏聚合结论；`.agents/product-marketing.md` 是唯一权威上下文，Obsidian 摘要只是镜像。
- 旧 package 目录名与既有公开文件名继续保留，用于兼容脚本、链接和历史发行包。
