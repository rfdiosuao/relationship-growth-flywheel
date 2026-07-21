# Marketing Skills 增长增强包

> 可选模块：核心关系库完成最终验收后再使用；跳过本模块不影响核心教程。

本目录只提供安装契约、来源说明和本地验收规则，不包含上游 Skill 源文件。

## 固定来源契约

### Marketing Skills

```yaml
repository: https://github.com/coreyhaines31/marketingskills
version: v2.8.12
commit: 67264763cb107d61749f418d081c56e5bcbc0209
license: MIT
```

### Agent Skills CLI

```yaml
repository: https://github.com/vercel-labs/skills
version: 1.5.19
license: MIT
agent: codex
scope: project
mode: copy
confirmation: yes
telemetry_disabled: true
telemetry_variable: DISABLE_TELEMETRY=1
```

## 五个固定 Skill

只安装下面五个项目级 Skill，不能把整个上游仓库当作本增强包：

1. `product-marketing`
2. `customer-research`
3. `content-strategy`
4. `marketing-loops`
5. `copywriting`

## 安装与运行是两个不同阶段

安装阶段只把固定版本的五个 Skill 复制到读者已确认的项目本地目录。安装成功不代表关系库输入已经获准，也不代表可以运行下游 Skill。运行阶段必须另行确认输入范围、脱敏状态和人工批准门。

## `.agents/product-marketing.md` 是唯一权威上下文

后续增强流程只把读者私人项目中的 `.agents/product-marketing.md` 作为产品营销上下文的唯一权威来源。Obsidian 中的摘要只能是可见镜像，不能独立改写或覆盖权威上下文。本公开包不预置该私人文件。

## 默认隐私模式 `privacy_first`

增强流程只读取已确认、已脱敏的聚合结论，不读取或复制原始聊天、联系人标识、本地配置、密钥或原始数据库。工具失败、样本缺失和未知状态必须保留为 unknown/null，不能记为零。

## 默认不安装的外联与投放 Skill

以下 Skill 默认禁止安装：`cold-email`、`prospecting`、`ads`、`ad-creative`、`social`、`emails`、`public-relations`、`directory-submissions`。它们涉及外联、投放、发布或目录提交，不属于本地关系增长分析的默认边界。

## 文件导航

- [安装与验收](安装与验收.md)：固定版本安装、五目录验收、ZIP 降级和精确回滚。
- [关系库转营销上下文提示词](关系库转营销上下文提示词.md)：先把已确认聚合结论转换为唯一权威营销上下文。
- [每周增长循环提示词](每周增长循环提示词.md)：人工触发一轮 state-first 本地增长循环。
- [10_增长增强 overlay](vault-overlay/10_增长增强/README.md)：复制到已经通过核心验收的私人 Vault。
- [完全虚构的增强结果示例](example/完全虚构的增强结果示例/README.md)：查看最终目录、主题、机会、循环和本地草稿的结构。
- [extension-manifest.json](extension-manifest.json)：本增强包当前文件与固定 Skill 的唯一机器清单。

## 快速开始

1. 先完成核心关系库的最终验收。
2. 阅读并执行《安装与验收》的预检；先让用户确认当前项目根目录。安装成功只代表五个本地目录存在，不代表授权运行。
3. 只安装清单中的五个 Skill，核对五个项目本地目录，再复制 overlay。
4. 先运行“关系库转营销上下文提示词”，确认 `.agents/product-marketing.md` 与 Obsidian 镜像版本一致。
5. 再依次生成客户主题、内容机会，人工运行一轮周循环，最后只生成一份本地 staged draft。
6. 保持 `user_approved: false` 和 `external_action: none`，以 `no-send / no-publish / no-spend` 结束。

## 停止与人工批准门

遇到路径未确认、输入未脱敏、身份不唯一、来源证据不足、工具失败，或准备发送、发布、投放、报价、花费预算、联系他人时立即停止。安装和本地草稿不授予任何外部行动权限；所有发送、发布和支出都必须由用户针对具体动作明确批准。
