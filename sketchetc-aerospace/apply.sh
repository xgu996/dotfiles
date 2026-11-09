#!/usr/bin/env bash
# 把 AeroSpace 版的工作区部件重新打进 sketchetc 的 checkout。
#
# 为什么需要这个: sketchetc 的配置是一个 git checkout, 软链到 ~/.config/sketchybar。
# 它的安装器升级时跑 `git pull --ff-only`, 遇到本地改动会 `git stash` 掉。
# 也就是说每次 sketchetc 升级后, 这几个文件都会被换回上游的原生 Space 版本,
# 工作区栏就不再跟随 AeroSpace。升级完跑一下这个脚本即可。
#
#   ~/dotfiles/sketchetc-aerospace/apply.sh
#
# 沿革: 2026-08-06 有过一个 sketchetc-rift 版, 2026-08-09 换 AeroSpace 后作废,
# 那个目录已经删掉。
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP="${SKETCHETC_APP:-$HOME/.local/share/sketchetc/app}"

[ -d "$APP/config" ] || { echo "找不到 sketchetc checkout: $APP" >&2; exit 1; }

install -m 755 "$SRC/items-spaces.sh"                 "$APP/config/items/spaces.sh"
install -m 755 "$SRC/plugins-space.sh"                "$APP/config/plugins/space.sh"
install -m 755 "$SRC/plugins-spaces_refresh.sh"       "$APP/config/plugins/spaces_refresh.sh"
install -m 644 "$SRC/plugins-spaces_lib.sh"           "$APP/config/plugins/spaces_lib.sh"
# 布局 / 模式指示器。由 items/spaces.sh 末尾 source, 不动 sketchybarrc ——
# 那个文件的本地改动会被 sketchetc 升级 stash 掉。
install -m 755 "$SRC/items-aerospace_status.sh"       "$APP/config/items/aerospace_status.sh"
install -m 755 "$SRC/plugins-aerospace_status.sh"     "$APP/config/plugins/aerospace_status.sh"
install -m 755 "$SRC/plugins-aerospace_layout_click.sh" "$APP/config/plugins/aerospace_layout_click.sh"
echo "已写入 7 个文件到 $APP/config"

# spaces 部件默认是 off, 上游升级可能把用户配置补回默认值
WCONF="$HOME/.config/sketchetc/widgets.conf"
if [ -f "$WCONF" ] && grep -q '^spaces=off' "$WCONF"; then
  sed -i '' 's/^spaces=off/spaces=on/' "$WCONF"
  echo "widgets.conf: spaces 已打开"
fi

if command -v sketchybar >/dev/null; then
  sketchybar --reload
  echo "sketchybar 已重载"
fi

cat <<'EOF'

提醒: 升级后还要跑 ~/dotfiles/sketchetc-perf/apply.sh (点击延迟的优化补丁)。

事件源在 AeroSpace 那边 (~/.config/aerospace/aerospace.toml 的
exec-on-workspace-change)。若工作区栏不再自动更新, 依次检查:

  aerospace list-workspaces --all      # AeroSpace 服务是否在跑
  grep -n exec-on-workspace-change ~/.config/aerospace/aerospace.toml
  aerospace reload-config              # 改完配置要重载

工作区列表写死在 plugins/spaces_lib.sh 的 SPACE_WORKSPACES, 必须和
aerospace.toml 里的 persistent-workspaces 与 ctrl-1..9/ctrl-t 绑定保持一致。
EOF
