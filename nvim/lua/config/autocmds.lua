-- 自动命令配置
local autocmd = vim.api.nvim_create_autocmd
local augroup = vim.api.nvim_create_augroup

-- ============================================================================
-- 通用
-- ============================================================================

-- 高亮复制内容
autocmd("TextYankPost", {
  group = augroup("highlight_yank", { clear = true }),
  callback = function()
    vim.highlight.on_yank({ higroup = "IncSearch", timeout = 200 })
  end,
})

-- 自动回到上次编辑位置
autocmd("BufReadPost", {
  group = augroup("last_loc", { clear = true }),
  callback = function(event)
    local exclude = { "gitcommit" }
    local buf = event.buf
    if vim.tbl_contains(exclude, vim.bo[buf].filetype) or vim.b[buf].lazyvim_last_loc then
      return
    end
    vim.b[buf].lazyvim_last_loc = true
    local mark = vim.api.nvim_buf_get_mark(buf, '"')
    local lcount = vim.api.nvim_buf_line_count(buf)
    if mark[1] > 0 and mark[1] <= lcount then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- 关闭某些文件类型用 q
autocmd("FileType", {
  group = augroup("close_with_q", { clear = true }),
  pattern = {
    "help",
    "lspinfo",
    "man",
    "qf",
    "checkhealth",
  },
  callback = function(event)
    vim.bo[event.buf].buflisted = false
    vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = event.buf, silent = true })
  end,
})

-- o / O 时不要自动续注释
-- formatoptions 的 `o` 标志就是干这个的, 而 Neovim 自带的 ftplugin 基本都会加上它。
-- 这条 FileType autocmd 注册得比 runtime ftplugin 晚, 所以后执行, 能盖掉它们。
-- 注: 这里只摘 `o`; `r` (在注释里按回车续注释) 留着 —— 写 /** */ 块注释时通常是
-- 想要的。要是连回车也不想续, 把下面的 "o" 改成 "[or]"。
autocmd("FileType", {
  group = augroup("no_comment_continuation", { clear = true }),
  callback = function(event)
    vim.bo[event.buf].formatoptions = vim.bo[event.buf].formatoptions:gsub("o", "")
  end,
})

-- 自动创建目录
autocmd("BufWritePre", {
  group = augroup("auto_create_dir", { clear = true }),
  callback = function(event)
    if event.match:match("^%w%w+:[\\/][\\/]") then
      return
    end
    local file = vim.uv.fs_realpath(event.match) or event.match
    vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
  end,
})

-- ============================================================================
-- 科研相关文件类型
-- ============================================================================

-- LaTeX
autocmd("FileType", {
  group = augroup("latex_settings", { clear = true }),
  pattern = { "tex", "plaintex", "latex" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.spell = true
    vim.opt_local.spelllang = "en_us"
    -- K 恢复为快速移动 (覆盖 LSP hover)
    vim.keymap.set("n", "K", "5k", { buffer = true, silent = true })
  end,
})

-- Markdown
autocmd("FileType", {
  group = augroup("markdown_settings", { clear = true }),
  pattern = { "markdown" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.spell = true
    vim.opt_local.spelllang = "en_us"
    vim.opt_local.conceallevel = 2
  end,
})

-- Typst
autocmd("FileType", {
  group = augroup("typst_settings", { clear = true }),
  pattern = { "typst" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.spell = true
    vim.opt_local.spelllang = "en_us"
  end,
})

-- 注: Python 和 C/C++ 的缩进已统一使用全局设置 (2 空格, 见 config/options.lua)

-- ============================================================================
-- 终端
-- ============================================================================

autocmd("TermOpen", {
  group = augroup("terminal_settings", { clear = true }),
  callback = function()
    vim.opt_local.number = false
    vim.opt_local.relativenumber = false
    vim.opt_local.signcolumn = "no"
  end,
})
