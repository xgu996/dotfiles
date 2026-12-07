# PATH 和各工具链的初始化。zshrc 在 zim 之后、其他主题文件之前单独加载它：
# 新终端的系统 PATH 里没有 /opt/homebrew/bin，fzf、starship 都靠这里加上；
# 但 zim 初始化时按 PATH 定义 alias（比如 get 用 curl 还是 wget），提前加会改变 zim 的行为。
# 越靠后的越插在 PATH 前面、优先级越高；conda、nvm、Nix 也会往前插，这里的先后不要随手调。

# Netgen（也在这里把 /opt/homebrew/bin 加进 PATH）
export PYTHONPATH=/Users/biubiu/anaconda3/envs/ng/lib/python3.8/site-packages.
export NETGENDIR=/Applications/Netgen.app/Contents/MacOS
export DYLD_LIBRARY_PATH=$DYLD_LIBRARY_PATH:$NETGENDIR
export DYLD_FRAMEWORK_PATH=$DYLD_FRAMEWORK_PATH:$NETGENDIR/../Frameworks
export PATH=$NETGENDIR:/opt/homebrew/bin:$PATH

# >>> conda initialize >>>
# !! Contents within this block are managed by 'conda init' !!
__conda_setup="$('/Users/biubiu/anaconda3/bin/conda' 'shell.zsh' 'hook' 2> /dev/null)"
if [ $? -eq 0 ]; then
    eval "$__conda_setup"
else
    if [ -f "/Users/biubiu/anaconda3/etc/profile.d/conda.sh" ]; then
        . "/Users/biubiu/anaconda3/etc/profile.d/conda.sh"
    else
        export PATH="/Users/biubiu/anaconda3/bin:$PATH"
    fi
fi
unset __conda_setup
# <<< conda initialize <<<

# TeXLive
export PATH=$PATH:/usr/local/texlive/2023/bin/universal-darwin
export MANPATH=$MANPATH:/usr/local/texlive/2023/texmf-dist/doc/man
export INFOPATH=$INFOPATH:/usr/local/texlive/2023/texmf-dist/doc/info

# NVM
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

# Nix Daemon
source /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh

# >>> juliaup initialize >>>
# !! Contents within this block are managed by juliaup !!
path=('/Users/biubiu/.juliaup/bin' $path)
export PATH
# <<< juliaup initialize <<<

# Homebrew gcc、自己的脚本（最后插入，优先级最高）
export PATH="/opt/homebrew/opt/gcc/bin:$PATH"
export PATH="/Users/biubiu/.local/bin:$PATH"
