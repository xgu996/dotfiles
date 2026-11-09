#!/bin/bash
# 单个工作区项的点击处理。
#
# 上游原版是 osascript 模拟 ctrl+<N> 触发 macOS「切换到桌面 N」热键。
# 那套在 AeroSpace 下不能用 —— ctrl+1..9 已经绑给 aerospace 自己的 workspace 命令,
# 而且系统那些「切换到桌面 N」热键在迁 rift 的时候就全取消勾选了。
# 直接调 aerospace 是确定的一步。
#
# ⚠ 这个脚本刻意不 source 任何东西, 2026-08-09 实测的理由:
#     source colors.sh   ~50ms   (它要查缓存新鲜度、source user_config.sh)
#     source spaces_lib.sh ~2ms
#   而这里既不画颜色也不用图标尺寸 —— 原来那两行 source 是从 rift 版抄过来时
#   一并带上的, 纯粹是白烧, 而且烧在点击响应这条最敏感的路径上。
#   点击全程从 ~230ms 降到只剩 aerospace 命令本身的耗时。
#
#   所以: 除非真的要用颜色, 不要在这里加 source。

[ "$SENDER" = "mouse.clicked" ] || exit 0

# aerospace 可执行文件。sketchybar 由 launchd 拉起, PATH 里不一定有
# /opt/homebrew/bin, 所以兜底成绝对路径。
# 这里没有走 spaces_lib.sh 的 aerospace_bin(), 就是为了省掉那次 source。
AS=/opt/homebrew/bin/aerospace
[ -x "$AS" ] || AS=$(command -v aerospace 2>/dev/null)
[ -n "$AS" ] || exit 0

# 项名是 space.<工作区名>, 图标项是 space.<工作区名>.app.<n> —— 两者都要能点,
# 点图标和点数字是同一个意思。
# 工作区名直接就是 aerospace 用的名字(1..9 和 T), 不需要做索引换算 ——
# rift 那版要减一是因为它的工作区是 0-based。
SID=${NAME#space.}; SID=${SID%%.*}

# ── 乐观更新: 先画, 再切 ──
#
# 2026-08-09 实测: `aerospace workspace <N>` 最小 18ms, **中位 238ms**, 最大 318ms。
# AeroSpace 的虚拟工作区是靠 Accessibility API 把窗口挪到屏幕外实现的
# (这也是它不用关 SIP、永远没有动画的原因), 这个延迟是架构性的, 改不掉。
#
# 如果按「切完 -> 发事件 -> 重绘」的顺序, 点下去到药丸变色要等 238+110ms,
# 手感就是明显的迟钝 —— 而这跟 sketchybar 快不快没关系。
#
# 所以这里先把点中的那颗画成焦点态、其余画成收起态, 立刻给出反馈, 再去切。
# 之后事件驱动的 spaces_refresh.sh 会用 aerospace 的真实状态覆盖这里画的 ——
# 万一切换失败(比如工作区名不对), 最多是药丸闪一下就被纠正回去, 不会留下错误状态。
#
# 代价: 多 source 两个小文件(~10ms)和一条 sketchybar 消息。相对 238ms 可以忽略。
source "$CONFIG_DIR/plugins/spaces_lib.sh" 2>/dev/null
source "$CONFIG_DIR/.cache/spaces_colors.sh" 2>/dev/null

if [ -n "$PINK" ]; then
  opt=()
  for w in "${SPACE_WORKSPACES[@]}"; do
    if [ "$w" = "$SID" ]; then
      opt+=(--set "space.$w" icon.highlight=on label.highlight=on
            --set "space.$w.br" background.border_color=$PINK background.color=$ITEM_BG_COLOR)
    else
      # 只清焦点态, 不动青色的"他屏可见" —— 那个由真实状态决定, 这里猜不出来,
      # 猜错了反而闪。留给 spaces_refresh.sh 收尾。
      opt+=(--set "space.$w" icon.highlight=off label.highlight=off)
    fi
  done
  sketchybar "${opt[@]}" >/dev/null 2>&1 &
fi

exec "$AS" workspace "$SID" >/dev/null 2>&1
