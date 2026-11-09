#!/usr/bin/env bash
#
# sesh 选择器 —— 在 tmux popup 里跑, 绑在 ⌥o (见 tmux.conf)
#
# sesh list 默认的排序是: 活着的 tmux 会话 → sesh 配置 → tmuxinator → zoxide 目录。
# 这个顺序正好是我们要的「recent 在最上面」: 开机后 continuum 把上次的会话连
# 布局一起恢复出来, 它们就是列表顶上那几条; 再往下才是没开过 session 的项目目录
# (zoxide 按你 cd 的频率排)。
#
# ⚠ sesh 本身不存布局。它只负责「跳到哪个会话 / 从哪个目录新建会话」。
#   pane 布局是 resurrect + continuum 存的, 两者是互补的:
#     continuum  = 把上次的会话连布局恢复出来
#     sesh       = 在这些会话之间跳, 以及从任意目录拉一个新的起来

set -euo pipefail

if ! command -v sesh >/dev/null 2>&1; then
  echo "sesh 没装: brew install sesh"
  read -r -n 1 -s
  exit 1
fi

selected="$(
  sesh list --icons | fzf \
    --ansi \
    --no-sort \
    --reverse \
    --border-label=' sesh ' \
    --prompt='  ' \
    --height=100%
)" || exit 0

[ -z "$selected" ] && exit 0

# sesh 自己会判断: 在 tmux 里就 switch-client, 不在就 attach
exec sesh connect "$selected"
