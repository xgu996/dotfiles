-- Neovim 0.12 内置 Treesitter 配置

-- 自动为所有支持的文件启用 treesitter 高亮
vim.api.nvim_create_autocmd("FileType", {
  callback = function()
    pcall(vim.treesitter.start)
  end,
})

-- ============================================================================
-- 内置 parser 列表 (Neovim 0.12 自带)
-- ============================================================================
-- bash, c, lua, markdown, markdown_inline, python, query, vim, vimdoc

-- ============================================================================
-- 额外 parser 安装
-- ============================================================================
-- 如需额外语言支持，需要：
-- 1. 安装 tree-sitter-cli: brew install tree-sitter
-- 2. 运行 :TSInstall <lang>
--
-- 科研常用语言：
--   :TSInstall cpp latex typst json yaml toml
--
-- C++ 强烈建议再补这两个：
--   :TSInstall doxygen comment
--
--   doxygen —— cpp/injections.scm 本来就会把 /** */ 注释注入 doxygen 语言, 缺的
--     只是 parser。装上之后 @file / @param / @brief / @pre 这些标签会从散文里
--     单独上色。对 ~/Codes/complex_fluid 那种头文件-only + Doxygen 重注释的代码
--     很值得: 实测那边屏幕上 72.5% 的可见字符是文档注释, 长注释块里原本没有任何
--     路标 (注释本身的可读性另见 plugins/colorscheme.lua 的对比度下限)。
--   comment —— 注释里的 TODO / FIXME / NOTE / HACK 标签。和 todo-comments.nvim
--     有重叠, 后者认的是行首关键字, 这个认的是注释内任意位置。

-- ============================================================================
-- Treesitter 配置
-- ============================================================================

-- LaTeX 高亮选项：
-- 1. treesitter 高亮（默认开启）- 更现代，颜色更丰富
-- 2. vimtex 高亮 - 取消下面注释可切换回 vimtex
-- vim.api.nvim_create_autocmd("FileType", {
--   pattern = { "tex", "latex", "plaintex" },
--   callback = function()
--     vim.treesitter.stop()
--   end,
-- })

-- 增量选择 (块选中)：<CR> 扩展 / <BS> 收缩
-- 新版 nvim-treesitter 移除了 incremental_selection 模块，这里用内置 API 重新实现
require("config.ts-incremental").setup()
