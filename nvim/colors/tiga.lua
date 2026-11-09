-- ============================================================================
-- Ultraman Tiga · Multi Type (迪迦 复合型) — 自制配色
-- 参考原型：银色机体 + 红与紫的身体线条 + 翡翠绿色计时器 + 天空型蓝
-- 明亮、英雄、多彩；暗底让银色与线条色彩浮起
-- ============================================================================

vim.cmd("highlight clear")
if vim.fn.exists("syntax_on") == 1 then
  vim.cmd("syntax reset")
end
vim.o.background = "dark"
vim.g.colors_name = "tiga"

-- ---- 调色板 -------------------------------------------------------------
local c = {
  bg        = "#0e1017", -- 冷钢暗底（让银色浮起）
  bg_dark   = "#090a10", -- 更深：浮窗/侧栏底
  bg_high   = "#161a24", -- 高亮行 / 折叠
  bg_sel    = "#233047", -- Visual 选区（钢蓝）
  bg_float  = "#111420", -- 浮动窗口
  bg_menu   = "#131725", -- 补全菜单
  border    = "#2c3650", -- 边框（钢蓝灰）
  indent    = "#232a3c", -- 缩进线

  fg        = "#d4dbe2", -- 银色机体：主前景
  fg_dark   = "#8a95a8", -- 次前景
  silver_hi = "#eef2f5", -- 亮银高光
  comment   = "#5a6478", -- 注释

  red       = "#e83b3b", -- 迪迦红线条
  crimson   = "#c62828", -- 深红
  purple    = "#9d6cff", -- 迪迦紫线条：关键字
  violet    = "#b992ff", -- 亮紫
  green     = "#2fd6a0", -- 翡翠计时器：字符串
  emerald   = "#25b98a", -- 深绿
  blue      = "#4aa3e0", -- 天空型蓝：类型
  cyan      = "#46c6d8", -- 青
  amber     = "#e0b040", -- 琥珀：警告/常量点缀
}

-- 透明背景开关（用户要求：暗色透明）。想要实心底改成 false 即可。
local transparent = false
local nbg = transparent and "NONE" or c.bg

local function hl(group, opts)
  vim.api.nvim_set_hl(0, group, opts)
end

-- ---- 编辑器 UI ----------------------------------------------------------
hl("Normal",        { fg = c.fg, bg = nbg })
hl("NormalNC",      { fg = c.fg, bg = nbg })
hl("NormalFloat",   { fg = c.fg, bg = c.bg_float })
hl("FloatBorder",   { fg = c.border, bg = c.bg_float })
hl("FloatTitle",    { fg = c.green, bg = c.bg_float, bold = true })
hl("ColorColumn",   { bg = c.bg_high })
hl("Cursor",        { fg = c.bg, bg = c.green })
hl("CursorLine",    { bg = c.bg_high })
hl("CursorColumn",  { bg = c.bg_high })
hl("CursorLineNr",  { fg = c.green, bold = true })
hl("LineNr",        { fg = "#3a4560" })
hl("SignColumn",    { bg = nbg })
hl("Folded",        { fg = c.violet, bg = c.bg_high })
hl("FoldColumn",    { fg = c.comment, bg = nbg })
hl("VertSplit",     { fg = c.border })
hl("WinSeparator",  { fg = c.border })
hl("Visual",        { bg = c.bg_sel })
hl("VisualNOS",     { bg = c.bg_sel })
hl("Search",        { fg = c.bg, bg = c.green, bold = true })
hl("IncSearch",     { fg = c.bg, bg = c.red, bold = true })
hl("CurSearch",     { fg = c.bg, bg = c.red, bold = true })
hl("MatchParen",    { fg = c.green, bold = true, underline = true })
hl("NonText",       { fg = "#2a3040" })
hl("Whitespace",    { fg = "#202634" })
hl("SpecialKey",    { fg = "#2a3040" })
hl("EndOfBuffer",   { fg = "#202634" })
hl("Directory",     { fg = c.purple, bold = true })
hl("Title",         { fg = c.green, bold = true })
hl("ErrorMsg",      { fg = c.red, bold = true })
hl("WarningMsg",    { fg = c.amber })
hl("ModeMsg",       { fg = c.fg })
hl("MoreMsg",       { fg = c.green })
hl("Question",      { fg = c.green })
hl("WildMenu",      { fg = c.bg, bg = c.purple })
hl("QuickFixLine",  { bg = c.bg_sel, bold = true })
hl("Conceal",       { fg = c.comment })

