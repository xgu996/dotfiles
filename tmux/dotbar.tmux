#!/usr/bin/env bash
#
# vaaleyard/tmux-dotbar 的本地副本 (vendored), 改动只有一处主题相关:
# 所有写死的十六进制色值 → tmux 的 ANSI 色名, 跟终端调色盘走。
#
#   bg          #0B0E14 → default      (保持透明, alacritty opacity = 0.8)
#   fg          #475266 → brightblack  (非当前窗口)
#   fg_current  #BFBDB6 → white        (当前窗口)
#   fg_session  #565B66 → brightblack  (会话名 + 时钟)
#   fg_prefix   #95E6CB → magenta      (按下 prefix 时会话名那一格的底)
#   zoom 图标   #39BAE6 → 新选项 @tmux-dotbar-fg-zoom, 默认 blue
#               ← 上游把这个色写死在 current_format 里, 没给选项, 只能改源码
#
# 逻辑一行没动。
#
# ⚠ 为什么放在 dotfiles 里而不是原地改 ~/.tmux/plugins/tmux-dotbar:
#   那是 tpm 管的目录, prefix + U 更新插件会把本地改动冲掉 (和 sketchetc 那几个
#   apply.sh 一个坑)。这里自己拿着一份, tmux.conf 里直接 run-shell 它, 不走 tpm。
#   要跟上游更新: 重新 curl 一份, 再把上面那六处色值改回来。
#   上游: https://github.com/vaaleyard/tmux-dotbar

get_tmux_option() {
  local option="$1"
  local default_value="$2"
  local option_value
  option_value=$(tmux show-options -gqv "$option")
  [ -n "$option_value" ] && echo "$option_value" || echo "$default_value"
}

# Colors —— 默认值全部是 ANSI 色名, 不是十六进制
bg=$(get_tmux_option "@tmux-dotbar-bg" 'default')
fg=$(get_tmux_option "@tmux-dotbar-fg" 'brightblack')
fg_current=$(get_tmux_option "@tmux-dotbar-fg-current" 'white')
fg_session=$(get_tmux_option "@tmux-dotbar-fg-session" 'brightblack')
fg_prefix=$(get_tmux_option "@tmux-dotbar-fg-prefix" 'magenta')
# 上游写死的 #39BAE6, 提成选项
fg_zoom=$(get_tmux_option "@tmux-dotbar-fg-zoom" 'blue')

# Options
bold_status=$(get_tmux_option "@tmux-dotbar-bold-status" false)
bold_current_window=$(get_tmux_option "@tmux-dotbar-bold-current-window" false)
bold_session=$(get_tmux_option "@tmux-dotbar-bold-session" false)
bold_status_right=$(get_tmux_option "@tmux-dotbar-bold-status-right" false)
rounded=$(get_tmux_option "@tmux-dotbar-rounded" true)
status=$(get_tmux_option "@tmux-dotbar-position" "bottom")
justify=$(get_tmux_option "@tmux-dotbar-justify" "absolute-centre")
left_state=$(get_tmux_option "@tmux-dotbar-left" true)
right_state=$(get_tmux_option "@tmux-dotbar-right" false)

# Status Components
session_text=$(get_tmux_option "@tmux-dotbar-session-text" " #S ")
session_position=$(get_tmux_option "@tmux-dotbar-session-position" "left")
time_text=$(get_tmux_option "@tmux-dotbar-status-right-text" " %H:%M ")

session_bold_attr="nobold"
[ "$bold_session" = true ] && session_bold_attr="bold"

status_right_bold_attr="nobold"
[ "$bold_status_right" = true ] && status_right_bold_attr="bold"

prefix_bold_attr="bold"
if [ "$bold_status" = true ]; then
  session_bold_attr="bold"
  status_right_bold_attr="bold"
  prefix_bold_attr="nobold"
fi

if [ "$rounded" = "true" ]; then
  edge_left=''
  edge_right=''
  # Trim 1 char from each side so edge glyphs replace the padding, keeping width stable.
  # Bash does not allow negative substring lengths, so compute a safe explicit length.
  if [ "${#session_text}" -gt 2 ]; then
    session_text_inner="${session_text:1:${#session_text}-2}"
  else
    session_text_inner="$session_text"
  fi
  session_component="#[bg=$bg,fg=$fg_session,$session_bold_attr]#{?client_prefix,#[fg=$fg_prefix]$edge_left,$session_text}#[bg=$fg_prefix,fg=$bg,$prefix_bold_attr]#{?client_prefix,$session_text_inner,}#[bg=$bg,fg=${fg_session},$session_bold_attr]#{?client_prefix,#[fg=$fg_prefix]$edge_right,}"
else
  session_component="#[bg=$bg,fg=$fg_session,$session_bold_attr]#{?client_prefix,,$session_text}#[bg=$fg_prefix,fg=$bg,$prefix_bold_attr]#{?client_prefix,$session_text,}#[bg=$bg,fg=${fg_session},$session_bold_attr]"
fi
time_component="#[bg=$bg,fg=$fg_session,$status_right_bold_attr]$time_text#[bg=$bg,fg=${fg_session},$status_right_bold_attr]"

