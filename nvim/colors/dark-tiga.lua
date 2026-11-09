-- ============================================================================
-- Dark Tiga (黑暗迪迦 / ティガダーク) — 自制配色
-- 参考原型：漆黑机体 + 枪铁灰金属纹路 + 唯一的猩红色计时器
-- 忠于「黑暗巨人」本体：近乎单色的黑 / 钢银 / 一点红
-- ============================================================================

vim.cmd("highlight clear")
if vim.fn.exists("syntax_on") == 1 then
  vim.cmd("syntax reset")
end
vim.o.background = "dark"
vim.g.colors_name = "dark-tiga"

-- ---- 调色板 -------------------------------------------------------------
local c = {
  bg        = "#08090a", -- 漆黑机体
  bg_dark   = "#050506", -- 更深：浮窗/侧栏底
  bg_high   = "#0f1214", -- 高亮行 / 折叠
  bg_sel    = "#1b2226", -- Visual 选区（枪铁灰）
  bg_float  = "#0b0d0e", -- 浮动窗口
  bg_menu   = "#0d1012", -- 补全菜单
  gunmetal  = "#2c3539", -- 枪铁灰：边框/纹路
  gun_light = "#3a464b", -- 缩进线

  steel_dim = "#4a565c", -- 暗钢：注释/行号
  steel     = "#7f8c93", -- 钢灰：次前景/标点
  silver    = "#a7b3b9", -- 银灰：主前景
  silver_hi = "#cdd6da", -- 亮银：函数/标题
  steel_cy  = "#6f9aa5", -- 冷钢青：字符串/类型（金属反光）

  red       = "#e02a24", -- 猩红计时器：唯一强调色
  red_hi    = "#ff453a", -- 亮红：光标/搜索
  red_dim   = "#8f2420", -- 深红
  brass     = "#c9a227", -- 暗黄铜：仅用于警告（可读性）
}

local function hl(group, opts)
  vim.api.nvim_set_hl(0, group, opts)
end

-- ---- 编辑器 UI ----------------------------------------------------------
hl("Normal",        { fg = c.silver, bg = c.bg })
hl("NormalNC",      { fg = c.silver, bg = c.bg })
hl("NormalFloat",   { fg = c.silver, bg = c.bg_float })
hl("FloatBorder",   { fg = c.gunmetal, bg = c.bg_float })
hl("FloatTitle",    { fg = c.red, bg = c.bg_float, bold = true })
hl("ColorColumn",   { bg = c.bg_high })
hl("Cursor",        { fg = c.bg, bg = c.red })
hl("CursorLine",    { bg = c.bg_high })
hl("CursorColumn",  { bg = c.bg_high })
hl("CursorLineNr",  { fg = c.red, bold = true })
hl("LineNr",        { fg = "#3a464b" })
hl("SignColumn",    { bg = c.bg })
hl("Folded",        { fg = c.steel, bg = c.bg_high })
hl("FoldColumn",    { fg = c.steel_dim, bg = c.bg })
hl("VertSplit",     { fg = c.gunmetal })
hl("WinSeparator",  { fg = c.gunmetal })
hl("Visual",        { bg = c.bg_sel })
hl("VisualNOS",     { bg = c.bg_sel })
hl("Search",        { fg = c.bg, bg = c.silver, bold = true })
hl("IncSearch",     { fg = c.bg, bg = c.red, bold = true })
hl("CurSearch",     { fg = c.bg, bg = c.red_hi, bold = true })
hl("MatchParen",    { fg = c.red, bold = true, underline = true })
hl("NonText",       { fg = "#242c30" })
hl("Whitespace",    { fg = "#1c2226" })
hl("SpecialKey",    { fg = "#242c30" })
hl("EndOfBuffer",   { fg = c.bg })
hl("Directory",     { fg = c.silver_hi, bold = true })
hl("Title",         { fg = c.silver_hi, bold = true })
hl("ErrorMsg",      { fg = c.red, bold = true })
hl("WarningMsg",    { fg = c.brass })
hl("ModeMsg",       { fg = c.silver })
hl("MoreMsg",       { fg = c.steel_cy })
hl("Question",      { fg = c.steel_cy })
hl("WildMenu",      { fg = c.bg, bg = c.red })
hl("QuickFixLine",  { bg = c.bg_sel, bold = true })
hl("Conceal",       { fg = c.steel_dim })

