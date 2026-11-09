-- ============================================================================
-- 透明底 · 全局开关
--
-- 用途是让终端的背景图 (iTerm2 的 Background Image / kitty 的 background_image)
-- 从 Neovim 底下透出来。Neovim 自己画不了背景图 —— 屏幕上每个 cell 只有前景色和
-- 背景色, 没有图层这回事, 所以唯一的办法是把底色全部设成 NONE, 让终端那一层露出来。
--
--   <leader>ub   开/关
--   :Transparent [on|off|toggle]
--
-- 状态记在 state 目录里, 和主题选择 (plugins/colorscheme.lua) 一样跨重启保留。
--
-- ---------------------------------------------------------------------------
-- 为什么要两套机制
--
-- 这套配置里的底色有两条来路, 得分别处理:
--
--   1. 主题自己写的基础组 (Normal / StatusLine / NormalFloat / SignColumn ...)
--      —— 主题插件那边的 transparent 选项只覆盖 rose-pine / tokyonight /
--      catppuccin 那几个, 而实际在用的 ef-themes 34 套和 colors/ 下的自定义主题
--      压根没有这个选项。所以不走插件选项, 统一在主题加载完之后把下面 GROUPS 里
--      的 bg 抹掉 —— 对任何主题都成立, 只有一套机制要维护。
--
--   2. 插件的界面配色 (状态栏/标签栏/侧栏/浮窗) —— 这些全部经由
--      config/palette.lua 的语义字段流出去, 所以那边认 P.transparent 这个标志,
--      直接把 bg / bg_dim / bg_float / bg_panel / sl_bg 几个字段给成 "NONE"。
--      见 palette.lua 里"透明模式"那段。
--
-- 两条路都挂在 ColorScheme 上。顺序上本文件必须在 palette 之后 require (见
-- plugins/colorscheme.lua 开头), 这样 autocmd 注册得比 palette 晚, 每轮都跑在
-- palette 重刷之后 —— 谁最后写谁说了算。
--
-- ---------------------------------------------------------------------------
-- 关掉透明怎么还原
--
-- 不记录原值, 直接重载主题 (:colorscheme <当前主题>)。主题文件会把 bg 原样写回来,
-- 顺带触发 palette 重刷。winborder.lua 的 dim 还原走的也是这条路, 同一个道理:
-- 记忆原值在"当前窗口挂着 winhighlight"之类的情况下会记错, 重载不会。
-- ============================================================================

local P = require("config.palette")

local M = {}

-- ----------------------------------------------------------------------------
-- 要抹掉底色的高亮组
--
-- ⚠ 名单是白名单不是黑名单 —— 只抹这里列出的。有一类组的 bg 是它的功能本身,
--   抹了就等于把功能关掉, 绝对不能进这张表:
--
--     CursorLine / Visual / Search / IncSearch / CurSearch / Substitute
--     PmenuSel / MatchParen / ColorColumn / QuickFixLine
--     DiffAdd / DiffChange / DiffDelete / DiffText / Todo / ErrorMsg
--
--   这些留着实色反而是好事: 一整屏透明之后, 光标行和选区就是仅剩的定位手段。
--
-- 想调透明的范围就整段注释掉某一组, 不用改别处。
-- ----------------------------------------------------------------------------
local GROUPS = {
  -- ---- 编辑区本体 ---------------------------------------------------------
  "Normal", "NormalNC",
  "EndOfBuffer", "NonText", "Conceal", "Whitespace", "SpecialKey",
  "SignColumn", "FoldColumn", "Folded",
  "LineNr", "LineNrAbove", "LineNrBelow",
  "CursorLineNr", "CursorLineSign", "CursorLineFold",
  "MsgArea", "MsgSeparator", "ModeMsg", "MoreMsg", "Question",
  "Title", "Directory",

  -- ---- 窗口框架: 分隔线 / 状态栏 / 标签栏 / winbar -------------------------
  -- 这几条是"把图切成方块"的主犯, 不抹的话编辑区透了它们还是实色横条
  "VertSplit", "WinSeparator",
  "StatusLine", "StatusLineNC",
  "TabLine", "TabLineFill", "TabLineSel",
  "WinBar", "WinBarNC",

  -- ---- 浮窗 ---------------------------------------------------------------
  -- blink.cmp 的菜单/文档框是 link 到 NormalFloat 的 (plugins/completion.lua),
  -- 抹这两个就一起覆盖了。native 的 Pmenu 故意不抹 —— 命令行补全那个小菜单留实色
  -- 更好读, 而且它盖住的是命令行不是代码
  "NormalFloat", "FloatBorder", "FloatTitle", "FloatFooter",

  -- ---- 行内诊断 -----------------------------------------------------------
  -- 多数主题给虚拟文本铺了一层淡色底。平时看不太出来, 压在图上就是行尾一条条
  -- 横杠, 比诊断本身还抢眼
  "DiagnosticVirtualTextError", "DiagnosticVirtualTextWarn",
  "DiagnosticVirtualTextInfo", "DiagnosticVirtualTextHint",
  "DiagnosticVirtualTextOk",

  -- ---- treesitter 粘顶上下文 ----------------------------------------------
  "TreesitterContext", "TreesitterContextLineNumber", "TreesitterContextBottom",
}

