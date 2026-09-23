#!/usr/bin/env bash
# 原生 macOS Spaces 版工作区部件（10 个桌面）。
# sketchetc 升级时跑 `git pull --ff-only`，本地改动会被 git stash 掉，
# 所以升级完要重跑这个。
#
#   ~/dotfiles/sketchetc-native-spaces/apply.sh
#
# 前置条件（只需设一次，不归本脚本管）：
#   - 调度中心里主显示器要有 10 个桌面
#   - 系统设置 > 键盘 > 键盘快捷键 > 调度中心 >「切换到桌面 1..10」全部勾选
#     （对应 com.apple.symbolichotkeys 的 118..127）
set -euo pipefail
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP="${SKETCHETC_APP:-$HOME/.local/share/sketchetc/app}"
[ -d "$APP/config" ] || { echo "找不到 sketchetc checkout: $APP" >&2; exit 1; }
install -m 755 "$SRC/items-spaces.sh"  "$APP/config/items/spaces.sh"
install -m 755 "$SRC/plugins-space.sh" "$APP/config/plugins/space.sh"
echo "已写入 2 个文件到 $APP/config"
WCONF="$HOME/.config/sketchetc/widgets.conf"
if [ -f "$WCONF" ] && grep -q '^spaces=off' "$WCONF"; then
  sed -i '' 's/^spaces=off/spaces=on/' "$WCONF"; echo "widgets.conf: spaces 已打开"
fi
command -v sketchybar >/dev/null && { sketchybar --reload; echo "sketchybar 已重载"; }
