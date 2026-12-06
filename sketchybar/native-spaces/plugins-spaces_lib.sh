#!/bin/bash
# 工作区部件的共用常量与工具函数（macOS 原生 Spaces 版）。
# 由 items/spaces.sh(建项池)、plugins/space.sh(点击+高亮)、
# plugins/spaces_refresh.sh(填图标) 共用。

# ── 桌面列表 ──
#
# 不写死，从系统读。
#
# 第一版写死成 (1..10)，而用户在调度中心删掉了第 10 个桌面 —— 第十颗药丸就成了
# 死的：点它发 ctrl-T，而那个桌面已经不存在。写死的数字和调度中心里的实际桌面
# 之间没有任何强制对齐，迟早会漂。
#
# 这个值由 items/spaces.sh 在建项时算一次并写进缓存，这里只读缓存 ——
# 因为 spaces_refresh.sh 每次切桌面/切应用都会 source 本文件，而算它要起一个
# python3（~65ms，见 spaces_refresh.sh 顶部的性能说明），不能放在热路径上。
#
# ⚠ 于是有个结果：在调度中心增删桌面之后，要 `sketchybar --reload` 才会跟上。
#
# 这个缓存文件里有两个值:
#   SPACE_DESKTOPS  主显示器的桌面列表
#   SPACE_DISPLAY   主显示器在排列里的序号，给 items/spaces.sh 的 display=<N>。
#                   算不出来时这一行不写 —— items/spaces.sh 会因此完全不加
#                   display，药丸退化成「两块屏都画」。这是故意的降级方向:
#                   宁可副屏多一排没用的，也不要因为一个无效值整排消失。
if [ -r "$CONFIG_DIR/.cache/spaces_desktops.sh" ]; then
  source "$CONFIG_DIR/.cache/spaces_desktops.sh"
else
  # 缓存还没建起来时的兜底。取 4 是因为上游原版就是 4 个，
  # 宁可少画几颗也不要画出点了没反应的。
  SPACE_DESKTOPS=(1 2 3 4)
fi

SPACE_MAX_ICONS=4       # 一个桌面最多画几个图标, 超出的在数字旁写 +N
SPACE_ICON_H=17         # 画出来的高度; 药丸的背景是 24pt
SPACE_ICON_W=19         # 图标项的宽度
SPACE_ICON_SCALE=0.53   # macOS 给的是 32pt · 17/32

# 数主显示器上有几个普通桌面。只由 items/spaces.sh 在建项时调用 —— 别放进热路径。
#
# 只数 type == 0 的：全屏应用、Dashboard 在同一个数组里但 type 不同，
# 算进去的话开一个全屏窗口药丸就会多一颗。
space_count_desktops() {
  python3 - <<'PY' 2>/dev/null
import plistlib, subprocess, os
raw = subprocess.run(
    ["plutil", "-convert", "xml1", "-o", "-",
     os.path.expanduser("~/Library/Preferences/com.apple.spaces.plist")],
    capture_output=True).stdout
try:
    mons = plistlib.loads(raw)["SpacesDisplayConfiguration"]["Management Data"]["Monitors"]
except Exception:
    raise SystemExit
def ndesk(m):
    return len([x for x in m.get("Spaces", []) if x.get("type") == 0])
# 主显示器在这份 plist 里的 Display Identifier 就是字符串 "Main"。
# 找不到就退而求其次取桌面最多的那块，总比什么都不画强。
main = next((m for m in mons if m.get("Display Identifier") == "Main"), None)
if main is None and mons:
    main = max(mons, key=ndesk)
if main is None:
    raise SystemExit
n = ndesk(main)
# macOS 默认只给前 10 个桌面「切换到桌面 N」热键（symbolichotkeys 118..127），
# 再多的桌面点了也切不过去，所以封顶 10 —— 画出来会是个骗人的按钮。
if n > 0:
    print(min(n, 10))
PY
}

# 桌面编号写成大写数字: 壹 贰 叁 肆 伍 陆 柒 捌 玖 拾。
#
# 沿用 AeroSpace 版的做法。试过罗马数字, 换掉了: JetBrainsMono Nerd Font
# 没有 Unicode 的 Ⅰ Ⅱ Ⅲ (U+2160 那一段), 只能用 ASCII 拼, 于是 VIII 有四个
# 字符宽而 I 只有一个, 药丸宽度参差不齐。大写数字每个都是一个全角字,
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
