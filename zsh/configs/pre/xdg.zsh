# XDG 基础目录：macOS 不设这几个变量，这里写明，守规范的程序就不往 ~ 写点文件。
# 放在 pre/ 是因为 HISTFILE 要在 zim 初始化前设好（zim 只在没设时才给默认值）。
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_STATE_HOME="$HOME/.local/state"
export XDG_CACHE_HOME="$HOME/.cache"
# 下面几处程序自己不建目录，缺了历史和补全缓存就写不进去（比如新电脑上第一次开终端）
for _d in "$XDG_STATE_HOME"/{zsh,less} "$XDG_CACHE_HOME/zsh"; do [[ -d $_d ]] || mkdir -p "$_d"; done
unset _d

# 不守规范的程序，单独指过去（xdg-ninja 的建议，逐项在本机核实过）
HISTFILE="$XDG_STATE_HOME/zsh/history"                   # 原 ~/.zsh_history（macOS /etc/zshrc 设的）
export LESSHISTFILE="$XDG_STATE_HOME/less/history"      # 原 ~/.lesshst
export IPYTHONDIR="$XDG_CONFIG_HOME/ipython"            # 原 ~/.ipython
export JUPYTER_CONFIG_DIR="$XDG_CONFIG_HOME/jupyter"    # 原 ~/.jupyter
export PYTHONSTARTUP="$XDG_CONFIG_HOME/python/pythonrc" # 把 ~/.python_history 挪走，见 dotfiles/python/pythonrc
alias wget='wget --hsts-file="$XDG_DATA_HOME/wget-hsts"' # 原 ~/.wget-hsts
