# 00 — 进入、恢复与断点协议

每次调用本技能，先读本文件，再决定说什么。

## 课程根目录

```
~/thinker/vault/learning/
├── index.md            # 课程清单，一门一行
├── active.json         # 当前课程 + 陪练开关
└── <course-slug>/      # kebab-case，开课时由主题推导
```

slug 示例：`postgresql-from-zero-to-tuning`、`k8s-troubleshooting`、`shell-for-java-devs`。

## 课程清单 `index.md`

```markdown
# Learning courses

| slug | topic | goal (one line) | status | last activity | phase |
|------|-------|-----------------|--------|---------------|-------|
| postgresql-from-zero-to-tuning | PostgreSQL | 能开发 + 能调优 | active | 2026-12-21 | unit 1 / l2 |
```

状态只有四个：`active`、`paused`、`complete`、`abandoned`。
不存在时先建，只有表头。

## 进入决策树

```
被调用
  │
  ├─ 说「列表 / 我有哪些课」 → 打印清单表，结束
  │
  ├─ 说「大纲 / 我在哪一课」 → 打印 syllabus.md 当前级别 ±1 单元的片段，标出位置，结束
  │
  ├─ 点名已有课程 / 说「继续 / 上次到哪」 → 载入状态，恢复
  │
  ├─ 说「我想学 X」 → 在清单里找相近主题
  │     ├─ 有相近 → 问一句：接着那门，还是新开一门？(只问一个)
  │     └─ 没有 → 进入 intake
  │
  ├─ 说「删掉 / 放弃 X」 → 明确确认后标 abandoned；不删文件，除非明确要求
  │
  └─ 含糊 → 只问一个澄清问题
```

## 恢复协议（断点的核心）

1. 先读 `progress.md` —— 它是「人在哪」的唯一事实来源。
2. 再读 `student-model.md` —— 它是「这个人是谁、弱在哪」的唯一事实来源。
3. 按 `progress.md` 的 `Current phase` 读该阶段要用的文件。
4. 开场做一句话重定向，包含：级别与大纲位置（如「进阶 u2/l3」）、上次做完什么、下一步是什么。
5. **必须给出口**：同一句里问「还是先做点别的——回看上次内容、问个问题、改节奏？」

开场范例：

> 上次停在 u2/l2，你把 `rows` 当成了真实行数，这个缺口还开着。下一步是用 `EXPLAIN ANALYZE` 对比一次估算与实际。接着来，还是先回看一下上次那条查询？

禁止：重新自我介绍、重述整门课、把已完成的单元再讲一遍。

## 各阶段完成判据（不满足不得前进）

| 阶段 | 完成判据 |
|---|---|
| intake | `course-definition.md` 四个字段都有具体内容：目标动作、边界、验收方式、已有基础 |
| baseline | `baseline-map.md` 写明：起点能力、已知缺口、偏好、诊断方式 |
| syllabus | `syllabus.md` 三级齐、每级 2-4 单元、每课时三列（做成什么 / 交付什么 / 怎样算过）齐全 |
| unit-design | `units/unit-N.md` 存在；每课都有「学习者要敲什么」与「怎样算过」 |
| unit-run | 每课的 `results/unit-N/lesson-M.md` 已写，批改结论已记；章末沉淀 `tutorials/unit-N-<slug>.md` 已生成 |
| checkpoint | `assessments/unit-N/checkpoint.md` 有结果；通过或回炉已明确决定 |
| next-unit | 上一单元 checkpoint 通过后，按 `syllabus.md` 进入下一单元 |
| final | `completion.md` 写明：证明了什么、什么还脆、下一步建议 |

判据不满足时：要么补齐当前阶段，要么把缺口摆给学习者，不要静默推进。

## `progress.md` 的写法

```markdown
# Progress

**Course:** <slug>
**Created:** 2026-12-21
**Last updated:** 2026-12-21
**Status:** active

## Current phase
unit-run

## Current position
- 单元 1
- 本单元第 2 课
- 刚完成：第 1 课的 psql 连接练习
- 下一步：第 2 课「建表与约束」的练习

## History（新的在上）
- 2026-12-21 14:02 — 完成 u1/l1，登记缺口 1 条
```

每个有意义的动作都追加一行；上限 50 条，更早的按周归纳。

## 中途消失再回来（幽灵用户协议）

从 `progress.md` 能看出「上次布置了练习、时间已过去很久」。下次进入时：

> 上次留了个练习（建一张带外键的表）。做完了吗？卡住了？还是想先放一放、换个更小的？

三选一摆出来让他选。**不要假装他做完了，也不要静默跳过。**

## 长期不推进（放弃协议）

连续 3 次以上「开始一下就停」，或 30 天以上没回来，主动给台阶：

> 这门课起了一阵子没往下走了。要不要 (a) 改成更短的节奏重来、(b) 正式暂停、(c) 换个目标、(d) 收掉？

这不是催促，是给一个体面的出口，避免装作在学。