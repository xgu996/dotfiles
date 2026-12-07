# zim 模块和补全的 zstyle：有些只在 zim 初始化时读一次（比如 ':zim:completion' dumpfile），所以放在 pre/。

# 补全缓存放进 ~/.cache/zsh/（原来在 ~/.zcompdump*、~/.zcompcache）
zstyle ':zim:completion' dumpfile "${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump"
zstyle ':completion::complete:*' cache-path "${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompcache"
