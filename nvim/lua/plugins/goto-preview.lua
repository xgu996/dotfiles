-- goto-preview · 浮窗预览定义/实现/类型 (不离开当前文件)
-- 用途：光标停在别处定义的函数上，弹出浮窗查看其完整源码、签名、参数，
--       可在浮窗内滚动/跳转，看完按 gpc 关掉，光标不跳走。
local ok, gp = pcall(require, "goto-preview")
if not ok then return end

gp.setup({
  width = 120,
  height = 22,
  border = "rounded",
  default_mappings = false,   -- 自定义键位，见下
  resizing_mappings = true,   -- 浮窗内可 <C-w>+/- 等调整大小
  focus_on_open = true,       -- 打开即聚焦浮窗
  dismiss_on_move = false,    -- 移动光标不自动关（方便阅读）
  force_close = true,
  bufhidden = "wipe",
  stack_floating_preview_windows = true,  -- 可层叠预览
  preview_window_title = { enable = true, position = "left" },
})

local map = vim.keymap.set
map("n", "gpd", gp.goto_preview_definition,      { desc = "Peek 定义" })
map("n", "gpt", gp.goto_preview_type_definition, { desc = "Peek 类型定义" })
map("n", "gpi", gp.goto_preview_implementation,  { desc = "Peek 实现" })
map("n", "gpD", gp.goto_preview_declaration,     { desc = "Peek 声明" })
map("n", "gpc", gp.close_all_win,                { desc = "关闭所有预览窗" })
