# Zero Learn

**陪练式教学插件 —— 先出三级大纲，再看你真机跑出的结果，判对错、定位偏差后再讲**

![GitHub stars](https://img.shields.io/github/stars/caixibei/zero-learn?style=social)
![GitHub forks](https://img.shields.io/github/forks/caixibei/zero-learn?style=social)
![GitHub issues](https://img.shields.io/github/issues/caixibei/zero-learn)
![GitHub last commit](https://img.shields.io/github/last-commit/caixibei/zero-learn)

![version 0.3.2](https://img.shields.io/badge/version-0.3.2-blue)
![Claude Code 插件](https://img.shields.io/badge/Claude%20Code-plugin-8A2BE2)
![Windows · macOS · Linux](https://img.shields.io/badge/platform-Windows%20%7C%20macOS%20%7C%20Linux-lightgrey)
![文档 中文](https://img.shields.io/badge/docs-%E4%B8%AD%E6%96%87-red)
![状态 beta](https://img.shields.io/badge/status-beta-orange)

作者：蔡熙贝

---

## 目录

- [🎯 它解决什么问题](#-它解决什么问题)
- [⚖ 与教程生成器的区别](#-与教程生成器的区别)
- [📐 三条铁律](#-三条铁律)
- [👀 五种感知通道](#-五种感知通道)
- [🔖 断点学习](#-断点学习)
- [📚 章末沉淀](#-章末沉淀)
- [🔄 工作方式](#-工作方式)
- [📁 目录结构](#-目录结构)
- [🚀 安装](#-安装)
- [🧭 使用](#-使用)
- [⚙ 配置](#-配置)
- [🪝 钩子如何工作](#-钩子如何工作)
- [🩺 故障排查](#-故障排查)
- [🧱 设计取舍](#-设计取舍)
- [🛣 路线图](#-路线图)
- [🏷 标签](#-标签)

---

## 🎯 它解决什么问题

用 AI 学一项动手技能，常见的失败长这样：

> 你说「帮我搭一个 PostgreSQL」，AI 立刻生成两千字教程。
> 你照着抄，中间一步报错了，没人告诉你错在哪。
> 教程读完了，你既不确定自己会了没，也不知道下次遇到同样的错该怎么办。

问题不在教程质量，在于**没有人看你实际做了什么**。教程是内容分发，教学是对一个具体的人的当前误解做反应。

Zero Learn 把顺序倒过来：

1. 先出**三级大纲**（基础 → 进阶 → 高级），课时标题到「要能做成什么」为止
2. 按大纲定位下一课，给你一个能被检验的小任务
3. 看你真跑出来的输出 / 你贴来的代码
4. 判定 + 错因定位 + 一句话讲解或一个问题
5. 写进你的薄弱点台账，决定下一步

## ⚖ 与教程生成器的区别

| | 教程生成器 | Zero Learn |
|---|---|---|
| 备课时机 | 开课前一次生成整门课 | 大纲一次成型，讲义与练习按需即时生成 |
| 内容来源 | 通用知识 | 你真实的命令、真实的报错 |
| 观察方式 | 靠你口述 | 看终端输出、看你写完的代码 |
| 反馈粒度 | 一整章 | 一次执行、一段代码 |
| 「学会了」的判据 | 读完 / 交付 | 间隔两次独立演示 |
| 你的角色 | 读者 | 操作者 |

## 📐 三条铁律

1. **一次只问一个问题。** 连问三个会把人变成答题机。
2. **先动手，再听讲。** 讲解必须挂在你刚才那次失败上，否则你记不住。
3. **讲过不等于学会。** 概念只有被再次演示（间隔、非连续）才能标 `mastered`，讲完只能标 `taught-unverified`。

第 3 条是整套设计的支点。绝大多数教学工具把「我讲过」误当成「你学会」，于是台账永远是满的，人却什么也没留下。

## 👀 五种感知通道

看得见什么，决定能教什么。

| 通道 | 证据 | 做法 | 何时用 |
|---|---|---|---|
| **A 代执行** | 动态 | 用 `run_in_terminal` / Bash 跑你该跑的命令 | 默认，输出与报错全可见 |
| **B 追日志** | 动态 | 命令 `tee` 到日志，用 Monitor 追 | 长任务、连续操练 |
| **C 回读** | 动态 | 用 `read_terminal` 读你终端最后 N 行 | 你坚持自己敲时 |
| **D 审阅** | 静态 | 你写完后读代码，判语义与本地可证伪的错误 | IDEA / 编辑器里写代码时 |
| **E 交卷截图** | 动态 | 你答「写好了」后，倒计时 3 秒逐屏截图 | IDEA 运行窗口、DBeaver 等 GUI |

静态判「写得对不对」，动态判「结果对不对」，两者不互相替代。

**D 通道的铁律：先问，再看。** 不读你未完成的代码——半成品会被误判成错误。
布置任务时就说好「写完告诉我」；说了「还没」就等，**不追问第二次**。

## 🔖 断点学习

你可以随时关掉会话，明天再回来。恢复靠文件，不靠对话记忆。

**每次进入，先读状态再说话：**

```
index.md → course.meta.yaml → progress.md → syllabus.md → student-model.md → 当前阶段文件
```

**每次做完一件事，立刻写回：**

| 做完什么 | 写入什么 |
|---|---|
| 一次练习 | `progress.md` + 结果文件 |
| 答错 / 答得含糊 | `student-model.md` 缺口台账（当轮写） |
| 讲解完一个概念 | 概念台账标 `taught-unverified` |
| 检查点通过 | 复测队列排下一轮 |
| 单元结束 | 生成章末沉淀，按大纲进入下一单元 |

恢复时的第一句话应当像：

> 上次停在 u2/l2，你把 `rows` 当成了真实行数，这个缺口还开着。下一步是用 `EXPLAIN ANALYZE` 对比一次估算与实际。

而不是重新自我介绍。

配套的还有两套出口：**中途消失再回来**（三选一：做完了 / 卡住了 / 想放一放）和**长期不推进**（四选一：缩短节奏 / 正式暂停 / 换目标 / 收掉）。

## 📚 章末沉淀

检查点通过后，生成一份参考级教程，供三个月后复习与排查跳读。

它必须回答五个问题：

1. 你实际走的是哪条路（用你的原命令与原报错）
2. 同一件事还有别的做法吗（至少两种，标「本章是否实操」）
3. 做完这一步还差什么才算能用
4. 开发环境和生产环境各该怎么做
5. 怎么验证做对了，出错怎么退回去

**讲义按需，沉淀必做。** 讲义面向当下，沉淀面向三个月后。预生成讲义会偏离你的卡点，所以禁止；章末沉淀建立在既成事实上，所以必须做。

事实边界是硬性的：你跑过的标 `已实操`，补的标 `仅备查（未在本机验证）`，不确定的标 `【未核实】`。宁可整章只有两行实操，也不要把常识伪装成记录。

## 🔄 工作方式

```mermaid
flowchart LR
    T["教学循环"]
    O["三级大纲<br/>基础 → 进阶 → 高级"] -->|"定位课时"| T
    U["你 · 学习者"] -->|"敲命令 / 写代码"| T
    T --> A["A 代执行"]
    T --> C["C 回读终端"]
    T --> D["D 审阅代码<br/>先说写完"]
    T --> E2["E 交卷截图<br/>倒计时 3 秒"]
    A --> E["执行结果与报错"]
    C --> E
    D --> E
    E2 --> E
    E --> J["判断：对 / 错 / 卡住"]
    J -->|"对"| N["加难或换角度"]
    J -->|"错"| Q["先问你为什么"]
    J -->|"卡"| H["最小提示"]
    N --> S[("状态文件<br/>缺口 / 复测 / 进度")]
    Q --> S
    H --> S
    S -->|"下次接着教"| T
    S -->|"章末"| K["沉淀教程"]
```

钩子在你跑完课堂命令后，自动把「命令 + 输出末尾」注入当前回合，省掉每次手动贴。

编码任务交卷时，插件弹 3 秒倒计时并逐屏截图，用来判 IDEA、DBeaver 这类终端看不到的界面；精确值判不准时会要求导出，不拿像素硬猜。

## 📁 目录结构

```
zero-learn/
├── .claude-plugin/
│   ├── plugin.json            # 插件清单（displayName / version / author）
│   └── marketplace.json       # 本地市场清单
├── commands/
│   └── learn.md               # /zero-learn:learn
├── hooks/
│   ├── hooks.json             # PostToolUse 注册
│   └── scripts/
│       ├── coach-inject.js    # 取证、门控、脱敏、限流、注入
│       └── coach-policy.js    # 课堂节奏策略（可自行定义）
├── skills/zero-learn/
│   ├── SKILL.md               # 教学法主文件
│   ├── references/
│   │   ├── 00-entry.md        # 进入 / 恢复 / 阶段判据 / 退出通道
│   │   ├── 00-state.md        # 文件 schema / 压缩 / 读写纪律
│   │   ├── 01-loop.md         # 单元循环 / 检查点 / 脚手架淡出
│   │   ├── 02-observation.md  # 四通道 / 先问再看 / 脱敏
│   │   ├── 03-coaching.md     # 干预阶梯 / 判错归因 / 何时闭嘴
│   │   ├── 04-design.md       # intake / 出大纲 / 即时备课
│   │   ├── 05-consolidation.md# 章末沉淀
│   │   └── 06-grading.md      # 判题 / 错因四类 / 深讲 / 同构复测
│   └── scripts/
│       ├── init_course.sh     # 建课
│       ├── activate_course.sh # 激活课程（写 active.json）
│       └── capture_screen.ps1 # 交卷截图（倒计时 + 逐屏）
└── README.md
```

## 🚀 安装

### 方式一：插件页（推荐）

在 Claude Code 的插件页面搜索本地市场 `zero-learn-local`，安装 **Zero Learn**，然后**重启 Claude Code**。

钩子在会话启动时加载，不重启不会生效。

### 方式二：命令行

需要 `claude` 已在 PATH 中：

```powershell
claude plugin marketplace add F:\zero-learn
```

```powershell
claude plugin install zero-learn@zero-learn-local
```

> 如果你的终端提示 `claude: command not found`，用方式一。

## 🧭 使用

```text
/zero-learn:learn 我想学 PostgreSQL 性能调优
/zero-learn:learn 继续
/zero-learn:learn 大纲
/zero-learn:learn 列表
```

开一门新课：

```powershell
bash skills/zero-learn/scripts/init_course.sh postgresql-from-zero-to-tuning "PostgreSQL" "能开发 + 能调优"
```

激活（钩子只对激活的课程工作）：

```powershell
bash skills/zero-learn/scripts/activate_course.sh postgresql-from-zero-to-tuning "psql|EXPLAIN|pg_dump"
```

第二个参数是「课堂命令特征」正则。留空等于钩子静默——这是刻意设计，避免对无关命令插话。

## ⚙ 配置

| 位置 | 键 | 说明 |
|---|---|---|
| 环境变量 | `ZERO_LEARN_HOME` | 课程根目录，默认 `~/thinker/vault/learning` |
| `active.json` | `slug` | 当前课程 |
| `active.json` | `coach` | `on` / `off`，关闭钩子 |
| `active.json` | `practice` | 课堂命令正则 |
| `active.json` | `last_step` | 给钩子定位用的步骤标记 |

课程根目录与旧版 `personalized-learning-terminal` 一致，**已有课程可直接续上**。

## 🪝 钩子如何工作

三层收敛，任何一层不过就什么都不做：

```
① practice 正则   →  这条命令是不是课堂操作？
② 2 秒限流        →  是不是在刷屏？
③ 策略函数        →  此刻说话，是帮他还是打断他？
```

取证流程：取 `command` → 取输出末尾（≤1200 字符）→ 脱敏（密码 / 连接串 / Bearer）→ 判错误特征 → 交给 `decideIntervention()`。

`read_terminal` 这类没有 `command` 字段的纯取证工具会被直接拦掉，不会把刚读到的内容再注入一遍。

钩子任何异常都静默退出 0，不允许把会话搞崩。

## 🩺 故障排查

| 现象 | 先查 |
|---|---|
| 名字还是旧版本 | 插件页更新或重装，再重启 |
| 钩子完全不触发 | `active.json` 是否存在、`coach` 是否 `on`、`practice` 是否为空、装完是否重启 |
| 钩子每次都说话 | `practice` 是否过宽；检查 `decideIntervention` 的返回 |
| 课程续不上 | `progress.md` 的 `Current phase` 与实际文件是否一致 |
| 看不到学习者的终端 | 改用通道 C 回读，或让他贴最后 10 行 |

## 🧱 设计取舍

这些是有意为之，不是待补的坑：

- **看不见你在想什么。** 只能看执行结果与你写出来的代码。没运行的错误永远发现不了。
- **静态审阅判不了运行时。** 索引用没用上、`rows` 是估是实、并发下会怎样，必须真跑。
- **不确定性要如实标注。** 没验证的写「仅备查」，不确定的写「【未核实】」，不把推测写成结论。
- **钩子宁可沉默。** 判断错一次比不判断更伤信任，所以默认闭嘴。
- **大纲固定、讲义即兴。** 大纲保证可导航、可跳课；讲义必须挂在你真实的那次失败上，提前写死就一定偏离卡点。
- **截屏只在交卷时发生。** 不连续抓屏、不碰键盘；判不准的精确值要求导出，不拿像素硬猜。

## 🛣 路线图

- [x] 断点学习：状态 schema、恢复协议、阶段判据
- [x] 五通道观察与「先问再看」协议
- [x] 章末沉淀规范
- [x] 三级大纲（`syllabus.md`）与判题协议（`06-grading.md`）
- [x] 提问交卷 + 逐屏截图（E 通道）
- [x] 钩子门控、脱敏、限流
- [ ] 课堂节奏策略的具体实现（`coach-policy.js` 仍是空实现）
- [ ] 章末沉淀的 `.html` 自包含渲染
- [ ] 多课程并行时的 `active.json` 切换体验

## 🏷 标签

建议在 GitHub 仓库设置中使用以下 topics：

```
claude-code  claude-code-plugin  ai-tutor  learning-science
spaced-repetition  productive-failure  terminal  sql  postgresql
hands-on-learning  productivity
```

---

> **教学不是把内容推给人，是在人做错的那一下给出反馈。**