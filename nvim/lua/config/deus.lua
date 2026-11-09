-- nvim-deus 的 LaTeX 补充：使用原主题调色板，适配当前 Treesitter capture。
local M = {}
local original

local highlights = {
  -- deus 没有定义现代浮窗组，原来继承了 Nvim 默认的近黑色 #07080d。
  -- 正文仍保留 #2c323b；浮窗与补全只提亮为相邻的蓝灰色。
  NormalFloat = { fg = "#ebdbb2", bg = "#303640" },
  FloatBorder = { fg = "#697484", bg = "#303640" },
  FloatTitle = { fg = "#c678dd", bg = "#303640", bold = true },
  FloatFooter = { fg = "#928374", bg = "#303640" },
  Pmenu = { fg = "#ebdbb2", bg = "#303640" },
  PmenuSel = { fg = "#ebdbb2", bg = "#465362", bold = true },
  PmenuSbar = { bg = "#303640" },
  PmenuThumb = { bg = "#626c79" },
  NonText = { fg = "#5f6976" },

  -- 用明显的紫色块和亮字标出匹配位置，同时保持与正文的区分。
  MatchParen = { fg = "#fff5ff", bg = "#74518e", bold = true, underline = true },

  ["@function.latex"] = { fg = "#c678dd" },
  ["@function.macro.latex"] = { fg = "#c678dd" },
  ["@module.latex"] = { fg = "#b293bf", italic = true },
  ["@label.latex"] = { fg = "#83a598" },
  ["@keyword.import.latex"] = { fg = "#fe8019" },
  ["@keyword.conditional.latex"] = { fg = "#fb4934" },
  ["@keyword.directive.latex"] = { fg = "#b293bf" },

  ["@markup.math.latex"] = { fg = "#f4c069" },
  ["@operator.latex"] = { fg = "#a8d5e2" },
  ["@number.latex"] = { fg = "#fe8019" },
  ["@constant.latex"] = { fg = "#fe8019" },
  ["@punctuation.bracket.latex"] = { fg = "#9b9eaa" },
  ["@punctuation.delimiter.latex"] = { fg = "#a8d5e2" },
  ["@punctuation.special.latex"] = { fg = "#c678dd" },
  ["@variable.parameter.latex"] = { fg = "#d5c4a1" },

  ["@markup.heading.latex"] = { fg = "#f4c069", bold = true },
  ["@markup.heading.1.latex"] = { fg = "#f4c069", bold = true },
  ["@markup.heading.2.latex"] = { fg = "#fabd2f", bold = true },
  ["@markup.heading.3.latex"] = { fg = "#fabd2f", bold = true },
  ["@markup.heading.4.latex"] = { fg = "#98c379", bold = true },
  ["@markup.heading.5.latex"] = { fg = "#a8d5e2", bold = true },
  ["@markup.heading.6.latex"] = { fg = "#c678dd", bold = true },
  ["@markup.strong.latex"] = { bold = true },
  ["@markup.italic.latex"] = { italic = true },
  ["@markup.link.latex"] = { fg = "#49a0f0" },
  ["@markup.link.url.latex"] = { fg = "#49a0f0", underline = true },
  ["@string.latex"] = { fg = "#98c379" },
  ["@string.special.path.latex"] = { fg = "#98c379" },
  ["@string.regexp.latex"] = { fg = "#98c379" },
  ["@comment.latex"] = { link = "Comment" },
}

-- VimTeX 的语法回退也使用同一套层次，不修改全局的 Number/Function 等代码组。
local tex_links = {
  texCmd = "@function.latex",
  texCmdPart = "@module.latex",
  texEnvArgName = "@label.latex",
  texMathEnvArgName = "@label.latex",
  texMathZone = "@markup.math.latex",
  texMathRegion = "@markup.math.latex",
  texMathRegionX = "@markup.math.latex",
  texMathRegionXX = "@markup.math.latex",
  texMathSub = "@markup.math.latex",
  texMathSuper = "@markup.math.latex",
  texMathCmd = "@function.latex",
  texMathSymbol = "@function.latex",
  texMathOper = "@operator.latex",
  texMathDelim = "@punctuation.delimiter.latex",
  texMathMatcher = "@punctuation.delimiter.latex",
  texDelim = "@punctuation.bracket.latex",
  texRefArg = "@markup.link.latex",
  texFileArg = "@string.special.path.latex",
  texPartArgTitle = "@markup.heading.3.latex",
  texTitleArg = "@markup.heading.1.latex",
  texOpt = "@variable.parameter.latex",
  texComment = "Comment",
}
for name, target in pairs(tex_links) do
  highlights[name] = { link = target }
end

function M.apply()
  if vim.g.colors_name ~= "deus" then return end
  if not original then
    original = {}
    for name in pairs(highlights) do
      original[name] = vim.api.nvim_get_hl(0, { name = name, link = true })
    end
  end
  for name, definition in pairs(highlights) do
    vim.api.nvim_set_hl(0, name, definition)
  end
end

local function restore()
  if not original then return end
  for name, definition in pairs(original) do
    vim.api.nvim_set_hl(0, name, definition)
  end
  original = nil
end

function M.setup()
  local group = vim.api.nvim_create_augroup("deus_highlights", { clear = true })
  -- 在下一个主题加载前撤销，避免覆盖其它主题自己的 LaTeX 和 MatchParen 配色。
  vim.api.nvim_create_autocmd("ColorSchemePre", { group = group, callback = restore })
  vim.api.nvim_create_autocmd("ColorScheme", {
    group = group,
    pattern = "deus",
    callback = M.apply,
  })
  M.apply()
end

return M
