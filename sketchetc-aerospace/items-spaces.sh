#!/bin/bash
# AeroSpace 驱动的工作区部件
#
# 沿革:
#   上游原版绑的是 macOS 原生 Space (associated_space=$sid + 硬编码 4 个 +
#   点击靠模拟 ctrl+1..4 的系统热键)。
#   2026-08-06 改成 rift 版(查 rift-cli, 数量从 rift 的 default_workspace_count 取)。
#   2026-08-09 改成 AeroSpace 版, 就是这一份。
#
# AeroSpace 版跟 rift 版的两处结构差异:
#   1. 工作区列表写死在 spaces_lib.sh 的 SPACE_WORKSPACES 里, 不再动态查。
#      因为 aerospace.toml 用了 config-version = 2 的 persistent-workspaces,
#      那 10 个工作区即使为空也常驻, 是个定值。
#      (顺带: 第 10 个的名字是 "T" 不是 "10", 沿用 skhd 时代 alt-t 那个键。)
#   2. 高亮是三态而不是两态: 焦点 / 别的屏上可见 / 收起。见 spaces_refresh.sh。
#
# 图标是「每个应用一项, 画 image=app.<bundle id>」而不是「一个工作区一个部件,
# label 里拼 sketchybar-app-font 字形」。那个字体只有 242 个字形, 而 icon_map
# 认识一千多个应用名; 对不上的时候字体里连拉丁字母都没有, 拼出来是一段看不见的
# 文本 —— 装着 Outlook / QQ / Skim 的工作区看上去就是空的。
# 数字项和它的图标项由一个 bracket 框在一起, 高亮画在 bracket 上, 看起来是一颗药丸。
widget_on spaces || return 0

source "$CONFIG_DIR/plugins/spaces_lib.sh"

AS="$(aerospace_bin)"
[ -n "$AS" ] && [ -x "$AS" ] || return 0

# aerospace.toml 的 exec-on-workspace-change 触发这个事件。
# --add event 是幂等的, 重复加不会出错。
sketchybar --add event aerospace_workspace_change 2>/dev/null

# spaces_refresh.sh 拿这个文件当「已经画成这样了」的凭据。reload 会把所有项
# 重建, 所以它对刚刚消失的那批项什么都保证不了 —— 在这儿丢掉, 而不是在
# sketchybarrc 里, 这样这套工作区部件的每一样东西都在自己这几个文件里。
mkdir -p "$CONFIG_DIR/.cache" 2>/dev/null
rm -f "$CONFIG_DIR/.cache/spaces_sig"

# 颜色小缓存, 给 spaces_refresh.sh 用。
#
# 为什么不让它直接 source colors.sh: 实测那个要 ~50ms —— 它得先查缓存新鲜度、
# 再 source user_config.sh, 而重绘脚本只需要下面这 4 个颜色值和动画参数。
# 建项时这些值本来就在手上(sketchybarrc 已经 source 过 colors.sh 和 popup_lib.sh),
# 顺手写成一个 5 行的平文件, 那边 source 只要 ~1ms。
#
# 换主题会触发 sketchybar reload, items/spaces.sh 重跑, 这个文件跟着重建,
# 所以不会出现颜色对不上的情况。
{
  printf 'PINK=%s\n'          "$PINK"
  printf 'CYAN=%s\n'          "$CYAN"
  printf 'TRANSPARENT=%s\n'   "$TRANSPARENT"
  printf 'ITEM_BG_COLOR=%s\n' "$ITEM_BG_COLOR"
  printf 'ANIM_FAST=(%s)\n'   "${ANIM_FAST[*]}"
} > "$CONFIG_DIR/.cache/spaces_colors.sh" 2>/dev/null

args=()
for name in "${SPACE_WORKSPACES[@]}"; do
  args+=(--add item space.$name left
         --set space.$name
           icon="$(space_num "$name")"
           icon.color=$WHITE
           icon.highlight_color=$PINK
           icon.padding_left=9
           icon.padding_right=4
           label=""
           label.color=$WHITE
           label.highlight_color=$PINK
           label.padding_left=0
           label.padding_right=0
           padding_left=0 padding_right=0
           background.drawing=off
           script="$PLUGIN_DIR/space.sh"
         --subscribe space.$name mouse.clicked)

  # 图标项是一个池: 建好就不再销毁, 用不到的隐藏。一次 --remove 在 sketchybar
  # 里要 ~117ms (正则没匹配上也一样), 而 --set 隐藏是一条消息里的几微秒。
  members=(space.$name)
  for n in $(seq 1 "$SPACE_MAX_ICONS"); do
    args+=(--add item space.$name.app.$n left
           --set space.$name.app.$n
             drawing=off
             icon=" "
             icon.width=$SPACE_ICON_W
             icon.padding_left=0
             icon.padding_right=0
             icon.background.color=$TRANSPARENT
             icon.background.height=$SPACE_ICON_H
             icon.background.image.scale=$SPACE_ICON_SCALE
             icon.background.image.corner_radius=3
             icon.background.drawing=on
             label.drawing=off
             padding_left=0 padding_right=4
             background.drawing=off
             script="$PLUGIN_DIR/space.sh"
           --subscribe space.$name.app.$n mouse.clicked)
    members+=(space.$name.app.$n)
  done

  # 药丸画在 bracket 上而不是数字项上, 这样它会把数字和图标一起框住。
  # 成员被隐藏时 bracket 会跟着收缩 —— 实测过, 不是假设。
  args+=(--add bracket space.$name.br "${members[@]}"
         --set space.$name.br
           background.drawing=on
           background.color=$TRANSPARENT
           background.border_color=$TRANSPARENT
           background.border_width=1
           background.corner_radius=8
           background.height=24
           background.padding_left=0
           background.padding_right=0)
done
sketchybar "${args[@]}" >/dev/null 2>&1

# 单个隐藏项负责刷新全部工作区。
# 不让每个 space.N 各自订阅事件, 否则一次事件要跑 COUNT 次 aerospace 查询;
# 这样每次事件只查一次(两条 aerospace 命令), 然后用一条 sketchybar --set 批量更新。
#
# 订阅的四个事件:
#   aerospace_workspace_change  切工作区 —— 来自 aerospace.toml 的 exec-on-workspace-change
#   front_app_switched          切应用 —— sketchybar 自己的, 用来跟上新开/关闭的窗口
#   space_change                macOS 原生 space 变化(全屏应用等)
#   display_change              插拔显示器, 工作区的显示器归属会变
sketchybar --add item spaces_observer left \
  --set spaces_observer \
    drawing=off \
    updates=on \
    script="$PLUGIN_DIR/spaces_refresh.sh" \
  --subscribe spaces_observer aerospace_workspace_change \
                              front_app_switched space_change display_change

# 首次加载时画一次, 否则要等到第一个事件才有内容
"$PLUGIN_DIR/spaces_refresh.sh" >/dev/null 2>&1 &

# 布局 / 绑定模式指示器。
#
# 由这里 source 而不是在 sketchybarrc 里加一行, 是因为 sketchetc 升级时
# `git pull --ff-only` 会把 sketchybarrc 的本地改动 stash 掉 —— 那一行会消失,
# 而且不会有任何提示。这几个文件都归 apply.sh 管, 升级后重跑一次就全回来了。
[ -f "$ITEM_DIR/aerospace_status.sh" ] && source "$ITEM_DIR/aerospace_status.sh"