-- 状态栏 / 标签栏
hl("StatusLine",    { fg = c.fg, bg = c.bg_high })
hl("StatusLineNC",  { fg = c.comment, bg = c.bg_dark })
hl("TabLine",       { fg = c.fg_dark, bg = c.bg_dark })
hl("TabLineFill",   { bg = c.bg_dark })
hl("TabLineSel",    { fg = c.green, bg = c.bg, bold = true })
hl("WinBar",        { fg = c.fg, bg = c.bg })
hl("WinBarNC",      { fg = c.comment, bg = c.bg })

-- 补全菜单
hl("Pmenu",         { fg = c.fg, bg = c.bg_menu })
hl("PmenuSel",      { fg = c.bg, bg = c.purple, bold = true })
hl("PmenuSbar",     { bg = c.bg_menu })
hl("PmenuThumb",    { bg = c.purple })
hl("PmenuKind",     { fg = c.blue, bg = c.bg_menu })
hl("PmenuKindSel",  { fg = c.bg, bg = c.purple })
hl("PmenuExtra",    { fg = c.comment, bg = c.bg_menu })
hl("PmenuExtraSel", { fg = c.bg, bg = c.purple })

-- ---- 语法（银底 + 红/紫/绿/蓝多彩）------------------------------------
hl("Comment",       { fg = c.comment, italic = true })
hl("Constant",      { fg = c.amber })
hl("String",        { fg = c.green })
hl("Character",     { fg = c.green })
hl("Number",        { fg = c.red })
hl("Boolean",       { fg = c.red, bold = true })
hl("Float",         { fg = c.red })
hl("Identifier",    { fg = c.fg })
hl("Function",      { fg = c.silver_hi, bold = true })
hl("Statement",     { fg = c.purple, bold = true })
hl("Conditional",   { fg = c.purple, bold = true })
hl("Repeat",        { fg = c.purple, bold = true })
hl("Label",         { fg = c.violet })
hl("Operator",      { fg = c.red })
hl("Keyword",       { fg = c.purple, bold = true })
hl("Exception",     { fg = c.red, bold = true })
hl("PreProc",       { fg = c.cyan })
hl("Include",       { fg = c.cyan })
hl("Define",        { fg = c.cyan })
hl("Macro",         { fg = c.cyan })
hl("Type",          { fg = c.blue })
hl("StorageClass",  { fg = c.blue, bold = true })
hl("Structure",     { fg = c.blue })
hl("Typedef",       { fg = c.blue })
hl("Special",       { fg = c.violet })
hl("SpecialChar",   { fg = c.amber })
hl("Tag",           { fg = c.red })
hl("Delimiter",     { fg = c.fg_dark })
hl("SpecialComment",{ fg = c.violet, italic = true })
hl("Debug",         { fg = c.red })
hl("Underlined",    { fg = c.blue, underline = true })
hl("Error",         { fg = c.red, bold = true })
hl("Todo",          { fg = c.bg, bg = c.green, bold = true })

