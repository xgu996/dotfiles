-- markview.nvim Markdown 预览
local ok, markview = pcall(require, "markview")
if not ok then return end

markview.setup({
  modes = { "n", "i", "no", "c" },
  hybrid_modes = { "i" },
  callbacks = {
    on_enable = function(_, win)
      vim.wo[win].conceallevel = 2
      vim.wo[win].concealcursor = "nc"
    end,
  },
})

-- ============================================================================
-- Markdown 渲染配色 · 跟随主题
--
-- markview 自带一套 dynamic 高亮, 但它是在 setup 时按当时的主题算好写死的, 换主题
-- 不会重算 —— 标题的彩条底色会一直停在上一套主题上。这里按层级用 palette 的
-- rainbow 序列重画, 每次换主题重刷。
--
-- 标题用"彩色前景 + 同色系暗底"的横条: 底色由该层的主题色往背景压 (blend), 所以
-- 明暗主题都不会糊。
-- ============================================================================
local P = require("config.palette")

P.on_change(function(c)
  local set = vim.api.nvim_set_hl
  local dark = vim.o.background == "dark"

  -- 把强调色压向背景, 得到一条不抢戏的底。暗色主题往黑压, 亮色主题往白提
  local function band(color)
    return dark and P.darken(color, 0.72) or P.lighten(color, 0.72)
  end

  for i = 1, 6 do
    local color = c.rainbow[((i - 1) % #c.rainbow) + 1]
    set(0, "MarkviewHeading" .. i,       { fg = color, bg = band(color), bold = true })
    set(0, "MarkviewHeading" .. i .. "Sign", { fg = color })
    -- setext / 前缀符号那一段用同色但不铺底
    set(0, "MarkviewHeading" .. i .. "Corner", { fg = band(color), bg = band(color) })
  end

  set(0, "MarkviewCode",        { bg = c.bg_alt })
  set(0, "MarkviewCodeInfo",    { fg = c.comment, bg = c.bg_alt, italic = true })
  set(0, "MarkviewInlineCode",  { fg = c.accent3, bg = c.bg_alt })
  set(0, "MarkviewBlockQuoteDefault", { fg = c.comment })
  set(0, "MarkviewBlockQuoteNote",    { fg = c.info })
  set(0, "MarkviewBlockQuoteOk",      { fg = c.added })
  set(0, "MarkviewBlockQuoteWarn",    { fg = c.warn })
  set(0, "MarkviewBlockQuoteError",   { fg = c.error })
  set(0, "MarkviewBlockQuoteSpecial", { fg = c.accent2 })
  set(0, "MarkviewListItemMinus", { fg = c.accent })
  set(0, "MarkviewListItemPlus",  { fg = c.accent2 })
  set(0, "MarkviewListItemStar",  { fg = c.accent3 })
  set(0, "MarkviewCheckboxChecked",   { fg = c.added })
  set(0, "MarkviewCheckboxUnchecked", { fg = c.comment })
  set(0, "MarkviewCheckboxPending",   { fg = c.warn })
  set(0, "MarkviewHyperlink",   { fg = c.info, underline = true })
  set(0, "MarkviewImageLink",   { fg = c.accent2, underline = true })
  set(0, "MarkviewEmail",       { fg = c.info, underline = true })
  set(0, "MarkviewTableHeader", { fg = c.fg_bright, bold = true })
  set(0, "MarkviewTableBorder", { fg = c.border })
  set(0, "MarkviewGradient1",   { fg = c.comment })
  set(0, "MarkviewGradient10",  { fg = c.fg_bright })
end)
