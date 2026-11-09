-- ============================================================================
-- bufferline · horror tabs (墓場)
-- skull close button · blood-drop modified marker · "クリプト" (crypt) header
--   above neo-tree.
-- Icons are standard Nerd Font codepoints (skull U+EF0E / drop U+F043),
--   byte-escaped so the editor can't strip them; rendered by your terminal font.
--
-- 配色不再写死: 色值全部从 config.palette 取, 换主题后跟着重刷 (原先是一份
-- blood-d 的酒红/暗紫常量表, 编辑区换成 ef-dark 之后标签栏还留在旧配色里)。
-- 版式和图标不受影响 —— 变的只有颜色从哪来。
-- ============================================================================
local ok, bufferline = pcall(require, "bufferline")
if not ok then return end

local P = require("config.palette")

vim.opt.showtabline = 2

local opts = {
  mode = "buffers",

  -- 关掉 themable。它默认是 true, 意思是 bufferline 把自己所有高亮组 (含下面
  -- highlights 里我们指定的) 都用 `default = true` 写出去 —— 而 `:highlight
  -- default` 遇到主题已经显式定义过的组就直接跳过。
  --
  -- 后果: 凡是自带 bufferline 集成的主题 (tokyonight / catppuccin / rose-pine
  -- 那些) 都会把我们这份配色顶掉一部分, 而 ef-themes 和 colors/ 下的自定义主题
  -- 没有集成, 我们的就生效了 —— 表现出来就是"换某些主题标签栏配色对不上"。
  -- 实测 tokyonight 下 BufferLineIndicatorSelected 就一直是它自己的 #6183bb。
  --
  -- 设成 false = 我们的配色是最终值, 无论主题带不带集成都一样。颜色本来就来自
  -- 主题 (config.palette), 只是由这里统一分配到各个角色上
  themable = false,

  separator_style = "slant", -- 开透明底时会被换成 "thin", 见文件末尾
  always_show_bufferline = true,
  show_buffer_close_icons = true,
  show_close_icon = false,
  buffer_close_icon = "\238\188\142",  -- skull U+EF0E: close
  modified_icon = "\239\129\131",      -- blood drop U+F043: unsaved
  close_icon = "\238\188\142",         -- skull
  left_trunc_marker = "\239\129\147",  -- U+F053
  right_trunc_marker = "\239\129\148", -- U+F054
  diagnostics = "nvim_lsp",
  diagnostics_indicator = function(_, _, diag)
    local s = {}
    if diag.error then s[#s + 1] = " " .. diag.error end
    if diag.warning then s[#s + 1] = " " .. diag.warning end
    return table.concat(s, " ")
  end,
  indicator = { icon = "▎", style = "icon" },
  offsets = {
    {
      filetype = "neo-tree",
      text = "\238\188\142  クリプト",  -- ☠ crypt
      text_align = "center",
      separator = true,
      highlight = "Directory",
    },
  },
}

-- 角色分配与原来一致, 只是色值换成了主题的:
--   底色=编辑区背景 · 选中页=高亮行底 · 指示条/修改标记=强调色 · 诊断=语义色
local function highlights(c)
  -- 用 bg_panel 而不是 bg: 主题若自己把 Normal 设成透明, c.bg 是 "NONE", 整条
  -- 标签栏就只剩终端背景 —— 换什么主题都长一个样。bg_panel 平时是主题的真实底色,
  -- 只有明确开了 <leader>ub 的全局透明时才变 "NONE"。分工见 config/palette.lua
  local base = c.bg_panel -- 标签栏底色, 与编辑区同一层
  local high = c.bg_sel   -- 选中标签的底色

  -- ⚠ slant 和透明底不兼容, 所以下面 setup 里会连分隔符样式一起换掉。
  --
  -- slant 的分隔符是 U+E0BC/U+E0BA 那对实心三角 (bufferline/constants.lua),
  -- 画法是"三角填 fg, 剩下半格留 bg"。bufferline 自己的约定是 fg = 标签栏底色、
  -- bg = 这个标签自己的底色 (见 bufferline/config.lua 的 separator_selected),
  -- 斜边就是这两块色的交界。
  --
  -- 问题出在: bg = "NONE" 是"透出终端", 但 fg = "NONE" 不是 —— 它是"默认前景色",
  -- 也就是一片浅灰。于是透明时三角没法画成环境色, 要么是灰三角, 要么指定个颜色
  -- 变成一个个实心彩色楔子, 两种都比不透明时难看得多。
  --
  -- 换成 thin 就没这个问题: 分隔符是 "▏" 细线, 一根线用边框色画出来正好。
  -- 附带的好处是 slant 下 bufferline 会跳过指示条 (ui.lua 的 add_indicator 开头
  -- 就 return), 换成 thin 之后选中标签那根 ▎ 回来了 —— 底色透明之后正需要它来
  -- 标"当前在哪一页"
  local sep = (base == "NONE") and c.border or base

  return {
    fill                  = { bg = base },
    background            = { fg = c.comment, bg = base },
    buffer_visible        = { fg = c.fg_dim, bg = base },
    buffer_selected       = { fg = c.fg_bright, bg = high, bold = true, italic = false },
    numbers_selected      = { fg = c.accent2, bg = high },
    separator             = { fg = sep, bg = base },
    separator_visible     = { fg = sep, bg = base },
    separator_selected    = { fg = sep, bg = high },
    indicator_selected    = { fg = c.accent, bg = high },
    indicator_visible     = { fg = base, bg = base },
    modified              = { fg = c.changed, bg = base },
    modified_visible      = { fg = c.changed, bg = base },
    modified_selected     = { fg = c.changed, bg = high },
    close_button          = { fg = c.comment, bg = base },
    close_button_visible  = { fg = c.comment, bg = base },
    close_button_selected = { fg = c.red, bg = high },
    duplicate             = { fg = c.comment, bg = base, italic = true },
    duplicate_selected    = { fg = c.accent2, bg = high, italic = true },
    error_selected        = { fg = c.error, bg = high, bold = true },
    warning_selected      = { fg = c.warn, bg = high, bold = true },
    info_selected         = { fg = c.info, bg = high, bold = true },
    diagnostic_selected   = { fg = c.error, bg = high, bold = true },
  }
end

-- bufferline 的高亮只在 setup 时算一次, 所以换主题得整份重设一遍
P.on_change(function(c)
  -- 分隔符样式跟着透明状态走, 原因见 highlights() 里那段
  opts.separator_style = (c.bg_panel == "NONE") and "thin" or "slant"
  bufferline.setup({ options = opts, highlights = highlights(c) })
end)
