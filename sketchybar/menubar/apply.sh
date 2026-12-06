#!/usr/bin/env bash
# 让原生菜单栏和 SketchyBar 共存: 菜单栏自动隐藏, SketchyBar 占顶部, 鼠标碰顶端
# 时由 sketchybar-toggle 让路, 原生菜单栏随时能用。
#
# 为什么需要这个: 这两处改动都在 config/sketchybarrc 里, 而 sketchetc 的安装器
# 升级时跑 `git pull --ff-only`, 遇到本地改动会 `git stash` 掉 —— sketchybarrc
# 首当其冲。sketchetc-aerospace/apply.sh 就是为了躲这个才刻意不碰它。
#
#   ~/dotfiles/sketchybar/menubar/apply.sh
#
# 这里用幂等的 sed 而不是 diff hunk: perf.patch 的上下文绑死上游行号, 上游一动
# 就整片失败; sed 按模式匹配, 重跑安全, 上游怎么改都还能落上去。
#
# 背景: macOS 菜单栏设成自动隐藏后, 屏幕顶端留了一条不可见的跟踪区, 会吃掉落在
# SketchyBar 上的点击 (要点两下, 见 FelixKratz/SketchyBar#852)。sketchybar-toggle
# 按鼠标位置错开两者来规避, 它硬性要求 bar 是 topmost=window。
#
# 配套的系统设置 (只需设一次, 不归这个脚本管):
#   defaults write NSGlobalDomain _HIHideMenuBar -bool true
# 配套的 AeroSpace 间距 (在 ~/dotfiles/aerospace/aerospace.toml, 软链不会被 stash):
#   菜单栏隐藏后 visibleFrame 顶到 y=0, outer.top 要自己让出 bar 高度。
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP="${SKETCHETC_APP:-$HOME/.local/share/sketchetc/app}"
RC="$APP/config/sketchybarrc"

[ -f "$RC" ] || { echo "找不到 sketchybarrc: $RC" >&2; exit 1; }

# ---- 1. topmost: on -> window ----------------------------------------------
# on = 盖在一切之上, 连原生菜单栏一起盖掉; window = 只盖窗口, 菜单栏落下来时在
# bar 之上, 点得到。sketchybar-toggle 没有这个就等于没装 (bar 会一直看不见)。
if grep -qE '^[[:space:]]*topmost=window' "$RC"; then
  echo "topmost 已经是 window, 跳过"
elif grep -qE '^[[:space:]]*topmost=' "$RC"; then
  sed -i '' -E 's/^([[:space:]]*)topmost=[^ \\]*/\1topmost=window/' "$RC"
  echo "topmost 已改为 window"
else
  echo "sketchybarrc 里找不到 topmost= —— 上游可能改了 bar 配置写法。" >&2
  exit 1
fi

# ---- 2. 启动 sketchybar-toggle ---------------------------------------------
# 跟着 sketchybarrc 起, 和 bar_drop 同一个路子: reload 即重启, 不用额外的
# LaunchAgent。注意 `sketchybar-toggle --setup` 只打印说明, 什么都不装。
# --menu-bar-height 跟 bar 的 height 对齐 (默认 50 偏大, 会让 bar 藏得过早)。
if grep -q 'sketchybar-toggle' "$RC"; then
  echo "sketchybar-toggle 启动段已经在了, 跳过"
else
  BARH=$(sed -nE 's/^[[:space:]]*height=([0-9]+).*/\1/p' "$RC" | head -1)
  BARH="${BARH:-30}"
  cat >> "$RC" <<EOF

# 菜单栏自动隐藏后两条 bar 抢顶部同一块区域, 顶部跟踪区会吃掉点击 (SketchyBar #852)。
# 这个守护进程按鼠标位置让路: 靠近顶部就藏 bar, 离开再滑回来。依赖上面的 topmost=window。
if command -v sketchybar-toggle >/dev/null 2>&1; then
  pkill -x sketchybar-toggle 2>/dev/null
  nohup sketchybar-toggle --menu-bar-height $BARH >/dev/null 2>&1 &
fi
EOF
  echo "sketchybar-toggle 启动段已追加 (--menu-bar-height $BARH)"
fi

command -v sketchybar-toggle >/dev/null 2>&1 \
  || echo "注意: 没装 sketchybar-toggle, 上面那段会静默跳过。brew install malpern/tap/sketchybar-toggle" >&2

if command -v sketchybar >/dev/null; then
  sketchybar --reload
  echo "sketchybar 已重载"
fi
