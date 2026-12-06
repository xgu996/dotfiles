#!/bin/bash
# 屏幕亮起或显示器变化后, 比较 sketchybar 记住的屏幕和系统实际的屏幕; 不一致就重启 sketchybar。
#
# 为什么需要这个: 2026-12-05 息屏再亮屏后, sketchybar 一直以为主屏是 1800x1125,
# 实际是 2560x1440, 栏只画到屏幕 70% 处; --reload 不会重新识别显示器, 只有重启进程才好。
# 现在跑的是打了 PR #847 的私有版本 (~/.local/share/sketchetc/runtime/sketchybar-2.24.1-retain-windows),
# 它删掉了原版“唤醒 0.5 秒后再确认一次显示器”的那段, 很可能就是这个原因, 但没法证明。
# 所以这里不修原因, 只认症状: 两边屏幕列表对不上就重启。
#
#   check.sh                               正常检查 (由 sketchybar 的 display_guard 组件在事件来时调用)
#   check.sh --dry-run                     只报告, 不重启, 不等待
#   DISPLAY_GUARD_FAKE=1x1 check.sh --dry-run   假装系统只有一块 1x1 的屏, 测“不一致”那条路
#
# 记录: ~/.local/state/sketchybar-display-guard.log (只记读不到和重启, 一致时不记)
export PATH="/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin"

DRY=0; [ "${1:-}" = "--dry-run" ] && DRY=1
STATE="$HOME/.local/state"
LOG="$STATE/sketchybar-display-guard.log"
STAMP="$STATE/sketchybar-display-guard.last"
LOCK="${TMPDIR:-/tmp}/sketchybar-display-guard.lock"
MIN_GAP=120   # 两次重启至少隔 120 秒, 防止一直对不上时无限重启
mkdir -p "$STATE"

log() { printf '%s %s\n' "$(date '+%F %T')" "$*" >> "$LOG"; }

# 一次亮屏会连发好几个事件, 只让一个实例跑。上次被杀掉留下的旧锁 (超过 1 分钟) 先清掉,
# 不然以后每次都会以为有别的实例在跑
find "$LOCK" -maxdepth 0 -mmin +1 -exec rmdir {} \; 2>/dev/null
mkdir "$LOCK" 2>/dev/null || exit 0
trap 'rmdir "$LOCK" 2>/dev/null' EXIT

[ $DRY -eq 1 ] || sleep 3   # 等系统把显示器布局报完

# 两边都整理成“宽x高”一块一行, 排序后拼成一行, 才能直接比
bar=$(sketchybar --query displays 2>/dev/null \
  | jq -r '.[].frame | "\(.w | floor)x\(.h | floor)"' | sort | paste -sd' ' -)
if [ -n "${DISPLAY_GUARD_FAKE:-}" ]; then
  real="$DISPLAY_GUARD_FAKE"
else
  real=$(osascript -l JavaScript -e 'ObjC.import("AppKit");
    $.NSScreen.screens.js.map(s => Math.floor(s.frame.size.width) + "x" + Math.floor(s.frame.size.height)).join("\n")' \
    2>/dev/null | sort | paste -sd' ' -)
fi

if [ -z "$bar" ] || [ -z "$real" ]; then
  log "读不到屏幕信息, 不处理 (sketchybar: '${bar}' 系统: '${real}')"
  echo "读不到屏幕信息, 不处理 (sketchybar: '${bar}' 系统: '${real}')"
  exit 0
fi

if [ "$bar" = "$real" ]; then
  echo "一致, 不处理: ${bar}"
  exit 0
fi

now=$(date +%s); last=$(cat "$STAMP" 2>/dev/null || echo 0)
if [ $((now - last)) -lt $MIN_GAP ]; then
  log "不一致但 ${MIN_GAP} 秒内刚重启过, 跳过 (sketchybar: ${bar} 系统: ${real})"
  echo "不一致但 ${MIN_GAP} 秒内刚重启过, 跳过 (sketchybar: ${bar} 系统: ${real})"
  exit 0
fi

if [ $DRY -eq 1 ]; then
  echo "不一致, 会重启 sketchybar (预演, 没有重启): sketchybar: ${bar} 系统: ${real}"
  exit 0
fi

log "不一致, 重启 sketchybar (sketchybar: ${bar} 系统: ${real})"
echo "$now" > "$STAMP"
# 这个脚本是 sketchybar 的子进程, 重启时可能被一起杀掉, 所以先放锁、先写记录
rmdir "$LOCK" 2>/dev/null
launchctl kickstart -k "gui/$(id -u)/sh.brew.sketchybar"
