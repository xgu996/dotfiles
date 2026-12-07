# 本地代理 127.0.0.1:7890 的开关
alias proxy="export http_proxy=http://127.0.0.1:7890;export https_proxy=http://127.0.0.1:7890;export ALL_PROXY=socks5://127.0.0.1:7890"
alias unproxy="unset http_proxy;unset https_proxy;unset ALL_PROXY"
