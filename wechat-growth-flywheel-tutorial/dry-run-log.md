# Moect 同步验证记录

2026-12-16，Windows，Python 3.8。范围限于可选的 Moect 适配器，未验证 WeFlow HTTP API。

- 使用本机 Moect MCP 分页读取好友会话，在不传 --vault 的情况下预览。与同源离线 JSON 的好友数、消息数、话题命中会话数一致。未向个人工作库写入。
- 在仓库根目录运行 python -B -X utf8 tests/test_moect.py。虚构样本验证会话与消息翻页、跳过群聊、排除本人发言、隐藏原文与会话标识、同名标记、重复写入及手写文件保护。
- 没有调用外联或发送接口。
