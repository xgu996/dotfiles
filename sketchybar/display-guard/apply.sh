#!/usr/bin/env bash
# 把 display_guard 组件装进 sketchybarrc: 一个看不见的组件, 监听亮屏 (system_woke) 和
# 显示器变化 (display_change), 事件来了就跑同目录的 check.sh。原因和做法见 check.sh 开头。
#
#   ~/dotfiles/sketchybar/display-guard/apply.sh
#
# sketchetc 升级时会 git stash 掉 sketchybarrc 的本地改动, 升级后重跑一次。
# 可以重复运行: 已经装过就跳过。
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP="${SKETCHETC_APP:-$HOME/.local/share/sketchetc/app}"
RC="$APP/config/sketchybarrc"
MARK="# display-guard:"

[ -f "$RC" ] || { echo "找不到 sketchybarrc: $RC" >&2; exit 1; }
chmod +x "$SRC/check.sh"

if grep -qF "$MARK" "$RC"; then
  echo "display_guard 已经在 sketchybarrc 里了, 跳过"
elif ! grep -qE '^sketchybar --update$' "$RC"; then
  echo "sketchybarrc 里找不到 'sketchybar --update' 这一行 —— 上游可能改了写法, 没有改动。" >&2
  exit 1
else
  # 插在 sketchybar --update 前面: 组件要在这之前加好
  tmp="$RC.display-guard.tmp"
  awk -v src="$SRC" -v mark="$MARK" '
    /^sketchybar --update$/ {
      print mark " 息屏亮屏或换显示器后栏宽没跟上时, 自动重启 sketchybar (见 " src "/check.sh)"
      print "sketchybar --add item display_guard left \\"
      print "  --set display_guard drawing=off script=\"" src "/check.sh\" \\"
      print "  --subscribe display_guard system_woke display_change"
      print ""
    }
    { print }' "$RC" > "$tmp"
  cat "$tmp" > "$RC" && rm -f "$tmp"
  echo "display_guard 已加进 sketchybarrc"
fi

if command -v sketchybar >/dev/null; then
  sketchybar --reload
  echo "sketchybar 已重载"
fi
