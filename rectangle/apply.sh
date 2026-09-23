#!/usr/bin/env bash
# Rectangle：只做窗口尺寸，不做平铺。
#
# 为什么需要它: 切回 macOS 原生 Spaces 之后没有 WM 让位了。菜单栏是自动隐藏
# 的(_HIHideMenuBar=1)，visibleFrame 顶到 y=0，窗口最大化会钻到 SketchyBar
# 底下。screenEdgeGapTop 就是原来 aerospace.toml 里 outer.top = 35 的替代。
#
#   ~/dotfiles/rectangle/apply.sh
#
# ⚠ Rectangle 默认快捷键是 ⌃⌥+方向键，占 Option —— 而 Option 是留给 tmux 的。
#   装完必须去 Rectangle 偏好设置里把快捷键逐个清掉(点中再按 delete)，
#   只保留「拖到屏幕边缘吸附」。这一步没法用 defaults 脚本化。
set -euo pipefail
defaults write com.knollsoft.Rectangle screenEdgeGapTop -int 35
defaults write com.knollsoft.Rectangle subsequentExecutionMode -int 0
echo "已设 screenEdgeGapTop = 35"
osascript -e 'quit app "Rectangle"' 2>/dev/null || true
sleep 1
open -a Rectangle
echo "Rectangle 已重启（defaults 改动要重启才读取）"
