-- ============================================================================
-- Helix Default — 移植自 helix-editor 官方默认主题 (theme.toml)
-- 紫罗兰暗底 + 薰衣草正文 + 白色函数/类型；色名沿用官方 palette
-- 来源: https://github.com/helix-editor/helix/blob/master/theme.toml
-- ============================================================================

vim.cmd("highlight clear")
if vim.fn.exists("syntax_on") == 1 then
  vim.cmd("syntax reset")
end
vim.o.background = "dark"
vim.g.colors_name = "helix"

-- ---- 调色板 (官方 palette 原名原值) --------------------------------------
local c = {
  white     = "#ffffff", -- 函数 / 类型 / 常量
  lilac     = "#dbbfef", -- 运算符 / 宏 / 标题
  lavender  = "#a4a0e8", -- 正文 / 变量 / 标点
  comet     = "#5a5977", -- 行号 / 虚拟文本 / 缩进线
  bossanova = "#452859", -- 高亮行 / 标尺
  midnight  = "#3b224c", -- 主背景
  revolver  = "#281733", -- 浮窗 / 菜单 / 状态栏底
  silver    = "#cccccc", -- 字符串
  sirocco   = "#697c81", -- 注释
  mint      = "#9ff28f", -- 内置变量 (self/this)
  almond    = "#eccdba", -- 关键字 / 标签
  chamois   = "#e8dca0", -- 数字
  honey     = "#efba5d", -- 转义 / label / special
  apricot   = "#f47868", -- 错误
  lightning = "#ffcd1c", -- 警告
  delta     = "#6f44f0", -- 信息 / diff 变更
  selection = "#540099", -- Visual 选区 (官方 ui.selection)
  diff_add  = "#35bf86",
  diff_del  = "#f22c86",
}

local function hl(group, opts)
  vim.api.nvim_set_hl(0, group, opts)
end

-- ---- 编辑器 UI ----------------------------------------------------------
hl("Normal",        { fg = c.lavender, bg = c.midnight })
hl("NormalNC",      { fg = c.lavender, bg = c.midnight })
hl("NormalFloat",   { fg = c.lavender, bg = c.revolver })
hl("FloatBorder",   { fg = c.comet, bg = c.revolver })
hl("FloatTitle",    { fg = c.lilac, bg = c.revolver, bold = true })
hl("ColorColumn",   { bg = c.bossanova })
hl("Cursor",        { fg = c.midnight, bg = c.white })
hl("CursorLine",    { bg = c.bossanova })
hl("CursorColumn",  { bg = c.bossanova })
hl("CursorLineNr",  { fg = c.lilac, bold = true })
hl("LineNr",        { fg = c.comet })
hl("SignColumn",    { bg = c.midnight })
hl("Folded",        { fg = c.lilac, bg = c.revolver })
hl("FoldColumn",    { fg = c.comet, bg = c.midnight })
hl("VertSplit",     { fg = c.bossanova })
hl("WinSeparator",  { fg = c.bossanova })
hl("Visual",        { bg = c.selection })
hl("VisualNOS",     { bg = c.selection })
hl("Search",        { fg = c.white, bg = c.delta })
hl("IncSearch",     { fg = c.revolver, bg = c.honey, bold = true })
hl("CurSearch",     { fg = c.revolver, bg = c.honey, bold = true })
hl("MatchParen",    { fg = "#212121", bg = "#6c6999" }) -- 官方 ui.cursor.match
hl("NonText",       { fg = c.comet })
hl("Whitespace",    { fg = c.comet })
hl("SpecialKey",    { fg = c.comet })
hl("EndOfBuffer",   { fg = c.bossanova })
hl("Directory",     { fg = c.lilac })
hl("Title",         { fg = c.lilac, bold = true })
hl("ErrorMsg",      { fg = c.apricot, bold = true })
hl("WarningMsg",    { fg = c.lightning })
hl("ModeMsg",       { fg = c.lavender })
hl("MoreMsg",       { fg = c.lilac })
hl("Question",      { fg = c.lilac })
hl("WildMenu",      { fg = c.revolver, bg = c.white })
hl("QuickFixLine",  { bg = c.bossanova, bold = true })
hl("Conceal",       { fg = c.comet })

