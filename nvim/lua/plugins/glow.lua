-- glow.nvim Markdown 终端预览
local ok, glow = pcall(require, "glow")
if not ok then return end

glow.setup({
  border = "rounded",
  width = 120,
  height_ratio = 0.8,
  width_ratio = 0.8,
})

-- 快捷键
vim.keymap.set("n", "<leader>mp", "<cmd>Glow<cr>", { desc = "Markdown Preview (Glow)" })
