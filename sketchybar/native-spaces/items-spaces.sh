#!/bin/bash
# macOS 原生 Spaces 驱动的工作区部件（带应用图标）。
#
# 沿革:
#   上游原版: associated_space=$sid + 硬编码 4 个桌面 + 只画数字, 没有图标。
#   2026-08-06 rift 版 → 2026-08-09 AeroSpace 版(有图标, 查 aerospace list-windows)。
#   2026-09-23 拆掉全部 WM 回原生 —— 保留 AeroSpace 版的图标池和药丸,
#   数据源换成 CGWindowList(bin/space_apps.swift)。那一版的毛病是
#   CGWindowList 只看得见当前桌面, 图标要切过去一次才出现。
#   2026-09-25 数据源再换, 就是这一份 —— 用 sketchybar 内置的
#   space_windows_change 事件, 它内部走 SkyLight 能枚举所有桌面,
#   不用切过去。详见 plugins/spaces_refresh.sh 顶部。
#
# 和 AeroSpace 版的三处结构差异:
#   1. 桌面是实体, 数量问系统(见下面的 space_count_desktops), 不像 AeroSpace 的
#      persistent-workspaces 那样可以是个定值。写死过一版 10 个, 而调度中心里
#      被删到 9 个, 第十颗药丸就成了点了没反应的死按钮 —— 所以改成自动读。
#   2. 高亮回到两态(当前/非当前)。AeroSpace 版是三态, 第三态「别的屏上可见」
#      靠的是 workspace-is-visible, 原生没有等价物。
#   3. 高亮由 space.sh 画(sketchybar 的 space 组件会给它 $SELECTED),
#      spaces_refresh.sh 只管图标 —— 两者职责不重叠。
#
# 图标是「每个应用一项, 画 image=app.<bundle id>」而不是「label 里拼
# sketchybar-app-font 字形」。那个字体只有 242 个字形, 而 icon_map 认识一千多个
# 应用名; 对不上的时候字体里连拉丁字母都没有, 拼出来是一段看不见的文本 ——
# 装着 Outlook / QQ / Skim 的桌面看上去就是空的。
# 数字项和它的图标项由一个 bracket 框在一起, 高亮画在 bracket 上, 看起来是一颗药丸。
widget_on spaces || return 0

source "$CONFIG_DIR/plugins/spaces_lib.sh"

mkdir -p "$CONFIG_DIR/.cache" 2>/dev/null
# spaces_refresh.sh 拿这些文件当「已经画成这样了」的凭据。reload 会把所有项重建,
# 所以它们对刚刚消失的那批项什么都保证不了 —— 在这儿全丢掉。
#
# ⚠ 是 spaces_sig.<N> 一堆, 不是原来那个单文件 —— 现在一次事件只动一个桌面,
#   签名跟着按桌面分开了。glob 要写在引号外面, 不然不展开。
rm -f "$CONFIG_DIR"/.cache/spaces_sig.*

