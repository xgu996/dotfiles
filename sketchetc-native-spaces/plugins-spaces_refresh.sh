#!/bin/bash
# 把「某个桌面上有哪些应用」画成药丸里的图标。
#
# ═══ 数据来自 sketchybar 自己, 不再自己查窗口 ═══
#
# 2026-09-25 换掉了整个数据源。原来是 bin/space_apps.swift 调
# CGWindowListCopyWindowInfo(.optionOnScreenOnly) —— 那个只看得见当前桌面,
# 于是别的桌面只能吃「上次访问时的快照」, 没切过去过的就是空的。
#
# sketchybar 内置的 space_windows_change 事件正好给的就是这份数据:
#   $INFO = {
#           "space": 3,
#           "apps": {
#                   "Alacritty": 2,
#                   "Safari": 1
#           }
#   }
# 它在 src/app_windows.c 里用 SLSCopyWindowsWithOptionsAndTags(SkyLight 私有 API)
# 枚举**所有**显示器的**所有** space, 不需要那个桌面当前可见。
# 也就是说私有 API 的脏活由上游做了, 大版本升级挂掉是上游去修, 不是我们。
#
# $INFO 里的 "space" 是 mission_control_index()(src/misc/helpers.h) 的返回值,
# 而 sketchybar 的 associated_space 用的是同一个函数 —— 编号天然对得上,
# 不需要任何映射。⚠ 代价: 那个函数不过滤全屏 space, 开一个全屏窗口会让后面的
# 桌面编号整体错位。但这是本来就有的老问题(associated_space 一直如此), 不是这次引入的。
#
# 由两处触发:
#   1. spaces_observer 订阅的 space_windows_change —— 带 $INFO, 只重画那一个桌面
#   2. display_change / items/spaces.sh 首次加载 —— 按缓存重画全部
#      (display_change 也带 $INFO, 但那是个裸的显示器 id, 见下面的 _is_json)
#
# ⚠ 不再订阅 front_app_switched: 切应用不改变任何桌面的窗口构成, 那个事件
#   高频而且九成九会在签名比对那步空转掉 —— 白起一个 bash。窗口的增删由
#   space_windows_change 本身覆盖。

source "$CONFIG_DIR/plugins/spaces_lib.sh"
# 颜色小缓存, 建项时生成。取不到就退回完整的 colors.sh(慢但一定对)。
source "$CONFIG_DIR/.cache/spaces_colors.sh" 2>/dev/null \
  || source "$CONFIG_DIR/colors.sh"

CACHE="$CONFIG_DIR/.cache"
APPS="$CACHE/space_apps"
mkdir -p "$APPS" 2>/dev/null

# ── 1. 定下这次要重画哪些桌面 ──
TARGETS=()

# ⚠ 光判断 $INFO 非空是不够的 —— display_change 也带 $INFO, 而它的值是个
#   **裸的显示器 id**("1"), 不是 JSON。那样 _sid 会被解析成 1, 于是插拔一次
#   显示器就把 1 号桌面的应用列表清空了。必须按 JSON 的形状认, 不是按有没有值认。
_is_json=0
case "${INFO:-}" in *'"space"'*) case "$INFO" in *'"apps"'*) _is_json=1 ;; esac ;; esac

