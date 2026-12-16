# Moect 好友会话同步

已有 Moect 的用户可以单独使用这条路径。它只调用本地 MCP 的 list_conversations 和 read_messages，不需要 WeFlow 或额外 Python 包。群聊、朋友圈和 Bonjour 继续按各自教程处理。

## 直接读取

准备 Python 3.8 以上版本和已经能查看本人会话的 Moect。将 starter-vault 下的微信增长飞轮复制到仓库外作为工作库。以下命令从教程包目录运行，替换程序路径、本人在消息中显示的名字和工作库路径。

~~~powershell
$exe = Read-Host 'MoectMCP.exe 完整路径'
$me = '本人显示名'
$vault = Read-Host '工作库完整路径'
python -X utf8 scripts/moect_sync.py --mcp $exe --self-name $me
~~~

核对预览总数后写入。本人有多个显示名时重复传入 --self-name。

~~~powershell
python -X utf8 scripts/moect_sync.py --mcp $exe --self-name $me --vault $vault
~~~

可选地运行 `codex mcp add moect -- $exe`，让 Codex 按需核对上下文。同步脚本自行启动 MCP，不依赖 Codex 配置。

## 从已有 JSON 导入

~~~powershell
python -X utf8 scripts/moect_sync.py --json-dir (Read-Host '本地档案目录') --self-name $me --vault $vault
~~~

目录须包含 index.json 数组，每项有 category、session_id、name、file 和 count。file 指向同目录内含 profile 和 messages 的 JSON 文件，profile 与索引项一致。每条消息包含 time（ISO 日期时间）、sender、kind、text，可选 text_truncated。这是本工具兼容的离线格式，不要求 Moect 桌面版提供同名导出选项。

## 从话题到跟进

打开工作库的 01_人物库/Moect好友信号.md。重新运行会刷新这一个生成页，手写结论放在候选池或待确认需求中。不同账号使用不同工作库。只在个人工作库运行，不把生成页或离线档案提交到公开仓库。

每行显示会话编号、显示名、最近会话日、消息数和话题日期。编号来自会话标识的 SHA-256 前 20 位，离线档案可用编号去掉 M- 后查找对应文件。会话范围以本地可读记录为准。统计包含系统消息，话题仅匹配发送名与好友名相同的未截断文本，排除本人显示名。改名、同名、转发和引用都可能造成误判。

可交给 Codex 的复核任务：

> 从 Moect 好友信号选取最近提及报价或建站的会话，按编号核对来源。同名或无法确认发言方向时保留待核状态。只将有明确上下文的线索写入候选池，附来源、日期、置信度和不超过 200 字的必要摘要。保留原有笔记，不根据关键词认定购买意向，不发送消息。
