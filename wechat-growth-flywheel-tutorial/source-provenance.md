# 来源与实测版本

## Moect

- 下载：[Moect 发布页](https://github.com/mofan6/Moect/releases/latest)。选择附带 MoectMCP.exe 的 Windows 版本，记录实际版本。
- [接入文档](https://github.com/mofan6/Moect/blob/main/docs/mcp.md) · [许可](https://github.com/mofan6/Moect/blob/main/LICENSE)
- 使用本地 stdio 和两个只读工具 list_conversations、read_messages。仓库仅提供独立客户端，不分发 Moect。
- [验证记录](dry-run-log.md)只覆盖同步脚本，以下版本为既有环境参考。

## Obsidian

- 官方下载：https://obsidian.md/download
- 参考版本：1.12.7

## Codex

- 官方文档：https://developers.openai.com/codex/
- 参考桌面版：26.707.9981.0

## 微信

- 参考 Windows 客户端：Weixin 4.1.11.54
- 微信客户端兼容性需在本机确认。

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
