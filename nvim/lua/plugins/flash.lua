-- flash.nvim 快速跳转
local ok, flash = pcall(require, "flash")
if not ok then return end

flash.setup({
  modes = {
    search = { enabled = false },
    char = { enabled = true },
  },
})

-- 跳转标签配色 · 跟随主题
-- flash 默认把 FlashLabel link 到 Substitute, backdrop link 到 Comment。
-- Substitute 在不少主题里跟 Search 一个色, 跳转标签和搜索高亮就分不开了 ——
-- 标签是要"一眼扫到"的东西, 这里给它主题里最扎眼的那个色 (error 红/粉) 加反白底。
require("config.palette").on_change(function(c)
  local set = vim.api.nvim_set_hl
  set(0, "FlashBackdrop", { fg = c.comment })
  set(0, "FlashLabel",    { fg = c.bg_solid, bg = c.error, bold = true })
  set(0, "FlashMatch",    { fg = c.fg_bright, bg = c.bg_visual })
  set(0, "FlashCurrent",  { fg = c.bg_solid, bg = c.accent, bold = true })
  set(0, "FlashPrompt",   { fg = c.fg, bg = c.bg_dim })
  set(0, "FlashPromptIcon", { fg = c.accent })
end)

-- 快捷键
vim.keymap.set({ "n", "x", "o" }, "<leader><leader>s", function()
  flash.jump()
end, { desc = "[Flash] Jump" })

vim.keymap.set({ "n", "x", "o" }, "<leader><leader>S", function()
  flash.treesitter()
end, { desc = "[Flash] Treesitter" })
