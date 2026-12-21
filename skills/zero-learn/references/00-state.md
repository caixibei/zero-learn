# 00 — 状态：断点学习的全部依据

文件是唯一的跨会话记忆。对话会丢，文件不会。

## 根目录

```
~/thinker/vault/learning/            # 可用 ZERO_LEARN_HOME 覆盖
├── index.md                         # 课程清单，一行一门
├── active.json                      # 当前课程 + 陪练开关 + 练习命令特征
└── <slug>/
    ├── course.meta.yaml             # 版本、主题、状态
    ├── course-definition.md         # 目标、边界、验收能力
    ├── student-model.md             # 最重要：他是谁、弱在哪、什么还开着
    ├── progress.md                  # 停在哪
    ├── syllabus.md                  # 三级大纲（基础/进阶/高级 → 单元 → 课时），开课时一次成型
    ├── spaced-retrieval-queue.md    # 什么时候该回测什么
    ├── units/unit-N.md              # 单元计划
    ├── lessons/unit-N/lesson-M.md   # 课时讲义（按需生成）
    ├── tutorials/unit-N-<slug>.md   # 章末沉淀（检查点通过后必做），附同名 .html
    ├── drills/unit-N/lesson-M.md    # 练习与预期结果
    ├── results/unit-N/lesson-M.md   # 实际执行记录与批改
    ├── results/submissions/         # 交卷截图（按时间命名，不进仓库）
    └── assessments/
        ├── unit-N/checkpoint.md
        └── final.md
```

## `active.json`（钩子与技能共读）

```json
{
  "slug": "postgresql-from-zero-to-tuning",
  "coach": "on",
  "practice": "psql|pg_ctl|pg_dump|vacuumdb|EXPLAIN",
  "last_step": "u1/l2"
}
```

- `coach`：`on` 时钩子才注入；`off` 即静默。
- `practice`：正则。只有命令命中它才认为「这是课堂操作」，避免把无关命令也当教学材料。
- `last_step`：给钩子一句话定位，技能进入时以 `progress.md` 为准。

## `syllabus.md`（大纲，开课时一次成型）

```markdown
# 大纲 — <topic>

> 级别与单元结构开课时定下；课时标题可微调。

| 级别 | 单元 | 课时 | 要能做成什么 | 交付什么 | 怎样算过 |
|---|---|---|---|---|---|
| 基础 | U1 | L1 | 连上库并跑通一条查询 | 一条命令 | 看到结果行 |
```

- 三级齐；每级 2-4 个单元；每单元 3-5 个课时。单元编号跨级别连续（U1…UN），课时编号在单元内从 L1 起。
- 每课时必须有三列内容；缺一列视为大纲未成型，不得进入 unit-run。
- 大纲写标题与判据，不写讲稿与步骤；讲义仍按 `04-design.md` 即时生成。
- 旧课程没有该文件时，进入时提示「补生成大纲」，不得静默跳过。

## `student-model.md`（最重要）

```markdown
# Student model — <slug>

## 身份与背景
- 角色、年限、已确认的技术栈（注明哪些是本人确认、哪些是推断）

## 目标
- 学完要能独立完成的 2-4 个动作

## 偏好
- 讲解语言、喜欢的节奏、明确排斥的形式（如「不要前置问卷」）

## 概念台账
| 概念 | 状态 | 首次接触 | 最近一次 |
|---|---|---|---|
| 事务隔离级别 | taught-unverified | u1/l2 | u1/l2 |
| EXPLAIN 的 rows | mastered | u2/l1 | u3 checkpoint |

**状态取值**（只有这五个）：
- `pending` — 还没教
- `taught-unverified` — 讲过或答过一个提问，但**没有**演示过
- `brittle` — 演示过但含糊、犹豫
- `retrieval-due` — 曾掌握，到点该回测
- `mastered` — 间隔至少一次、共两次正确演示

铁律：**教过不等于掌握。** 任何 `taught-unverified` 在后续回测中失败，立刻进缺口台账。

## 开着的缺口（活的工作表）
| 缺口 | 发现于 | 原话证据 | 下次回测 | 状态 | 何时可关 |
|---|---|---|---|---|---|
| 把 rows 当成真实行数 | u2/l1 练习 | 「这里说 1200 行」 | u2 checkpoint | OPEN | 间隔两次正确演示 |

规则：
- 发现即写，当轮写。
- OPEN 缺口必须在下一个检查点出现，并在间隔复测队列里排队。
- 只有演示两次（间隔）才可关；**讲解一百遍都不算。**
- 单元可以带着缺口前进，缺口跟着人走。

## 思考模式
- 倾向先猜再验 / 倾向照抄命令 / 遇到报错先改参数

## 最近观察（只追加，保留最近 20 条）
- 2026-12-21 — 报错后第一反应是重跑原命令，未读错误信息
```

## `progress.md`

```markdown
# Progress

**Course:** <slug>
**Status:** active

## 当前位置
- 级别：进阶（基础检查点已通过）
- 单元 2 / 共 5（后续单元数量允许未知）
- 本单元第 3 课（大纲 u2/l3）
- 刚完成：EXPLAIN 的 rows 练习
- 下一步：一道「估算 vs 实际」的追问

## 最近动作（新的在上，最多 50 条）
- 2026-12-21 14:33 — u1/l1 完成，缺口已登记
```

## `spaced-retrieval-queue.md`

```markdown
## 本次到期
- <概念> — 首次 u1/l2 — 上次出现 u2 checkpoint — 用一句口头复述探测

## 两次课内到期
## 更远
## 刚出现过（别马上重复）
```

检查点之后、复测之后各更新一次。

## 压缩规则（文件会腐烂）

- `student-model.md` 上限约 250 行。超了先压「最近观察」（保留 20 条，其余归纳进「思考模式」）。
- 概念台账保留约 50 条活跃行，长期稳定的归档到 `student-model-archive.md`。
- **开着的缺口永不归档**，无论文件多大。已关闭的也只留一行，便于复发时重开。
- `progress.md` 的最近动作上限 50 条，更早的按周归纳。

## 读写纪律

- 每件事做完立刻写，不攒到会话结束。
- 追加用 Edit 精确定位，不整文件重写（压缩除外）。
- 不用 shell `>>` 写状态文件，走文件工具，保证读到的就是写下的。

## 版本钉住

`course.meta.yaml` 里写 `skill_version`。技能升级后，旧课程仍可读；若 schema 变化，进入时先提示需要迁移，不静默改写学习者历史。