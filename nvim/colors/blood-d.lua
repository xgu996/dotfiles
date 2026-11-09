-- ============================================================================
-- blood-d — Red-Eyes Darkness · 血の宴  (custom colorscheme, deep-dark)
-- Palette pulled from demon / dragon-warrior art: near-black armored night,
--   brick-blood body, moss sinew, olive scales, dark-teal glow.
-- All muted & desaturated — no neon. Warm/cool clash:
--   blood (keyword) x teal (function) x olive (type) x moss (string)
-- Opaque background by default (set transparent = true for terminal bg).
-- ============================================================================

vim.cmd("highlight clear")
if vim.fn.exists("syntax_on") == 1 then
  vim.cmd("syntax reset")
end
vim.o.background = "dark"
vim.g.colors_name = "blood-d"

-- set to true for a transparent background
local transparent = false

-- ---- palette (all from the art; muted & desaturated) -------------------
local c = {
  none      = "NONE",

  -- base: near-black armored night
  bg        = "#100e12", -- main background
  bg_dark   = "#0a090c", -- deeper: sidebar / tab base
  bg_high   = "#1a1622", -- cursorline / fold (violet tint)
  bg_sel    = "#2a2138", -- Visual selection (dark violet)
  bg_float  = "#131117", -- floating window
  bg_menu   = "#15121b", -- completion menu

  -- borders / structure (dark steel-teal)
  edge      = "#2f3742", -- border / separator
  edge_dim  = "#20242c", -- faint separator / indent

  -- steel foreground ramp
  steel_dim = "#5b5860", -- dim steel: comments / secondary
  steel     = "#7d7a80", -- steel: punctuation / secondary fg
  fg        = "#b5b0b4", -- dim silver: main foreground
  fg_hi     = "#d3cfc4", -- bright silver: sub-titles
  bone      = "#beba9e", -- bone: constants

  -- wine-red / violet (body & cloak + armor — eerie accents)
  blood     = "#a34a60", -- wine-red: declaration keywords (purplish red)
  blood_hi  = "#bf6079", -- bright wine: errors / cursor
  blood_dim = "#5c2436", -- deep wine: diff-delete bg
  plum      = "#8a5f9e", -- violet: control-flow keywords / exceptions
  plum_dim  = "#4a3358", -- deep violet: reserve
  rose      = "#99615c", -- dusty rose: reserve

  -- moss / olive (sinew, scales)
  moss      = "#788765", -- moss: strings
  olive     = "#9d9966", -- olive: types / structures / warnings

  -- dark teal (glow — cool)
  teal      = "#5b8199", -- dark teal: info / secondary
  teal_hi   = "#6e9bb2", -- bright teal: functions / titles (muted)
  teal_dim  = "#3d5e6e", -- deep teal: special bg
}

-- transparency-aware bg: editor follows the switch, floats keep solid
local BG   = transparent and c.none or c.bg
local BGNC = transparent and c.none or c.bg

local function hl(group, opts)
  vim.api.nvim_set_hl(0, group, opts)
end

-- ---- Editor UI ----------------------------------------------------------
hl("Normal",        { fg = c.fg, bg = BG })
hl("NormalNC",      { fg = c.fg, bg = BGNC })
hl("NormalFloat",   { fg = c.fg, bg = c.bg_float })
hl("FloatBorder",   { fg = c.edge, bg = c.bg_float })
hl("FloatTitle",    { fg = c.blood, bg = c.bg_float, bold = true })
hl("ColorColumn",   { bg = c.bg_high })
hl("Cursor",        { fg = c.bg, bg = c.blood_hi })
hl("CursorLine",    { bg = c.bg_high })
hl("CursorColumn",  { bg = c.bg_high })
hl("CursorLineNr",  { fg = c.blood, bold = true })
hl("LineNr",        { fg = "#33303c" })
hl("SignColumn",    { bg = BG })
hl("Folded",        { fg = c.steel, bg = c.bg_high })
hl("FoldColumn",    { fg = c.steel_dim, bg = BG })
hl("VertSplit",     { fg = c.edge_dim })
hl("WinSeparator",  { fg = c.edge_dim })
hl("Visual",        { bg = c.bg_sel })
hl("VisualNOS",     { bg = c.bg_sel })
hl("Search",        { fg = c.bg, bg = c.teal_hi, bold = true })
hl("IncSearch",     { fg = c.bg, bg = c.blood_hi, bold = true })
hl("CurSearch",     { fg = c.bg, bg = c.blood_hi, bold = true })
hl("MatchParen",    { fg = c.teal_hi, bold = true, underline = true })
hl("NonText",       { fg = "#242030" })
hl("Whitespace",    { fg = "#1c1926" })
hl("SpecialKey",    { fg = "#242030" })
hl("EndOfBuffer",   { fg = BG == c.none and c.bg or BG, bg = BG })
hl("Directory",     { fg = c.teal_hi, bold = true })
hl("Title",         { fg = c.teal_hi, bold = true })
hl("ErrorMsg",      { fg = c.blood_hi, bold = true })
hl("WarningMsg",    { fg = c.olive })
hl("ModeMsg",       { fg = c.fg })
hl("MoreMsg",       { fg = c.teal })
hl("Question",      { fg = c.teal })
hl("WildMenu",      { fg = c.bg, bg = c.blood })
hl("QuickFixLine",  { bg = c.bg_sel, bold = true })
hl("Conceal",       { fg = c.steel_dim })

