#!/bin/bash
# AeroSpace 状态挂件 —— 两个小项, 都放在工作区药丸右边。
#
#   aerospace_layout  当前焦点窗口所在容器的布局(横铺/竖铺/横叠/竖叠/浮动)
#                     alt-e / alt-r 会改它, 而在此之前没有任何视觉反馈,
#                     改完只能靠窗口重排猜。点它可以在平铺/手风琴之间切。
#
#   aerospace_mode    绑定模式。只在非 main 模式下显示(红色)。
#                     service 模式是个模态状态 —— 按 alt-shift-; 进去之后
#                     所有主键位都失效, 不知道自己在里面会以为 WM 挂了。
#                     按 esc 退出。
#
# 这两项都由一个隐藏 observer 驱动, 跟工作区药丸是同样的路子:
# 事件来了只跑一次脚本, 而不是每个项各订阅一次。
widget_on spaces || return 0

source "$CONFIG_DIR/plugins/spaces_lib.sh"

AS="$(aerospace_bin)"
[ -n "$AS" ] && [ -x "$AS" ] || return 0

# aerospace.toml 里切模式的键位 (alt-shift-; 和 service 模式下所有回 main 的键)
# 触发这个, MODE=service / MODE=main 是字面量传的。--add event 幂等。
sketchybar --add event aerospace_mode_change 2>/dev/null
# alt-e / alt-r / alt-space 触发这个 —— AeroSpace 本身没有「布局变化」事件。
sketchybar --add event aerospace_layout_change 2>/dev/null

sketchybar \
  --add item aerospace_layout left \
  --set aerospace_layout \
    icon.font="JetBrainsMono Nerd Font:Bold:13.0" \
    icon.color=$CYAN \
    icon.padding_left=8 \
    icon.padding_right=4 \
    label.color=$WHITE \
    label.padding_right=8 \
    background.color=$TRANSPARENT \
    background.border_color=$TRANSPARENT \
    padding_left=4 padding_right=0 \
    script="$PLUGIN_DIR/aerospace_layout_click.sh" \
  --subscribe aerospace_layout mouse.clicked \
  \
  --add item aerospace_mode left \
  --set aerospace_mode \
    drawing=off \
    icon=$'\357\201\261' \
    icon.font="JetBrainsMono Nerd Font:Bold:13.0" \
    icon.padding_left=8 \
    icon.padding_right=4 \
    label.padding_right=8 \
    background.color=$TRANSPARENT \
    background.border_width=1 \
    padding_left=0 padding_right=4 \
  >/dev/null 2>&1

# 隐藏 observer: 一个事件跑一次脚本, 更新上面两项。
#
#   aerospace_workspace_change  切工作区 -> 布局可能不同
#   aerospace_layout_change     alt-e / alt-r / alt-space 改了布局
#   aerospace_mode_change       进出 service 模式
#   front_app_switched          切窗口 -> 焦点窗口所在容器变了
sketchybar --add item aerospace_status_observer left \
  --set aerospace_status_observer \
    drawing=off \
    updates=on \
    script="$PLUGIN_DIR/aerospace_status.sh" \
  --subscribe aerospace_status_observer aerospace_workspace_change \
                                        aerospace_layout_change \
                                        aerospace_mode_change front_app_switched

# 首次加载画一次
"$PLUGIN_DIR/aerospace_status.sh" >/dev/null 2>&1 &
