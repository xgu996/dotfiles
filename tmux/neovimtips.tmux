#!/usr/bin/env bash
# Reference: https://www.youtube.com/watch?v=HNiqJKtvZJA&t=19s
# Square segments, bottom bar, purple session/clock and ordinary current window.
# A zoomed current window (Z) is red; both current states use black text.
# Cyan last window, pink battery, cyan RAM and orange CPU.
# Prefix reverses the functional segments; other indicators keep their palette.
set -uo pipefail
export LC_ALL=C

readonly purple='#563e9b'
readonly active_purple='#b488f7' # Sampled from VVkD8eY_2Gw, 00:10 (video compression).
readonly bar_bg='#38383b'
readonly white='#eeeeee'
readonly dark='#17191c'
readonly red='#c55052'
readonly pink='#e769bd'
readonly cyan='#83e4f6'
readonly orange='#e9ac5d'
readonly yellow='#ffe46b'

apply_theme() {
    local script_file shell_script status_command save_script right_format
    script_file="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/neovimtips.tmux"
    printf -v shell_script '%q' "$script_file"
    status_command="#(/bin/bash $shell_script status #{client_width})"
    right_format="#[#{?client_prefix,reverse,noreverse}]$status_command"
    save_script="${XDG_CONFIG_HOME:-$HOME/.config}/tmux/plugins/tmux-continuum/scripts/continuum_save.sh"
    if [[ -x "$save_script" && -n "$(tmux show-option -gqv @continuum-save-interval)" ]]; then
        printf -v save_script '%q' "$save_script"
        right_format="#($save_script)$right_format"
    fi

    tmux set-option -g status on
    tmux set-option -g status-position bottom
    tmux set-option -g status-justify left
    tmux set-option -g status-interval 5
    tmux set-option -g status-style "bg=$bar_bg,fg=$white"
    tmux set-option -g status-left-style default
    tmux set-option -g status-right-style default
    tmux set-option -g status-left-length 26
    tmux set-option -g status-right-length 100
    # client_prefix is evaluated on every redraw, independently of metrics.
    tmux set-option -g status-left "#[bg=$purple,fg=$white,#{?client_prefix,reverse,noreverse},nobold] #{=/24/...:session_name} "
    tmux set-option -g status-right "$right_format"

    tmux set-window-option -g window-status-separator ''
    tmux set-window-option -g window-status-style "bg=$bar_bg,fg=$white,nobold"
    tmux set-window-option -g window-status-last-style "fg=$cyan,bold"
    tmux set-window-option -g window-status-activity-style "fg=$orange,bold"
    tmux set-window-option -g window-status-bell-style "bg=$pink,fg=$dark,bold"
    tmux set-window-option -g window-status-current-style "bg=$active_purple,fg=#000000,nobold"
    local flags='#{?window_zoomed_flag, Z,}#{?synchronize-panes, S,}#{?pane_in_mode, C,}#{?window_marked_flag, M,}#{?window_bell_flag, !,}#{?window_activity_flag, +,}'
    tmux set-window-option -g window-status-format "#[#{?client_prefix,reverse,noreverse}] #I:#W$flags "
    tmux set-window-option -g window-status-current-format "#[bg=#{?window_zoomed_flag,$red,$active_purple},fg=#000000,#{?client_prefix,reverse,noreverse}] #I:#W$flags "

    tmux set-option -g pane-border-style "fg=$bar_bg"
    tmux set-option -g pane-active-border-style "fg=$purple"
    tmux set-option -g message-style "bg=$purple,fg=$white"
    tmux set-option -g message-command-style "bg=$purple,fg=$white"
    tmux set-window-option -g mode-style "bg=$purple,fg=$white"
    tmux set-window-option -g clock-mode-colour "$purple"
}

memory_mb() {
    vm_stat 2>/dev/null | awk '
        /page size of/ {
            sub(/.*page size of /, ""); sub(/ bytes.*/, ""); page_size = $0
        }
        /^Pages active:|^Pages wired down:|^Pages occupied by compressor:/ {
            gsub(/[^0-9]/, ""); pages += $0
        }
        END {
            if (page_size > 0) printf "%d", pages * page_size / 1048576
            else printf "--"
        }'
}

cpu_percent() {
    local core_count
    core_count=$(sysctl -n hw.logicalcpu 2>/dev/null) || core_count=1
    [[ "$core_count" =~ ^[1-9][0-9]*$ ]] || core_count=1
    ps -A -o %cpu= 2>/dev/null | awk -v cores="$core_count" '
        { total += $1; found = 1 }
        END {
            if (!found) { printf "--"; exit }
            usage = total / cores
            if (usage > 100) usage = 100
            if (usage < 0) usage = 0
            printf "%.0f", usage
        }'
}

battery_segment() {
    local width="$1" battery_info percent remaining icon icon_fg battery_bg
    battery_info=$(pmset -g batt 2>/dev/null) || return 0
    percent=$(printf '%s\n' "$battery_info" | awk '
        match($0, /[0-9]+%/) { print substr($0, RSTART, RLENGTH - 1); exit }')
    [[ "$percent" =~ ^[0-9]+$ ]] || return 0
    remaining=$(printf '%s\n' "$battery_info" | awk '
        match($0, /[0-9]+:[0-9]+/) { print substr($0, RSTART, RLENGTH); exit }')
    battery_bg="$pink"
    icon_fg="$dark"
    if [[ "$battery_info" == *"AC Power"* ]]; then
        icon='⚡'
        icon_fg="$yellow"
        remaining=${remaining:-0:00}
    else
        icon='▰'
        remaining=${remaining:---:--}
        if (( percent <= 15 )); then
            battery_bg="$red"
            icon='!'
        fi
    fi
    printf '#[bg=%s,fg=%s,nobold] %s#[fg=%s]' "$battery_bg" "$icon_fg" "$icon" "$dark"
    if (( width >= 110 )); then
        printf ' %s (%s%%) ' "$remaining" "$percent"
    else
        printf ' %s%% ' "$percent"
    fi
}

status_right() {
    local width=${1:-120} ram cpu clock_text daylight
    [[ "$width" =~ ^[0-9]+$ ]] || width=120
    if (( width >= 50 )); then
        battery_segment "$width"
    fi
    if (( width >= 100 )); then
        ram=$(memory_mb)
        printf '#[bg=%s,fg=%s,nobold] %sMB ' "$cyan" "$dark" "$ram"
    fi
    if (( width >= 70 )); then
        cpu=$(cpu_percent)
        printf '#[bg=%s,fg=%s,nobold] %s%% ' "$orange" "$dark" "$cpu"
    fi
    # Only the daytime sun is visible in the reference; the moon is an extension.
    daylight=$(date +%H)
    daylight=$((10#$daylight))
    if (( daylight >= 7 && daylight < 19 )); then
        daylight='☀️'
    else
        daylight='🌙'
    fi
    if (( width >= 110 )); then
        clock_text=$(date '+%a %d %b %H:%M')
    elif (( width >= 85 )); then
        clock_text=$(date '+%d %b %H:%M')
    else
        clock_text=$(date '+%H:%M')
    fi
    printf '#[bg=%s,fg=%s,nobold] %s %s ' "$purple" "$white" "$clock_text" "$daylight"
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    case "${1:-apply}" in
        apply) apply_theme ;;
        status) status_right "${2:-120}" ;;
        *) printf 'Usage: %s [apply|status [width]]\n' "$0" >&2; exit 2 ;;
    esac
fi