-- ---- Treesitter ---------------------------------------------------------
hl("@variable",             { fg = c.fg })
hl("@variable.builtin",     { fg = c.red, italic = true })
hl("@variable.parameter",   { fg = c.violet })
hl("@variable.member",      { fg = c.fg_dark })
hl("@constant",             { fg = c.amber })
hl("@constant.builtin",     { fg = c.amber, bold = true })
hl("@constant.macro",       { fg = c.cyan })
hl("@module",               { fg = c.fg_dark })
hl("@string",               { fg = c.green })
hl("@string.escape",        { fg = c.amber })
hl("@string.special",       { fg = c.amber })
hl("@character",            { fg = c.green })
hl("@number",               { fg = c.red })
hl("@boolean",              { fg = c.red, bold = true })
hl("@function",             { fg = c.silver_hi, bold = true })
hl("@function.builtin",     { fg = c.silver_hi })
hl("@function.call",        { fg = c.silver_hi })
hl("@function.method",      { fg = c.silver_hi })
hl("@constructor",          { fg = c.blue })
hl("@keyword",              { fg = c.purple, bold = true })
hl("@keyword.function",     { fg = c.purple, bold = true })
hl("@keyword.return",       { fg = c.red, bold = true })
hl("@keyword.operator",     { fg = c.red })
hl("@keyword.import",       { fg = c.cyan })
hl("@operator",             { fg = c.red })
hl("@type",                 { fg = c.blue })
hl("@type.builtin",         { fg = c.blue, italic = true })
hl("@property",             { fg = c.cyan })
hl("@field",                { fg = c.cyan })
hl("@parameter",            { fg = c.violet })
hl("@punctuation",          { fg = c.fg_dark })
hl("@punctuation.bracket",  { fg = c.comment })
hl("@punctuation.delimiter",{ fg = c.fg_dark })
hl("@punctuation.special",  { fg = c.green })
hl("@comment",              { fg = c.comment, italic = true })
hl("@tag",                  { fg = c.red })
hl("@tag.attribute",        { fg = c.amber })
hl("@tag.delimiter",        { fg = c.fg_dark })
hl("@markup.heading",       { fg = c.green, bold = true })
hl("@markup.strong",        { fg = c.red, bold = true })
hl("@markup.italic",        { fg = c.violet, italic = true })
hl("@markup.link",          { fg = c.blue, underline = true })
hl("@markup.raw",           { fg = c.green })
hl("@markup.list",          { fg = c.purple })
hl("@diff.plus",            { fg = c.green })
hl("@diff.minus",           { fg = c.red })

-- ---- LSP / 诊断 ---------------------------------------------------------
hl("DiagnosticError",       { fg = c.red })
hl("DiagnosticWarn",        { fg = c.amber })
hl("DiagnosticInfo",        { fg = c.blue })
hl("DiagnosticHint",        { fg = c.violet })
hl("DiagnosticOk",          { fg = c.green })
hl("DiagnosticUnderlineError", { undercurl = true, sp = c.red })
hl("DiagnosticUnderlineWarn",  { undercurl = true, sp = c.amber })
hl("DiagnosticUnderlineInfo",  { undercurl = true, sp = c.blue })
hl("DiagnosticUnderlineHint",  { undercurl = true, sp = c.violet })
hl("DiagnosticVirtualTextError", { fg = c.red, bg = "#1c0f12" })
hl("DiagnosticVirtualTextWarn",  { fg = c.amber, bg = "#1b1608" })
hl("DiagnosticVirtualTextInfo",  { fg = c.blue, bg = "#0c1520" })
hl("DiagnosticVirtualTextHint",  { fg = c.violet, bg = "#150f20" })
hl("LspReferenceText",      { bg = c.bg_sel })
hl("LspReferenceRead",      { bg = c.bg_sel })
hl("LspReferenceWrite",     { bg = c.bg_sel, bold = true })
hl("LspInlayHint",          { fg = "#5a6478", bg = c.bg_high, italic = true })
hl("LspSignatureActiveParameter", { fg = c.green, bold = true })

-- ---- Git / diff ---------------------------------------------------------
hl("DiffAdd",       { bg = "#0f1e18" })
hl("DiffChange",    { bg = "#1a1608" })
hl("DiffDelete",    { fg = c.crimson, bg = "#1e0d11" })
hl("DiffText",      { bg = "#2a2210", bold = true })
hl("Added",         { fg = c.green })
hl("Changed",       { fg = c.amber })
hl("Removed",       { fg = c.red })
hl("GitSignsAdd",       { fg = c.green })
hl("GitSignsChange",    { fg = c.amber })
hl("GitSignsDelete",    { fg = c.red })
hl("GitSignsAddNr",     { fg = c.green })
hl("GitSignsChangeNr",  { fg = c.amber })
hl("GitSignsDeleteNr",  { fg = c.red })

