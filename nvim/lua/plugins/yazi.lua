-- yazi.nvim 文件管理器
local ok, yazi = pcall(require, "yazi")
if not ok then return end

yazi.setup({
  open_for_directories = false,
  keymaps = {
    show_help = "<F1>",
  },
})

-- 快捷键
vim.keymap.set("n", "<leader>-", "<cmd>Yazi<cr>", { desc = "[Yazi] Open at current file" })
vim.keymap.set("n", "<leader>fY", "<cmd>Yazi cwd<cr>", { desc = "[Yazi] Open at cwd" })
