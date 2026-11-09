-- ============================================================================
-- 语义色板 — 全配置唯一的取色口
--
-- 起因: lualine / bufferline / alpha / which-key 这些插件的配色是 blood-d 时代
-- 一个个写死的十六进制值。换到 ef-dark 之后, 编辑区变了, 状态栏标签栏仪表盘
-- 还停在旧的酒红暗紫里 —— 颜色写死在哪, 哪就跟不上主题。
--
-- 这里把"取色"收成一个口子, 插件只描述语义, 不碰具体色值:
--
--   local P = require("config.palette")
--   P.on_change(function(c)
--     vim.api.nvim_set_hl(0, "Foo", { fg = c.accent, bg = c.bg_alt })
--   end)
--
-- on_change 的回调会立刻执行一次, 并挂在 ColorScheme 上, 之后换任何主题都自动
-- 重刷。插件侧不需要再关心当前是哪套主题。
--
-- 目前订阅了这一口的: lualine / bufferline / neo-tree / dropbar / alpha /
-- which-key / snacks / fzf-lua / markview / gitsigns / flash / blink-cmp /
-- toggleterm / smoothcursor / colorful-winsep。加新插件时也走这里, 别再写死色值。
--
-- ⚠ 关于底色, 三个字段分工不同, 别混用:
--
--     c.bg        编辑区的底。忠实反映透明设置 —— 主题自己透明, 或者开了
--                 config/transparent.lua 的全局开关时, 给的是 "NONE"。
--     c.bg_panel  标签栏/侧栏/状态栏这类"面板"的底。平时 = bg_solid (实色),
--                 只有全局开关打开时才变 "NONE"。它比 c.bg 多挡一种情况: 某个
--                 主题自作主张把 Normal 设成透明、但你并没想要透明底。
--     c.bg_solid  保证是实色, 任何时候都不会是 "NONE"。用在两个地方 —— 反白标签
--                 (fg = c.bg_solid, bg = c.accent) 和算对比度的基准。拿它当面板
--                 底色是错的, 那是 bg_panel 的活。
--
-- 色板有两条来路:
--   1. ef-themes 系 —— 直接问插件要官方调色板。语义最准, accent / err / warning
--      / rainbow 都是主题作者定义好的, 不用猜。
--   2. 其他任何主题 —— 从高亮组反推 (Normal / Comment / Function /
--      terminal_color_*)。colors/ 里的 blood-d、tiga、dark-tiga 走这条路,
--      rose-pine / tokyonight / catppuccin 这些也一样能用。
--      代价是语义粗一些: 主题作者眼里的"强调色"只能拿 Function 的前景色近似。
-- ============================================================================

local M = {}

-- ----------------------------------------------------------------------------
-- 取色工具
-- ----------------------------------------------------------------------------

--- 依次尝试若干高亮组, 取第一个有该属性的; 都没有则返回 nil (交给调用方兜底)
--- @param attr string "fg" | "bg"
--- @param groups string[] 按优先级排列的高亮组名
local function hl(attr, groups)
  for _, group in ipairs(groups) do
    local ok, def = pcall(vim.api.nvim_get_hl, 0, { name = group, link = false })
    if ok and type(def) == "table" and type(def[attr]) == "number" then
      return string.format("#%06x", def[attr])
    end
  end
  return nil
end

--- 取 :terminal 的 16 色之一
---
--- ⚠ 只能当补充, 不能当首选: terminal_color_* 是全局变量, 主题不设就不会被清掉。
--- colors/ 里的 blood-d、tiga、dark-tiga 都没设这组变量, 从 ef-* 切过去的话
--- 读到的会是上一套主题留下的红绿蓝 —— 状态栏和标签栏会串色。高亮组没这个毛病,
--- 换主题时一定会被新主题覆盖。
local function term(idx)
  local v = vim.g["terminal_color_" .. idx]
  return type(v) == "string" and v or nil
end

--- 把颜色往白/黑推 pct (0..1)。"NONE" 和非法值原样返回
local function shift(hex, pct, toward)
  if type(hex) ~= "string" then return hex end
  local r, g, b = hex:match("^#(%x%x)(%x%x)(%x%x)$")
  if not r then return hex end
  local function move(x)
    local v = tonumber(x, 16)
    return math.floor(v + (toward - v) * pct + 0.5)
  end
  return string.format("#%02x%02x%02x", move(r), move(g), move(b))
end