-- ---- Neo-tree -----------------------------------------------------------
hl("NeoTreeNormal",       { fg = c.fg, bg = c.bg_dark })
hl("NeoTreeNormalNC",     { fg = c.fg, bg = c.bg_dark })
hl("NeoTreeEndOfBuffer",  { fg = c.bg_dark, bg = c.bg_dark })
hl("NeoTreeWinSeparator", { fg = c.border, bg = c.bg_dark })
hl("NeoTreeRootName",     { fg = c.green, bold = true })
hl("NeoTreeDirectoryName",{ fg = c.purple })
hl("NeoTreeDirectoryIcon",{ fg = c.purple })
hl("NeoTreeFileName",     { fg = c.fg })
hl("NeoTreeFileIcon",     { fg = c.blue })
hl("NeoTreeIndentMarker", { fg = c.indent })
hl("NeoTreeGitAdded",     { fg = c.green })
hl("NeoTreeGitModified",  { fg = c.amber })
hl("NeoTreeGitDeleted",   { fg = c.red })
hl("NeoTreeGitUntracked", { fg = c.violet })
hl("NeoTreeGitConflict",  { fg = c.red, bold = true })
hl("NeoTreeGitIgnored",   { fg = c.comment })
hl("NeoTreeCursorLine",   { bg = c.bg_high })
hl("NeoTreeFloatBorder",  { fg = c.border, bg = c.bg_float })
hl("NeoTreeTitleBar",     { fg = c.bg, bg = c.purple, bold = true })

-- ---- blink.cmp ----------------------------------------------------------
hl("BlinkCmpMenu",            { fg = c.fg, bg = c.bg_menu })
hl("BlinkCmpMenuBorder",      { fg = c.border, bg = c.bg_menu })
hl("BlinkCmpMenuSelection",   { fg = c.bg, bg = c.purple, bold = true })
hl("BlinkCmpLabel",           { fg = c.fg })
hl("BlinkCmpLabelMatch",      { fg = c.green, bold = true })
hl("BlinkCmpKind",            { fg = c.blue })
hl("BlinkCmpDoc",             { fg = c.fg, bg = c.bg_float })
hl("BlinkCmpDocBorder",       { fg = c.border, bg = c.bg_float })
hl("BlinkCmpGhostText",       { fg = c.comment, italic = true })

-- ---- fzf-lua ------------------------------------------------------------
hl("FzfLuaNormal",      { fg = c.fg, bg = c.bg_float })
hl("FzfLuaBorder",      { fg = c.border, bg = c.bg_float })
hl("FzfLuaTitle",       { fg = c.green, bold = true })
hl("FzfLuaCursorLine",  { bg = c.bg_sel })

-- ---- flash.nvim ---------------------------------------------------------
hl("FlashLabel",    { fg = c.bg, bg = c.red, bold = true })
hl("FlashMatch",    { fg = c.bg, bg = c.green })
hl("FlashCurrent",  { fg = c.bg, bg = c.violet })

-- ---- which-key ----------------------------------------------------------
hl("WhichKey",          { fg = c.green })
hl("WhichKeyGroup",     { fg = c.purple })
hl("WhichKeyDesc",      { fg = c.fg })
hl("WhichKeySeparator", { fg = c.comment })
hl("WhichKeyFloat",     { bg = c.bg_float })
hl("WhichKeyBorder",    { fg = c.border, bg = c.bg_float })

-- ---- 其它 ---------------------------------------------------------------
hl("SmoothCursor",  { fg = c.green })
hl("SpellBad",      { undercurl = true, sp = c.red })
hl("SpellCap",      { undercurl = true, sp = c.amber })
hl("SpellRare",     { undercurl = true, sp = c.violet })
hl("SpellLocal",    { undercurl = true, sp = c.blue })
