-- ============================================================================
-- visual-studio-dark — Microsoft Visual Studio (IDE) 的 Dark 主题移植
--
-- 注意不是 VS Code。两套配色是两个东西, 常被混为一谈:
--
--                VS (本主题)      VS Code Dark+     dark2026
--   关键字        #569CD6 蓝       #569CD6 蓝        #FF7B72 红
--   控制流        #D8A0DF 紫       #C586C0 紫        #FF7B72 红
--   字符串        #D69D85 砖红     #CE9178 橙        #A5D6FF 淡蓝
--   注释          #57A64A 绿       #6A9955 绿        #8B949E 灰蓝
--   类型          #4EC9B0 青绿     #4EC9B0 青绿      #4EC9B0 青绿
--   函数/方法     #DCDCAA 卡其     #DCDCAA 卡其      #D2A8FF 紫
--   局部变量/参数 #9CDCFE 淡蓝     #9CDCFE 淡蓝      #FFA657 橙
--
-- 最像 VS 的一点是它"该不上色的就不上色": 字段、属性、枚举成员、命名空间在 VS
-- 里都是普通的 #DCDCDC —— 屏幕上有颜色的地方比 VS Code 少一截。下面照做了, 别
-- 当成漏配。
--
-- ---- 色值来源 --------------------------------------------------------------
--
-- 不是照着截图吸的。编辑区的语义色直接来自 VS 自己发布的配色文件:
--
--   dotnet/roslyn — src/VisualStudio/Core/Def/ColorSchemes/VisualStudio2019.xml
--   里 <Theme Name="Dark" GUID="{1ded0138-47ce-435e-84ef-9ec1f439b749}"> 那一段
--
-- 这是 VS 装机时真正写进注册表的那份 (同目录的 .pkgdef 是它的二进制形态), 所以
-- class/struct/enum/interface/local/parameter/method/keyword-control/xml-doc
-- 这些是原值, 不是近似。
--
-- 界面壳的颜色 (#252526 / #2D2D30 / #3F3F46 / #333337 / #007ACC / #3399FF /
-- #F1F1F1) 来自微软的 Color Value Reference 文档的 Dark theme 列。
--
-- ⚠ 有三个值 roslyn 那份管不到 (它只覆盖自己的 MEF 项, 基础语法色在 VS 内核里),
--   是按公认值填的, 没找到可引用的官方文件:
--     keyword    #569CD6   -- 被 nikeee/visual-studio-dark 那份 tmTheme 印证
--     number     #B5CEA8
--     preproc    #9B9B9B   -- #define / #include 那圈灰
--     cpp_macro  #BD63C5   -- VS 的 C++ 宏色, 这个最没把握
--   要改的话改下面 c 表里对应那一行就行。
--
-- ⚠ 文档注释 #608B4E 在 #1E1E1E 上只有 4.21:1, 低于 plugins/colorscheme.lua 里
--   那条 4.5 的下限 —— 但普通注释 #57A64A 有 5.52:1 是达标的, 而那段代码是"普通
--   注释达标就整个跳过", 所以 @comment.documentation 不会被自动推亮。VS 原样就是
--   这么暗。嫌暗把下面 doc_cmt 换成 #6A9955 (5.09:1) 或直接用 c.comment。
-- ============================================================================

vim.cmd("highlight clear")
if vim.fn.exists("syntax_on") == 1 then
  vim.cmd("syntax reset")
end
vim.o.background = "dark"
vim.g.colors_name = "visual-studio-dark"

-- 想让编辑区透出终端背景就改成 true (浮窗/侧栏仍保持实色)
local transparent = false

-- ---- 底色深浅 --------------------------------------------------------------
-- 改这一行切换, 三档:
--
--   "vs"     VS 原样。编辑区 #1e1e1e, 工具窗口 #252526, 都是微软文档里的原值
--   "dark"   压深一档 (当前)。编辑区 #141415
--   "black"  近黑。编辑区 #0b0b0c
--
-- 只动背景那一组, 前景色一个都不碰 —— 所以对比度只升不降, 语法色仍是 VS 的原值。
-- 三档保持了 VS 那套壳的相对层次 (编辑区最深, 工具窗口比它亮一档, 标签/悬停再
-- 亮一档), 换句话说是把整条梯子往下搬, 不是把它压扁。
local depth = "dark"

local ramp = {
  vs    = { bg = "#1e1e1e", alt = "#252526", line = "#2a2a2b", tab = "#2d2d30",
            hover = "#333337", border = "#3f3f46", border_lo = "#2b2b2c",
            linenr = "#5a5a5a", nontext = "#3a3a3a", ws = "#2f2f2f" },
  dark  = { bg = "#141415", alt = "#1a1a1c", line = "#1f1f21", tab = "#212124",
            hover = "#26262a", border = "#33333a", border_lo = "#202022",
            linenr = "#565659", nontext = "#303032", ws = "#262628" },
  black = { bg = "#0b0b0c", alt = "#111113", line = "#161618", tab = "#17171a",
            hover = "#1c1c20", border = "#2a2a30", border_lo = "#161618",
            linenr = "#4e4e52", nontext = "#26262a", ws = "#1d1d20" },
}
local r = ramp[depth] or ramp.vs

-- ---- palette ---------------------------------------------------------------
local c = {
  none      = "NONE",

  -- 界面壳 (Color Value Reference, Dark 列; 深浅见上面的 depth)
  bg        = r.bg,        -- 编辑区
  bg_alt    = r.alt,       -- 工具窗口 / 侧栏 / 浮窗
  bg_tab    = r.tab,       -- 非活动标签 / 工具栏
  bg_hover  = r.hover,     -- 悬停 / 菜单
  bg_line   = r.line,      -- 当前行 (VS 画的是细边框, nvim 这边改成淡填充)
  bg_sel    = "#264f78",   -- 选中文本
  bg_find   = "#623315",   -- 查找结果 (由 VS 的琥珀高亮压暗到深色底上)
  border    = r.border,
  border_lo = r.border_lo, -- 更淡的分隔线 / 缩进线

  -- 前景
  fg        = "#dcdcdc", -- Plain Text
  fg_ui     = "#f1f1f1", -- 界面文字
  fg_dim    = "#9b9b9b", -- 预处理指令 / 次要
  fg_lo     = "#808080", -- 被排除的代码 / 行号
  fg_op     = "#b4b4b4", -- 运算符

  -- 强调 (VS 的蓝)
  accent    = "#007acc", -- 焦点边框 / 按下态 (MS 文档的 "Border: selected")
  accent_hi = "#3399ff", -- 选中项

  -- 状态栏。VS 的状态栏是跟状态变色的: 未打开解决方案紫, 打开变蓝 (#007acc),
  -- 编译中深蓝, 调试中橙 (#ca5100)。这里取紫的那一档 —— 蓝那一档虽然同样是
  -- VS 的真色 (微软文档里 "Default status bar background" 就是 #007acc), 但
  -- 搬到 nvim 上比例完全变了: VS 里那是整窗最底下一条 22px 的细边, 这边 lualine
  -- 把 a/b/c 三段全刷成一个底色, 成了贯穿全屏的亮带, 上面还叠着 bufferline。
  -- 紫这一档亮度只有蓝的 1/3.4, 白字可读性 8.91:1 (蓝只有 3.99:1)。
  sl_bg     = "#68217a",

  -- 语法
  comment   = "#57a64a", -- 注释
  doc_cmt   = "#608b4e", -- XML 文档注释
  string    = "#d69d85", -- 字符串 (含 verbatim / 正则文本)
  number    = "#b5cea8",
  keyword   = "#569cd6", -- 蓝: 声明关键字
  ctrl_kw   = "#d8a0df", -- 紫: 控制流 if/for/return/throw
  type      = "#4ec9b0", -- 青绿: class / delegate / namespace
  struct    = "#86c691", -- 结构体单独一档
  enum      = "#b8d7a3", -- enum / interface / 类型参数
  local_var = "#9cdcfe", -- 局部变量 / 参数
  method    = "#dcdcaa", -- 方法 / 扩展方法 / 重载运算符
  preproc   = "#9b9b9b",
  cpp_macro = "#bd63c5",

  -- 正则 (roslyn 那份里有, 顺手用作 markup 的点缀色)
  re_class  = "#2eabfe",
  re_anchor = "#f979ae",
  re_group  = "#05c3ba",
  re_esc    = "#ffd68f",
  cdata     = "#e9d585",

  -- 诊断 / 状态
  err       = "#fc3e36", -- roslyn: inline diagnostics - syntax error
  warn      = "#95bd7d", -- roslyn: inline diagnostics - compiler warning
  info      = "#9cdcfe",
  hint      = "#4ec9b0",
  ok        = "#86c691",

  -- diff
  diff_add  = "#123018",
  diff_chg  = "#1f2a3a",
  diff_del  = "#3a1416",
  diff_txt  = "#1d3b52",
}

local BG = transparent and c.none or c.bg

local function hl(group, opts)
  vim.api.nvim_set_hl(0, group, opts)
end

-- ---- Editor UI -------------------------------------------------------------
hl("Normal",        { fg = c.fg, bg = BG })
hl("NormalNC",      { fg = c.fg, bg = BG })
hl("NormalFloat",   { fg = c.fg, bg = c.bg_alt })
hl("FloatBorder",   { fg = c.border, bg = c.bg_alt })
hl("FloatTitle",    { fg = c.accent_hi, bg = c.bg_alt, bold = true })
hl("ColorColumn",   { bg = c.bg_alt })
hl("Cursor",        { fg = c.bg, bg = c.fg })
hl("CursorLine",    { bg = c.bg_line })
hl("CursorColumn",  { bg = c.bg_line })
hl("CursorLineNr",  { fg = c.fg_ui, bold = true })
hl("LineNr",        { fg = r.linenr })
hl("SignColumn",    { bg = BG })
hl("Folded",        { fg = c.fg_dim, bg = c.bg_alt })
hl("FoldColumn",    { fg = c.fg_lo, bg = BG })
hl("VertSplit",     { fg = c.border_lo })
hl("WinSeparator",  { fg = c.border_lo })
hl("Visual",        { bg = c.bg_sel })
hl("VisualNOS",     { bg = c.bg_sel })
hl("Search",        { bg = c.bg_find })
hl("IncSearch",     { fg = c.bg, bg = c.re_esc, bold = true })
hl("CurSearch",     { fg = c.bg, bg = c.re_esc, bold = true })
hl("MatchParen",    { bg = "#3a4a52", bold = true })
hl("NonText",       { fg = r.nontext })
hl("Whitespace",    { fg = r.ws })
hl("SpecialKey",    { fg = r.nontext })
hl("EndOfBuffer",   { fg = BG == c.none and c.bg or BG, bg = BG })
hl("Directory",     { fg = c.local_var })
hl("Title",         { fg = c.accent_hi, bold = true })
hl("ErrorMsg",      { fg = c.err, bold = true })
hl("WarningMsg",    { fg = c.re_esc })
hl("ModeMsg",       { fg = c.fg })
hl("MoreMsg",       { fg = c.type })
hl("Question",      { fg = c.type })
hl("WildMenu",      { fg = c.fg_ui, bg = c.accent_hi })
hl("QuickFixLine",  { bg = c.bg_sel })
hl("Conceal",       { fg = c.fg_lo })

-- Statusline / Tabline: 走 VS 的壳色, 状态栏用 VS 那条紫 (见 c.sl_bg 的注释)。
-- lualine 是从 config/palette.lua 的 sl_bg 取色的, 而那个字段读的就是这一组,
-- 所以改这里 lualine 会跟着走, 不用再去动 plugins/lualine.lua
hl("StatusLine",    { fg = c.fg_ui, bg = c.sl_bg })
hl("StatusLineNC",  { fg = c.fg_dim, bg = c.bg_tab })
hl("TabLine",       { fg = c.fg_dim, bg = c.bg_tab })
hl("TabLineFill",   { bg = c.bg_tab })
hl("TabLineSel",    { fg = c.fg_ui, bg = c.bg, bold = true })
hl("WinBar",        { fg = c.fg_dim, bg = BG })
hl("WinBarNC",      { fg = c.fg_lo, bg = BG })

-- 补全菜单
hl("Pmenu",         { fg = c.fg, bg = c.bg_hover })
hl("PmenuSel",      { fg = c.fg_ui, bg = c.accent_hi })
hl("PmenuSbar",     { bg = c.bg_hover })
hl("PmenuThumb",    { bg = c.border })
hl("PmenuKind",     { fg = c.type, bg = c.bg_hover })
hl("PmenuKindSel",  { fg = c.fg_ui, bg = c.accent_hi })
hl("PmenuExtra",    { fg = c.fg_dim, bg = c.bg_hover })
hl("PmenuExtraSel", { fg = c.fg_ui, bg = c.accent_hi })

-- ---- 传统语法组 ------------------------------------------------------------
-- VS 的分配: 蓝=声明关键字 / 紫=控制流 / 砖红=字符串 / 绿=注释 / 青绿=类型 /
-- 卡其=方法 / 淡蓝=局部变量和参数。剩下的一律 Plain Text。
hl("Comment",       { fg = c.comment })
hl("Constant",      { fg = c.fg })
hl("String",        { fg = c.string })
hl("Character",     { fg = c.string })
hl("Number",        { fg = c.number })
hl("Boolean",       { fg = c.keyword })
hl("Float",         { fg = c.number })
hl("Identifier",    { fg = c.fg })
hl("Function",      { fg = c.method })
hl("Statement",     { fg = c.keyword })
hl("Conditional",   { fg = c.ctrl_kw })
hl("Repeat",        { fg = c.ctrl_kw })
hl("Label",         { fg = c.fg })
hl("Operator",      { fg = c.fg_op })
hl("Keyword",       { fg = c.keyword })
hl("Exception",     { fg = c.ctrl_kw })
hl("PreProc",       { fg = c.preproc })
hl("Include",       { fg = c.preproc })
hl("Define",        { fg = c.preproc })
hl("Macro",         { fg = c.cpp_macro })
hl("Type",          { fg = c.type })
hl("StorageClass",  { fg = c.keyword })
hl("Structure",     { fg = c.struct })
hl("Typedef",       { fg = c.type })
hl("Special",       { fg = c.re_esc })
hl("SpecialChar",   { fg = c.re_esc })
hl("Tag",           { fg = c.keyword })
hl("Delimiter",     { fg = c.fg })
hl("SpecialComment",{ fg = c.doc_cmt })
hl("Debug",         { fg = c.cpp_macro })
hl("Underlined",    { fg = c.local_var, underline = true })
hl("Error",         { fg = c.err })
hl("Todo",          { fg = c.bg, bg = c.re_esc, bold = true })

-- ---- Treesitter ------------------------------------------------------------
hl("@variable",             { fg = c.fg })
hl("@variable.builtin",     { fg = c.keyword })
hl("@variable.parameter",   { fg = c.local_var })  -- VS: parameter name
hl("@variable.member",      { fg = c.fg })         -- VS: field name = Plain Text
hl("@constant",             { fg = c.fg })
hl("@constant.builtin",     { fg = c.keyword })    -- true/false/null 走关键字蓝
hl("@constant.macro",       { fg = c.cpp_macro })
hl("@module",               { fg = c.type })       -- VS: module/namespace name
hl("@string",               { fg = c.string })
hl("@string.escape",        { fg = c.re_esc })
hl("@string.special",       { fg = c.re_esc })
hl("@string.regexp",        { fg = c.string })
hl("@character",            { fg = c.string })
hl("@character.special",    { fg = c.re_esc })
hl("@number",               { fg = c.number })
hl("@number.float",         { fg = c.number })
hl("@boolean",              { fg = c.keyword })
hl("@function",             { fg = c.method })
hl("@function.builtin",     { fg = c.method })
hl("@function.call",        { fg = c.method })
hl("@function.method",      { fg = c.method })
hl("@function.method.call", { fg = c.method })
hl("@function.macro",       { fg = c.cpp_macro })
hl("@constructor",          { fg = c.type })
hl("@keyword",              { fg = c.keyword })
hl("@keyword.function",     { fg = c.keyword })
hl("@keyword.operator",     { fg = c.keyword })
hl("@keyword.modifier",     { fg = c.keyword })
hl("@keyword.type",         { fg = c.keyword })
hl("@keyword.coroutine",    { fg = c.ctrl_kw })
-- 控制流: VS 单独有 "Keyword - Control" 这一档, 是它跟 VS Code 最直观的区别
hl("@keyword.return",       { fg = c.ctrl_kw })
hl("@keyword.conditional",  { fg = c.ctrl_kw })
hl("@keyword.repeat",       { fg = c.ctrl_kw })
hl("@keyword.exception",    { fg = c.ctrl_kw })
hl("@keyword.import",       { fg = c.preproc })    -- #include / using / import
hl("@keyword.directive",    { fg = c.preproc })
hl("@operator",             { fg = c.fg_op })
hl("@type",                 { fg = c.type })
hl("@type.builtin",         { fg = c.keyword })    -- int/double 在 VS 里是关键字
hl("@type.definition",      { fg = c.type })
hl("@type.qualifier",       { fg = c.keyword })
hl("@attribute",            { fg = c.type })
hl("@property",             { fg = c.fg })
hl("@field",                { fg = c.fg })
hl("@label",                { fg = c.fg })
hl("@punctuation",          { fg = c.fg })
hl("@punctuation.bracket",  { fg = c.fg })
hl("@punctuation.delimiter",{ fg = c.fg })
hl("@punctuation.special",  { fg = c.re_esc })
hl("@comment",              { fg = c.comment })
hl("@comment.documentation",{ fg = c.doc_cmt })
hl("@comment.error",        { fg = c.err })
hl("@comment.warning",      { fg = c.re_esc })
hl("@comment.note",         { fg = c.type })
hl("@comment.todo",         { fg = c.bg, bg = c.re_esc, bold = true })
hl("@tag",                  { fg = c.keyword })
hl("@tag.builtin",          { fg = c.keyword })
hl("@tag.attribute",        { fg = c.local_var })
hl("@tag.delimiter",        { fg = c.fg_op })
hl("@diff.plus",            { fg = c.ok })
hl("@diff.minus",           { fg = c.err })

-- markup (markdown / latex): VS 没有对应设定, 用它的正则那组点缀色搭
hl("@markup.heading",       { fg = c.keyword, bold = true })
hl("@markup.heading.1",     { fg = c.type, bold = true })
hl("@markup.heading.2",     { fg = c.keyword, bold = true })
hl("@markup.heading.3",     { fg = c.local_var, bold = true })
hl("@markup.strong",        { fg = c.fg_ui, bold = true })
hl("@markup.italic",        { fg = c.fg, italic = true })
hl("@markup.strikethrough", { fg = c.fg_lo, strikethrough = true })
hl("@markup.link",          { fg = c.re_group, underline = true })
hl("@markup.link.label",    { fg = c.local_var })
hl("@markup.raw",           { fg = c.string })
hl("@markup.list",          { fg = c.ctrl_kw })
hl("@markup.quote",         { fg = c.comment, italic = true })
hl("@markup.math",          { fg = c.cdata })      -- 公式: 醒目但不抢注释的绿

-- ---- LSP 语义 token --------------------------------------------------------
-- VS 的配色本质是语义驱动的 (class 和 struct 不同色、局部变量和字段不同色, 这些
-- 只有语义信息给得出), 所以这一段才是本主题的重点。名字对着 roslyn 那份原样映射,
-- clangd / pyright 用的是同一套 LSP 标准 token 名。
--
-- ⚠ 但 LSP token 的优先级是 125, treesitter 是 100 —— 语义 token 一到就盖在
--   treesitter 上面。所以只在"语义确实比语法知道得多"的地方设色, 反过来
--   treesitter 分得更细的那些必须留空 (下面第二组), 留空 = 这个组不贡献任何属性,
--   底下 treesitter 的颜色照常透出来。
--
--   踩过的坑: @lsp.type.keyword 一上色, if / return / for 就从控制流的粉紫
--   #D8A0DF 被压成普通关键字的蓝 —— 表现是"LSP 一挂上关键字就变色"。LSP 标准
--   只有一个笼统的 keyword, 分不出控制流, 而 VS 恰恰把 "Keyword - Control"
--   单列一档, 只有 treesitter 的 @keyword.conditional/.return 给得出来。
--
--   要查某个 token 到底是谁画的, 光标停上去 :Inspect, 它会按优先级列全部命中项。

-- 第一组: 语义信息比语法多, 由 LSP 说了算
hl("@lsp.type.class",         { fg = c.type })
hl("@lsp.type.decorator",     { fg = c.type })
hl("@lsp.type.enum",          { fg = c.enum })
hl("@lsp.type.enumMember",    { fg = c.fg })       -- VS 留空 = Plain Text
hl("@lsp.type.event",         { fg = c.fg })
hl("@lsp.type.function",      { fg = c.method })
hl("@lsp.type.interface",     { fg = c.enum })
hl("@lsp.type.macro",         { fg = c.cpp_macro })
hl("@lsp.type.method",        { fg = c.method })
hl("@lsp.type.namespace",     { fg = c.type })
hl("@lsp.type.parameter",     { fg = c.local_var })
hl("@lsp.type.property",      { fg = c.fg })
hl("@lsp.type.struct",        { fg = c.struct })
hl("@lsp.type.type",          { fg = c.type })
hl("@lsp.type.typeParameter", { fg = c.enum })
hl("@lsp.type.variable",      { fg = c.local_var })  -- VS: local name
hl("@lsp.type.concept",       { fg = c.enum })       -- clangd 的 C++20 concept

-- 第二组: treesitter 分得更细, 一律留空让它透出来
hl("@lsp.type.keyword",       {})  -- 否则控制流的粉紫被压成关键字蓝
hl("@lsp.type.modifier",      {})  -- static/const 同上
hl("@lsp.type.operator",      {})  -- 否则 sizeof/new 这类关键字运算符被压成灰
hl("@lsp.type.string",        {})  -- 否则串里的 \n 转义色被抹平
hl("@lsp.type.number",        {})
hl("@lsp.type.regexp",        {})
hl("@lsp.type.comment",       {})  -- 否则注释里的 TODO/FIXME 高亮被盖掉
hl("@lsp.type.bracket",       {})
hl("@lsp.type.label",         {})
hl("@lsp.type.unknown",       {})
-- 修饰符: 全局变量/静态成员在 VS 里不额外着色, 只有 deprecated 划掉
hl("@lsp.mod.deprecated",     { strikethrough = true })
hl("@lsp.typemod.variable.readonly", { fg = c.local_var })
hl("@lsp.typemod.variable.fileScope", { fg = c.fg })
hl("@lsp.typemod.property.readonly",  { fg = c.fg })

-- ---- 诊断 ------------------------------------------------------------------
hl("DiagnosticError",       { fg = c.err })
hl("DiagnosticWarn",        { fg = c.re_esc })
hl("DiagnosticInfo",        { fg = c.info })
hl("DiagnosticHint",        { fg = c.hint })
hl("DiagnosticOk",          { fg = c.ok })
hl("DiagnosticUnderlineError", { undercurl = true, sp = c.err })
hl("DiagnosticUnderlineWarn",  { undercurl = true, sp = c.re_esc })
hl("DiagnosticUnderlineInfo",  { undercurl = true, sp = c.info })
hl("DiagnosticUnderlineHint",  { undercurl = true, sp = c.hint })
hl("DiagnosticVirtualTextError", { fg = c.err,     bg = "#2a1615" })
hl("DiagnosticVirtualTextWarn",  { fg = c.re_esc,  bg = "#2a2415" })
hl("DiagnosticVirtualTextInfo",  { fg = c.info,    bg = "#16212a" })
hl("DiagnosticVirtualTextHint",  { fg = c.hint,    bg = "#152624" })
hl("LspReferenceText",      { bg = "#2f3a3f" })   -- VS 的"高亮引用"淡灰蓝
hl("LspReferenceRead",      { bg = "#2f3a3f" })
hl("LspReferenceWrite",     { bg = "#3a3540" })   -- 写引用在 VS 里偏紫一点
-- VS 的 inline hints 是深灰底 + 暖灰字, roslyn 那份里有原值
hl("LspInlayHint",          { fg = "#a9a8a7", bg = "#3e3e3e" })
hl("LspSignatureActiveParameter", { fg = c.local_var, bold = true })
hl("LspCodeLens",           { fg = c.fg_lo })
hl("LspCodeLensSeparator",  { fg = c.border })

-- ---- Git / diff ------------------------------------------------------------
hl("DiffAdd",       { bg = c.diff_add })
hl("DiffChange",    { bg = c.diff_chg })
hl("DiffDelete",    { fg = "#6b2b2f", bg = c.diff_del })
hl("DiffText",      { bg = c.diff_txt, bold = true })
hl("Added",         { fg = c.ok })
hl("Changed",       { fg = c.local_var })
hl("Removed",       { fg = c.err })
-- VS 的改动条: 未保存黄、已保存绿, 这里对到 gitsigns 的增改删
hl("GitSignsAdd",       { fg = "#57a64a" })
hl("GitSignsChange",    { fg = "#c19c00" })
hl("GitSignsDelete",    { fg = "#b03a3a" })
hl("GitSignsAddNr",     { fg = "#57a64a" })
hl("GitSignsChangeNr",  { fg = "#c19c00" })
hl("GitSignsDeleteNr",  { fg = "#b03a3a" })
hl("GitSignsCurrentLineBlame", { fg = c.fg_lo, italic = true })

-- ---- Neo-tree (对到 VS 的解决方案资源管理器) -------------------------------
hl("NeoTreeNormal",       { fg = c.fg, bg = c.bg_alt })
hl("NeoTreeNormalNC",     { fg = c.fg, bg = c.bg_alt })
hl("NeoTreeEndOfBuffer",  { fg = c.bg_alt, bg = c.bg_alt })
hl("NeoTreeWinSeparator", { fg = c.border_lo, bg = c.bg_alt })
hl("NeoTreeRootName",     { fg = c.fg_ui, bold = true })
hl("NeoTreeDirectoryName",{ fg = c.fg })
hl("NeoTreeDirectoryIcon",{ fg = c.re_esc })       -- VS 的文件夹是暖黄的
hl("NeoTreeFileName",     { fg = c.fg })
hl("NeoTreeFileIcon",     { fg = c.local_var })
hl("NeoTreeIndentMarker", { fg = c.border })
hl("NeoTreeGitAdded",     { fg = c.ok })
hl("NeoTreeGitModified",  { fg = c.local_var })
hl("NeoTreeGitDeleted",   { fg = c.err })
hl("NeoTreeGitUntracked", { fg = c.fg_dim })
hl("NeoTreeGitConflict",  { fg = c.err, bold = true })
hl("NeoTreeGitIgnored",   { fg = c.fg_lo })
hl("NeoTreeCursorLine",   { bg = c.bg_hover })
hl("NeoTreeFloatBorder",  { fg = c.border, bg = c.bg_alt })
hl("NeoTreeTitleBar",     { fg = c.fg_ui, bg = c.accent, bold = true })

-- ---- blink.cmp -------------------------------------------------------------
hl("BlinkCmpMenu",            { fg = c.fg, bg = c.bg_hover })
hl("BlinkCmpMenuBorder",      { fg = c.border, bg = c.bg_hover })
hl("BlinkCmpMenuSelection",   { fg = c.fg_ui, bg = c.accent_hi })
hl("BlinkCmpLabel",           { fg = c.fg })
hl("BlinkCmpLabelMatch",      { fg = c.accent_hi, bold = true })
hl("BlinkCmpKind",            { fg = c.type })
hl("BlinkCmpDoc",             { fg = c.fg, bg = c.bg_alt })
hl("BlinkCmpDocBorder",       { fg = c.border, bg = c.bg_alt })
hl("BlinkCmpGhostText",       { fg = r.linenr })

-- ---- fzf-lua ---------------------------------------------------------------
hl("FzfLuaNormal",      { fg = c.fg, bg = c.bg_alt })
hl("FzfLuaBorder",      { fg = c.border, bg = c.bg_alt })
hl("FzfLuaTitle",       { fg = c.accent_hi, bold = true })
hl("FzfLuaCursorLine",  { bg = c.bg_sel })

-- ---- flash.nvim ------------------------------------------------------------
hl("FlashLabel",    { fg = c.fg_ui, bg = c.cpp_macro, bold = true })
hl("FlashMatch",    { fg = c.bg, bg = c.local_var })
hl("FlashCurrent",  { fg = c.bg, bg = c.re_esc })

-- ---- which-key -------------------------------------------------------------
hl("WhichKey",          { fg = c.local_var, bold = true })
hl("WhichKeyGroup",     { fg = c.ctrl_kw })
hl("WhichKeyDesc",      { fg = c.fg })
hl("WhichKeySeparator", { fg = c.fg_lo })
hl("WhichKeyValue",     { fg = c.fg_dim })
hl("WhichKeyTitle",     { fg = c.fg_ui, bg = c.accent, bold = true })
hl("WhichKeyNormal",    { fg = c.fg, bg = c.bg_alt })
hl("WhichKeyFloat",     { bg = c.bg_alt })
hl("WhichKeyBorder",    { fg = c.border, bg = c.bg_alt })
hl("WhichKeyIconRed",    { fg = c.err })
hl("WhichKeyIconOrange", { fg = c.string })
hl("WhichKeyIconYellow", { fg = c.method })
hl("WhichKeyIconGreen",  { fg = c.comment })
hl("WhichKeyIconAzure",  { fg = c.local_var })
hl("WhichKeyIconBlue",   { fg = c.keyword })
hl("WhichKeyIconCyan",   { fg = c.type })
hl("WhichKeyIconPurple", { fg = c.ctrl_kw })
hl("WhichKeyIconGrey",   { fg = c.fg_dim })

-- ---- Misc ------------------------------------------------------------------
hl("SmoothCursor",  { fg = c.accent_hi })
hl("SpellBad",      { undercurl = true, sp = c.err })
hl("SpellCap",      { undercurl = true, sp = c.re_esc })
hl("SpellRare",     { undercurl = true, sp = c.cpp_macro })
hl("SpellLocal",    { undercurl = true, sp = c.type })

-- ---- :terminal 的 16 色 ----------------------------------------------------
-- 必须设。config/palette.lua 里写了原因: terminal_color_* 是全局变量, 主题不设
-- 就不会被清掉 —— colors/ 下那几套自定义主题都漏了这个, 从 ef-* 切过去时状态栏
-- 和标签栏会读到上一套主题留下的颜色。这里补全, 顺带让内置终端也是 VS 的色。
local term = {
  c.bg,        c.err,      c.comment,  c.re_esc,
  c.keyword,   c.ctrl_kw,  c.type,     c.fg,
  c.fg_lo,     "#f48771",  "#7fc76b",  c.method,
  c.local_var, "#e6b3ec",  c.re_group, c.fg_ui,
}
for i, color in ipairs(term) do
  vim.g["terminal_color_" .. (i - 1)] = color
end
