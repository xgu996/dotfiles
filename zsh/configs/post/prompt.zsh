# Prompt：Catppuccin Mocha（prompt、fzf、文件颜色、autosuggestions）+ starship，最后加载
source "$ZSH_CONF_DIR/theme/catppuccin-mocha.zsh"
export STARSHIP_CONFIG="$HOME/dotfiles/starship/catppuccin-mocha.toml"
eval "$(starship init zsh)"
ulimit -n 8192
