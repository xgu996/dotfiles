#!/bin/bash
# 单个桌面项的点击处理 + 高亮。
#
# ⚠ 点击这条路径刻意不 source 任何东西, 沿用 AeroSpace 版 2026-08-09 的实测结论:
#     source colors.sh     ~50ms   (要查缓存新鲜度、再 source user_config.sh)
#     source spaces_lib.sh  ~2ms
#   点击既不画颜色也不用图标尺寸, 那两行纯粹是白烧, 而且烧在最敏感的路径上。
#   所以 key code 表在这里内联一份, 和 spaces_lib.sh 的 space_keycode() 重复 ——
#   是有意的重复, 改一处必须改两处。

# 数字项的 NAME 是 space.<N>, 图标项是 space.<N>.app.<n> —— 两者都要能点,
# 点图标和点数字是同一个意思。
#
# ⚠ 这里必须把 .app.<n> 后缀也剥掉。只写 ${NAME#space.} 的话图标项会剥成
#   "3.app.2", 匹配不上任何 case 分支, 点图标就完全没反应 —— 第一版的 bug。
SID="${NAME#space.}"
SID="${SID%%.*}"

# ── 点击: 切到那个桌面 ──
if [ "$SENDER" = "mouse.clicked" ]; then
  # ⚠ 不是 17+N。macOS 数字键 key code 不连续(22 是 6 不是 5), 上游用算术式
  # 所以只能支持 4 个桌面。见 spaces_lib.sh 里的长注释。
  case "$SID" in
     1) KEY=18 ;;  2) KEY=19 ;;  3) KEY=20 ;;  4) KEY=21 ;;  5) KEY=23 ;;
     6) KEY=22 ;;  7) KEY=26 ;;  8) KEY=28 ;;  9) KEY=25 ;; 10) KEY=17 ;;
     *) exit 0 ;;
  esac
  osascript -e "tell application \"System Events\" to key code $KEY using control down"
  exit 0
fi

# ── 其余(space_change / 首次加载): 画高亮, 并记下当前是第几个桌面 ──
#
# 只有数字项负责这件事。图标项是普通 item, 拿不到有意义的 $SELECTED,
# 让它们也跑一遍只会用错误的值覆盖高亮。
case "$NAME" in
  *.app.*) exit 0 ;;
esac

CACHE="$CONFIG_DIR/.cache"

# 颜色小缓存, 建项时由 items/spaces.sh 生成。取不到就退回完整的 colors.sh。
source "$CACHE/spaces_colors.sh" 2>/dev/null || source "$CONFIG_DIR/colors.sh"

# ⚠ 2026-09-25: 这里原来还干两件事, 都删了 ——
#   1. 把当前桌面号写进 .cache/current_space
#   2. 在后台触发一次 spaces_refresh.sh
#   那是 CGWindowList 时代的产物: 它只看得见当前桌面, 所以必须先告诉
#   spaces_refresh.sh「现在是第几个桌面」, 再趁桌面可见的时候赶紧查一次。
#   换成 space_windows_change 之后, 每个桌面的应用列表由 sketchybar 直接在
#   $INFO 里给出并带着桌面号, 不再需要「当前桌面」这个概念 ——
#   切桌面这条路径现在只画高亮, 一个子进程都不起。
if [ "$SELECTED" = "true" ]; then
  sketchybar --set "$NAME" icon.highlight=on \
             --set "space.$SID.br" background.border_color="$PINK" \
                                   background.color="$ITEM_BG_COLOR" >/dev/null 2>&1
else
  sketchybar --set "$NAME" icon.highlight=off \
             --set "space.$SID.br" background.border_color="$TRANSPARENT" \
                                   background.color="$TRANSPARENT" >/dev/null 2>&1
fi
exit 0
