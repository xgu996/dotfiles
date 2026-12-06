# tmux-ai-usage

在 tmux 状态栏显示 **Claude 用量**(基于本地 [ccusage](https://github.com/ryoppippi/ccusage) 读取 `~/.claude`),外加 GPT 占位。

- **无 `@claude_limit_usd`**:显示 `✳ 3h30m⟳ │ $13.73`
  = 距当前 5 小时额度块**重置的倒计时** + 本块已花费(倒计时 <30 分变红)。
- **设了 `@claude_limit_usd`**(如 `"100"`):显示 `✳ 86% │ 3h30m⟳`
  = 相对你设定上限的**剩余百分比**(<40% 黄、<15% 红)+ 重置倒计时。
- **GPT**:OpenAI 无本地用量数据、也无公开「剩余额度」接口,故显示 `GPT n/a` 占位。

## 依赖
- `jq`、`node`(用 `npx` 跑 ccusage)。**建议全局装** ccusage 让后台刷新更快:
  ```sh
  npm i -g ccusage
  ```
  未装则自动回退到 `npx -y ccusage@latest`(首次较慢)。

## 接入 (已在 ~/dotfiles/tmux/tmux.conf 中配置)
```tmux
set -g @claude_limit_usd ""      # 留空=倒计时+已花费; 设成数字=剩余百分比
set -g @ai_usage_show_gpt "on"   # 是否显示 GPT 占位
set -ga status-right " #($HOME/dotfiles/tmux/tmux-ai-usage/ai_usage.sh) "
```

## 原理 / 性能
- tmux 每次刷新只 `cat` 缓存文件(即时返回,不阻塞状态栏)。
- ccusage 在后台节流运行(默认 60s 一次,`mkdir` 原子锁防并发多开),结果写入
  `$TMPDIR/tmux-ai-usage.cache`。
- 僵死锁超过 180s 自动清理。

调刷新频率/颜色改脚本顶部常量即可。
