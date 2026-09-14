# 来源与实测版本

## WeFlow

- Fork 仓库：https://github.com/rfdiosuao/WeFlow
- 上游仓库：https://github.com/hicccc77/WeFlow
- 核对源码：https://github.com/rfdiosuao/WeFlow/tree/692fbe817e8604d07c103bea3fa21dd77ba97eee
- commit：`692fbe817e8604d07c103bea3fa21dd77ba97eee`
- `package.json` 版本：`5.0.0`（源码版本，不是已核实的 release tag）
- API 文档：[HTTP-API.md](https://github.com/rfdiosuao/WeFlow/blob/692fbe817e8604d07c103bea3fa21dd77ba97eee/docs/HTTP-API.md)
- 许可：[CC BY-NC-SA 4.0](https://github.com/rfdiosuao/WeFlow/blob/692fbe817e8604d07c103bea3fa21dd77ba97eee/LICENSE)
- 2026-09-14 已核对源码、接口和许可文件；尚未完成真实微信数据的端到端实测。
- Fork 尚无已核实的发行安装包；按 README 构建固定 commit，或选用上游发行包并另记实际来源与版本。本教程不再分发 WeFlow 源码或二进制。

下列软件版本是既有环境参考，不代表与 WeFlow 已完成联合实测。

## Obsidian

- 官方下载：https://obsidian.md/download
- 参考版本：1.12.7

## Codex

- 官方文档：https://developers.openai.com/codex/
- 参考桌面版：26.707.9981.0

## 微信

- 参考 Windows 客户端：Weixin 4.1.11.54
- 本教程不保证其他客户端版本与 WeFlow 5.0.0 完全兼容。

## Marketing Skills

- 上游仓库：https://github.com/coreyhaines31/marketingskills
- 固定版本：v2.8.12
- 固定 commit：`67264763cb107d61749f418d081c56e5bcbc0209`
- 许可：MIT
- 只选择 `product-marketing`、`customer-research`、`content-strategy`、`marketing-loops` 和 `copywriting` 五个 Skill，不安装完整上游仓库。
- 本仓库只记录来源与安装说明，不再分发上游源文件或第三方 `SKILL.md` 文件。

## Agent Skills CLI

- 上游仓库：https://github.com/vercel-labs/skills
- 固定版本：1.5.19
- 许可：MIT
- 使用项目级本地安装，目标 agent 为 `codex`，并使用 `--copy` 和 `--yes`。
- 安装时设置 `DISABLE_TELEMETRY=1`，选择退出匿名遥测。
- 本仓库只记录来源与安装说明，不再分发上游源文件。
