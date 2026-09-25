#!/usr/bin/env bash
# 原生 macOS Spaces 版工作区部件（10 个桌面 + 应用图标）。
#
# sketchetc 升级时跑 `git pull --ff-only`，本地改动会被 git stash 掉，
# 所以升级完要重跑这个。同批还有:
#   ~/dotfiles/sketchetc-menubar/apply.sh
#   ~/dotfiles/sketchetc-perf/apply.sh
#   ~/dotfiles/sketchetc-no-skhd/apply.sh
#
#   ~/dotfiles/sketchetc-native-spaces/apply.sh
#
# 桌面数不用配：建项时从 com.apple.spaces.plist 读主显示器的实际桌面数。
# 但在调度中心增删桌面之后要重跑本脚本（或 `sketchybar --reload`）才跟得上。
#
# 前置条件（只需设一次，不归本脚本管）：
#   - 系统设置 > 键盘 > 键盘快捷键 > 调度中心 >「切换到桌面 N」要勾选，
#     有几个桌面就勾几个（对应 com.apple.symbolichotkeys 的 118..127）。
#     没勾的那个，药丸点了不会有反应。
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP="${SKETCHETC_APP:-$HOME/.local/share/sketchetc/app}"
[ -d "$APP/config" ] || { echo "找不到 sketchetc checkout: $APP" >&2; exit 1; }

install -m 755 "$SRC/items-spaces.sh"           "$APP/config/items/spaces.sh"
install -m 755 "$SRC/plugins-space.sh"          "$APP/config/plugins/space.sh"
install -m 755 "$SRC/plugins-spaces_refresh.sh" "$APP/config/plugins/spaces_refresh.sh"
install -m 644 "$SRC/plugins-spaces_lib.sh"     "$APP/config/plugins/spaces_lib.sh"
install -m 644 "$SRC/bin-main_display.swift"    "$APP/config/plugins/bin/main_display.swift"
echo "已写入 5 个文件到 $APP/config"

# ⚠ 旧 helper 必须删掉, 不是留着不管。
#   2026-09-25 之前叫 space_apps, 除了算主屏序号还负责查窗口。查窗口那半边
#   没有了, 文件也改了名 —— 但 build.sh 会编译 plugins/bin 下**任何** .swift,
#   旧源文件留着就会一直被编出一个没人调用的二进制, 而且下次有人翻到它会
#   以为图标还是从那儿来的。
rm -f "$APP/config/plugins/bin/space_apps.swift" "$APP/config/plugins/bin/space_apps"

# build.sh 会编译 plugins/bin 下任何「二进制不存在或比源文件旧」的 .swift。
# 不用自己调 swiftc —— 硬编码列表会在新 helper 落地时悄悄漏掉。
CONFIG_DIR="$APP/config" "$APP/config/plugins/build.sh"
if [ -x "$APP/config/plugins/bin/main_display" ]; then
  echo "main_display helper 已就绪"
else
  echo "⚠ main_display 没编译出来 —— 药丸会画在所有屏上，其余功能不受影响" >&2
fi

# ── 桌面数在这里算, 不在 sketchybar 里算 ──
#
# 这是桌面数的权威来源。本脚本跑在用户的登录 shell 里, python3 一定在;
# 而 sketchybar 由 launchd 拉起, 环境不同 —— 实测 space_count_desktops 在那个
# 环境下返回空, 当时缓存又不存在, 于是退回兜底值 4, 药丸只剩 4 颗。
# 把缓存在这里写好, items/spaces.sh 就只是「读」, 算不出来也不会退化。
mkdir -p "$APP/config/.cache"
_n=$(CONFIG_DIR="$APP/config" bash -c "source '$APP/config/plugins/spaces_lib.sh'; space_count_desktops")

# 主显示器在排列里的序号，给 items/spaces.sh 的 display=<N> 用。
# ⚠ 不能写 display=main —— sketchybar v2.24.0 的合法取值是 <数字>|all|active，
#   "main" 是无效值，结果是哪块屏都不画，药丸整排消失。踩过一次。
# ⚠ 算不出来就不写这一行，items/spaces.sh 会因此完全不加 display，
#   退化成「两块屏都画」。宁可副屏多一排没用的，也不要再整排消失。
# 可以用环境变量覆盖，万一 helper 算出的序号和 sketchybar 的编号对不上:
#     SPACE_DISPLAY=2 ~/dotfiles/sketchetc-native-spaces/apply.sh
# 症状是药丸跑到了错误的那块屏上。设成 0 或空则完全不限定 display。
_d="${SPACE_DISPLAY:-}"
if [ -z "$_d" ] && [ -x "$APP/config/plugins/bin/main_display" ]; then
  _d=$("$APP/config/plugins/bin/main_display" 2>/dev/null || true)
fi
# 写成显式 if 而不是 `[ ... ] && _d=""` —— 后者在 set -e 下要靠
# AND-OR 列表的豁免规则才不会中止脚本，太依赖细节。
if [ "${_d:-}" = "0" ]; then _d=""; fi

if [ -n "${_n:-}" ] && [ "$_n" -gt 0 ] 2>/dev/null; then
  {
    printf 'SPACE_DESKTOPS=(%s)\n' "$(seq 1 "$_n" | tr '\n' ' ')"
    [ -n "${_d:-}" ] && printf 'SPACE_DISPLAY=%s\n' "$_d"
  } > "$APP/config/.cache/spaces_desktops.sh"
  # ⚠ 必须写 ${_n} 而不是 $_n —— 后面紧跟的是全角括号，bash 会把那个多字节
  #   字符的字节当成变量名的一部分，变成 `_n（`，在 set -u 下直接 unbound 报错。
  #   中文注释/输出里只要变量后面紧跟非 ASCII 字符，就得用花括号括起来。
  echo "主显示器桌面数 = ${_n}"
  if [ -n "${_d:-}" ]; then
    echo "主显示器排列序号 = ${_d}（药丸只画在这块屏上）"
  else
    echo "⚠ 算不出主显示器序号 —— 药丸会画在所有屏上（副屏那排不会高亮）" >&2
  fi
else
  echo "⚠ 读不出主显示器桌面数 —— 药丸会退回兜底的 4 颗。" >&2
  echo "  手查: plutil -p ~/Library/Preferences/com.apple.spaces.plist | grep -c 'type\" => 0'" >&2
fi

# 换数据源之后旧缓存的格式对不上，清掉重建。
# ⚠ 2026-09-25 起 space_apps/<N> 里存的是**应用名**(Alacritty)而不是 bundle id
#   (org.alacritty) —— 两种格式混在一起会画出一半空图标，必须清。
#   current_space 也不再有人写/读了，一并删掉。
rm -rf "$APP/config/.cache/space_apps" "$APP/config/.cache/current_space" 2>/dev/null || true
rm -f "$APP/config/.cache"/spaces_sig.* "$APP/config/.cache/spaces_sig" 2>/dev/null || true

# spaces 部件默认是 off，上游升级可能把用户配置补回默认值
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

图标现在来自 sketchybar 内置的 space_windows_change 事件（它内部走 SkyLight，
能枚举所有桌面），不再需要「切过去一次」才显示。

刚 reload 完缓存是空的，药丸上会是一排「—」，等 sketchybar 发第一轮事件才填满。
开关任意一个窗口、或者切一次桌面就会立刻填满 —— 之后缓存跨 reload 保留。
EOF
