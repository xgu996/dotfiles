#!/bin/bash
# 查当前桌面有哪些应用, 更新缓存, 然后批量重绘所有桌面的图标。
#
# 由两处触发:
#   1. plugins/space.sh  —— 切到某个桌面时(SELECTED=true), 写完 current_space 后调用
#   2. items/spaces.sh 里的隐藏 spaces_observer 项 —— front_app_switched / display_change
#
# 为什么 space_change 不挂在 observer 上: 那样会和 space.sh 抢 current_space,
# observer 先跑的话会拿着上一个桌面号去查新桌面的窗口, 把结果写错地方。
# 让 space.sh 写完索引再自己触发, 竞态就不存在了。
#
# ═══ 原生 Spaces 的固有限制 ═══
# CGWindowList 只能看到当前桌面。所以每个桌面的应用列表是「上次访问时的快照」,
# 存在 .cache/space_apps/<N>。刚登录、还没切过去的桌面是空的, 切过去一次就填上。
# 这是选择公开 API 的代价, 不是 bug —— 要所有桌面随时准确只能上私有 API。

source "$CONFIG_DIR/plugins/spaces_lib.sh"
# 颜色小缓存, 建项时生成。取不到就退回完整的 colors.sh(慢但一定对)。
source "$CONFIG_DIR/.cache/spaces_colors.sh" 2>/dev/null \
  || source "$CONFIG_DIR/colors.sh"

CACHE="$CONFIG_DIR/.cache"
APPS="$CACHE/space_apps"
mkdir -p "$APPS" 2>/dev/null

# ── 1. 刷新当前桌面的快照 ──
CUR=$(cat "$CACHE/current_space" 2>/dev/null)
BIN="$CONFIG_DIR/plugins/bin/space_apps"
if [ -n "$CUR" ] && [ -x "$BIN" ]; then
  # 写临时文件再 mv: 这个脚本可能被并发触发(切桌面 + 切应用几乎同时),
  # 直接重定向会让读方看到写了一半的文件。
  if "$BIN" > "$APPS/.tmp.$$" 2>/dev/null; then
    mv -f "$APPS/.tmp.$$" "$APPS/$CUR" 2>/dev/null
  else
    rm -f "$APPS/.tmp.$$" 2>/dev/null
  fi
fi

# ── 2. 拼签名, 没变就什么都不发 ──
#
# 这个脚本也订阅 front_app_switched, 而切应用九成九不改变任何桌面的内容。
# 签名没变就直接退出, 省掉后面几十个项的那条 sketchybar 消息(~28ms)。
# space_apps 的输出是排过序的, 所以焦点变化不会让签名抖动。
SIG_NEW="cur=$CUR"
for sid in "${SPACE_DESKTOPS[@]}"; do
  SIG_NEW="$SIG_NEW|$sid:$(tr '\n' ',' < "$APPS/$sid" 2>/dev/null)"
done
SIG="$CACHE/spaces_sig"
PREV=$(cat "$SIG" 2>/dev/null)
[ "$SIG_NEW" = "$PREV" ] && exit 0

# ── 3. 重绘 ──
args=()
for sid in "${SPACE_DESKTOPS[@]}"; do
  n=0
  while IFS= read -r bid; do
    [ -n "$bid" ] || continue
    n=$((n + 1))
    [ "$n" -le "$SPACE_MAX_ICONS" ] || continue
    # 画 image=app.<bundle id> 而不是 sketchybar-app-font 的字形:
    # 那个字体只有 242 个字形, 而 icon_map 认识一千多个应用名; 对不上的时候
    # 字体里连拉丁字母都没有, 拼出来是一段看不见的文本 —— 装着 Outlook/QQ/Skim
    # 的桌面看上去就是空的。app.<bundle id> 拿的是 macOS 真实图标, 覆盖率 100%。
    args+=(--set "space.$sid.app.$n" drawing=on icon.background.image="app.$bid")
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
done

# 高亮不在这里画 —— 那是 space.sh 的事(它拿得到 sketchybar 给的 $SELECTED,
# 不用自己判断哪个桌面是当前的)。这里只管图标和 +N 标签。
if [ ${#args[@]} -gt 0 ]; then
  sketchybar "${ANIM_FAST[@]}" "${args[@]}" >/dev/null 2>&1
  printf '%s' "$SIG_NEW" > "$SIG" 2>/dev/null
fi
exit 0