-- 状态栏 / 标签栏 (官方 ui.statusline: lilac on revolver)
hl("StatusLine",    { fg = c.lilac, bg = c.revolver })
hl("StatusLineNC",  { fg = c.lavender, bg = c.revolver })
hl("TabLine",       { fg = c.lavender, bg = c.revolver })
hl("TabLineFill",   { bg = c.revolver })
hl("TabLineSel",    { fg = c.lilac, bg = c.midnight, bold = true })
hl("WinBar",        { fg = c.lilac, bg = c.midnight })
hl("WinBarNC",      { fg = c.comet, bg = c.midnight })

-- 补全菜单 (官方 ui.menu: lavender on revolver, 选中反白)
hl("Pmenu",         { fg = c.lavender, bg = c.revolver })
hl("PmenuSel",      { fg = c.revolver, bg = c.white, bold = true })
hl("PmenuSbar",     { bg = c.comet })
hl("PmenuThumb",    { bg = c.lavender })
hl("PmenuKind",     { fg = c.lilac, bg = c.revolver })
hl("PmenuKindSel",  { fg = c.revolver, bg = c.white })
hl("PmenuExtra",    { fg = c.comet, bg = c.revolver })
hl("PmenuExtraSel", { fg = c.revolver, bg = c.white })

-- ---- 语法 (对应 helix scope → vim 组) -----------------------------------
hl("Comment",       { fg = c.sirocco, italic = true })
hl("Constant",      { fg = c.white })
hl("String",        { fg = c.silver })
hl("Character",     { fg = c.silver })
hl("Number",        { fg = c.chamois })
hl("Boolean",       { fg = c.white })
hl("Float",         { fg = c.chamois })
hl("Identifier",    { fg = c.lavender })
hl("Function",      { fg = c.white })
hl("Statement",     { fg = c.almond })
hl("Conditional",   { fg = c.almond })
hl("Repeat",        { fg = c.almond })
hl("Label",         { fg = c.honey })
hl("Operator",      { fg = c.lilac })
hl("Keyword",       { fg = c.almond })
hl("Exception",     { fg = c.almond })
hl("PreProc",       { fg = c.lilac })  -- keyword.directive
hl("Include",       { fg = c.lilac })
hl("Define",        { fg = c.lilac })
hl("Macro",         { fg = c.lilac })  -- function.macro
hl("Type",          { fg = c.white })
hl("StorageClass",  { fg = c.almond })
hl("Structure",     { fg = c.almond })
hl("Typedef",       { fg = c.white })
hl("Special",       { fg = c.honey })
hl("SpecialChar",   { fg = c.honey })
hl("Tag",           { fg = c.almond })
hl("Delimiter",     { fg = c.lavender })
hl("SpecialComment",{ fg = c.sirocco, italic = true })
hl("Debug",         { fg = c.apricot })
hl("Underlined",    { fg = c.silver, underline = true })
hl("Error",         { fg = c.apricot, bold = true })
hl("Todo",          { fg = c.revolver, bg = c.honey, bold = true })