-- Statusline / Tabline
hl("StatusLine",    { fg = c.fg, bg = c.bg_high })
hl("StatusLineNC",  { fg = c.steel_dim, bg = c.bg_dark })
hl("TabLine",       { fg = c.steel, bg = c.bg_dark })
hl("TabLineFill",   { bg = c.bg_dark })
hl("TabLineSel",    { fg = c.blood, bg = c.bg, bold = true })
hl("WinBar",        { fg = c.fg, bg = BG })
hl("WinBarNC",      { fg = c.steel_dim, bg = BG })

-- Completion menu
hl("Pmenu",         { fg = c.fg, bg = c.bg_menu })
hl("PmenuSel",      { fg = c.bg, bg = c.blood, bold = true })
hl("PmenuSbar",     { bg = c.bg_menu })
hl("PmenuThumb",    { bg = c.edge })
hl("PmenuKind",     { fg = c.teal, bg = c.bg_menu })
hl("PmenuKindSel",  { fg = c.bg, bg = c.blood })
hl("PmenuExtra",    { fg = c.steel_dim, bg = c.bg_menu })
hl("PmenuExtraSel", { fg = c.bg, bg = c.blood })

-- ---- Syntax (red=keyword / teal=func / olive=type / moss=string) --------
hl("Comment",       { fg = c.steel_dim, italic = true })
hl("Constant",      { fg = c.bone })
hl("String",        { fg = c.moss })
hl("Character",     { fg = c.moss })
hl("Number",        { fg = c.teal })
hl("Boolean",       { fg = c.teal, bold = true })
hl("Float",         { fg = c.teal })
hl("Identifier",    { fg = c.fg })
hl("Function",      { fg = c.teal_hi, bold = true })
hl("Statement",     { fg = c.blood, bold = true })
hl("Conditional",   { fg = c.plum, bold = true })
hl("Repeat",        { fg = c.plum, bold = true })
hl("Label",         { fg = c.plum })
hl("Operator",      { fg = c.steel })
hl("Keyword",       { fg = c.blood, bold = true })
hl("Exception",     { fg = c.plum, bold = true })
hl("PreProc",       { fg = c.teal })
hl("Include",       { fg = c.teal })
hl("Define",        { fg = c.teal })
hl("Macro",         { fg = c.teal })
hl("Type",          { fg = c.olive })
hl("StorageClass",  { fg = c.olive, bold = true })
hl("Structure",     { fg = c.olive })
hl("Typedef",       { fg = c.olive })
hl("Special",       { fg = c.teal_hi })
hl("SpecialChar",   { fg = c.blood })
hl("Tag",           { fg = c.blood })
hl("Delimiter",     { fg = c.steel })
hl("SpecialComment",{ fg = c.steel, italic = true })
hl("Debug",         { fg = c.blood })
hl("Underlined",    { fg = c.teal, underline = true })
hl("Error",         { fg = c.blood_hi, bold = true })
hl("Todo",          { fg = c.bg, bg = c.olive, bold = true })