-- 状态栏 / 标签栏
hl("StatusLine",    { fg = c.silver, bg = c.bg_high })
hl("StatusLineNC",  { fg = c.steel_dim, bg = c.bg_dark })
hl("TabLine",       { fg = c.steel, bg = c.bg_dark })
hl("TabLineFill",   { bg = c.bg_dark })
hl("TabLineSel",    { fg = c.red, bg = c.bg, bold = true })
hl("WinBar",        { fg = c.silver, bg = c.bg })
hl("WinBarNC",      { fg = c.steel_dim, bg = c.bg })

-- 补全菜单
hl("Pmenu",         { fg = c.silver, bg = c.bg_menu })
hl("PmenuSel",      { fg = c.bg, bg = c.red, bold = true })
hl("PmenuSbar",     { bg = c.bg_menu })
hl("PmenuThumb",    { bg = c.gunmetal })
hl("PmenuKind",     { fg = c.steel_cy, bg = c.bg_menu })
hl("PmenuKindSel",  { fg = c.bg, bg = c.red })
hl("PmenuExtra",    { fg = c.steel_dim, bg = c.bg_menu })
hl("PmenuExtraSel", { fg = c.bg, bg = c.red })

-- ---- 语法（近单色：钢灰梯度 + 红色强调）--------------------------------
hl("Comment",       { fg = c.steel_dim, italic = true })
hl("Constant",      { fg = c.silver_hi })
hl("String",        { fg = c.steel_cy })
hl("Character",     { fg = c.steel_cy })
hl("Number",        { fg = c.silver_hi })
hl("Boolean",       { fg = c.silver_hi, bold = true })
hl("Float",         { fg = c.silver_hi })
hl("Identifier",    { fg = c.silver })
hl("Function",      { fg = c.silver_hi, bold = true })
hl("Statement",     { fg = c.red, bold = true })
hl("Conditional",   { fg = c.red, bold = true })
hl("Repeat",        { fg = c.red, bold = true })
hl("Label",         { fg = c.red })
hl("Operator",      { fg = c.red })
hl("Keyword",       { fg = c.red, bold = true })
hl("Exception",     { fg = c.red_hi, bold = true })
hl("PreProc",       { fg = c.steel })
hl("Include",       { fg = c.steel })
hl("Define",        { fg = c.steel })
hl("Macro",         { fg = c.steel })
hl("Type",          { fg = c.steel_cy })
hl("StorageClass",  { fg = c.steel_cy, bold = true })
hl("Structure",     { fg = c.steel_cy })
hl("Typedef",       { fg = c.steel_cy })
hl("Special",       { fg = c.silver_hi })
hl("SpecialChar",   { fg = c.red })
hl("Tag",           { fg = c.red })
hl("Delimiter",     { fg = c.steel })
hl("SpecialComment",{ fg = c.steel, italic = true })
hl("Debug",         { fg = c.red })
hl("Underlined",    { fg = c.steel_cy, underline = true })
hl("Error",         { fg = c.red, bold = true })
hl("Todo",          { fg = c.bg, bg = c.red, bold = true })