-- ---- Treesitter (直接照 helix scope 表翻译) ------------------------------
hl("@variable",             { fg = c.lavender })
hl("@variable.builtin",     { fg = c.mint })
hl("@variable.parameter",   { fg = c.lavender })
hl("@variable.member",      { fg = c.white })  -- variable.other.member
hl("@constant",             { fg = c.white })
hl("@constant.builtin",     { fg = c.white })
hl("@constant.macro",       { fg = c.lilac })
hl("@module",               { fg = c.lilac })  -- namespace
hl("@string",               { fg = c.silver })
hl("@string.escape",        { fg = c.honey })
hl("@string.special",       { fg = c.honey })
hl("@character",            { fg = c.silver })
hl("@number",               { fg = c.chamois })
hl("@number.float",         { fg = c.chamois })
hl("@boolean",              { fg = c.white })
hl("@function",             { fg = c.white })
hl("@function.builtin",     { fg = c.white })
hl("@function.call",        { fg = c.white })
hl("@function.method",      { fg = c.white })
hl("@function.macro",       { fg = c.lilac })
hl("@constructor",          { fg = c.lilac })
hl("@keyword",              { fg = c.almond })
hl("@keyword.function",     { fg = c.almond })
hl("@keyword.return",       { fg = c.almond })
hl("@keyword.operator",     { fg = c.almond })
hl("@keyword.directive",    { fg = c.lilac })
hl("@keyword.import",       { fg = c.almond })
hl("@operator",             { fg = c.lilac })
hl("@type",                 { fg = c.white })
hl("@type.builtin",         { fg = c.white })
hl("@attribute",            { fg = c.lilac })
hl("@property",             { fg = c.white })
hl("@field",                { fg = c.white })
hl("@parameter",            { fg = c.lavender })
hl("@label",                { fg = c.honey })
hl("@punctuation",          { fg = c.lavender })
hl("@punctuation.bracket",  { fg = c.lavender })
hl("@punctuation.delimiter",{ fg = c.lavender })
hl("@punctuation.special",  { fg = c.honey })
hl("@comment",              { fg = c.sirocco, italic = true })
hl("@tag",                  { fg = c.almond })
hl("@tag.attribute",        { fg = c.lilac })
hl("@tag.delimiter",        { fg = c.lavender })
hl("@markup.heading",       { fg = c.lilac, bold = true })
hl("@markup.strong",        { bold = true })
hl("@markup.italic",        { italic = true })
hl("@markup.strikethrough", { strikethrough = true })
hl("@markup.link",          { fg = c.silver, underline = true })  -- link.url
hl("@markup.link.label",    { fg = c.almond })                    -- link.text
hl("@markup.raw",           { fg = c.almond })
hl("@markup.list",          { fg = c.lilac })
hl("@diff.plus",            { fg = c.diff_add })
hl("@diff.minus",           { fg = c.diff_del })
hl("@diff.delta",           { fg = c.delta })

-- ---- LSP / 诊断 (官方 diagnostic.*: hint=silver info=delta warn=lightning err=apricot)
hl("DiagnosticError",       { fg = c.apricot })
hl("DiagnosticWarn",        { fg = c.lightning })
hl("DiagnosticInfo",        { fg = c.delta })
hl("DiagnosticHint",        { fg = c.silver })
hl("DiagnosticOk",          { fg = c.mint })
hl("DiagnosticUnderlineError", { undercurl = true, sp = c.apricot })
hl("DiagnosticUnderlineWarn",  { undercurl = true, sp = c.lightning })
hl("DiagnosticUnderlineInfo",  { undercurl = true, sp = c.delta })
hl("DiagnosticUnderlineHint",  { undercurl = true, sp = c.silver })
hl("DiagnosticVirtualTextError", { fg = c.apricot, bg = c.revolver })
hl("DiagnosticVirtualTextWarn",  { fg = c.lightning, bg = c.revolver })
hl("DiagnosticVirtualTextInfo",  { fg = c.delta, bg = c.revolver })
hl("DiagnosticVirtualTextHint",  { fg = c.silver, bg = c.revolver })
hl("DiagnosticUnnecessary",  { fg = c.comet })
hl("DiagnosticDeprecated",   { strikethrough = true })
hl("LspReferenceText",      { bg = c.bossanova })
hl("LspReferenceRead",      { bg = c.bossanova })
hl("LspReferenceWrite",     { bg = c.bossanova, bold = true })
hl("LspInlayHint",          { fg = c.comet, italic = true })
hl("LspSignatureActiveParameter", { fg = c.honey, bold = true })

-- ---- Git / diff (官方 diff.plus/minus/delta) -----------------------------
hl("DiffAdd",       { bg = "#1c3a2f" })
hl("DiffChange",    { bg = "#2b2050" })
hl("DiffDelete",    { fg = c.diff_del, bg = "#3a132f" })
hl("DiffText",      { bg = "#3d2d70", bold = true })
hl("Added",         { fg = c.diff_add })
hl("Changed",       { fg = c.delta })
hl("Removed",       { fg = c.diff_del })
hl("GitSignsAdd",       { fg = c.diff_add })
hl("GitSignsChange",    { fg = c.delta })
hl("GitSignsDelete",    { fg = c.diff_del })
hl("GitSignsAddNr",     { fg = c.diff_add })
hl("GitSignsChangeNr",  { fg = c.delta })
hl("GitSignsDeleteNr",  { fg = c.diff_del })

