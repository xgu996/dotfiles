# dotfiles

My dotfiles on macOS. 一个工具一个文件夹，用 [dotbot](https://github.com/anishathalye/dotbot) 建链接。

## 安装

```sh
git clone --recursive git@github.com:xgu996/dotfiles.git ~/dotfiles
cd ~/dotfiles
brew bundle install --file=Brewfile   # 装回全部软件
./install                             # 按 install.conf.yaml 建链接
```

`./install` 可以重复运行；已有的链接会改指到新位置（`relink: true`），不会动真实文件。

## 目录

| 文件夹 | 工具 | 链接到 |
|---|---|---|
| `zsh/` | zsh 配置：`zshrc` 只负责加载，设置在 `configs/` 按主题分文件（`pre/` → 其余 → `post/`），配色在 `theme/` | `~/.zshrc` |
| `starship/` | 提示符主题 | 由 `zshrc` 里的 `STARSHIP_CONFIG` 读取 |
| `tmux/` | tmux 配置、主题、脚本；插件由 tpm 装在 `~/.config/tmux/plugins/` | `~/.config/tmux/tmux.conf` |
| `python/` | `pythonrc`：把交互历史写到 `~/.local/state/python_history` | `~/.config/python/pythonrc` |
| `nvim/` | Neovim | `~/.config/nvim` |
| `emacs/` | Emacs（只有自己写的 `init.el`、`early-init.el`、`lisp/`） | `~/.emacs.d/` 下同名 |
| `yazi/` | 终端文件管理器 | `~/.config/yazi` |
| `tex-fmt/` | LaTeX 格式化配置和合并短行脚本，Emacs 和 nvim 共用 | `~/Library/Application Support/tex-fmt` |
| `clangd/` | clangd 配置 | `~/Library/Preferences/clangd` |
| `clang-format` | C/C++ 全局格式兜底 | `~/.clang-format` |
| `aerospace/` | 平铺窗口管理 | `~/.config/aerospace` |
| `borders/` | 窗口边框 | `~/.config/borders` |
| `fastfetch/` | 系统信息 | `~/.config/fastfetch` |
| `sketchybar/` | 给 sketchetc 打的补丁（见下） | 不链接，运行各自的 `apply.sh` |
| `rectangle/`、`iterm/` | 导出的设置，在 App 里手动导入 | 不链接 |
| `Brewfile` | 软件清单 | — |

## 软件清单

软件有增减后更新清单（不含 VS Code 扩展）：

```sh
brew bundle dump --force --no-vscode --file=~/dotfiles/Brewfile
```

## sketchybar 补丁

状态栏用的是 sketchetc（装在 `~/.local/share/sketchetc`，不在这里）。它升级时会 `git stash` 掉本地改动，所以**升级 sketchetc 后要重跑补丁**：

```sh
~/dotfiles/sketchybar/native-spaces/apply.sh   # 原生 macOS 桌面版工作区部件（10 个桌面 + 应用图标）
~/dotfiles/sketchybar/display-guard/apply.sh   # 息屏亮屏或换显示器后栏宽没跟上时自动重启 sketchybar
```

- `display-guard` 的记录在 `~/.local/state/sketchybar-display-guard.log`。
- `menubar/` 是让原生菜单栏自动隐藏、和 sketchybar 轮流让路的补丁。2026-11-01 起栏改成了始终显示，
  现在的 sketchybarrc 会主动停掉它启动的 `sketchybar-toggle`，所以**目前不要重跑它**。
