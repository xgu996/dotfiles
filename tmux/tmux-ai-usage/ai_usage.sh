#!/usr/bin/env bash
# ============================================================================
# tmux-ai-usage · Claude 用量 (ccusage 本地数据) + GPT 占位
#   - 显示"距 5 小时额度块重置的倒计时"; 若设 @claude_limit_usd 则显示"还剩百分比"
#   - 非阻塞: tmux 只读缓存; ccusage 在后台节流刷新 (TTL 秒)
# 选项 (在 tmux.conf 里 set -g):
#   @claude_limit_usd   ""   留空=显示倒计时+已花费; 设成如 "50"=显示剩余百分比
#   @ai_usage_show_gpt  "on" 是否显示 GPT 占位
# ============================================================================
set -uo pipefail

CACHE="${TMPDIR:-/tmp}/tmux-ai-usage.cache"
LOCK="${TMPDIR:-/tmp}/tmux-ai-usage.lock"
TTL=60          # 缓存有效秒数 (后台最短刷新间隔)
LOCK_MAX=180    # 锁最长存活秒数 (防后台任务卡死后锁死)

# ---- 颜色 (blood-d 墓場血色调) ----
C_BRAND='#[fg=#bf6079]'   # 玫瑰 · 品牌 ✳
C_OK='#[fg=#d3cfc4]'      # 骨白 · 充足
C_WARN='#[fg=#9d9966]'    # 暗金 · 偏低
C_LOW='#[fg=#a34a60]'     # 血红 · 告急
C_INFO='#[fg=#6e9bb2]'    # 钢蓝 · 倒计时
C_SEP='#[fg=#5a5560]'     # 灰 · 分隔
C_DIM='#[fg=#6b6770]'     # 暗灰 · 占位
C_END='#[fg=#b5b0b4,bg=#100e12,nobold]'   # 回到 blood-d 基色, 不留 bg 污染下个胶囊

tmux_opt() { tmux show-option -gqv "$1" 2>/dev/null; }
now() { date +%s; }
mtime() { stat -f %m "$1" 2>/dev/null || stat -c %Y "$1" 2>/dev/null; }

is_stale() {
  [ -f "$CACHE" ] || return 0
  local m; m="$(mtime "$CACHE")"; [ -n "$m" ] || return 0
  [ "$(( $(now) - m ))" -ge "$TTL" ]
}

run_ccusage() {
  if command -v ccusage >/dev/null 2>&1; then
    ccusage blocks --active --json 2>/dev/null
  else
    npx -y ccusage@latest blocks --active --json 2>/dev/null
  fi
}

refresh() {
  local json limit show_gpt seg
  json="$(run_ccusage)" || return 0
  [ -n "$json" ] || return 0

  limit="$(tmux_opt @claude_limit_usd)"
  show_gpt="$(tmux_opt @ai_usage_show_gpt)"; [ -z "$show_gpt" ] && show_gpt="on"

  seg="$(printf '%s' "$json" | jq -r \
    --arg brand "$C_BRAND" --arg ok "$C_OK" --arg warn "$C_WARN" \
    --arg low "$C_LOW" --arg info "$C_INFO" --arg sep "$C_SEP" \
    --arg limit "$limit" '
    .blocks[0] as $b
    | if $b == null then "\($brand)✳ \($sep)idle"
      else
        (($b.projection.remainingMinutes // 0)) as $rm
        | (($b.costUSD // 0)) as $cost
        | ($rm/60 | floor) as $h | ($rm % 60 | floor) as $m
        | (if $h > 0
             then "\($h)h" + (if $m < 10 then "0\($m)" else "\($m)" end) + "m"
             else "\($m)m" end) as $tstr
        | (if $rm < 30 then $low elif $rm < 60 then $warn else $info end) as $tcol
        | (($limit | tonumber?) // 0) as $lim
        | if ($lim > 0) then
            ((($lim - $cost)/$lim*100) | floor) as $p
            | ([$p, 0] | max) as $pct
            | (if $pct < 15 then $low elif $pct < 40 then $warn else $ok end) as $pcol
            | "\($brand)✳ \($pcol)\($pct)% \($sep)│ \($tcol)\($tstr)⟳"
          else
            "\($brand)✳ \($tcol)\($tstr)⟳ \($sep)│ \($warn)$\((($cost*100)|round)/100)"
          end
      end
  ')" || return 0
  [ -n "$seg" ] || return 0

  [ "$show_gpt" = "on" ] && seg="$seg ${C_SEP}│ ${C_DIM}GPT n/a"

  printf '%s%s' "$seg" "$C_END" > "$CACHE.tmp" && mv "$CACHE.tmp" "$CACHE"
}

# ---- 后台刷新模式 ----
if [ "${1:-}" = "--refresh" ]; then
  refresh
  exit 0
fi

# ---- 前台 (tmux 调用): 立即回显缓存, 需要时派后台刷新 ----
if [ -f "$CACHE" ]; then
  cat "$CACHE"
else
  printf '%s✳ …%s' "$C_BRAND" "$C_END"
fi

# 清理僵死锁
if [ -d "$LOCK" ]; then
  m="$(mtime "$LOCK")"
  [ -n "$m" ] && [ "$(( $(now) - m ))" -ge "$LOCK_MAX" ] && rmdir "$LOCK" 2>/dev/null
fi

# 节流后台刷新 (mkdir 原子锁, 避免并发多开)
if is_stale && mkdir "$LOCK" 2>/dev/null; then
  ( "$0" --refresh; rmdir "$LOCK" 2>/dev/null ) >/dev/null 2>&1 &
fi

exit 0
