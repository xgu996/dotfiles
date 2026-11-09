-- ============================================================================
-- space-vim-dark — liuchengxu/space-vim-dark 的 Neovim 移植
--
-- 原主题是 spacemacs-dark 的 vim 版 (Liu-Cheng Xu 写的, 一个 441 行的 .vim),
-- 只配了传统语法组 + 一堆按 filetype 手写的 vim-syntax 组 (cConstant / goField /
-- pythonDecorator ...)。那套写法在 nvim 上大半是废的 —— 装了 treesitter 之后
-- 高亮走的是 @capture, 不是 cConstant。所以这里没有照抄它的 hi 语句, 而是:
--
--   1. 把它的色值全部解出来 (原文件用 cterm 序号 + 一张 s:colors 覆盖表, 见下)
--   2. 按现代写法重铺一遍: 传统组 + treesitter @组 + LSP 语义 token + 诊断 +
--      本配置在用的那些插件组 (neo-tree / blink.cmp / fzf-lua / flash / ...)
--   3. 原来按 filetype 手写的那些语法组不搬, 它们对应的语义在 @组 里都有位置
--
-- ---- 色值来源 --------------------------------------------------------------
--
-- 原文件里 `call s:hi('Function', 169, ...)` 的 169 不是普通的 xterm-256 序号:
-- 它先查 s:colors 这张覆盖表, 查不到才落回标准 256 色表。169 在覆盖表里是
-- #bc6ec5 (spacemacs 的紫), 而标准 256 色的 169 是 #d75faf —— 两回事。下面的
-- 调色板是按"先覆盖表后 256 表"这个顺序解出来的, 是原值不是近似。
--
--   来源: https://github.com/liuchengxu/space-vim-dark/blob/master/colors/space-vim-dark.vim
--
-- ---- 和原主题的三处出入 ----------------------------------------------------
--
--   LineNr  原值 #44505c 压在 #212026 上只有 1.96:1, 基本看不见。这里提到
--           #657386 (2.9:1, 和其它主题的行号一个量级)。要还原就改 c.linenr。
--   底色     原主题的 g:space_vim_dark_background 只有 233/234/235 三档, 而且是
--           按 cterm 序号加减出来的, 换档时 CursorLine 会比正文底还亮 (序号
--           233→#303030 比 235→#292b2e 更浅)。这里换成下面那个 depth 阶梯,
--           保持"编辑区最深、浮窗次之、选区最亮"的层次不被打乱。
--   斜体     原主题只有 Comment 是斜体。这里给关键字也加了斜体, 和本配置其它
--           主题一致; 不想要就删掉 italic = true。
--
-- ---- 配色逻辑 (原主题的分配, 照搬) -----------------------------------------
--
--   蓝  #4f97d7  关键字 / 类型 / 控制流 —— 原主题里最重的一格, 加粗
--   紫  #bc6ec5  函数与方法 (加粗) / Special
--   玫红 #ce537a  Identifier / 异常 / 标签名
--   绿  #20af81  字符串
--   青  #2aa1ae  注释 (斜体) —— 注意注释在这套里是有色相的, 不是灰
--   粉紫 #e697e6  数字 / 预处理 / 标题
--   金  #d1951d  布尔 / 存储类 / 常量类
--
-- 注释色 #2aa1ae 压在原底色 #292b2e 上是 4.6:1, 刚好过 plugins/colorscheme.lua
-- 里那条 4.5 的下限 —— 换句话说这套主题不会被那段代码推亮, 青色是原样的。
-- ============================================================================

vim.cmd("highlight clear")
if vim.fn.exists("syntax_on") == 1 then
  vim.cmd("syntax reset")
end
vim.o.background = "dark"
vim.g.colors_name = "space-vim-dark"

-- 默认实色背景；透明模式统一由 <leader>ub / :Transparent 控制。
local transparent = false

-- ---- 底色深浅 --------------------------------------------------------------
-- 三档, 只动背景那一组, 前景色一个都不碰 —— 对比度只升不降:
--
--   "spacemacs"  原样。编辑区 #292b2e, 就是 spacemacs-dark 的底
--   "dark"       压深一档 (当前)。编辑区 #1c1d20
--   "black"      近黑。编辑区 #111214
local depth = "dark"

local ramp = {
  -- bg 正文底 / dim 光标行 (比正文再深) / alt 浮窗菜单 / hi 状态栏
  -- sel 选区 (原主题的 #544a65, 紫灰) / sel_alt 当前标签 (原主题 #44505c, 蓝灰)
  spacemacs = { bg = "#292b2e", dim = "#212026", alt = "#34323e", hi = "#3a3a3a",
                sel = "#544a65", sel_alt = "#44505c" },
  dark      = { bg = "#1c1d20", dim = "#161619", alt = "#26252e", hi = "#2b2b2b",
                sel = "#3f3950", sel_alt = "#343d47" },
  black     = { bg = "#111214", dim = "#0c0c0e", alt = "#1b1a21", hi = "#1f1f1f",
                sel = "#2f2b3c", sel_alt = "#262d35" },
}
local r = ramp[depth] or ramp.spacemacs

-- ---- palette ---------------------------------------------------------------
-- 右边括号里是原文件用的 cterm 序号, 方便回去对照
local c = {
  bg      = r.bg,
  bg_dim  = r.dim,
  bg_alt  = r.alt,
  bg_hi   = r.hi,
  sel     = r.sel,
  sel_alt = r.sel_alt,

  fg      = "#b2b2b2", -- 249  正文
  fg_dim  = "#9a9aba", -- 141  Pmenu 前景, 带一点紫
  fg_lo   = "#65737e", -- 243  SpecialComment / 折叠里的次要文字
  fg_hi   = "#c6c6c6", -- 251  选中项文字

  linenr  = "#657386", -- 见上面"三处出入": 原值 #44505c 太暗
  nontext = "#534b5d", -- 241  ~ 和缩进线
  ws      = "#3f3a48", -- 空白符, 原主题没配, 按 nontext 压暗一档补的

  keyword = "#4f97d7", -- 68   关键字 / 类型 / 控制流 / 结构
  func    = "#bc6ec5", -- 169  函数 / 方法 / Special
  ident   = "#ce537a", -- 167  Identifier / 异常 / 标签名
  string  = "#20af81", -- 36   字符串
  comment = "#2aa1ae", -- 30   注释
  number  = "#e697e6", -- 176  数字 / PreProc / Title
  float   = "#b7b7ff", -- 135  浮点
  gold    = "#d1951d", -- 178  布尔 / 存储类 / 当前标签
  const   = "#d19a66", -- 218  Constant
  macro   = "#b888e2", -- 140  Macro
  define  = "#d881ed", -- 177  Define
  precond = "#d698fe", -- 139  PreCondit
  label   = "#df90ff", -- 104  Label
  delim   = "#74baac", -- 151  Delimiter, 青绿
  op      = "#87afff", -- 111  运算符
  char    = "#ff62b0", -- 75   字符字面量
  sp_char = "#6094db", -- 171  转义
  sp_key  = "#ff73b9", -- 59   SpecialKey
  class   = "#ff68dd", -- 207  原主题 pythonClass, 这里给构造器/类型定义
  dir     = "#5f87af", -- 67   Directory / FoldColumn
  fold    = "#af5faf", -- 133  Folded

  green_hi = "#86dc2f", -- 76   Search 底
  green_lo = "#67b11d", -- 114  markdown H3 / 次级绿
  yellow   = "#f9bb00", -- 81   Question
  cream    = "#fff06a", -- 229  ModeMsg
  orange   = "#d78700", -- 172  Todo
  warn     = "#dc752f", -- 136  Warning
  err      = "#e0211d", -- 160  Error
  hot      = "#ff4848", -- 214  WildMenu
  pink     = "#ffc8c8", -- 225  Debug
  sel_bg   = "#875faf", -- 97   PmenuSel 底
  teal_dk  = "#3c8380", -- 24   暗青, 给虚拟文本一类

  none = "NONE",
}

local BG = transparent and c.none or c.bg

local function hl(group, opts)
  vim.api.nvim_set_hl(0, group, opts)
end

-- ---- Editor UI -------------------------------------------------------------
hl("Normal",        { fg = c.fg, bg = BG })
hl("NormalNC",      { fg = c.fg, bg = BG })
hl("NormalFloat",   { fg = c.fg, bg = c.bg_alt })
hl("FloatBorder",   { fg = c.macro, bg = c.bg_alt })
hl("FloatTitle",    { fg = c.number, bg = c.bg_alt, bold = true })
hl("ColorColumn",   { bg = c.bg_dim })
hl("Cursor",        { fg = c.bg, bg = c.gold, bold = true })  -- 原主题: 235 on 178
hl("CursorLine",    { bg = c.bg_dim })
hl("CursorColumn",  { bg = c.bg_dim })
hl("CursorLineNr",  { fg = c.func, bold = true })             -- 原主题 170
hl("LineNr",        { fg = c.linenr })
hl("SignColumn",    { bg = BG })
hl("Folded",        { fg = c.fold, bg = c.bg_alt, bold = true })
hl("FoldColumn",    { fg = c.dir, bg = BG })
hl("VertSplit",     { fg = c.bg_alt })
hl("WinSeparator",  { fg = c.bg_alt })
hl("Visual",        { bg = c.sel })
hl("VisualNOS",     { bg = c.sel })
hl("Search",        { fg = c.bg, bg = c.green_hi, bold = true })
hl("IncSearch",     { fg = c.bg, bg = c.ident, bold = true })
hl("CurSearch",     { fg = c.bg, bg = c.ident, bold = true })
-- 原主题是绿字加粗下划线 + 透明底, 括号配对在满屏蓝紫里一眼能看见
hl("MatchParen",    { fg = "#00ff00", bold = true, underline = true })
hl("NonText",       { fg = c.nontext })
hl("Whitespace",    { fg = c.ws })
hl("SpecialKey",    { fg = c.sp_key })
hl("EndOfBuffer",   { fg = BG == c.none and c.bg or BG, bg = BG })
hl("Directory",     { fg = c.dir, bold = true })
hl("Title",         { fg = c.number, bold = true })
hl("ErrorMsg",      { fg = c.err, bold = true })
hl("WarningMsg",    { fg = c.warn, bold = true })
hl("ModeMsg",       { fg = c.cream })
hl("MoreMsg",       { fg = c.string })
hl("Question",      { fg = c.yellow })
hl("WildMenu",      { fg = c.hot, bg = c.sel })
hl("QuickFixLine",  { bg = c.sel })
hl("Conceal",       { fg = c.nontext })

-- 状态栏 / 标签栏。lualine 和 bufferline 是从 config/palette.lua 取色的, 而那边
-- 读的就是这几组, 所以改这里它们会跟着走, 不用再去动 plugins/ 下的文件
hl("StatusLine",    { fg = c.macro, bg = c.bg_hi })
hl("StatusLineNC",  { fg = c.fg_lo, bg = c.bg_alt })
hl("TabLine",       { fg = c.delim, bg = c.sel })
hl("TabLineFill",   { bg = c.bg_hi })
hl("TabLineSel",    { fg = c.gold, bg = c.sel_alt, bold = true })
hl("WinBar",        { fg = c.fg_dim, bg = BG })
hl("WinBarNC",      { fg = c.fg_lo, bg = BG })

-- 补全菜单 (原主题: 141 on bg1, 选中 251 on #875faf)
hl("Pmenu",         { fg = c.fg_dim, bg = c.bg_alt })
hl("PmenuSel",      { fg = c.fg_hi, bg = c.sel_bg, bold = true })
hl("PmenuSbar",     { bg = c.bg_alt })
hl("PmenuThumb",    { bg = c.sel_bg })
hl("PmenuKind",     { fg = c.keyword, bg = c.bg_alt })
hl("PmenuKindSel",  { fg = c.fg_hi, bg = c.sel_bg })
hl("PmenuExtra",    { fg = c.fg_lo, bg = c.bg_alt })
hl("PmenuExtraSel", { fg = c.fg_hi, bg = c.sel_bg })

-- ---- 传统语法组 ------------------------------------------------------------
hl("Comment",       { fg = c.comment, italic = true })
hl("Constant",      { fg = c.const })
hl("String",        { fg = c.string })
hl("Character",     { fg = c.char })
hl("Number",        { fg = c.number })
hl("Boolean",       { fg = c.gold })
hl("Float",         { fg = c.float })
hl("Identifier",    { fg = c.ident })
hl("Function",      { fg = c.func, bold = true })
hl("Statement",     { fg = c.keyword })
hl("Conditional",   { fg = c.keyword, bold = true })
hl("Repeat",        { fg = c.keyword, bold = true })
hl("Label",         { fg = c.label })
hl("Operator",      { fg = c.op })
hl("Keyword",       { fg = c.keyword, bold = true, italic = true })
hl("Exception",     { fg = c.ident, bold = true })
hl("PreProc",       { fg = c.number })
hl("PreCondit",     { fg = c.precond })
hl("Include",       { fg = c.define })
hl("Define",        { fg = c.define })
hl("Macro",         { fg = c.macro })
hl("Type",          { fg = c.keyword })
hl("StorageClass",  { fg = c.gold, bold = true })
hl("Structure",     { fg = c.keyword, bold = true })
hl("Typedef",       { fg = c.keyword })
hl("Special",       { fg = c.func })
hl("SpecialChar",   { fg = c.sp_char, bold = true })
hl("SpecialComment",{ fg = c.fg_lo, italic = true })
hl("Tag",           { fg = c.ident })
hl("Delimiter",     { fg = c.delim })
hl("Debug",         { fg = c.pink })
hl("Underlined",    { underline = true })
hl("Ignore",        { fg = c.fg_lo })
hl("Error",         { fg = c.err, bold = true })
hl("Todo",          { fg = c.orange, bold = true })

-- ---- Treesitter ------------------------------------------------------------
-- 原主题没有 @组 (它比 treesitter 早), 下面这层是按它的色相分配推的: 蓝=关键字与
-- 类型, 紫=函数, 玫红=标识符/成员, 绿=字符串, 粉紫=数字与预处理。
hl("@variable",             { fg = c.fg })
hl("@variable.builtin",     { fg = c.keyword, bold = true })   -- self / this, 原主题 pythonSelf 就是蓝加粗
hl("@variable.parameter",   { fg = "#afafff" })                -- 原主题 pythonParameters 147
hl("@variable.member",      { fg = c.ident })                  -- 字段, 跟 Identifier 一格
hl("@constant",             { fg = c.const })
hl("@constant.builtin",     { fg = c.gold, bold = true })
hl("@constant.macro",       { fg = c.macro })
hl("@module",               { fg = c.gold, bold = true })      -- 原主题 cppSTLnamespace 178
hl("@label",                { fg = c.label })

hl("@string",               { fg = c.string })
hl("@string.documentation", { fg = c.string })
hl("@string.escape",        { fg = c.sp_char, bold = true })
hl("@string.special",       { fg = c.sp_char })
hl("@string.regexp",        { fg = c.delim })
hl("@character",            { fg = c.char })
hl("@character.special",    { fg = c.sp_char, bold = true })
hl("@number",               { fg = c.number })
hl("@number.float",         { fg = c.float })
hl("@boolean",              { fg = c.gold })

hl("@function",             { fg = c.func, bold = true })
hl("@function.builtin",     { fg = c.func, bold = true })
hl("@function.call",        { fg = c.func, bold = true })
hl("@function.method",      { fg = c.func, bold = true })
hl("@function.method.call", { fg = c.ident, bold = true })     -- 原主题 goMethodCall 168
hl("@function.macro",       { fg = c.macro })
hl("@constructor",          { fg = c.class, bold = true })     -- 原主题 pythonClass 207

hl("@keyword",              { fg = c.keyword, bold = true, italic = true })
hl("@keyword.function",     { fg = c.keyword, bold = true, italic = true })
hl("@keyword.operator",     { fg = c.keyword, bold = true })
hl("@keyword.return",       { fg = c.ident, bold = true })     -- 落点, 从蓝里拆出来
hl("@keyword.exception",    { fg = c.ident, bold = true })
hl("@keyword.conditional",  { fg = c.keyword, bold = true })
hl("@keyword.repeat",       { fg = c.keyword, bold = true })
hl("@keyword.import",       { fg = c.define })                 -- import / #include 走 Define 那格粉紫
hl("@keyword.directive",    { fg = c.number })
hl("@keyword.storage",      { fg = c.gold, bold = true })
hl("@keyword.coroutine",    { fg = c.keyword, bold = true, italic = true })

hl("@type",                 { fg = c.keyword })
hl("@type.builtin",         { fg = c.keyword, italic = true })
hl("@type.definition",      { fg = c.class })
hl("@type.qualifier",       { fg = c.gold, bold = true })      -- const / static
hl("@attribute",            { fg = c.func, bold = true })      -- 装饰器, 原主题 pythonDecorator 169
hl("@property",             { fg = c.ident })
hl("@field",                { fg = c.ident })

hl("@operator",             { fg = c.op })
hl("@punctuation",          { fg = c.delim })
hl("@punctuation.bracket",  { fg = c.delim })
hl("@punctuation.delimiter",{ fg = c.delim })
hl("@punctuation.special",  { fg = c.sp_char })

hl("@comment",              { fg = c.comment, italic = true })
hl("@comment.documentation",{ fg = c.comment, italic = true })
hl("@comment.error",        { fg = c.err, bold = true })
hl("@comment.warning",      { fg = c.warn, bold = true })
hl("@comment.todo",         { fg = c.orange, bold = true })
hl("@comment.note",         { fg = c.comment, bold = true })

hl("@tag",                  { fg = c.ident })
hl("@tag.builtin",          { fg = c.ident, bold = true })
hl("@tag.attribute",        { fg = c.keyword })
hl("@tag.delimiter",        { fg = c.delim })

-- markup: 标题按原主题的 markdownH1..H6 走 蓝→绿→草绿→金, 五六级不加粗
hl("@markup.heading.1",     { fg = c.keyword, bold = true })
hl("@markup.heading.2",     { fg = c.string, bold = true })
hl("@markup.heading.3",     { fg = c.green_lo, bold = true })
hl("@markup.heading.4",     { fg = c.gold, bold = true })
hl("@markup.heading.5",     { fg = c.keyword })
hl("@markup.heading.6",     { fg = c.string })
hl("@markup.strong",        { bold = true })
hl("@markup.italic",        { italic = true })
hl("@markup.strikethrough", { strikethrough = true })
hl("@markup.underline",     { underline = true })
hl("@markup.raw",           { fg = c.green_lo })               -- 原主题 mkdCode 114
hl("@markup.raw.block",     { fg = c.green_lo })
hl("@markup.link",          { fg = c.delim, underline = true })
hl("@markup.link.label",    { fg = c.func })
hl("@markup.link.url",      { fg = c.delim, underline = true })
hl("@markup.list",          { fg = c.op })
hl("@markup.list.checked",  { fg = c.string })
hl("@markup.list.unchecked",{ fg = c.fg_lo })
hl("@markup.quote",         { fg = c.fg_lo, italic = true })
hl("@markup.math",          { fg = c.gold })                   -- 公式给暖色, 在满屏蓝紫里认得出来
hl("@markup.environment",   { fg = c.define })                 -- \begin \end

hl("@diff.plus",            { fg = c.string })
hl("@diff.minus",           { fg = c.ident })
hl("@diff.delta",           { fg = c.gold })

-- ---- LSP 语义 token --------------------------------------------------------
-- clangd / pyright 发的语义 token 优先级高于 treesitter, 不铺这层会出现"同一个
-- 符号在有没有 LSP 时两种颜色"
hl("@lsp.type.class",         { fg = c.class })
hl("@lsp.type.struct",        { fg = c.class })
hl("@lsp.type.enum",          { fg = c.class })
hl("@lsp.type.interface",     { fg = c.class, italic = true })
hl("@lsp.type.type",          { fg = c.keyword })
hl("@lsp.type.typeParameter", { fg = c.keyword, italic = true })
hl("@lsp.type.namespace",     { fg = c.gold, bold = true })
hl("@lsp.type.function",      { fg = c.func, bold = true })
hl("@lsp.type.method",        { fg = c.func, bold = true })
hl("@lsp.type.macro",         { fg = c.macro })
hl("@lsp.type.property",      { fg = c.ident })
hl("@lsp.type.variable",      { fg = c.fg })
hl("@lsp.type.parameter",     { fg = "#afafff" })
hl("@lsp.type.enumMember",    { fg = c.const })
hl("@lsp.type.keyword",       { fg = c.keyword, bold = true, italic = true })
hl("@lsp.type.comment",       { fg = c.comment, italic = true })
hl("@lsp.type.decorator",     { fg = c.func, bold = true })
hl("@lsp.type.operator",      { fg = c.op })
hl("@lsp.type.string",        { fg = c.string })
hl("@lsp.type.number",        { fg = c.number })
hl("@lsp.mod.readonly",       { fg = c.const })
hl("@lsp.mod.deprecated",     { strikethrough = true })
hl("@lsp.typemod.variable.readonly",  { fg = c.const })
hl("@lsp.typemod.function.defaultLibrary", { fg = c.func, bold = true })
hl("@lsp.typemod.variable.defaultLibrary", { fg = c.keyword, bold = true })

-- ---- 诊断 ------------------------------------------------------------------
hl("DiagnosticError", { fg = c.err })
hl("DiagnosticWarn",  { fg = c.warn })
hl("DiagnosticInfo",  { fg = c.keyword })
hl("DiagnosticHint",  { fg = c.comment })
hl("DiagnosticOk",    { fg = c.string })
hl("DiagnosticUnderlineError", { undercurl = true, sp = c.err })
hl("DiagnosticUnderlineWarn",  { undercurl = true, sp = c.warn })
hl("DiagnosticUnderlineInfo",  { undercurl = true, sp = c.keyword })
hl("DiagnosticUnderlineHint",  { undercurl = true, sp = c.comment })
hl("DiagnosticVirtualTextError", { fg = c.err, bg = c.bg_alt })
hl("DiagnosticVirtualTextWarn",  { fg = c.warn, bg = c.bg_alt })
hl("DiagnosticVirtualTextInfo",  { fg = c.keyword, bg = c.bg_alt })
hl("DiagnosticVirtualTextHint",  { fg = c.teal_dk, bg = c.bg_alt })
hl("DiagnosticUnnecessary", { fg = c.nontext })
hl("DiagnosticDeprecated",  { strikethrough = true })
hl("LspReferenceText",  { bg = c.sel })
hl("LspReferenceRead",  { bg = c.sel })
hl("LspReferenceWrite", { bg = c.sel, bold = true })
hl("LspInlayHint",      { fg = c.teal_dk, bg = c.bg_dim, italic = true })
hl("LspSignatureActiveParameter", { fg = c.gold, bold = true })
hl("LspCodeLens",       { fg = c.fg_lo, italic = true })

-- ---- Git / diff ------------------------------------------------------------
-- 原主题的 DiffAdd/Change 是 reverse 反显的 (gruvbox 抄来的那几行), 在 nvim 里
-- 反显会把 treesitter 的前景色全盖掉, 所以改成实底
hl("DiffAdd",    { bg = "#1d3a2e" })
hl("DiffChange", { bg = "#2a2a3d" })
hl("DiffDelete", { fg = c.err, bg = "#3a1a1d" })
hl("DiffText",   { bg = "#3d3d58", bold = true })
hl("Added",      { fg = c.string })
hl("Changed",    { fg = c.gold })
hl("Removed",    { fg = c.ident })
hl("GitSignsAdd",      { fg = c.string })
hl("GitSignsChange",   { fg = c.gold })
hl("GitSignsDelete",   { fg = c.err })
hl("GitSignsAddNr",    { fg = c.string })
hl("GitSignsChangeNr", { fg = c.gold })
hl("GitSignsDeleteNr", { fg = c.err })
hl("GitSignsCurrentLineBlame", { fg = c.nontext, italic = true })

-- ---- Neo-tree --------------------------------------------------------------
hl("NeoTreeNormal",       { fg = c.fg, bg = c.bg_alt })
hl("NeoTreeNormalNC",     { fg = c.fg, bg = c.bg_alt })
hl("NeoTreeEndOfBuffer",  { fg = c.bg_alt, bg = c.bg_alt })
hl("NeoTreeWinSeparator", { fg = c.bg_dim, bg = c.bg_alt })
hl("NeoTreeRootName",     { fg = c.func, bold = true })   -- 原主题 NERDTreeCWD 169
hl("NeoTreeDirectoryName",{ fg = c.keyword, bold = true }) -- NERDTreeDir 68
hl("NeoTreeDirectoryIcon",{ fg = c.keyword })
hl("NeoTreeFileName",     { fg = c.fg })
hl("NeoTreeFileIcon",     { fg = c.fg_dim })
hl("NeoTreeIndentMarker", { fg = c.nontext })
hl("NeoTreeGitAdded",     { fg = c.string })
hl("NeoTreeGitModified",  { fg = c.gold })
hl("NeoTreeGitDeleted",   { fg = c.err })
hl("NeoTreeGitUntracked", { fg = c.green_lo })
hl("NeoTreeGitConflict",  { fg = c.ident, bold = true })
hl("NeoTreeGitIgnored",   { fg = c.nontext })
hl("NeoTreeCursorLine",   { bg = c.sel })
hl("NeoTreeFloatBorder",  { fg = c.macro, bg = c.bg_alt })
hl("NeoTreeTitleBar",     { fg = c.bg, bg = c.func, bold = true })

-- ---- blink.cmp -------------------------------------------------------------
hl("BlinkCmpMenu",          { fg = c.fg_dim, bg = c.bg_alt })
hl("BlinkCmpMenuBorder",    { fg = c.macro, bg = c.bg_alt })
hl("BlinkCmpMenuSelection", { fg = c.fg_hi, bg = c.sel_bg, bold = true })
hl("BlinkCmpLabel",         { fg = c.fg_dim })
hl("BlinkCmpLabelMatch",    { fg = c.gold, bold = true })
hl("BlinkCmpLabelDetail",   { fg = c.fg_lo })
hl("BlinkCmpKind",          { fg = c.keyword })
hl("BlinkCmpDoc",           { fg = c.fg, bg = c.bg_alt })
hl("BlinkCmpDocBorder",     { fg = c.macro, bg = c.bg_alt })
hl("BlinkCmpGhostText",     { fg = c.nontext, italic = true })
hl("BlinkCmpSignatureHelp", { fg = c.fg, bg = c.bg_alt })

-- ---- fzf-lua ---------------------------------------------------------------
hl("FzfLuaNormal",     { fg = c.fg, bg = c.bg_alt })
hl("FzfLuaBorder",     { fg = c.macro, bg = c.bg_alt })
hl("FzfLuaTitle",      { fg = c.number, bold = true })
hl("FzfLuaCursorLine", { bg = c.sel })
hl("FzfLuaHeaderText", { fg = c.ident })
hl("FzfLuaPathLineNr", { fg = c.linenr })

-- ---- flash.nvim ------------------------------------------------------------
-- 原主题 EasyMotionTarget 是 #86dc2f 亮绿加粗, 跳转标签沿用
hl("FlashLabel",   { fg = c.bg, bg = c.green_hi, bold = true })
hl("FlashMatch",   { fg = c.fg_hi, bg = c.sel })
hl("FlashCurrent", { fg = c.bg, bg = c.gold, bold = true })

-- ---- which-key -------------------------------------------------------------
hl("WhichKey",          { fg = c.func, bold = true })  -- 原主题 LeaderGuideKeys 169
hl("WhichKeyGroup",     { fg = c.keyword, bold = true })
hl("WhichKeyDesc",      { fg = c.fg })
hl("WhichKeySeparator", { fg = c.string })             -- LeaderGuideBrackets 36
hl("WhichKeyFloat",     { bg = c.bg_alt })
hl("WhichKeyBorder",    { fg = c.macro, bg = c.bg_alt })
hl("WhichKeyIconRed",    { fg = c.err })
hl("WhichKeyIconOrange", { fg = c.warn })
hl("WhichKeyIconYellow", { fg = c.gold })
hl("WhichKeyIconGreen",  { fg = c.string })
hl("WhichKeyIconAzure",  { fg = c.op })
hl("WhichKeyIconBlue",   { fg = c.keyword })
hl("WhichKeyIconCyan",   { fg = c.comment })
hl("WhichKeyIconPurple", { fg = c.func })
hl("WhichKeyIconGrey",   { fg = c.fg_lo })

-- ---- todo-comments / 其它 --------------------------------------------------
hl("TodoBgTODO",  { fg = c.bg, bg = c.orange, bold = true })
hl("TodoFgTODO",  { fg = c.orange })
hl("TodoBgFIX",   { fg = c.bg, bg = c.err, bold = true })
hl("TodoFgFIX",   { fg = c.err })
hl("TodoBgNOTE",  { fg = c.bg, bg = c.string, bold = true })
hl("TodoFgNOTE",  { fg = c.string })
hl("TodoBgWARN",  { fg = c.bg, bg = c.warn, bold = true })
hl("TodoFgWARN",  { fg = c.warn })

hl("SmoothCursor", { fg = c.func })
hl("SpellBad",   { undercurl = true, sp = c.ident })
hl("SpellCap",   { undercurl = true, sp = c.keyword })
hl("SpellRare",  { undercurl = true, sp = c.const })
hl("SpellLocal", { undercurl = true, sp = c.comment })

-- ---- :terminal 的 16 色 ----------------------------------------------------
-- 必须设。terminal_color_* 是全局变量, 主题不设就不会被清掉 —— 从别的主题切过来
-- 时状态栏/标签栏会读到上一套留下的颜色 (config/palette.lua 里写了来龙去脉)
local term = {
  c.bg,      c.err,      c.string,   c.gold,
  c.keyword, c.func,     c.comment,  c.fg,
  c.fg_lo,   c.ident,    c.green_hi, c.yellow,
  c.op,      c.number,   c.delim,    "#e4e4e4",
}
for i, color in ipairs(term) do
  vim.g["terminal_color_" .. (i - 1)] = color
end