-- ---- Treesitter ---------------------------------------------------------
hl("@variable",             { fg = c.silver })
hl("@variable.builtin",     { fg = c.red, italic = true })
hl("@variable.parameter",   { fg = c.silver_hi })
hl("@variable.member",      { fg = c.steel })
hl("@constant",             { fg = c.silver_hi })
hl("@constant.builtin",     { fg = c.silver_hi, bold = true })
hl("@constant.macro",       { fg = c.steel })
hl("@module",               { fg = c.steel })
hl("@string",               { fg = c.steel_cy })
hl("@string.escape",        { fg = c.red })
hl("@string.special",       { fg = c.red })
hl("@character",            { fg = c.steel_cy })
hl("@number",               { fg = c.silver_hi })
hl("@boolean",              { fg = c.silver_hi, bold = true })
hl("@function",             { fg = c.silver_hi, bold = true })
hl("@function.builtin",     { fg = c.silver_hi })
hl("@function.call",        { fg = c.silver_hi })
hl("@function.method",      { fg = c.silver_hi })
hl("@constructor",          { fg = c.steel_cy })
hl("@keyword",              { fg = c.red, bold = true })
hl("@keyword.function",     { fg = c.red, bold = true })
hl("@keyword.return",       { fg = c.red_hi, bold = true })
hl("@keyword.operator",     { fg = c.red })
hl("@keyword.import",       { fg = c.steel })
hl("@operator",             { fg = c.red })
hl("@type",                 { fg = c.steel_cy })
hl("@type.builtin",         { fg = c.steel_cy, italic = true })
hl("@property",             { fg = c.steel })
hl("@field",                { fg = c.steel })
hl("@parameter",            { fg = c.silver_hi })
hl("@punctuation",          { fg = c.steel })
hl("@punctuation.bracket",  { fg = c.steel_dim })
hl("@punctuation.delimiter",{ fg = c.steel })
hl("@punctuation.special",  { fg = c.red })
hl("@comment",              { fg = c.steel_dim, italic = true })
hl("@tag",                  { fg = c.red })
hl("@tag.attribute",        { fg = c.silver_hi })
hl("@tag.delimiter",        { fg = c.steel })
hl("@markup.heading",       { fg = c.silver_hi, bold = true })
hl("@markup.strong",        { fg = c.red, bold = true })
hl("@markup.italic",        { fg = c.silver, italic = true })
hl("@markup.link",          { fg = c.steel_cy, underline = true })
hl("@markup.raw",           { fg = c.steel_cy })
hl("@markup.list",          { fg = c.red })
hl("@diff.plus",            { fg = c.steel_cy })
hl("@diff.minus",           { fg = c.red })

-- ---- LSP / 诊断 ---------------------------------------------------------
hl("DiagnosticError",       { fg = c.red })
hl("DiagnosticWarn",        { fg = c.brass })
hl("DiagnosticInfo",        { fg = c.steel_cy })
hl("DiagnosticHint",        { fg = c.steel })
hl("DiagnosticOk",          { fg = c.steel_cy })
hl("DiagnosticUnderlineError", { undercurl = true, sp = c.red })
hl("DiagnosticUnderlineWarn",  { undercurl = true, sp = c.brass })
hl("DiagnosticUnderlineInfo",  { undercurl = true, sp = c.steel_cy })
hl("DiagnosticUnderlineHint",  { undercurl = true, sp = c.steel })
hl("DiagnosticVirtualTextError", { fg = c.red, bg = "#170b0a" })
hl("DiagnosticVirtualTextWarn",  { fg = c.brass, bg = "#151206" })
hl("DiagnosticVirtualTextInfo",  { fg = c.steel_cy, bg = "#0c1315" })
hl("DiagnosticVirtualTextHint",  { fg = c.steel, bg = "#101315" })
hl("LspReferenceText",      { bg = c.bg_sel })
hl("LspReferenceRead",      { bg = c.bg_sel })
hl("LspReferenceWrite",     { bg = c.bg_sel, bold = true })
hl("LspInlayHint",          { fg = "#4a565c", bg = c.bg_high, italic = true })
hl("LspSignatureActiveParameter", { fg = c.red, bold = true })

-- ---- Git / diff ---------------------------------------------------------
hl("DiffAdd",       { bg = "#0c1618" })
hl("DiffChange",    { bg = "#141210" })
hl("DiffDelete",    { fg = c.red_dim, bg = "#170b0a" })
hl("DiffText",      { bg = "#241010", bold = true })
hl("Added",         { fg = c.steel_cy })
hl("Changed",       { fg = c.brass })
hl("Removed",       { fg = c.red })
hl("GitSignsAdd",       { fg = c.steel_cy })
hl("GitSignsChange",    { fg = c.brass })
hl("GitSignsDelete",    { fg = c.red })
hl("GitSignsAddNr",     { fg = c.steel_cy })
hl("GitSignsChangeNr",  { fg = c.brass })
hl("GitSignsDeleteNr",  { fg = c.red })