--- 抹掉一个组的底色, 其余属性原样保留
---
--- link = false 让 nvim_get_hl 把链接解析成真实属性 —— 直接读链接组会拿到
--- { link = "X" }, 那样写回去等于什么都没做。解析之后这个组就不再跟着被链接的组
--- 走了, 但无所谓: 每次 ColorScheme 都会重跑一遍。
local function strip(group)
  local ok, def = pcall(vim.api.nvim_get_hl, 0, { name = group, link = false })
  if not ok or type(def) ~= "table" or vim.tbl_isempty(def) then return end
  if def.bg == nil and def.ctermbg == nil then return end -- 本来就没底色

  def.bg = nil
  def.ctermbg = nil
  -- blend 是配合实色底用的, 底没了留着它只会让前景发灰
  def.blend = nil
  pcall(vim.api.nvim_set_hl, 0, group, def)
end

-- ----------------------------------------------------------------------------
-- 状态: 记在 state 目录, 跨重启保留
-- ----------------------------------------------------------------------------

local state_file = vim.fs.joinpath(vim.fn.stdpath("state"), "transparent.txt")

local function recall()
  local ok, lines = pcall(vim.fn.readfile, state_file)
  return ok and type(lines) == "table" and lines[1] == "on"
end

local function remember(on)
  pcall(vim.fn.writefile, { on and "on" or "off" }, state_file)
end

local enabled = recall()

-- palette 得在任何订阅者注册之前就知道当前是不是透明 —— 插件的 on_change 回调在
-- 注册那一刻就会执行一次, 那时候读到的 c.bg 必须已经是对的
P.transparent = enabled

-- ----------------------------------------------------------------------------
-- 对外接口
-- ----------------------------------------------------------------------------

--- @return boolean
function M.enabled() return enabled end

function M.apply()
  if not enabled then return end

  -- 抹之前先把主题的真实底色记下来交给 palette。
  --
  -- 必须在这里记, 不能等 palette 自己去读: palette 的 bg_solid 是顺着
  -- Normal → NormalFloat → Pmenu → StatusLine → CursorLine 找第一个有底色的,
  -- 而前四个正好都在 GROUPS 里 —— 抹完再读就掉到 CursorLine 上去了。实测 ef-dark
  -- 的 bg_solid 会从 #14161b 漂成 #2c2e33 (亮了一档), 而 bg_solid 正是注释对比度
  -- 的计算基准和反白标签的前景色, 漂了这两处都跟着错。
  --
  -- 一轮 ColorScheme 里 palette 先刷、我们后抹, 所以每次主题一换这里读到的都还是
  -- 新主题没被动过的原值; 之后 palette 的第二遍重刷就用这个存下来的值
  local ok, n = pcall(vim.api.nvim_get_hl, 0, { name = "Normal", link = false })
  if ok and type(n) == "table" and type(n.bg) == "number" then
    P.solid_bg = string.format("#%06x", n.bg)
  end

  for _, group in ipairs(GROUPS) do strip(group) end
end

--- @param on boolean
function M.set(on)
  on = not not on
  if on == enabled then return end

  enabled = on
  P.transparent = on
  if not on then P.solid_bg = nil end
  remember(on)

  -- 重载主题。开: ColorScheme 里会走到 apply; 关: 主题把底色原样写回来。
  -- 两个方向都靠这一句, 不需要记原值 (原因见文件开头)。
  --
  -- colors_name 为空说明压根没加载过主题, 被抹掉的就是 Nvim 内置的那套默认色 ——
  -- :colorscheme default 正好把它们装回来。不能退化成"只 refresh 一下": 那样
  -- 关不掉, 因为 palette 重刷不会给 Normal 这些基础组写回底色
  pcall(vim.cmd.colorscheme, vim.g.colors_name or "default")
end

function M.toggle() M.set(not enabled) end

-- ----------------------------------------------------------------------------
-- 挂载
-- ----------------------------------------------------------------------------

vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("transparent", { clear = true }),
  callback = function()
    -- 跑两遍的原因和 palette.lua 末尾那段一样 —— 立刻这遍不闪旧底色, schedule
    -- 那遍等本轮 autocmd 全跑完再写一次, 赢下"谁最后写"。palette 的 schedule 是在
    -- 它自己的回调里排的队, 比这里早, 所以最终顺序是 palette 先、我们后
    M.apply()
    vim.schedule(M.apply)
  end,
})

vim.api.nvim_create_user_command("Transparent", function(args)
  local arg = args.args
  if arg == "on" then
    M.set(true)
  elseif arg == "off" then
    M.set(false)
  else
    M.toggle()
  end
  vim.notify("透明底: " .. (enabled and "开" or "关"), vim.log.levels.INFO)
end, {
  nargs = "?",
  complete = function() return { "on", "off", "toggle" } end,
  desc = "切换透明底 (让终端背景图透出来)",
})

vim.keymap.set("n", "<leader>ub", function()
  M.toggle()
  vim.notify("透明底: " .. (enabled and "开" or "关"), vim.log.levels.INFO)
end, { desc = "transparent · 透明底 (透出终端背景图)" })

return M
