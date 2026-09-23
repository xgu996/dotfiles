#!/bin/bash
# 工作区部件的共用常量与工具函数（macOS 原生 Spaces 版）。
# 由 items/spaces.sh(建池)、plugins/space.sh(点击+高亮)、
# plugins/spaces_refresh.sh(填图标) 共用。

# ── 桌面列表 ──
#
# 必须跟两处保持一致:
#   1. 调度中心里主显示器实际建了几个桌面
#   2. 系统设置 > 键盘 > 键盘快捷键 > 调度中心 >「切换到桌面 N」的勾选
#      (对应 com.apple.symbolichotkeys 的 118..127)
#
# 原生 Spaces 和 AeroSpace 的 persistent-workspaces 不一样: 桌面是实体，
# 少建一个这里就多一个点了没反应的空格子。改数量要两边一起改。
SPACE_DESKTOPS=(1 2 3 4 5 6 7 8 9 10)

SPACE_MAX_ICONS=4       # 一个桌面最多画几个图标, 超出的在数字旁写 +N
SPACE_ICON_H=17         # 画出来的高度; 药丸的背景是 24pt
SPACE_ICON_W=19         # 图标项的宽度
SPACE_ICON_SCALE=0.53   # macOS 给的是 32pt · 17/32

# 桌面编号写成大写数字: 壹 贰 叁 肆 伍 陆 柒 捌 玖 拾。
#
# 沿用 AeroSpace 版的做法。试过罗马数字, 换掉了: JetBrainsMono Nerd Font
# 没有 Unicode 的 Ⅰ Ⅱ Ⅲ (U+2160 那一段), 只能用 ASCII 拼, 于是 VIII 有四个
# 字符宽而 I 只有一个, 十个药丸宽度参差不齐。大写数字每个都是一个全角字,
# 宽度反而齐。字体本身没有 CJK, 靠 macOS 回退到苹方渲染。
space_num() { # <1..10> -> 大写数字
  case "$1" in
    1) printf '壹' ;;  2) printf '贰' ;;  3) printf '叁' ;;
    4) printf '肆' ;;  5) printf '伍' ;;  6) printf '陆' ;;
    7) printf '柒' ;;  8) printf '捌' ;;  9) printf '玖' ;;
   10) printf '拾' ;;
    *) printf '%s' "$1" ;;
  esac
}

# 「切换到桌面 N」系统热键的 key code。
#
# ⚠ 不是 17+N —— macOS 数字键的 key code 不连续(22 是 6 不是 5)。上游 space.sh
# 就是用 KEY=$((17 + N)) 的算法, 所以它只敢写死 4 个桌面, 第 5 个往后全点错。
# 下面这张表照 com.apple.symbolichotkeys 118..127 的 parameters 实测值抄的,
# 改之前先 plutil -p ~/Library/Preferences/com.apple.symbolichotkeys.plist 看一眼。
# 第 10 个是 ctrl-T(key code 17), 沿用 AeroSpace 时期 ctrl-t = workspace T 的习惯。
space_keycode() { # <1..10> -> key code
  case "$1" in
     1) printf 18 ;;  2) printf 19 ;;  3) printf 20 ;;  4) printf 21 ;;
     5) printf 23 ;;  6) printf 22 ;;  7) printf 26 ;;  8) printf 28 ;;
     9) printf 25 ;; 10) printf 17 ;;
     *) return 1 ;;
  esac
}
