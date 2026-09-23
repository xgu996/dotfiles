#!/usr/bin/env bash
# 把 sketchetc 装回来的 skhd 再清掉。
#
# 为什么需要这个: sketchetc 的 docs/install.sh 里写死了这几步 ——
#   brew install koekeishiya/formulae/skhd        (第 46 行)
#   往 ~/.config/skhd/skhdrc 追加 alt-v / alt-p   (第 170-174 行)
#   skhd --install-service && --start-service     (第 178-179 行)
# 所以每次 sketchetc 升级/重装，skhd 都会被装回来并重新占用 Option 键。
# 而 Option 是留给 tmux 前缀的，不能被抢。升级完跑一下这个。
#
#   ~/dotfiles/sketchetc-no-skhd/apply.sh
#
# 代价: sketchybar 的剪贴板选择器和 prompts 就没有键盘快捷键了，
# 只能点 bar 上的图标触发。这是有意的取舍，不是漏配。
set -uo pipefail
skhd --stop-service      2>/dev/null || true
skhd --uninstall-service 2>/dev/null || true
rm -f "$HOME/Library/LaunchAgents/com.koekeishiya.skhd.plist"
rm -rf "$HOME/.config/skhd"
if brew list skhd >/dev/null 2>&1; then
  brew uninstall skhd && echo "skhd 已卸载"
else
  echo "skhd 未安装，无需处理"
fi
