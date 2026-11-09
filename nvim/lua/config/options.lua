-- 基础选项配置

-- Leader 键 (保持你原来的习惯)
vim.g.mapleader = "\\"
vim.g.maplocalleader = " "

-- 文件类型扩展 (科研相关)
vim.filetype.add({
  extension = {
    tpp = "cpp",
    ipp = "cpp",
    tcc = "cpp",
    inc = "cpp",
    typ = "typst",
  },
})

-- 编辑器基础
vim.o.number = true
vim.o.relativenumber = true
vim.o.cursorline = true
vim.o.termguicolors = true
vim.o.wrap = true
vim.o.linebreak = true
vim.o.autoindent = true
vim.o.smartindent = true
vim.o.expandtab = true
vim.o.tabstop = 2
vim.o.shiftwidth = 2
vim.o.softtabstop = 2

-- 搜索
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.hlsearch = true
vim.o.incsearch = true

-- UI
vim.o.signcolumn = "yes"
vim.o.scrolloff = 8
vim.o.sidescrolloff = 8
vim.o.splitright = true
vim.o.splitbelow = true
vim.o.mouse = "a"
vim.o.clipboard = "unnamedplus"
vim.o.updatetime = 250
vim.o.timeoutlen = 300

-- 补全 (Nvim 0.12 增强)
vim.o.completeopt = "menu,menuone,noselect"
vim.o.pumheight = 10
vim.o.pumblend = 10

-- 撤销持久化
vim.o.undofile = true
vim.o.undolevels = 10000

-- 禁用自动格式化
vim.g.autoformat = false

-- 关闭 LSP 日志 (clangd 会把大量正常 stderr 当 ERROR 写入, 导致 lsp.log 暴涨到上 GB)
-- 需要排查 LSP 问题时, 临时改成 "debug" 或 "warn" 再重启复现即可
vim.lsp.set_log_level("off")

-- 禁用一些内置插件加速启动
vim.g.loaded_gzip = 1
vim.g.loaded_tar = 1
vim.g.loaded_tarPlugin = 1
vim.g.loaded_zip = 1
vim.g.loaded_zipPlugin = 1
vim.g.loaded_getscript = 1
vim.g.loaded_getscriptPlugin = 1
vim.g.loaded_vimball = 1
vim.g.loaded_vimballPlugin = 1
vim.g.loaded_2html_plugin = 1
vim.g.loaded_logiPat = 1
vim.g.loaded_rrhelper = 1
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
vim.g.loaded_netrwSettings = 1
vim.g.loaded_netrwFileHandlers = 1

-- Nvim 0.12 特性
vim.env.NVIM_TUI_ENABLE_TRUE_COLOR = 1

-- ============================================================================
-- 原生 Statusline (Nvim 0.12)
-- ============================================================================
vim.o.laststatus = 3  -- 全局状态栏

-- vim.o.statusline = table.concat({
--   " %{v:lua.vim.fn.mode():upper()}",  -- 模式
--   " │ %f",                             -- 文件名
--   " %m%r",                             -- 修改/只读标志
--   "%=",                                -- 右对齐
--   "%{&filetype} ",                     -- 文件类型
--   "│ %l:%c ",                          -- 行:列
--   "│ %p%% ",                           -- 百分比
-- })

-- ============================================================================
-- 文件类型:*.inc = C++ 内联实现头(deal.II / mimir 的 .h + .inc 拆分写法)
-- ============================================================================
-- Neovim 默认把 *.inc 猜成 asm/pov/php 之类,于是 clang-format 和 clangd 都不认
-- 它。按内容判断,只有像 C++ 头的才改判,别的 .inc 走原来的猜测。
-- 必须注册在这里(init.lua 最先 require):filetype 探测发生在启动读缓冲区时,
-- 放进 lua/plugins/*.lua 会晚于它,`nvim foo.inc` 的第一个文件就识别错了。
vim.filetype.add({
  extension = {
    inc = function(_, bufnr)
      for _, line in ipairs(vim.api.nvim_buf_get_lines(bufnr, 0, 5, false)) do
        if line:match("^%s*#pragma") or line:match("^%s*#include") then
          return "cpp"
        end
      end
    end,
  },
})
