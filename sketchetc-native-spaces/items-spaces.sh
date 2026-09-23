#!/bin/bash
# 原生 macOS Spaces 版。上游只做 4 个桌面，这里扩到 10，和系统热键 118..127 对齐。
widget_on spaces || return 0
for sid in 1 2 3 4 5 6 7 8 9 10; do
  ICON=$sid
  # 桌面 10 的系统热键是 ctrl-T（symbolichotkeys 127，key code 17），
  # 沿用 AeroSpace 时期 ctrl-t = workspace T 的习惯
  [ "$sid" = "10" ] && ICON=T
  sketchybar --add space space.$sid left \
    --set space.$sid associated_space=$sid \
      icon=$ICON \
      icon.color=$WHITE \
      icon.highlight_color=$PINK \
      icon.padding_left=9 \
      icon.padding_right=9 \
      label.drawing=off \
      script="$PLUGIN_DIR/space.sh" \
    --subscribe space.$sid mouse.clicked
done