local function lighten(hex, pct) return shift(hex, pct, 255) end
local function darken(hex, pct) return shift(hex, pct, 0) end

--- 饱和度近似 (HSV 的 S): (max-min)/max。灰、白、黑都接近 0, 纯色接近 1
local function chroma(hex)
  if type(hex) ~= "string" then return 0 end
  local r, g, b = hex:match("^#(%x%x)(%x%x)(%x%x)$")
  if not r then return 0 end
  r, g, b = tonumber(r, 16), tonumber(g, 16), tonumber(b, 16)
  local hi, lo = math.max(r, g, b), math.min(r, g, b)
  if hi == 0 then return 0 end
  return (hi - lo) / hi
end

--- 依次尝试若干高亮组的前景色, 取第一个"真的有颜色"的 —— 灰白色调的直接跳过。
---
--- 起因: colors/tiga.lua 把 Function 定成近白的高光银 (#eef2f5)。那是它对函数名
--- 的设计, 没问题; 但拿来当界面的强调色, 启动页标题 / 面包屑 / 活动窗口边框就全
--- 是白的, 等于没有强调色。这种主题得往后找 Keyword / Type 那些有彩度的。
---
--- 一个都不够彩就退回最前面那个有值的 (总比 nil 强), 再不济交给调用方兜底。
local function vivid(groups, min_chroma)
  local first
  for _, group in ipairs(groups) do
    local color = hl("fg", { group })
    if color then
      first = first or color
      if chroma(color) >= (min_chroma or 0.15) then return color end
    end
  end
  return first
end

--- vivid 的反面: 依次尝试若干高亮组的背景色, 取第一个"够素"的 —— 明显有色相的
--- 跳过。
---
--- 起因是 colors/visual-studio-dark.lua: Visual Studio 的状态栏是那条标志性的
--- #007acc 蓝, 主题照做了。但 bg_dim 原本首选 StatusLine 的底, 于是侧栏整块变成
--- 亮蓝 —— 装饰件要的是"比正文暗一档的底", 不是主题拿来点睛的那个色。
---
--- 对状态栏本来就是灰的主题 (ef-* / tokyonight / blood-d 这些) 这一步不改变任何
--- 结果, 只有作者特意把状态栏画成彩色时才会往后顺延。
local function muted(groups, max_chroma)
  local first
  for _, group in ipairs(groups) do
    local color = hl("bg", { group })
    if color then
      first = first or color
      if chroma(color) <= (max_chroma or 0.35) then return color end
    end
  end
  return first
end

--- 相对亮度 (WCAG 2.1)。"NONE" 之类算不出来的返回 nil
local function luminance(hex)
  if type(hex) ~= "string" then return nil end
  local r, g, b = hex:match("^#(%x%x)(%x%x)(%x%x)$")
  if not r then return nil end
  local function ch(x)
    local c = tonumber(x, 16) / 255
    return c <= 0.03928 and c / 12.92 or ((c + 0.055) / 1.055) ^ 2.4
  end
  return 0.2126 * ch(r) + 0.7152 * ch(g) + 0.0722 * ch(b)
end

--- 前景/背景的对比度 (WCAG), 1..21。算不出来返回 nil
local function contrast(fg, bg)
  local a, b = luminance(fg), luminance(bg)
  if not a or not b then return nil end
  local hi, lo = math.max(a, b), math.min(a, b)
  return (hi + 0.05) / (lo + 0.05)
end

--- 把 fg 往 toward 方向推, 直到相对 bg 的对比度够 min 为止; 已经够了就原样返回
---
--- 用途见 plugins/colorscheme.lua 的"注释可读性下限"。做成通用工具而不是给某个
--- 主题写死一个色值 —— 每套主题的注释色和底色都不一样, 该推多少只能算。
--- @param min number 目标对比度, 正文一般取 WCAG AA 的 4.5
local function readable(fg, bg, toward, min)
  local cur = contrast(fg, bg)
  if not cur or cur >= min then return fg end
  -- 二分不值当, 20 步线性够用了 (每步 5%); 推到头还不够就返回推到头的那个
  local out = fg
  for i = 1, 20 do
    out = (toward == "light") and lighten(fg, i * 0.05) or darken(fg, i * 0.05)
    if (contrast(out, bg) or 0) >= min then return out end
  end
  return out
end

M.lighten = lighten
M.darken = darken
M.contrast = contrast
M.readable = readable

-- ----------------------------------------------------------------------------
-- 路线 1: ef-themes 官方调色板
-- ----------------------------------------------------------------------------

--- @return table|nil 非 ef 主题时返回 nil, 交给降级路线
local function from_ef()
  -- EfThemes 全局由 colors/ef-*.lua 在加载主题时暴露, 没换到 ef 主题就没有
  if not _G.EfThemes then return nil end

  local name = vim.g.colors_name
  if type(name) ~= "string" then return nil end

  -- 非 ef 主题名会直接 error, 所以必须包 pcall
  local ok, c = pcall(EfThemes.get_palette, name)
  if not ok or type(c) ~= "table" or not c.bg_main then return nil end

  -- 注: 调色板取回来时已经解析过别名 —— comment 在主题文件里写的是
  -- "yellow-faint" 这种引用, get_palette 会把它展开成真正的色值
  return {
    bg        = c.bg_main,
    bg_solid  = c.bg_main,
    bg_dim    = c.bg_dim,
    bg_alt    = c.bg_alt,
    bg_float  = c.bg_dim,
    bg_sel    = c.bg_hl_line,
    bg_visual = c.bg_region,

    fg        = c.fg_main,
    fg_dim    = c.fg_dim,
    fg_bright = c.fg_intense,
    comment   = c.comment,
    border    = c.border,

    red       = c.red,
    green     = c.green,
    yellow    = c.yellow,
    blue      = c.blue,
    magenta   = c.magenta,
    cyan      = c.cyan,
    orange    = c.yellow_warmer,
    purple    = c.magenta_cooler or c.magenta,
    pink      = c.magenta_warmer or c.magenta,

    -- 层级色 · 面包屑 / markdown 标题 / 缩进线这类"第 n 层用第 n 个颜色"的地方。
    -- ef 主题自己就定义了这一组, 是作者调好的循环序列
    rainbow   = {
      c.rainbow_0 or c.accent_0, c.rainbow_1 or c.accent_1,
      c.rainbow_2 or c.accent_2, c.rainbow_3 or c.accent_3,
      c.rainbow_4 or c.accent_0, c.rainbow_5 or c.accent_1,
    },

    accent    = c.accent_0,
    accent2   = c.accent_1,
    accent3   = c.accent_2,

    error     = c.err,
    warn      = c.warning,
    info      = c.info,
    hint      = c.cyan_cooler,

    added     = c.fg_added,
    changed   = c.fg_changed,
    removed   = c.fg_removed,

    -- 状态栏 · 主题对 mode-line 的原生设计。ef 系是一整条纯色 (Emacs 那边就长
    -- 这样), modeline_* 三个色专门用来在这条上标状态, 不是普通的红黄绿
    sl_bg     = c.bg_mode_line,
    sl_fg     = c.fg_mode_line,
    sl_nc_bg  = c.bg_alt,
    sl_nc_fg  = c.fg_dim,
    sl_info   = c.modeline_info,
    sl_warn   = c.modeline_warning,
    sl_err    = c.modeline_err,
  }
end

-- ----------------------------------------------------------------------------
-- 路线 2: 从高亮组反推 (适用于任何主题)
-- ----------------------------------------------------------------------------

local function from_highlights()
  -- 透明主题的 Normal 没有 bg, 这时候一路传 "NONE" 下去, 让底色透出终端背景
  local bg = hl("bg", { "Normal" }) or "NONE"
  local fg = hl("fg", { "Normal" }) or "#d0d0d0"
  local dark = vim.o.background == "dark"

  -- 装饰件 (标签栏/状态栏/侧栏/浮窗) 要的是一个能真正上色的底。主题若把 Normal
  -- 设成透明就得另找一个 —— 这几个界面组即使在透明主题里也基本都是实色
  local bg_solid = hl("bg", { "Normal", "NormalFloat", "Pmenu", "StatusLine", "CursorLine" })
    or (dark and "#101010" or "#f0f0f0")

  -- 比正文更亮/更沉的一档, 用来点"选中项"。主题很少专门给这个色, Title 又常常
  -- 是彩色的 (tokyonight 的 Title 是蓝的), 拿来当"亮白"会把选中标签染成蓝字,
  -- 所以直接由 Normal 前景推一档, 明暗主题各推各的方向
  local fg_bright = dark and lighten(fg, 0.35) or darken(fg, 0.35)

  -- 一律 高亮组 → terminal_color → 兜底常量。顺序不能反, 原因见上面 term() 的注释。
  -- 用 vivid 而不是 hl: 主题把某个语法组定成灰白时 (tiga 的 Function 是近白的
  -- 高光银) 往后找一个有彩度的, 免得整套界面色塌成一片白
  local red     = vivid({ "DiagnosticError", "ErrorMsg" }) or term(1) or "#ef6560"
  local green   = vivid({ "DiagnosticOk", "String" }) or term(2) or "#0faa26"
  local yellow  = vivid({ "DiagnosticWarn", "WarningMsg" }) or term(3) or "#bf9032"
  local blue    = vivid({ "Function", "DiagnosticInfo", "Type" }) or term(4) or "#3f95f6"
  local magenta = vivid({ "Keyword", "Statement", "Special" }) or term(5) or "#d369af"
  local cyan    = vivid({ "DiagnosticHint", "Special", "Type" }) or term(6) or "#4fbaef"

  return {
    bg        = bg,
    bg_solid  = bg_solid,
    -- muted 而不是 hl: 状态栏被主题画成彩色时往后顺延, 见 muted 的注释
    bg_dim    = muted({ "StatusLine", "CursorLine", "Pmenu" }) or bg_solid,
    bg_alt    = hl("bg", { "Pmenu", "CursorLine" }) or bg_solid,
    bg_float  = hl("bg", { "NormalFloat", "Pmenu" }) or bg_solid,
    bg_sel    = hl("bg", { "CursorLine", "Visual" }) or bg_solid,
    bg_visual = hl("bg", { "Visual", "CursorLine" }) or bg_solid,

    fg        = fg,
    fg_dim    = hl("fg", { "LineNr", "NonText" }) or fg,
    fg_bright = fg_bright,
    comment   = hl("fg", { "Comment" }) or "#7d7a80",
    border    = hl("fg", { "FloatBorder", "WinSeparator", "VertSplit" }) or "#4f4f5f",

    red       = red,
    green     = green,
    yellow    = yellow,
    blue      = blue,
    magenta   = magenta,
    cyan      = cyan,
    orange    = vivid({ "Constant", "Number" }) or term(11) or yellow,
    purple    = vivid({ "Keyword", "Statement" }) or term(13) or magenta,
    pink      = vivid({ "Special", "Identifier" }) or term(5) or magenta,

    -- 层级色 · 见 ef 分支同名字段。非 ef 主题没有官方的循环序列, 用语法色凑一组
    -- 彼此拉得开的
    rainbow   = { blue, magenta, green, yellow, cyan, red },

    -- 主题作者用来"点睛"的三个位置: 函数名 / 关键字 / 类型。首选各自那一个,
    -- 灰白的往后顺延 (见 vivid 的注释)
    accent    = vivid({ "Function", "Keyword", "Type", "Constant" }) or blue,
    accent2   = vivid({ "Keyword", "Statement", "Special", "Function" }) or magenta,
    accent3   = vivid({ "Type", "String", "Constant" }) or green,

    error     = hl("fg", { "DiagnosticError" }) or red,
    warn      = hl("fg", { "DiagnosticWarn" }) or yellow,
    info      = hl("fg", { "DiagnosticInfo" }) or blue,
    hint      = hl("fg", { "DiagnosticHint" }) or cyan,

    added     = hl("fg", { "Added", "DiffAdd", "GitSignsAdd" }) or green,
    changed   = hl("fg", { "Changed", "DiffChange", "GitSignsChange" }) or yellow,
    removed   = hl("fg", { "Removed", "DiffDelete", "GitSignsDelete" }) or red,

    -- 状态栏 · 直接取主题自己画的 StatusLine, 这是任何主题都会定义的组, 所以
    -- 非 ef 主题也能拿到作者本人对状态栏的设计, 不用我们去凑
    sl_bg     = hl("bg", { "StatusLine" }) or bg,
    sl_fg     = hl("fg", { "StatusLine" }) or fg,
    sl_nc_bg  = hl("bg", { "StatusLineNC" }) or bg,
    sl_nc_fg  = hl("fg", { "StatusLineNC" }) or (hl("fg", { "Comment" }) or "#7d7a80"),
    sl_info   = green,
    sl_warn   = yellow,
    sl_err    = red,
  }
end

-- ----------------------------------------------------------------------------
-- 对外接口
-- ----------------------------------------------------------------------------

-- ----------------------------------------------------------------------------
-- 透明模式
--
-- 由 config/transparent.lua 写入 (它同时负责把主题自己写的 Normal / StatusLine
-- 那些基础组的底色抹掉)。这里只管一件事: 让所有订阅者拿到的"面板底色"变成 NONE,
-- 状态栏标签栏侧栏浮窗就一起跟着透了。
--
-- 哪些字段跟着透、哪些必须留实色:
--
--   透 — bg / bg_panel / bg_dim / bg_float / sl_bg / sl_nc_bg
--        编辑区、面板、侧栏、浮窗、状态栏。这些是"一整片底", 透明的意义就在它们。
--
--   不透 — bg_solid  反白标签的前景色 + 算对比度的基准, 给 NONE 直接不成立
--          bg_sel / bg_visual  光标行和选区。一整屏透明之后这两个是仅剩的定位
--                              手段, 反而更该留着
--          bg_alt  行内代码块 (markview) 的底。它是贴着文字的一小块色, 不是面板;
--                  透了 `code` 就和正文没区别了
-- ----------------------------------------------------------------------------

--- 全局透明开关。别直接改这个, 走 require("config.transparent").set(bool)
--- —— 那边还要重载主题、写状态文件
M.transparent = false

--- 透明模式下主题的真实底色, 由 config/transparent.lua 在抹掉之前存进来。
--- 没有它 bg_solid 会漂 —— 原因见那边 apply() 里的注释
M.solid_bg = nil

--- 当前主题的语义色板
--- @return table
function M.get()
  local c = from_ef() or from_highlights()
  c.is_dark = vim.o.background == "dark"

  if M.transparent then
    -- bg_solid 先修: 底下 bg_panel 要用它, 而透明时从高亮组反推出来的那个已经
    -- 不可信了 (Normal/NormalFloat/StatusLine 都被抹过)
    c.bg_solid = M.solid_bg or c.bg_solid

    c.bg       = "NONE"
    c.bg_dim   = "NONE"
    c.bg_float = "NONE"
    c.sl_bg    = "NONE"
    c.sl_nc_bg = "NONE"
    c.bg_panel = "NONE"
  else
    -- 面板底色。不透明时就是主题的实色底, 分工见文件开头
    c.bg_panel = c.bg_solid
  end

  return c
end

local subscribers = {}

--- 注册一个"跟着主题走"的上色回调
---
--- 回调立刻执行一次 (插件 setup 时就上好色), 之后每次 ColorScheme 再执行。
--- @param fn fun(c: table)
function M.on_change(fn)
  table.insert(subscribers, fn)
  local ok, err = pcall(fn, M.get())
  if not ok then
    vim.schedule(function()
      vim.notify("palette: 上色回调出错, 这块配色不会跟随主题\n" .. tostring(err),
        vim.log.levels.WARN)
    end)
  end
end

-- 换主题后重刷所有订阅者。用 pcall 兜住: 某个插件的上色函数炸了, 不能把其余
-- 插件的配色一起带走 (换主题换到一半的界面比配色不对更难受)
-- 上色函数炸了不能把其余插件的配色一起带走, 但也不能像原来那样纯 pcall 一声不吭
-- —— 那样某个插件的一整块配色悄悄不生效, 表现出来就是"这个组件不跟主题变", 而且
-- 完全没有线索。这里吞掉异常但报一次, 每个订阅者只报一次, 免得换一次主题刷屏。
local reported = {}

local function refresh()
  local c = M.get()
  for _, fn in ipairs(subscribers) do
    local ok, err = pcall(fn, c)
    if not ok and not reported[fn] then
      reported[fn] = true
      vim.schedule(function()
        vim.notify("palette: 上色回调出错, 这块配色不会跟随主题\n" .. tostring(err),
          vim.log.levels.WARN)
      end)
    end
  end
end

M.refresh = refresh

vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("palette_refresh", { clear = true }),
  callback = function()
    -- 跑两遍, 不是手抖:
    --   立刻这遍保证不闪一帧旧配色;
    --   schedule 那遍是为了赢下"谁最后写"—— bufferline / todo-comments / 各主题
    --   插件自带的集成也都挂在 ColorScheme 上, 它们注册得比我们晚就会在我们之后
    --   执行, 把这里设的组又覆盖回去 (实测 BufferLineIndicatorSelected 就是这么
    --   被 tokyonight 抢走的)。放到 schedule 里等这一轮 autocmd 全跑完再写一次,
    --   谁的注册顺序都不用管
    refresh()
    vim.schedule(refresh)
  end,
})

return M