-- ---- Neo-tree -----------------------------------------------------------
hl("NeoTreeNormal",       { fg = c.lavender, bg = c.revolver })
hl("NeoTreeNormalNC",     { fg = c.lavender, bg = c.revolver })
hl("NeoTreeEndOfBuffer",  { fg = c.revolver, bg = c.revolver })
hl("NeoTreeWinSeparator", { fg = c.bossanova, bg = c.revolver })
hl("NeoTreeRootName",     { fg = c.lilac, bold = true })
hl("NeoTreeDirectoryName",{ fg = c.lilac })
hl("NeoTreeDirectoryIcon",{ fg = c.lilac })
hl("NeoTreeFileName",     { fg = c.lavender })
hl("NeoTreeFileIcon",     { fg = c.lavender })
hl("NeoTreeIndentMarker", { fg = c.comet })
hl("NeoTreeGitAdded",     { fg = c.diff_add })
hl("NeoTreeGitModified",  { fg = c.honey })
hl("NeoTreeGitDeleted",   { fg = c.diff_del })
hl("NeoTreeGitUntracked", { fg = c.mint })
hl("NeoTreeGitConflict",  { fg = c.apricot, bold = true })
hl("NeoTreeGitIgnored",   { fg = c.comet })
hl("NeoTreeCursorLine",   { bg = c.bossanova })
hl("NeoTreeFloatBorder",  { fg = c.comet, bg = c.revolver })
hl("NeoTreeTitleBar",     { fg = c.revolver, bg = c.lilac, bold = true })

-- ---- blink.cmp ----------------------------------------------------------
hl("BlinkCmpMenu",            { fg = c.lavender, bg = c.revolver })
hl("BlinkCmpMenuBorder",      { fg = c.comet, bg = c.revolver })
hl("BlinkCmpMenuSelection",   { fg = c.revolver, bg = c.white, bold = true })
hl("BlinkCmpLabel",           { fg = c.lavender })
hl("BlinkCmpLabelMatch",      { fg = c.honey, bold = true })
hl("BlinkCmpKind",            { fg = c.lilac })
hl("BlinkCmpDoc",             { fg = c.lavender, bg = c.revolver })
hl("BlinkCmpDocBorder",       { fg = c.comet, bg = c.revolver })
hl("BlinkCmpGhostText",       { fg = c.comet, italic = true })

-- ---- fzf-lua ------------------------------------------------------------
hl("FzfLuaNormal",      { fg = c.lavender, bg = c.revolver })
hl("FzfLuaBorder",      { fg = c.comet, bg = c.revolver })
hl("FzfLuaTitle",       { fg = c.lilac, bold = true })
hl("FzfLuaCursorLine",  { bg = c.bossanova })

-- ---- flash.nvim (官方 jump-label: apricot 加粗) --------------------------
hl("FlashLabel",    { fg = c.apricot, bg = c.revolver, bold = true })
hl("FlashMatch",    { bg = c.selection })
hl("FlashCurrent",  { fg = c.white, bg = c.delta })

-- ---- which-key ----------------------------------------------------------
hl("WhichKey",          { fg = c.lilac })
hl("WhichKeyGroup",     { fg = c.almond })
hl("WhichKeyDesc",      { fg = c.lavender })
hl("WhichKeySeparator", { fg = c.comet })
hl("WhichKeyFloat",     { bg = c.revolver })
hl("WhichKeyBorder",    { fg = c.comet, bg = c.revolver })

-- ---- 其它 ---------------------------------------------------------------
hl("SmoothCursor",  { fg = c.lilac })
hl("SpellBad",      { undercurl = true, sp = c.apricot })
hl("SpellCap",      { undercurl = true, sp = c.lightning })
hl("SpellRare",     { undercurl = true, sp = c.lilac })
hl("SpellLocal",    { undercurl = true, sp = c.delta })
