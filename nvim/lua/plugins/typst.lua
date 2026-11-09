-- Typst 配置

-- typst.vim 基础支持
vim.g.typst_pdf_viewer = "skim"

-- typst-preview.nvim
local ok, typst_preview = pcall(require, "typst-preview")
if ok then
  typst_preview.setup({
    open_cmd = "open -a Skim %s",
  })

  -- 快捷键
  vim.keymap.set("n", "<leader>tp", "<cmd>TypstPreview<cr>", { desc = "[Typst] Preview" })
  vim.keymap.set("n", "<leader>tw", "<cmd>TypstWatch<cr>", { desc = "[Typst] Watch" })
end
