---
tags: [关系增长飞轮/增长增强]
user_approved: false
external_action: none
---

# 10_增长增强

> [!info] 可选复制层
> 这是一个 copy-only overlay。需要时将整个 `10_增长增强` 目录复制到 Vault 根目录；不需要时可以跳过，已经复制后也可以整目录删除。

## 权威来源与镜像

- `.agents/product-marketing.md` 是唯一的 **authoritative context**；本目录中的 [[产品营销上下文摘要]] 只是供 Obsidian 阅读的 **visible mirror**，不得反向覆盖权威来源。
- `confidence_scheme: marketing-v1` 是增强层的 **downstream aggregation rule**，只用于汇总客户信号与内容机会，**does not overwrite core confidence**，不得改写核心人物卡或需求卡的置信度字段。
- 本层 **optional and removable**：跳过复制或删除整个目录都不会破坏核心 00–09 Vault，也不会让核心校验依赖本目录。

## 导航

- [[产品营销上下文摘要]]：查看权威产品营销上下文的可见镜像。
- [[客户信号主题]]：汇总有证据引用的客户信号主题。
- [[内容机会池]]：把合格主题整理为待人工判断的内容机会。
- [[增长循环]]：定义手动执行的检查节奏、行动条件、自检、去重与停止规则。
- [[内容草稿/README|内容草稿]]：保存仅供本地审阅的草稿。

## 安全边界

- 自动处理只覆盖本地文件、分析、报告与草稿；默认值如下：
- `user_approved: false`
- `external_action: none`
- 发送、发布、花费、联系、介绍、报价或撮合都必须停在明确的人工检查点。
- 数据缺失或工具失败记为“未知”或 `null`，不能写成 0；`identity_pending: true` 的输入必须排除。