-- ---- Neo-tree -----------------------------------------------------------
hl("NeoTreeNormal",       { fg = c.silver, bg = c.bg_dark })
hl("NeoTreeNormalNC",     { fg = c.silver, bg = c.bg_dark })
hl("NeoTreeEndOfBuffer",  { fg = c.bg_dark, bg = c.bg_dark })
hl("NeoTreeWinSeparator", { fg = c.gunmetal, bg = c.bg_dark })
hl("NeoTreeRootName",     { fg = c.red, bold = true })
hl("NeoTreeDirectoryName",{ fg = c.silver })
hl("NeoTreeDirectoryIcon",{ fg = c.steel })
hl("NeoTreeFileName",     { fg = c.silver })
hl("NeoTreeFileIcon",     { fg = c.steel })
hl("NeoTreeIndentMarker", { fg = c.gun_light })
hl("NeoTreeGitAdded",     { fg = c.steel_cy })
hl("NeoTreeGitModified",  { fg = c.brass })
hl("NeoTreeGitDeleted",   { fg = c.red })
hl("NeoTreeGitUntracked", { fg = c.steel })
hl("NeoTreeGitConflict",  { fg = c.red, bold = true })
hl("NeoTreeGitIgnored",   { fg = c.steel_dim })
hl("NeoTreeCursorLine",   { bg = c.bg_high })
hl("NeoTreeFloatBorder",  { fg = c.gunmetal, bg = c.bg_float })
hl("NeoTreeTitleBar",     { fg = c.bg, bg = c.red, bold = true })

-- ---- blink.cmp ----------------------------------------------------------
hl("BlinkCmpMenu",            { fg = c.silver, bg = c.bg_menu })
hl("BlinkCmpMenuBorder",      { fg = c.gunmetal, bg = c.bg_menu })
hl("BlinkCmpMenuSelection",   { fg = c.bg, bg = c.red, bold = true })
hl("BlinkCmpLabel",           { fg = c.silver })
hl("BlinkCmpLabelMatch",      { fg = c.red, bold = true })
hl("BlinkCmpKind",            { fg = c.steel_cy })
hl("BlinkCmpDoc",             { fg = c.silver, bg = c.bg_float })
hl("BlinkCmpDocBorder",       { fg = c.gunmetal, bg = c.bg_float })
hl("BlinkCmpGhostText",       { fg = c.steel_dim, italic = true })

-- ---- fzf-lua ------------------------------------------------------------
hl("FzfLuaNormal",      { fg = c.silver, bg = c.bg_float })
hl("FzfLuaBorder",      { fg = c.gunmetal, bg = c.bg_float })
hl("FzfLuaTitle",       { fg = c.red, bold = true })
hl("FzfLuaCursorLine",  { bg = c.bg_sel })

-- ---- flash.nvim ---------------------------------------------------------
hl("FlashLabel",    { fg = c.bg, bg = c.red, bold = true })
hl("FlashMatch",    { fg = c.bg, bg = c.silver })
hl("FlashCurrent",  { fg = c.bg, bg = c.red_hi })

-- ---- which-key ----------------------------------------------------------
hl("WhichKey",          { fg = c.red })
hl("WhichKeyGroup",     { fg = c.silver })
hl("WhichKeyDesc",      { fg = c.silver_hi })
hl("WhichKeySeparator", { fg = c.steel_dim })
hl("WhichKeyFloat",     { bg = c.bg_float })
hl("WhichKeyBorder",    { fg = c.gunmetal, bg = c.bg_float })

-- ---- 其它 ---------------------------------------------------------------
hl("SmoothCursor",  { fg = c.red })
hl("SpellBad",      { undercurl = true, sp = c.red })
hl("SpellCap",      { undercurl = true, sp = c.brass })
hl("SpellRare",     { undercurl = true, sp = c.steel })
hl("SpellLocal",    { undercurl = true, sp = c.steel_cy })
