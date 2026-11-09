#!/bin/bash
# 工作区部件的共用常量与工具函数。
# 由 items/spaces.sh(建池) 和 plugins/spaces_refresh.sh(填内容) 共用 ——
# 两边各写一份迟早对不上, 所以放这儿。

# ── 工作区列表 ──
#
# 必须跟三处保持一致, 改一处就要改三处:
#   1. ~/.config/aerospace/aerospace.toml 的 persistent-workspaces
#   2. 同文件里 ctrl-1..9 / ctrl-t 的 workspace 绑定
#   3. 这里
#
# 为什么能写死: AeroSpace 的工作区默认是动态的(空工作区不存在, list-workspaces
# 查不到), 药丸会随着开关窗口增减、编号跳动。config-version = 2 引入的
# persistent-workspaces 让这 10 个即使为空也常驻, 所以这里可以是一个定值。
# rift 时代靠查 default_workspace_count, paneru 时代根本做不到固定格数。
SPACE_WORKSPACES=(1 2 3 4 5 6 7 8 9 T)

SPACE_MAX_ICONS=4       # 一个工作区最多画几个图标, 超出的在数字旁写 +N
SPACE_ICON_H=17         # 画出来的高度; 药丸的背景是 24pt
SPACE_ICON_W=19         # 图标项的宽度
SPACE_ICON_SCALE=0.53   # macOS 给的是 32pt · 17/32

# 工作区编号写成大写数字: 壹 贰 叁 肆 伍 陆 柒 捌 玖 拾。
#
# 试过罗马数字, 换掉了: JetBrainsMono Nerd Font 没有 Unicode 的 Ⅰ Ⅱ Ⅲ
# (U+2160 那一段, 查过 cmap), 只能用 ASCII 拼, 于是 VIII 有四个字符宽而 I 只有
# 一个, 十个工作区的药丸宽度参差不齐。大写数字每个都是一个全角字, 宽度反而齐,
# 而且总宽比罗马数字省。字体本身没有 CJK, 靠 macOS 回退到苹方渲染。
#
# AeroSpace 的第 10 个工作区名字是 "T" 不是 "10"(沿用你 skhd 时代 alt-t 那个键),
# 所以这里除了数字还要认字母。
space_num() { # <1..9|T> -> 大写数字
  case "$1" in
    1) printf '壹' ;;  2) printf '贰' ;;  3) printf '叁' ;;
    4) printf '肆' ;;  5) printf '伍' ;;  6) printf '陆' ;;
    7) printf '柒' ;;  8) printf '捌' ;;  9) printf '玖' ;;
    T) printf '拾' ;;
    *) printf '%s' "$1" ;;
  esac
}

# aerospace 可执行文件。
# sketchybar 由 launchd 拉起, PATH 里不一定有 /opt/homebrew/bin, 所以兜底成绝对路径。
aerospace_bin() {
  command -v aerospace 2>/dev/null || {
    [ -x /opt/homebrew/bin/aerospace ] && echo /opt/homebrew/bin/aerospace
  }
}
