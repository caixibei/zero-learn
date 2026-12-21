#!/usr/bin/env bash
# zero-learn：创建一门新课程。
# 用法：init_course.sh <slug> "<主题>" "<目标一句话>"
# 幂等：课程目录已存在时不做任何修改，直接退出 0。

set -euo pipefail

if [[ $# -lt 3 ]]; then
  echo "usage: $0 <slug> \"<topic>\" \"<goal>\"" >&2
  exit 2
fi

SLUG="$1"
TOPIC="$2"
GOAL="$3"
# 版本号从插件清单读取，避免脚本常量与 plugin.json 漂移；清单缺失时退回内置值
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_MANIFEST="$SCRIPT_DIR/../../../.claude-plugin/plugin.json"
SKILL_VERSION="$(sed -n 's/.*"version"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$PLUGIN_MANIFEST" 2>/dev/null | head -1)"
SKILL_VERSION="${SKILL_VERSION:-0.4.1}"
ROOT="${ZERO_LEARN_HOME:-$HOME/thinker/vault/learning}"
COURSE_DIR="$ROOT/$SLUG"
MANIFEST="$ROOT/index.md"
TODAY="$(date +%Y-%m-%d)"

# slug 只允许 kebab-case，避免在 Windows 上出现空格与非法字符
if ! [[ "$SLUG" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]]; then
  echo "error: slug 必须是 kebab-case，收到：$SLUG" >&2
  exit 2
fi

mkdir -p "$ROOT"
if [[ ! -f "$MANIFEST" ]]; then
  cat > "$MANIFEST" <<'EOF'
# Learning courses

| slug | topic | goal (one line) | status | last activity | phase |
|------|-------|-----------------|--------|---------------|-------|
EOF
fi

if [[ -d "$COURSE_DIR" ]]; then
  echo "课程已存在：$COURSE_DIR"
  echo "续课请用 activate_course.sh $SLUG"
  exit 0
fi

mkdir -p "$COURSE_DIR"/{units,lessons,tutorials,drills,results,assessments}

cat > "$COURSE_DIR/course.meta.yaml" <<EOF
course_meta:
  slug: $SLUG
  skill_version: $SKILL_VERSION
  created: $TODAY
  topic: $TOPIC
  status: active
EOF

cat > "$COURSE_DIR/course-definition.md" <<EOF
# 课程定义 — $TOPIC

## 目标动作
1. <学完能独立做成的事，要动词开头>

## 边界
- 不做：<明确排除的范围>

## 验收方式
- 每单元一道可执行检查题；结课一个真实小项目

## 起点
- <当前能力，来自 intake 与 baseline>

## 目标一句话
$GOAL
EOF

cat > "$COURSE_DIR/syllabus.md" <<EOF
# 大纲 — $TOPIC

> 开课时一次成型；级别与单元结构不随意增删，课时标题可微调。

| 级别 | 单元 | 课时 | 要能做成什么 | 交付什么 | 怎样算过 |
|---|---|---|---|---|---|
| 基础 | U1 | L1 | <可观察的动作> | <一条命令 / 一段代码 / 一句话> | <判据> |
| 进阶 | U4 | L1 | <可观察的动作> | <一条命令 / 一段代码 / 一句话> | <判据> |
| 高级 | U7 | L1 | <可观察的动作> | <一条命令 / 一段代码 / 一句话> | <判据> |
EOF

cat > "$COURSE_DIR/student-model.md" <<'EOF'
# Student model

## 身份与背景
- <角色、年限、已确认的技术栈；区分本人确认与推断>

## 目标
- <2-4 个动作>

## 偏好
- <讲解语言、节奏、明确排斥的形式>

## 概念台账
| 概念 | 状态 | 首次接触 | 最近一次 |
|---|---|---|---|

状态只能取：pending / taught-unverified / brittle / retrieval-due / mastered。
规则：教过不等于掌握，只有间隔两次正确演示才算 mastered。

## 开着的缺口
| 缺口 | 发现于 | 原话证据 | 下次回测 | 状态 | 何时可关 |
|---|---|---|---|---|---|

## 思考模式
- <倾向先猜再验 / 照抄命令 / 报错先改参数>

## 最近观察（只追加，保留最近 20 条）
EOF

cat > "$COURSE_DIR/progress.md" <<EOF
# Progress

**Course:** $SLUG
**Created:** $TODAY
**Last updated:** $TODAY
**Status:** active

## Current phase
intake

## Current position
- 级别：未开始
- 单元：未开始
- 本单元：未开始
- 刚完成：课程创建
- 下一步：intake（最多 3 个问题，一次一个）→ 出三级大纲

## History（新的在上）
- $TODAY — 课程创建
EOF

cat > "$COURSE_DIR/spaced-retrieval-queue.md" <<'EOF'
# 复测队列

## 本次到期

## 两次课内到期

## 更远

## 刚出现过（别马上重复）
EOF

# 清单追加一行，/learn 列表靠它发现课程；已在上面判过目录不存在，这里不会重复
echo "| $SLUG | $TOPIC | $GOAL | active | $TODAY | intake |" >> "$MANIFEST"

echo "已创建：$COURSE_DIR"
echo "下一步：activate_course.sh $SLUG \"<练习命令正则>\""