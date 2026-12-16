<div align="center">

<a href="README.md">简体中文</a> · <strong>English</strong>

<img src="assets/relationship-growth-flywheel-logo.png" width="168" alt="Relationship Growth Flywheel logo">

# Relationship Growth Flywheel

**Turn valuable people and projects found across authorized group chats, visible social updates, and conversations into a local, verifiable relationship knowledge base.**

A local-first relationship knowledge workflow built with Codex, WeFlow, and Obsidian.

[Moect integration](wechat-growth-flywheel-tutorial/Moect.md) imports friend conversation signals from local MCP or offline JSON into an Obsidian review queue. Preview counts before writing.

[Official website](https://rfdiosuao.github.io/relationship-growth-flywheel/) · [Chinese tutorial](wechat-growth-flywheel-tutorial/微信增长飞轮保姆级教程.md) · [Example vault](wechat-growth-flywheel-tutorial/example-vault/微信增长飞轮示例/README.md)

</div>

![Relationship Growth Flywheel dashboard](wechat-growth-flywheel-tutorial/screenshots/00-最终总控.png)

> [!NOTE]
> All people, relationships, needs, opportunities, and numbers shown in repository examples are fully synthetic and do not represent real contacts or business opportunities.

## What It Does

Conversations often contain four overlapping signals: what a person can offer, what they need, who may complement whom, and what should be verified next. This project turns those signals into a local, reviewable workflow:

1. Read only relationship data the user is authorized to process through WeFlow's local bridge.
2. Separate facts, forwarded claims, assumptions, identity ambiguity, and unknowns.
3. Build linked Obsidian records for people, needs, offers, opportunities, and follow-ups.
4. Produce a small set of proposed actions that still require human approval.
5. Record results and review the system weekly.

It is not a bulk-messaging, contact-scraping, or autonomous sales tool. It does not promise revenue.

## Deliverables

- A flywheel dashboard with verified counts and safety gates
- Stable person records with evidence and confidence notes
- Separate need and offer databases
- Opportunity cards with validation conditions and risk flags
- A bounded weekly-action list
- An optional growth pack for approved, de-identified aggregate insights

## Quick Start

The tutorial targets Windows 10/11 x64 and now uses the [WeFlow fork](https://github.com/rfdiosuao/WeFlow) (source version 5.0.0). The HTTP API integration has not yet been tested end to end with real Weixin data. Record actual versions and complete the acceptance checklist; earlier environment results do not validate this migration.

1. Review the fully synthetic [example vault](wechat-growth-flywheel-tutorial/example-vault/微信增长飞轮示例/README.md).
2. Follow the [installation and acceptance checklist](wechat-growth-flywheel-tutorial/安装与验收清单.md).
3. Run the privacy check:

```powershell
powershell -ExecutionPolicy Bypass -File wechat-growth-flywheel-tutorial/scripts/Test-Privacy.ps1
```

4. Continue only after it prints `PRIVACY_OK` and the read-only bridge and Vault path have passed acceptance.
5. Copy the [starter vault](wechat-growth-flywheel-tutorial/starter-vault/微信增长飞轮/README.md) into a private directory and run the documented Codex setup prompt.

## Safety Boundary

- Process only data you are authorized to use.
- Keep Weixin and WeFlow access local and read-only.
- Never publish contact names, IDs, chat quotations, databases, secrets, or local paths.
- Never contact, introduce, quote, match, publish, or spend on behalf of the user without explicit approval for that action.
- Preserve unknown, ambiguous, and `identity_pending` states instead of inventing certainty.
- Keep opportunity cards and drafts at `user_approved: false` and `external_action: none` by default.

## Validation

Use the repository's privacy, fixture, and project test scripts before applying the workflow to authorized real data. Failure, timeout, insufficient permission, or incomplete evidence must remain visible as a failure or `NEEDS_REVIEW` state.

## License and Contributing

[MIT](LICENSE). Read the Chinese documentation and repository contribution guidance before changing privacy or action-approval behavior.
