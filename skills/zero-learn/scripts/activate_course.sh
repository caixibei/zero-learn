#!/usr/bin/env bash
# zero-learn：把某门课设为当前陪练课程，钩子据此判断「这条命令是不是课堂操作」。
# 用法：activate_course.sh <slug> ["<练习命令正则>"]
# 第二个参数省略时沿用已有 practice，没有则用空（表示不强过滤）。

set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "usage: $0 <slug> [\"<practice-regex>\"]" >&2
  exit 2
fi

SLUG="$1"
ROOT="${ZERO_LEARN_HOME:-$HOME/thinker/vault/learning}"
COURSE_DIR="$ROOT/$SLUG"
ACTIVE="$ROOT/active.json"

if [[ ! -d "$COURSE_DIR" ]]; then
  echo "error: 课程不存在：$COURSE_DIR" >&2
  exit 2
fi

PRACTICE="${2-}"
if [[ -z "$PRACTICE" && -f "$ACTIVE" ]] && grep -q "\"$SLUG\"" "$ACTIVE" 2>/dev/null; then
  # 沿用同一门课原来的过滤规则，避免每次激活都要重写正则
  PRACTICE="$(sed -n 's/.*"practice"[[:space:]]*:[[:space:]]*"\(.*\)".*/\1/p' "$ACTIVE" | head -1)"
fi

# 正则里含双引号会破坏 JSON，直接拒绝而不是生成坏文件
case "$PRACTICE" in
  *'"'*)
    echo "error: practice 正则不能包含双引号" >&2
    exit 2
    ;;
esac

cat > "$ACTIVE" <<EOF
{
  "slug": "$SLUG",
  "coach": "on",
  "practice": "$PRACTICE",
  "last_step": ""
}
EOF

echo "当前陪练课程：$SLUG"
if [[ -z "$PRACTICE" ]]; then
  echo "警告：未配置练习过滤正则，钩子将保持静默（不会自动注入课堂上下文）。"
  echo "      重新运行并带上正则即可启用，例如：activate_course.sh $SLUG \"psql|EXPLAIN\""
else
  echo "练习过滤：$PRACTICE"
fi
echo "关闭钩子：把 $ACTIVE 里的 coach 改为 off"