-- ---- Treesitter ---------------------------------------------------------
hl("@variable",             { fg = c.fg })
hl("@variable.builtin",     { fg = c.teal, italic = true })
hl("@variable.parameter",   { fg = c.fg_hi })
hl("@variable.member",      { fg = c.steel })
hl("@constant",             { fg = c.bone })
hl("@constant.builtin",     { fg = c.teal, bold = true })
hl("@constant.macro",       { fg = c.teal })
hl("@module",               { fg = c.steel })
hl("@string",               { fg = c.moss })
hl("@string.escape",        { fg = c.blood })
hl("@string.special",       { fg = c.blood })
hl("@character",            { fg = c.moss })
hl("@number",               { fg = c.teal })
hl("@boolean",              { fg = c.teal, bold = true })
hl("@function",             { fg = c.teal_hi, bold = true })
hl("@function.builtin",     { fg = c.teal })
hl("@function.call",        { fg = c.teal_hi })
hl("@function.method",      { fg = c.teal_hi })
hl("@constructor",          { fg = c.olive })
hl("@keyword",              { fg = c.blood, bold = true })
hl("@keyword.function",     { fg = c.blood, bold = true })
hl("@keyword.return",       { fg = c.plum, bold = true })
hl("@keyword.conditional",  { fg = c.plum, bold = true })
hl("@keyword.repeat",       { fg = c.plum, bold = true })
hl("@keyword.exception",    { fg = c.plum, bold = true })
hl("@keyword.operator",     { fg = c.steel })
hl("@keyword.import",       { fg = c.teal })
hl("@operator",             { fg = c.steel })
hl("@type",                 { fg = c.olive })
hl("@type.builtin",         { fg = c.olive, italic = true })
hl("@property",             { fg = c.steel })
hl("@field",                { fg = c.steel })
hl("@parameter",            { fg = c.fg_hi })
hl("@punctuation",          { fg = c.steel })
hl("@punctuation.bracket",  { fg = c.steel_dim })
hl("@punctuation.delimiter",{ fg = c.steel })
hl("@punctuation.special",  { fg = c.blood })
hl("@comment",              { fg = c.steel_dim, italic = true })
hl("@tag",                  { fg = c.blood })
hl("@tag.attribute",        { fg = c.olive })
hl("@tag.delimiter",        { fg = c.steel })
hl("@markup.heading",       { fg = c.teal_hi, bold = true })
hl("@markup.strong",        { fg = c.blood, bold = true })
hl("@markup.italic",        { fg = c.fg, italic = true })
hl("@markup.link",          { fg = c.teal, underline = true })
hl("@markup.raw",           { fg = c.moss })
hl("@markup.list",          { fg = c.blood })
hl("@diff.plus",            { fg = c.moss })
hl("@diff.minus",           { fg = c.blood })

-- ---- LSP / Diagnostics --------------------------------------------------
hl("DiagnosticError",       { fg = c.blood_hi })
hl("DiagnosticWarn",        { fg = c.olive })
hl("DiagnosticInfo",        { fg = c.teal })
hl("DiagnosticHint",        { fg = c.steel })
hl("DiagnosticOk",          { fg = c.moss })
hl("DiagnosticUnderlineError", { undercurl = true, sp = c.blood_hi })
hl("DiagnosticUnderlineWarn",  { undercurl = true, sp = c.olive })
hl("DiagnosticUnderlineInfo",  { undercurl = true, sp = c.teal })
hl("DiagnosticUnderlineHint",  { undercurl = true, sp = c.steel })
hl("DiagnosticVirtualTextError", { fg = c.blood_hi, bg = "#1a0e0d" })
hl("DiagnosticVirtualTextWarn",  { fg = c.olive, bg = "#16130c" })
hl("DiagnosticVirtualTextInfo",  { fg = c.teal, bg = "#0d1216" })
hl("DiagnosticVirtualTextHint",  { fg = c.steel, bg = "#121216" })
hl("LspReferenceText",      { bg = c.bg_sel })
hl("LspReferenceRead",      { bg = c.bg_sel })
hl("LspReferenceWrite",     { bg = c.bg_sel, bold = true })
hl("LspInlayHint",          { fg = c.steel_dim, bg = c.bg_high, italic = true })
hl("LspSignatureActiveParameter", { fg = c.teal_hi, bold = true })

-- ---- Git / diff ---------------------------------------------------------
hl("DiffAdd",       { bg = "#101610" })
hl("DiffChange",    { bg = "#16130c" })
hl("DiffDelete",    { fg = c.blood_dim, bg = "#1a0e0d" })
hl("DiffText",      { bg = "#261111", bold = true })
hl("Added",         { fg = c.moss })
hl("Changed",       { fg = c.olive })
hl("Removed",       { fg = c.blood })
hl("GitSignsAdd",       { fg = c.moss })
hl("GitSignsChange",    { fg = c.olive })
hl("GitSignsDelete",    { fg = c.blood })
hl("GitSignsAddNr",     { fg = c.moss })
hl("GitSignsChangeNr",  { fg = c.olive })
hl("GitSignsDeleteNr",  { fg = c.blood })