# ── 桌面数: 尽力刷新一次, 失败就沿用缓存 ──
#
# 权威来源是 apply.sh —— 它在用户的完整 shell 里算好写进
# .cache/spaces_desktops.sh, spaces_lib.sh 在本文件开头 source 时已经读到了。
#
# ⚠ 这里的重算是「锦上添花」, 绝不能让它把已有的值搞坏。实测踩过:
#   sketchybar 由 launchd 拉起, 环境和登录 shell 不同, space_count_desktops
#   在那个环境下返回了空 —— 当时缓存还不存在, 于是退回兜底的 4, 药丸只剩 4 颗。
#   现在缓存由 apply.sh 保证存在, 这里算不出来就什么都不做。
_n=$(space_count_desktops 2>/dev/null)
if [ -n "$_n" ] && [ "$_n" -gt 0 ] 2>/dev/null; then
  SPACE_DESKTOPS=($(seq 1 "$_n"))
  # ⚠ 这个缓存文件里同时放着 SPACE_DISPLAY(由 apply.sh 算的主屏序号)。
  #   只写 SPACE_DESKTOPS 会把它冲掉, 药丸就又画回副屏上去了 —— 两行一起写。
  {
    printf 'SPACE_DESKTOPS=(%s)\n' "$(seq 1 "$_n" | tr '\n' ' ')"
    [ -n "${SPACE_DISPLAY:-}" ] && printf 'SPACE_DISPLAY=%s\n' "$SPACE_DISPLAY"
  } > "$CONFIG_DIR/.cache/spaces_desktops.sh" 2>/dev/null
  # 桌面变少时, 多出来那几个的图标快照就是垃圾了 —— 留着不会被读, 但也没必要。
  for _stale in "$CONFIG_DIR"/.cache/space_apps/*; do
    [ -e "$_stale" ] || continue
    [ "$(basename "$_stale")" -gt "$_n" ] 2>/dev/null && rm -f "$_stale"
  done
fi
unset _n _stale

# 颜色小缓存, 给 space.sh 和 spaces_refresh.sh 用。
#
# 为什么不让它们直接 source colors.sh: 实测那个要 ~50ms —— 它得先查缓存新鲜度、
# 再 source user_config.sh, 而那两个脚本只需要下面这几个值。建项时这些值本来就
# 在手上(sketchybarrc 已经 source 过 colors.sh), 顺手写成一个平文件, 那边 source
# 只要 ~1ms。换主题会触发 reload, 本文件重跑, 缓存跟着重建, 不会对不上。
{
  printf 'PINK=%s\n'          "$PINK"
  printf 'CYAN=%s\n'          "$CYAN"
  printf 'TRANSPARENT=%s\n'   "$TRANSPARENT"
  printf 'ITEM_BG_COLOR=%s\n' "$ITEM_BG_COLOR"
  printf 'ANIM_FAST=(%s)\n'   "${ANIM_FAST[*]}"
} > "$CONFIG_DIR/.cache/spaces_colors.sh" 2>/dev/null

# ── 只画在主显示器上 ──
#
# 系统是「每个显示器独立 Spaces」(spans-displays 未设置, macOS 默认)。这种模式下
# space 索引跨显示器全局编号: 主屏那几个桌面占 1..N, 副屏的桌面从 N+1 起。
# 这排药丸只对主屏有意义 —— 画在副屏上就是「显示着主屏的桌面和主屏的应用图标」,
# 既不会高亮也不对应那块屏的内容。
#
# ⚠ 第一版写的是 display=main, 药丸整排消失了。sketchybar v2.24.0 的 display
#   合法取值是 <数字>|all|active, "main" 不在其中, 无效值的结果是哪块屏都不画。
#   现在用数字: apply.sh 跑 `main_display` 算出主屏在排列里的序号,
#   写进 .cache/spaces_desktops.sh, spaces_lib.sh 读成 SPACE_DISPLAY。
#
# ⚠ 算不出来就一个字都不写 —— 宁可副屏上多一排没用的, 也不要再来一次整排消失。
#   这是上一次的教训: 不确定的值不要往 display 里塞。
if [ -n "${SPACE_DISPLAY:-}" ] && [ "${SPACE_DISPLAY}" -gt 0 ] 2>/dev/null; then
  _disp=(display="$SPACE_DISPLAY")
else
  _disp=()
fi

# 图标归属的污染是另一回事: space_windows_change 对**所有**显示器的 space 都会发,
# 副屏那几个的编号落在 SPACE_DESKTOPS 之外, 由 spaces_refresh.sh 挡掉。
# (原来是在 bin/space_apps.swift 里按 CGDisplayBounds 过滤的, 那个文件已经不管窗口了。)
args=()
for sid in "${SPACE_DESKTOPS[@]}"; do
  # --add space(不是 --add item): 这是 sketchybar 的原生 space 组件,
  # 配 associated_space 之后由它自己判断哪个桌面是当前的, 并把结果
  # 以 $SELECTED 传给 script。不需要我们去查系统状态。
  args+=(--add space space.$sid left
         --set space.$sid
           associated_space=$sid
           ${_disp[@]+"${_disp[@]}"}
           icon="$(space_num "$sid")"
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
         --subscribe space.$sid mouse.clicked)

  # 图标项是一个池: 建好就不再销毁, 用不到的隐藏。一次 --remove 在 sketchybar
  # 里要 ~117ms (正则没匹配上也一样), 而 --set 隐藏是一条消息里的几微秒。
  #
  # ⚠ 这些是 --add item 而不是 --add space, 而且绝不能设 associated_space ——
  #   普通 item 的 associated_space 语义是「只在那个桌面上绘制」, 设了的话
  #   图标就只有切到对应桌面时才看得见, 正好和需求相反。
  members=(space.$sid)
  for n in $(seq 1 "$SPACE_MAX_ICONS"); do
    args+=(--add item space.$sid.app.$n left
           --set space.$sid.app.$n
             ${_disp[@]+"${_disp[@]}"}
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
           --subscribe space.$sid.app.$n mouse.clicked)
    members+=(space.$sid.app.$n)
  done

  # 药丸画在 bracket 上而不是数字项上, 这样它会把数字和图标一起框住。
  # 成员被隐藏时 bracket 会跟着收缩。
  args+=(--add bracket space.$sid.br "${members[@]}"
         --set space.$sid.br
           ${_disp[@]+"${_disp[@]}"}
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

# 单个隐藏项负责刷新图标。不让每个 space.N 各自订阅 —— space_windows_change
# 会对每个桌面各发一次, N 个订阅者就是 N×N 次脚本调用。
#
# 订阅的两个事件:
#   space_windows_change  某个桌面上的窗口增删。$INFO 里带着桌面号和应用名,
#                         sketchybar 内部用 SkyLight 枚举, 不需要那个桌面可见 ——
#                         这就是图标不用「切过去」才出现的原因。
#   display_change        插拔显示器 —— 不带 $INFO, 按缓存整体重画一次。
#
# ⚠ 不订阅 space_change: 切桌面不改变任何桌面的窗口构成。而且 macOS 发出
#   space 变化时 sketchybar 自己会重跑 update_all_spaces() 并重发一轮
#   space_windows_change, 我们从那里就拿到了 —— 再订阅一次是纯重复。
#
# ⚠ 也不再订阅 front_app_switched: 切应用同样不改变窗口构成, 那个事件高频,
#   九成九会在签名比对那步空转掉, 白起一个 bash。
sketchybar --add item spaces_observer left \
  --set spaces_observer \
    drawing=off \
    updates=on \
    script="$PLUGIN_DIR/spaces_refresh.sh" \
  --subscribe spaces_observer space_windows_change display_change

# 首次加载按缓存画一次, 否则要等到第一个事件才有内容。
#
# ⚠ 缓存(.cache/space_apps/<N>)是跨 reload 保留的, 所以 reload 之后图标立刻就在。
#   但全新一台机器/清过缓存之后, 这里画出来的是一排 "—" —— 要等 sketchybar
#   发第一轮 space_windows_change。开关任意一个窗口、或者切一次桌面就会填满。
"$PLUGIN_DIR/spaces_refresh.sh" >/dev/null 2>&1 &
