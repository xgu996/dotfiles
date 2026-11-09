#!/bin/bash
# 点布局指示器 = 在平铺和手风琴之间切换。
#
# `layout tiles accordion` 是 AeroSpace 的「在这两个之间轮换」写法 ——
# 给多个布局名时它会切到列表里的下一个, 而不是固定切到第一个。
# 跟键位上的 alt-e(`layout tiles horizontal vertical`, 切分方向)
# 是两个不同的维度: 那个改横竖, 这个改平铺/手风琴。
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/plugins/spaces_lib.sh"

[ "$SENDER" = "mouse.clicked" ] || exit 0

AS="$(aerospace_bin)"
[ -n "$AS" ] && [ -x "$AS" ] || exit 0

"$AS" layout tiles accordion >/dev/null 2>&1

# 布局变了但 AeroSpace 不会为此发任何事件, 自己触发一次重画。
#
# ⚠ 这里发事件而不是直接调 aerospace_status.sh, 是因为 2026-08-09 踩过一次:
#   原来写的是 "$PLUGIN_DIR/aerospace_status.sh"。PLUGIN_DIR 是 sketchybarrc
#   里 export 的, 只在 source 阶段(建项时)有效; sketchybar 后来真正调用
#   点击脚本时用的是它自己的环境, 里面没有 PLUGIN_DIR —— 那一行展开成
#   "/aerospace_status.sh", 静默失败。
#   表现是: 点击真的改了布局, 但挂件不重画, 看起来就是"点了没反应"。
#
#   运行时能拿到的只有 CONFIG_DIR(sketchybar 注入)。本目录其他插件都只用
#   CONFIG_DIR, 是既有约定。发事件比拼路径更稳, 而且 observer 那边本来就订阅了。
sketchybar --trigger aerospace_layout_change
exit 0
