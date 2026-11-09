#!/bin/bash
# AeroSpace 状态挂件: 布局指示器 + 绑定模式指示器。
# 由 items/aerospace_status.sh 建的隐藏 observer 调用。
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/plugins/spaces_lib.sh"

AS="$(aerospace_bin)"
[ -n "$AS" ] && [ -x "$AS" ] || exit 0

# ── 绑定模式 ──
#
# 事件来自 aerospace.toml 的 on-mode-changed, 它把模式名放在 $MODE 里传过来
# (sketchybar --trigger aerospace_mode_change MODE=...)。
# 收不到就当是 main —— 首次加载时没有事件, 而 aerospace 没有查询当前模式的命令,
# 所以这里只能以事件为准。
if [ "$SENDER" = "aerospace_mode_change" ]; then
  if [ -n "$MODE" ] && [ "$MODE" != "main" ]; then
    # 非 main 模式必须显眼: 这是个模态状态, 不知道自己在里面的话
    # 会觉得"键位全乱了"。红底 + 模式名。
    sketchybar --set aerospace_mode drawing=on \
      label="$(echo "$MODE" | tr '[:lower:]' '[:upper:]')" \
      icon.color=$RED label.color=$RED \
      background.border_color=$RED
  else
    sketchybar --set aerospace_mode drawing=off
  fi
  # 模式变化不影响布局, 到此为止
  exit 0
fi

# ── 布局 ──
#
# 取的是「焦点窗口所在容器」的布局, 不是工作区根容器的 ——
# alt-e / alt-r 改的正是前者。没有焦点窗口时(空工作区)退回根容器。
LAYOUT=$("$AS" list-windows --focused --format '%{window-parent-container-layout}' 2>/dev/null | head -1)
[ -n "$LAYOUT" ] || LAYOUT=$("$AS" list-workspaces --focused --format '%{workspace-root-container-layout}' 2>/dev/null | head -1)
[ -n "$LAYOUT" ] || { sketchybar --set aerospace_layout drawing=off; exit 0; }

# 图标用的是 Nerd Font 的 Font Awesome 段, 这一段在所有 Nerd Font v3 补丁字体
# 里都有, 不像 sketchybar-app-font 那样有覆盖率问题。
#
# ⚠ 必须写成八进制 UTF-8 转义, 不能直接贴字符。
#   这些码点在 Unicode 私有使用区(U+E000–U+F8FF), 经过编辑器/剪贴板/某些
#   写文件的路径时会被静默吃掉 —— 2026-08-09 就踩了一次: 字符贴进来了,
#   落到磁盘上 ICON 全成了空串, 而脚本照跑不报错, 只是图标不见了。
#   八进制转义是纯 ASCII, 传哪都不会变形, 而且 bash 3.2 就认(macOS 自带的
#   /bin/bash 是 3.2, $'\uXXXX' 那种写法在它上面不工作)。
#
#   对照表(码点 -> UTF-8 八进制):
#     U+F0DB fa-columns         \357\203\233
#     U+F0C9 fa-bars            \357\203\211
#     U+F0CA fa-list-ul         \357\203\212
#     U+F2D2 fa-window-restore  \357\213\222
case "$LAYOUT" in
  h_tiles)     ICON=$'\357\203\233'; TXT="横铺" ;;   # 竖直分栏
  v_tiles)     ICON=$'\357\203\211'; TXT="竖铺" ;;   # 水平分行
  h_accordion) ICON=$'\357\203\212'; TXT="横叠" ;;   # 手风琴
  v_accordion) ICON=$'\357\203\212'; TXT="竖叠" ;;
  floating)    ICON=$'\357\213\222'; TXT="浮动" ;;
  *)           ICON=$'\357\203\233'; TXT="$LAYOUT" ;;
esac

# 签名缓存: 布局没变就什么都不发。
#
# 为什么需要: alt-h/j/k/l(移焦点) 和 alt-shift-h/j/k/l(移窗口) 都会触发
# aerospace_layout_change —— 因为这两组操作都可能让「焦点窗口所在的容器」
# 换掉, 从而布局显示要变。但绝大多数时候容器布局其实没变, 这时候再发一条
# sketchybar --set 就是纯浪费。
# 焦点键是高频操作, 之前正是因为这个把 aerospace.toml 里的 on-focus-changed
# 删掉了, 这里不能把成本又加回去。
SIG="$CONFIG_DIR/.cache/aerospace_layout_sig"
read -r PREV < "$SIG" 2>/dev/null
[ "$LAYOUT" = "$PREV" ] && exit 0

sketchybar --set aerospace_layout drawing=on icon="$ICON" label="$TXT"
mkdir -p "$CONFIG_DIR/.cache" 2>/dev/null
printf '%s' "$LAYOUT" > "$SIG" 2>/dev/null
exit 0
