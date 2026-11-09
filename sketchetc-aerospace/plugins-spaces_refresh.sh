#!/bin/bash
# 查询 AeroSpace 状态, 批量重绘所有工作区项。
# 由 items/spaces.sh 里的隐藏 spaces_observer 项调用。
#
# ═══ 性能说明 (2026-08-09 实测后重写) ═══
# 这个脚本在每次切工作区/切应用时都要跑一遍, 直接决定点击药丸切屏的跟手程度。
# 优化前 ~220ms, 拆开量是:
#     source colors.sh          ~50ms
#     aerospace list-workspaces ~62ms
#     aerospace list-windows    ~57ms
#     python3 启动              ~65ms
# 四处各自处理:
#   1. colors.sh 只为拿 4 个颜色值, 但它要查缓存新鲜度、再 source user_config.sh。
#      改成读 items/spaces.sh 建项时生成的 5 行小文件, 换主题会跟着重建。
#   2+3. 两个查询互不依赖, 改成并行, 两次 ~60ms 变一次 ~65ms。
#   4. python3 光启动就 65ms, awk 只要 35ms。这里的解析逻辑 awk 完全够用。
#      (试过纯 bash 零 fork, 但 macOS 自带 bash 是 3.2, 没有关联数组;
#       用 eval 模拟会把应用 bundle id 拼进 eval, 不值得为 35ms 冒这个险。)

source "$CONFIG_DIR/plugins/spaces_lib.sh"
# 颜色小缓存, 建项时生成。取不到就退回完整的 colors.sh(慢但一定对)。
source "$CONFIG_DIR/.cache/spaces_colors.sh" 2>/dev/null \
  || source "$CONFIG_DIR/colors.sh"

AS="$(aerospace_bin)"
[ -n "$AS" ] && [ -x "$AS" ] || exit 0

CACHE="$CONFIG_DIR/.cache"
mkdir -p "$CACHE" 2>/dev/null
WF="$CACHE/.ws.$$"
NF="$CACHE/.win.$$"
trap 'rm -f "$WF" "$NF"' EXIT

# ── 两个查询并行 ──
#
# 查询 1: 工作区状态。focused 和 visible 是两回事, 这正是多显示器要显示的东西:
#   focused = true   当前键盘焦点所在的那一个, 全局只有一个
#   visible = true   正显示在某块屏上的, 每块屏各有一个
# 接两块屏时会有一个 focused+visible 和一个只 visible ——
# 后者就是"另一块屏上正开着的工作区"。
#
# 查询 2: 窗口归属。图标不走 icon_map_fn.sh(应用名->字体字形): 那个字体只有
# 242 个字形, 认不出来的应用会画成一段看不见的文本, 装着 Outlook/QQ/Skim 的
# 工作区看上去就是空的。AeroSpace 直接能给 bundle id, sketchybar 认
# `image=app.<bundle id>`, 拿的是 macOS 真实应用图标, 覆盖率 100%。
"$AS" list-workspaces --all \
  --format '%{workspace}%{tab}%{workspace-is-focused}%{tab}%{workspace-is-visible}' \
  >"$WF" 2>/dev/null &
"$AS" list-windows --all \
  --format '%{workspace}%{tab}%{app-bundle-id}' \
  >"$NF" 2>/dev/null &
wait

[ -s "$WF" ] || exit 0

# 每行输出: <工作区> <TAB> <focused> <TAB> <visible> <TAB> <bundle ids 以 | 分隔>
# awk 直接读两个文件, FNR==NR 区分第一个文件, 不用先拼接。
PARSED=$(awk -F'\t' '
  FNR==NR { ord[++n]=$1; foc[$1]=$2; vis[$1]=$3; next }
  $2 != "" && !seen[$1 FS $2]++ {
    bid[$1] = bid[$1] (bid[$1] == "" ? "" : "|") $2
  }
  END {
    for (i = 1; i <= n; i++) {
      w = ord[i]
      print w "\t" foc[w] "\t" vis[w] "\t" bid[w]
    }
  }
' "$WF" "$NF" 2>/dev/null)
[ -n "$PARSED" ] || exit 0

# 这个脚本也订阅了 front_app_switched, 而切应用九成九不改变任何工作区的内容。
# PARSED 就是要画的全部东西, 所以它没变就什么都不用发 —— 省掉后面几十个项的
# 那条消息 (~28ms) 和搭参数的功夫。sketchybarrc 在加载时清掉这个文件, 因为
# reload 会把所有项重建, 缓存不能替刚消失的项打包票。
SIG="$CACHE/spaces_sig"
read -r -d '' PREV < "$SIG" 2>/dev/null
[ "$PARSED" = "$PREV" ] && exit 0

args=()
# 用进程替换而非管道: 管道会让 while 跑在子 shell 里, args 拿不出来
while IFS=$'\t' read -r name focused visible bidlist; do
  [ -n "$name" ] || continue

  n=0
  if [ -n "$bidlist" ]; then
    OLD_IFS="$IFS"; IFS='|'
    for bid in $bidlist; do
      [ -n "$bid" ] || continue
      n=$((n + 1))
      [ "$n" -le "$SPACE_MAX_ICONS" ] || continue
      args+=(--set "space.$name.app.$n" drawing=on icon.background.image="app.$bid")
    done
    IFS="$OLD_IFS"
  fi

  # 多出来的池位隐藏 —— 不是删掉。一次 --remove 在 sketchybar 里要 ~117ms
  # (正则没匹配上也一样), 而 --set 隐藏是一条消息里的几微秒。bracket 会跟着收缩。
  for h in $(seq $((n + 1)) "$SPACE_MAX_ICONS"); do
    args+=(--set "space.$name.app.$h" drawing=off)
  done

  # 空工作区留一个占位, 否则药丸会塌成只剩数字, 宽度跳动;
  # 装不下的那几个用 +N 说出来, 而不是安静地丢掉。
  if [ "$n" -eq 0 ]; then
    tail="—"
  elif [ "$n" -gt "$SPACE_MAX_ICONS" ]; then
    tail="+$((n - SPACE_MAX_ICONS))"
  else
    tail=""
  fi
  if [ -n "$tail" ]; then
    args+=(--set "space.$name" label="$tail" label.padding_right=4)
  else
    args+=(--set "space.$name" label="")
  fi

  # ── 三态高亮 ──
  #   focused           键盘焦点所在        粉色描边 + 填充 + 数字高亮
  #   visible 非 focused 另一块屏上开着的   青色描边, 不填充, 数字不高亮
  #   其余               收起的             全透明
  if [ "$focused" = "true" ]; then
    args+=(--set "space.$name" icon.highlight=on label.highlight=on
           --set "space.$name.br" background.border_color=$PINK background.color=$ITEM_BG_COLOR)
  elif [ "$visible" = "true" ]; then
    args+=(--set "space.$name" icon.highlight=off label.highlight=off
           --set "space.$name.br" background.border_color=$CYAN background.color=$TRANSPARENT)
  else
    args+=(--set "space.$name" icon.highlight=off label.highlight=off
           --set "space.$name.br" background.border_color=$TRANSPARENT background.color=$TRANSPARENT)
  fi
done < <(printf '%s\n' "$PARSED")

if [ ${#args[@]} -gt 0 ]; then
  sketchybar "${ANIM_FAST[@]}" "${args[@]}" >/dev/null 2>&1
  printf '%s' "$PARSED" > "$SIG" 2>/dev/null
fi
exit 0