# Build Default Status Strings
if [ "$session_position" = "right" ]; then
  default_left=""
  [ "$right_state" = "true" ] && default_right="$time_component$session_component" || default_right="$session_component"
else
  default_left="$session_component"
  [ "$right_state" = "true" ] && default_right="$time_component" || default_right=""
fi

status_left=$(get_tmux_option "@tmux-dotbar-status-left" "$default_left")
status_right=$(get_tmux_option "@tmux-dotbar-status-right" "$default_right")

[ "$left_state" != "true" ] && status_left=""
([ "$right_state" != "true" ] && [ "$session_position" != "right" ]) && status_right=""

# Window Format & SSH
base_window_format=$(get_tmux_option "@tmux-dotbar-window-status-format" ' #W ')
ssh_enabled=$(get_tmux_option "@tmux-dotbar-ssh-enabled" true)

if [ "$ssh_enabled" = true ]; then
  ssh_icon=$(get_tmux_option "@tmux-dotbar-ssh-icon" '󰌘')
  ssh_icon_only=$(get_tmux_option "@tmux-dotbar-ssh-icon-only" false)
  if [ "$ssh_icon_only" = true ]; then
    ssh_window_format=" ${ssh_icon}${base_window_format}"
  else
    ssh_window_format=" ${ssh_icon} #(host=\$(echo '#{pane_title}' | sed 's/^ssh //; s/ .*//; s/.*@//; s/:.*//'); if echo \"\$host\" | grep -qE '^[0-9.]+\$|^[0-9]'; then echo '#W'; else echo \"\$host\"; fi | cut -c1-20) "
  fi
  window_status_format="#{?#{==:#{pane_current_command},ssh},${ssh_window_format},${base_window_format}}"
else
  window_status_format="${base_window_format}"
fi

window_status_separator=$(get_tmux_option "@tmux-dotbar-window-status-separator" ' • ')
maximized_pane_icon=$(get_tmux_option "@tmux-dotbar-maximized-icon" '󰊓')
show_maximized_icon_for_all_tabs=$(get_tmux_option "@tmux-dotbar-show-maximized-icon-for-all-tabs" false)

# Apply Options
tmux set-option -g status-position "$status"
tmux set-option -g status-justify "$justify"
tmux set-option -g status-left "$status_left"
tmux set-option -g status-right "$status_right"
tmux set-window-option -g window-status-separator "$window_status_separator"
tmux set-option -g window-status-style "bg=${bg},fg=${fg}"
tmux set-option -g window-status-format "$window_status_format"
[ "$show_maximized_icon_for_all_tabs" = true ] && tmux set-option -g window-status-format "${window_status_format}#{?window_zoomed_flag,${maximized_pane_icon},}"

status_style="bg=${bg},fg=${fg}"
[ "$bold_status" = true ] && status_style="$status_style,bold"
tmux set-option -g status-style "$status_style"

tmux set-option -g window-status-bell-style "bg=${fg_prefix},fg=${bg},bold"
tmux set-option -g window-status-activity-style "bg=${fg_current},fg=${bg}"

current_format="#[bg=${bg},fg=${fg_current}]${window_status_format}#[fg=${fg_zoom},bg=${bg}]#{?window_zoomed_flag,${maximized_pane_icon},}#[fg=${bg},bg=default]"
[ "$bold_current_window" = true ] && current_format="#[bg=${bg},fg=${fg_current},bold]${window_status_format}#[fg=${fg_zoom},bg=${bg}]#{?window_zoomed_flag,${maximized_pane_icon},}#[fg=${bg},bg=default]"
tmux set-option -g window-status-current-format "$current_format"

# 上游不设这两项, 于是 server 里 dracula/catppuccin 留下的旧值会继续生效
# (当前窗口顶着一块 #44475a 灰底)。这里显式清掉, 换主题不用 kill-server。
tmux set-option -g window-status-current-style "default"
tmux set-option -g window-status-last-style "default"

# ── 把 continuum 的存档钩子补回去 ──────────────────────────────────────
# tmux-continuum 定时存档的实现方式是往 status-right 前面塞一个
# "#(.../continuum_save.sh)" 插值, 靠状态栏每次刷新来驱动
# (见 tmux-continuum/continuum.tmux 里的 add_resurrect_save_interpolation)。
#
# 上面我们把 status-right 整条重写了, 会把那个插值冲掉 —— 而且是静默失效:
# 状态栏看着一切正常, 开机自动恢复也还在, 只是恢复出来的永远是很久以前那一份,
# 因为定时存档从此再没跑过。所以这里补回去。
#
# case 判断保证幂等: tpm 里的 run-shell 是异步的, continuum 有可能比这个脚本
# 后跑, 那样它自己已经加过了, 不能再加一遍。
continuum_save="$HOME/.tmux/plugins/tmux-continuum/scripts/continuum_save.sh"
if [ -x "$continuum_save" ]; then
  current_right="$(tmux show-option -gqv status-right)"
  case "$current_right" in
    *continuum_save.sh*) ;;
    *) tmux set-option -g status-right "#($continuum_save)${current_right}" ;;
  esac
fi
