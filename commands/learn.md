---
name: learn
description: 开始或继续一次 zero-learn 陪练课（主题或留空表示继续）
argument-hint: [主题 | 继续 | 列表]
---

按 `skills/zero-learn/SKILL.md` 执行。入口判断：

- 参数为空或「继续」→ 读 `active.json` 与 `progress.md`，从上次断点接着做，不重述已有进度。
- 参数是「列表」→ 打印 `~/thinker/vault/learning/index.md` 的课程清单。
- 参数是一个主题 → 进入 intake（`references/04-design.md`），最多问 3 个问题。

本轮第一条回复必须包含：当前进度一行、下一个动作一句话、需要学习者执行的**一条**命令或回答。不要输出整章教程。