if [ "$_is_json" = 1 ]; then
  # 纯 shell 解析, 不用 jq —— 这台机器上的 jq 来自 anaconda3, 而 sketchybar 由
  # launchd 拉起, PATH 里未必有它。python3 更慢(~65ms), 这是热路径。
  # 先把换行和 tab 抹平, 上面那段 JSON 就成了一行, 后面全是 ${} 展开, 不起子进程。
  _flat=$(printf '%s' "$INFO" | tr -d '\n\t')

  _sid=${_flat#*\"space\":}   # -> ` 3, "apps": {...}}`
  _sid=${_sid%%,*}            # -> ` 3`
  _sid=${_sid//[!0-9]/}       # -> `3`

  # 必须过滤掉不属于主显示器的桌面号。space_windows_change 对**所有**显示器的
  # space 都会发, 副屏那几个的编号落在 SPACE_DESKTOPS 之外 —— 不挡的话会去
  # --set 一批不存在的项, 每次都白发一条消息。
  if [ -n "$_sid" ]; then
    for _d in "${SPACE_DESKTOPS[@]}"; do
      if [ "$_d" = "$_sid" ]; then TARGETS=("$_sid"); break; fi
    done
  fi
  # 不是主屏的桌面, 或者 $INFO 没解析出来 —— 直接退, 别碰缓存。
  [ ${#TARGETS[@]} -gt 0 ] || exit 0

  # 取 "apps" 那个对象里的所有 key。值(窗口数)用不上, 只要应用名。
  # 写临时文件再 mv: 这个脚本会被并发触发(多个桌面几乎同时变化),
  # 直接重定向会让读方看到写了一半的文件。
  #
  # 排序是必需的: sketchybar 给的顺序跟它内部的窗口表走, 会抖 ——
  # 不排的话签名每次都变, 白白重绘, 图标还会左右跳。
  printf '%s' "${_flat#*\"apps\":}" \
    | grep -o '"[^"]*"[[:space:]]*:' \
    | sed 's/^"//; s/"[[:space:]]*:$//' \
    | LC_ALL=C sort -u > "$APPS/.tmp.$$" 2>/dev/null
  mv -f "$APPS/.tmp.$$" "$APPS/$_sid" 2>/dev/null
  rm -f "$APPS/.tmp.$$" 2>/dev/null
else
  TARGETS=("${SPACE_DESKTOPS[@]}")
fi

# ── 2. 重画, 逐个桌面比签名 ──
#
# 签名按桌面分文件(spaces_sig.<N>), 不是原来那个把所有桌面拼一起的单文件 ——
# 现在一次事件只动一个桌面, 拼在一起的话任何一个桌面变化都会让整串失配。
args=()
drawn=()
for sid in "${TARGETS[@]}"; do
  sig_new=$(tr '\n' ',' < "$APPS/$sid" 2>/dev/null)
  # ⚠ 必须先判断签名文件存不存在, 不能只比内容。空桌面的 sig_new 是空串, 而
  #   `cat` 一个不存在的文件输出也是空串 —— 两者相等, 于是空桌面会被当成
  #   「已经画成这样了」直接跳过, 从来没画过, 也就拿不到那个 `—` 占位符,
  #   药丸塌成只剩数字。2026-09-25 首次装上就踩到了(9 个桌面只生成了 2 个签名)。
  sig_file="$CACHE/spaces_sig.$sid"
  [ -f "$sig_file" ] && [ "$sig_new" = "$(cat "$sig_file")" ] && continue

  n=0
  while IFS= read -r app; do
    [ -n "$app" ] || continue
    n=$((n + 1))
    [ "$n" -le "$SPACE_MAX_ICONS" ] || continue
    # image=app.<名字>: workspace_icon_for_app()(src/workspace.m) 先拿它当
    # bundle id 试 URLForApplicationWithBundleIdentifier, 失败再回退到遍历
    # **正在运行的应用**按名字找。$INFO 给的是 localizedName, 而这些应用按定义
    # 都在运行(它们有窗口), 所以一定命中, 拿到的是 macOS 真实图标, 覆盖率 100%。
    #
    # 别改回 sketchybar-app-font 的字形: 那个字体只有 242 个字形, 对不上的时候
    # 连拉丁字母都没有, 拼出来是一段看不见的文本 —— 装着 Outlook/QQ/Skim 的
    # 桌面看上去就是空的。
    args+=(--set "space.$sid.app.$n" drawing=on icon.background.image="app.$app")
  done < "$APPS/$sid" 2>/dev/null

  # 多出来的池位隐藏 —— 不是删掉。一次 --remove 在 sketchybar 里要 ~117ms
  # (正则没匹配上也一样), 而 --set 隐藏是一条消息里的几微秒。bracket 会跟着收缩。
  for h in $(seq $((n + 1)) "$SPACE_MAX_ICONS"); do
    args+=(--set "space.$sid.app.$h" drawing=off)
  done

  # 空桌面留一个占位, 否则药丸会塌成只剩数字, 宽度跳动;
  # 装不下的那几个用 +N 说出来, 而不是安静地丢掉。
  if [ "$n" -eq 0 ]; then
    tail="—"
  elif [ "$n" -gt "$SPACE_MAX_ICONS" ]; then
    tail="+$((n - SPACE_MAX_ICONS))"
  else
    tail=""
  fi
  if [ -n "$tail" ]; then
    args+=(--set "space.$sid" label="$tail" label.padding_right=4)
  else
    args+=(--set "space.$sid" label="")
  fi

  drawn+=("$sid")
done

# 高亮不在这里画 —— 那是 space.sh 的事(它拿得到 sketchybar 给的 $SELECTED,
# 不用自己判断哪个桌面是当前的)。这里只管图标和 +N 标签。
if [ ${#args[@]} -gt 0 ]; then
  # 签名在画成功之后才落盘 —— 先写的话, sketchybar 那条消息失败时缓存就撒谎了,
  # 下一次会因为签名相同而跳过重绘, 图标永远停在错的状态。
  if sketchybar "${ANIM_FAST[@]}" "${args[@]}" >/dev/null 2>&1; then
    for sid in "${drawn[@]}"; do
      tr '\n' ',' < "$APPS/$sid" >| "$CACHE/spaces_sig.$sid" 2>/dev/null
    done
  fi
fi
exit 0
