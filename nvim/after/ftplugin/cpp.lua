-- C++ buffer-local 设置 —— 与 Google C++ Style 对齐
-- (项目的 .clang-format 才是权威;这里只是让编辑器"看起来"和它一致)

-- Google: 2 空格缩进,不用 Tab
vim.bo.expandtab = true
vim.bo.tabstop = 2
vim.bo.shiftwidth = 2
vim.bo.softtabstop = 2

-- 120 列,与 ~/.clang-format 及 complex_fluid 的 ColumnLimit 一致。
-- textwidth 让 gq / 注释自动换行落在 120,
-- colorcolumn 把那条线画出来,写的时候就知道要断。
vim.bo.textwidth = 120
vim.wo[0][0].colorcolumn = "120"

-- 注释续行:回车时自动补 * 和 ///,不自动折行代码(只折注释)
-- 没有 `o`: o/O 开新行时不续注释 (autocmds.lua 里对所有文件类型也摘了这个标志)
vim.bo.formatoptions = "crqlj"
vim.bo.commentstring = "// %s"

-- 尖括号匹配 (% 跳转 / 配对高亮 / < 自动配对) —— 见 lua/config/cpp-brackets.lua
pcall(function() require("config.cpp-brackets").setup_buffer(0) end)
