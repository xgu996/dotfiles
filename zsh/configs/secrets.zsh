# 密钥：只存读取命令，密钥本身在 macOS 钥匙串里（服务名 openai-api-key）
export OPENAI_API_KEY="$(security find-generic-password -s openai-api-key -w 2>/dev/null)"