-- ---- Neo-tree -----------------------------------------------------------
hl("NeoTreeNormal",       { fg = c.fg, bg = c.bg_dark })
hl("NeoTreeNormalNC",     { fg = c.fg, bg = c.bg_dark })
hl("NeoTreeEndOfBuffer",  { fg = c.bg_dark, bg = c.bg_dark })
hl("NeoTreeWinSeparator", { fg = c.edge_dim, bg = c.bg_dark })
hl("NeoTreeRootName",     { fg = c.blood, bold = true })
hl("NeoTreeDirectoryName",{ fg = c.teal_hi })
hl("NeoTreeDirectoryIcon",{ fg = c.teal })
hl("NeoTreeFileName",     { fg = c.fg })
hl("NeoTreeFileIcon",     { fg = c.steel })
hl("NeoTreeIndentMarker", { fg = c.edge })
hl("NeoTreeGitAdded",     { fg = c.moss })
hl("NeoTreeGitModified",  { fg = c.olive })
hl("NeoTreeGitDeleted",   { fg = c.blood })
hl("NeoTreeGitUntracked", { fg = c.steel })
hl("NeoTreeGitConflict",  { fg = c.blood, bold = true })
hl("NeoTreeGitIgnored",   { fg = c.steel_dim })
hl("NeoTreeCursorLine",   { bg = c.bg_high })
hl("NeoTreeFloatBorder",  { fg = c.edge, bg = c.bg_float })
hl("NeoTreeTitleBar",     { fg = c.bg, bg = c.blood, bold = true })

-- ---- blink.cmp ----------------------------------------------------------
hl("BlinkCmpMenu",            { fg = c.fg, bg = c.bg_menu })
hl("BlinkCmpMenuBorder",      { fg = c.edge, bg = c.bg_menu })
hl("BlinkCmpMenuSelection",   { fg = c.bg, bg = c.blood, bold = true })
hl("BlinkCmpLabel",           { fg = c.fg })
hl("BlinkCmpLabelMatch",      { fg = c.teal_hi, bold = true })
hl("BlinkCmpKind",            { fg = c.teal })
hl("BlinkCmpDoc",             { fg = c.fg, bg = c.bg_float })
hl("BlinkCmpDocBorder",       { fg = c.edge, bg = c.bg_float })
hl("BlinkCmpGhostText",       { fg = c.steel_dim, italic = true })

-- ---- fzf-lua ------------------------------------------------------------
hl("FzfLuaNormal",      { fg = c.fg, bg = c.bg_float })
hl("FzfLuaBorder",      { fg = c.edge, bg = c.bg_float })
hl("FzfLuaTitle",       { fg = c.blood, bold = true })
hl("FzfLuaCursorLine",  { bg = c.bg_sel })

-- ---- flash.nvim ---------------------------------------------------------
hl("FlashLabel",    { fg = c.bg, bg = c.blood, bold = true })
hl("FlashMatch",    { fg = c.bg, bg = c.teal_hi })
hl("FlashCurrent",  { fg = c.bg, bg = c.blood_hi })

-- ---- which-key ----------------------------------------------------------
hl("WhichKey",          { fg = c.blood_hi, bold = true })  -- the key itself
hl("WhichKeyGroup",     { fg = c.plum, bold = true })      -- group prefix
hl("WhichKeyDesc",      { fg = c.fg_hi })                  -- description
hl("WhichKeySeparator", { fg = c.steel_dim })
hl("WhichKeyValue",     { fg = c.steel })
hl("WhichKeyTitle",     { fg = c.bg, bg = c.blood, bold = true })
hl("WhichKeyNormal",    { fg = c.fg, bg = c.bg_float })
hl("WhichKeyFloat",     { bg = c.bg_float })
hl("WhichKeyBorder",    { fg = c.edge, bg = c.bg_float })
-- themed icon colors (which-key color names -> blood-d palette)
hl("WhichKeyIconRed",    { fg = c.blood })
hl("WhichKeyIconOrange", { fg = c.olive })
hl("WhichKeyIconYellow", { fg = c.olive })
hl("WhichKeyIconGreen",  { fg = c.moss })
hl("WhichKeyIconAzure",  { fg = c.teal })
hl("WhichKeyIconBlue",   { fg = c.teal_hi })
hl("WhichKeyIconCyan",   { fg = c.teal_hi })
hl("WhichKeyIconPurple", { fg = c.plum })
hl("WhichKeyIconGrey",   { fg = c.steel })

-- ---- Misc ---------------------------------------------------------------
hl("SmoothCursor",  { fg = c.blood })
hl("SpellBad",      { undercurl = true, sp = c.blood })
hl("SpellCap",      { undercurl = true, sp = c.olive })
hl("SpellRare",     { undercurl = true, sp = c.steel })
hl("SpellLocal",    { undercurl = true, sp = c.teal })
