-- Neovim 0.12 配置 - 科研工作者专用
-- 流体力学 / 相场方程 / 计算方法

-- 基础配置
require("config.options")
require("config.keymaps")
require("config.autocmds")

-- 内置 Treesitter 配置 (Nvim 0.12 自带)
require("config.treesitter")

-- 插件管理 (vim.pack)
require("config.plugins")

-- 分屏边框:已改用 colorful-winsep.nvim (见 lua/plugins/colorful-winsep.lua),
-- 它用浮动窗口画框,能解决自研版绕不过去的两窗口歧义。
-- config/winborder.lua 保留着,想退回不依赖插件的版本就打开下面这行、并把
-- plugins.lua 里的 colorful-winsep 两处注释掉 (两者会互相打架,不能同时开)
-- require("config.winborder")

-- LSP 配置 (Nvim 0.12 原生 API)
require("config.lsp")

-- C/C++ include 卫生:<leader>ci 补齐遗漏的 #include 并按 Google 顺序重排
-- (依赖 clangd + 项目根的 .clangd 打开 include-cleaner 诊断)
require("config.cpp-includes")

-- 光标形状 + 配色 (跟着主题走)。要放在 config.plugins 之后 —— 它注册的是
-- palette 的 on_change, 而 on_change 会立刻用当前主题的颜色跑一次。
require("config.cursor")
