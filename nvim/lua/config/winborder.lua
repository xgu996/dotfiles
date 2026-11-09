-- ============================================================================
-- 分屏边框加粗 — 一眼看出焦点在哪个窗口
--
-- 起因: laststatus=3 之后整个界面只剩一条全局状态栏, 分屏之间就只有一根细线,
-- 而且活动窗口和非活动窗口的分隔线长得一模一样。窗口一多就得靠找光标定位焦点。
--
-- 做法: 把当前窗口四周的分隔线换成双线 (│→║, ─→═) 并染上主题的 accent 色, 其余
-- 分隔线压暗。终端画不出 2 格宽的边框, 换字符是唯一能让线真正变粗的手段。
--
-- 为什么是双线不是重线 (┃━): iTerm2 默认用内置字形画框线, 重线和细线画出来一样
-- 粗, 双线才看得出区别。换终端/字体的话 style 改成 "heavy" 通常更好看。
--
-- ⚠ 两个窗口的布局下, 这套东西给不出"焦点在哪边"的信号, 而且改不掉 —— 两块窗口
-- 之间只有一根分隔线, 它同时是两边的边框, 不管焦点在哪边它都属于"活动窗口的边
-- 框", 所以恒定是粗的。三个窗口以上才会出现差异。也就是说这套方案的定位是"让分
-- 屏边界显眼", 顺带在多窗口时指示焦点; 真要在两窗口布局里分辨焦点, 得靠别的信号
-- (NormalNC 把非活动窗口背景压暗、cursorline 之类)。
--
-- ⚠ 全篇的关键前提 —— 分隔线不属于它两边的窗口, 而是由左边/上边那个窗口画出
-- 来的 (窗口宽高不含分隔线, 线画在窗口的右侧/下方)。所以要让当前窗口"四周"都
-- 变粗, 得同时改三类窗口:
--
--     ┌────────┰────────┐    当前窗口 = 右上
--     │  左邻  ┃ 当前窗 │    当前窗自己画: 右边 (贴屏幕边, 没有) + 下边 ━
--     │        ┣━━━━━━━━┫    左邻画:       当前窗口的左边 ┃
--     │        ┃  下邻  │    上邻画:       当前窗口的上边 (这里没有上邻)
--     └────────┸────────┘
--
-- 而"改邻居"必须按方向分开下手, 否则会串线: 左列被切成三块、当前窗口在右侧占满
-- 整个高度时, 三块的右边框都贴着当前窗口 —— 但它们同时还画着左列内部的横向隔断,
-- 那几根跟当前窗口不挨边。所以左邻只动 vert*, 上邻只动 horiz*, 只有当前窗口两个
-- 方向都动。fillchars 的键本来就是分方向的, 刚好做得到。
--
-- 剩下一种改不掉的溢出: 邻居比当前窗口高 (或宽) 时, 它那根线会整根变粗, 多出当
-- 前窗口范围一小截。要精确到"只有相邻的那一段"就得逐格重绘, 不值当, 而且它仍然
-- 是同一根连续的线, 视觉上读得通。
--
-- 开关: :WinBorderToggle
-- ============================================================================

local M = {}

-- ----------------------------------------------------------------------------
-- 配置
-- ----------------------------------------------------------------------------

local opts = {
  style = "double", -- "double" (║═╬) | "heavy" (┃━╋) | "none" (只染色不换字符)

  -- 活动边框的颜色。字形粗细在有些终端里根本看不出来 (iTerm2 内置字形就把 ┃ 和
  -- │ 画成一样粗), 颜色是唯一到哪都靠得住的信号, 所以默认开。
  --   "#ff69b4" 之类的色值 = 固定用这个色
  --   true                 = 跟主题的 accent 走
  --   false                = 不染色, 只换字符
  -- 代价: winhighlight 只有 WinSeparator 一个键, 分不了横竖方向 —— 遇到"左列切三
  -- 块、焦点在右侧整条"这种布局, 左列内部那几根不相邻的隔断会跟着一起染色。字符
  -- 那一半是分了方向的 (见下面 apply_fillchars), 只有颜色没办法
  color = "#ff69b4",

  -- 把非活动的分隔线压到 comment 色。跟 accent 拉开对比用的 —— 不少主题的
  -- WinSeparator 直接 link 到 Normal, 那样分隔线跟正文一个颜色, 活动边框再怎么染
  -- 也不显眼
  dim = true,
}

local HL_ACTIVE = "WinSeparatorActive"

-- 顺序固定, 保证生成的 fillchars 字符串稳定 (省掉无谓的 set_option 调用)。
-- 竖线一组、横线一组: 邻居只按其中一组下手
local STYLES = {
  heavy = {
    vert  = { { "vert", "┃" }, { "vertleft", "┫" }, { "vertright", "┣" } },
    horiz = { { "horiz", "━" }, { "horizup", "┻" }, { "horizdown", "┳" } },
    cross = { { "verthoriz", "╋" } },
  },
  double = {
    vert  = { { "vert", "║" }, { "vertleft", "╣" }, { "vertright", "╠" } },
    horiz = { { "horiz", "═" }, { "horizup", "╩" }, { "horizdown", "╦" } },
    cross = { { "verthoriz", "╬" } },
  },
}

-- 我们接管的 fillchars 键。窗口本地的其它键 (neo-tree / snacks 会设 eob 之类)
-- 必须原样保留, 不能整个覆盖掉
local OURS = {}
for _, group in pairs(STYLES.heavy) do
  for _, kv in ipairs(group) do OURS[kv[1]] = true end
end

-- ----------------------------------------------------------------------------
-- fillchars: 逐键改, 不整体覆盖
-- ----------------------------------------------------------------------------

local function parse(s)
  local t, order = {}, {}
  for item in vim.gsplit(s or "", ",", { trimempty = true }) do
    local k, v = item:match("^([^:]+):(.*)$")
    if k then
      if t[k] == nil then order[#order + 1] = k end
      t[k] = v
    end
  end
  return t, order
end

--- @param win integer
--- @param vert boolean 这个窗口画的竖分隔线要不要加粗
--- @param horiz boolean 这个窗口画的横分隔线要不要加粗
local function apply_fillchars(win, vert, horiz)
  local cur = vim.api.nvim_get_option_value("fillchars", { win = win, scope = "local" })

  -- fillchars 是 global-local: 一旦设了 local 值, 没列出来的键回落到内置默认,
  -- 而不是回落到 global 值。所以重建时得先把 global 铺进去打底
  local t, order = parse(vim.go.fillchars)
  local function put(k, v)
    if t[k] == nil then order[#order + 1] = k end
    t[k] = v
  end

  -- 窗口自己的 local 键覆盖 global, 但我们管的那几个键跳过 (下面重新决定)
  local lt, lorder = parse(cur)
  for _, k in ipairs(lorder) do
    if not OURS[k] then put(k, lt[k]) end
  end

  local style = STYLES[opts.style] -- style="none" 时为 nil, 只染色不换字符
  vert = vert and style ~= nil
  horiz = horiz and style ~= nil
  if vert then for _, kv in ipairs(style.vert) do put(kv[1], kv[2]) end end
  if horiz then for _, kv in ipairs(style.horiz) do put(kv[1], kv[2]) end end
  -- 十字交叉点只有横竖都粗时才粗: 只粗一个方向的话, ╋ 会把另一条细线的两臂也
  -- 画成粗的。留一个细 ┼ 在粗线交汇处稍微有点收腰, 但只是一个字符, 可以接受
  if vert and horiz then for _, kv in ipairs(style.cross) do put(kv[1], kv[2]) end end

  local out = {}
  for _, k in ipairs(order) do out[#out + 1] = k .. ":" .. t[k] end
  local new = table.concat(out, ",")

  -- pcall: 'ambiwidth' 为 double 时这些框线字符算双宽, 会报 E1512。宁可这次不
  -- 加粗, 也不能让一个 autocmd 天天弹错误
  if new ~= cur then
    pcall(vim.api.nvim_set_option_value, "fillchars", new, { win = win, scope = "local" })
  end
end

-- ----------------------------------------------------------------------------
-- winhighlight: 只动 WinSeparator 一项
-- ----------------------------------------------------------------------------

-- win -> 该窗口原本的 WinSeparator 映射 (没有则 false)。
-- neo-tree 会自己设 WinSeparator:NeoTreeWinSeparator, 还原时得还回去
local saved = {}

local function set_winhl(win, on)
  local cur = vim.api.nvim_get_option_value("winhighlight", { win = win, scope = "local" })
  local parts, found = {}, nil
  for item in vim.gsplit(cur, ",", { trimempty = true }) do
    local from, to = item:match("^([^:]+):(.*)$")
    if from == "WinSeparator" then
      found = to
    else
      parts[#parts + 1] = item
    end
  end

  -- 只要现值不是我们写的, 它就是"原值" —— 每次都重新记, 这样插件在我们接管之后
  -- 才设 winhighlight (neo-tree 开窗、切 buffer) 也不会被我们还原时抹掉
  if found ~= HL_ACTIVE then saved[win] = found or false end

  if on then
    parts[#parts + 1] = "WinSeparator:" .. HL_ACTIVE
  else
    local orig = saved[win]
    saved[win] = nil
    if orig then parts[#parts + 1] = "WinSeparator:" .. orig end
  end

  local new = table.concat(parts, ",")
  if new ~= cur then
    vim.api.nvim_set_option_value("winhighlight", new, { win = win, scope = "local" })
  end
end

-- ----------------------------------------------------------------------------
-- 找出"画了当前窗口边框"的那几个窗口
-- ----------------------------------------------------------------------------

local function is_float(win)
  local ok, cfg = pcall(vim.api.nvim_win_get_config, win)
  return not ok or (cfg.relative or "") ~= ""
end

--- @return table<integer,true> vert 要加粗竖线的窗口
--- @return table<integer,true> horiz 要加粗横线的窗口
local function border_windows(cur)
  local p = vim.fn.win_screenpos(cur)
  local cr, cc = p[1], p[2]
  local cw = vim.api.nvim_win_get_width(cur)
  local ch = vim.api.nvim_win_get_height(cur)

  -- 当前窗口自己画的右边和下边, 两个方向都是它的边框
  local vert, horiz = { [cur] = true }, { [cur] = true }

  for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if w ~= cur and not is_float(w) then
      local q = vim.fn.win_screenpos(w)
      local r, c = q[1], q[2]
      local ww = vim.api.nvim_win_get_width(w)
      local wh = vim.api.nvim_win_get_height(w)

      -- w 占 c..c+ww-1 列, 它的竖分隔线画在第 c+ww 列。这一列正好紧贴当前窗口
      -- 左边 (cc-1), 且两者行区间有重叠 → w 画的就是当前窗口的左边框
      if c + ww == cc - 1 and r < cr + ch and r + wh > cr then vert[w] = true end

      -- 同理, 横分隔线画在第 r+wh 行
      if r + wh == cr - 1 and c < cc + cw and c + ww > cc then horiz[w] = true end
    end
  end

  return vert, horiz
end

-- ----------------------------------------------------------------------------
-- 刷新
-- ----------------------------------------------------------------------------

local enabled = true
local pending = false

local function refresh()
  for win in pairs(saved) do
    if not vim.api.nvim_win_is_valid(win) then saved[win] = nil end
  end

  local cur = vim.api.nvim_get_current_win()

  -- 焦点在浮窗里 (fzf-lua / which-key / hover) 时什么都不做: 浮窗没有分隔线,
  -- 保持底下那个真实窗口的高亮才是对的
  if is_float(cur) then return end

  local vert, horiz = {}, {}
  if enabled then vert, horiz = border_windows(cur) end

  for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if not is_float(w) then
      local v, h = vert[w] == true, horiz[w] == true
      apply_fillchars(w, v, h)
      if opts.color then set_winhl(w, v or h) end
    end
  end
end

-- WinClosed 触发时窗口还在列表里, WinResized 又常和 WinEnter 连着来。
-- 统一推迟到事件循环末尾跑一次, 顺便把连发的事件合并掉
local function schedule()
  if pending then return end
  pending = true
  vim.schedule(function()
    pending = false
    pcall(refresh)
  end)
end

-- ----------------------------------------------------------------------------
-- 装配
-- ----------------------------------------------------------------------------

local P = require("config.palette")

-- ⚠ 这里绝对不能用 nvim_get_hl 去读 WinSeparator 现在是什么色 —— 当前窗口挂着
-- winhighlight=WinSeparator:X 的时候, 读回来的是重映射之后的 X, 不是 WinSeparator
-- 本身。拿它当"主题原值"记下来, 换主题时就会把 accent 当原值存进去。
-- 所以 dim 只做单向覆盖, 不试图记忆和还原; 要还原走 setup() 里重载主题那条路
local function apply_hl(c)
  local fg = type(opts.color) == "string" and opts.color or c.accent
  vim.api.nvim_set_hl(0, HL_ACTIVE, { fg = fg, bold = true })
  if opts.dim then
    vim.api.nvim_set_hl(0, "WinSeparator", { fg = c.comment })
  end
end

P.on_change(apply_hl)

vim.api.nvim_create_autocmd({
  "WinEnter", "WinNew", "WinClosed", "WinResized", "VimResized",
  "TabEnter", "BufWinEnter", "TermOpen", "ColorScheme",
}, {
  group = vim.api.nvim_create_augroup("win_border", { clear = true }),
  callback = schedule,
})

--- 改配置并立刻重画, 例: require("config.winborder").setup({ color = true })
--- @param o table
function M.setup(o)
  local was_dim = opts.dim
  opts = vim.tbl_extend("force", opts, o or {})

  -- dim 是单向覆盖 (原因见 apply_hl 上面那段), 关掉它只能靠重载主题把 WinSeparator
  -- 还原。重载会触发 ColorScheme → palette 重刷 → apply_hl 这时已经不 dim 了
  if was_dim and not opts.dim then
    if vim.g.colors_name then
      vim.cmd.colorscheme(vim.g.colors_name)
    else
      vim.cmd("highlight clear WinSeparator") -- 没主题, 退回 Nvim 内置默认
    end
  end
  apply_hl(P.get())
  -- 关掉 color 之前得先把已经写进去的 winhighlight 收回来, 不然它们会留在窗口上
  for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if not is_float(w) then set_winhl(w, false) end
  end
  refresh()
end

vim.api.nvim_create_user_command("WinBorderToggle", function()
  enabled = not enabled
  refresh()
  vim.notify("分屏边框加粗: " .. (enabled and "开" or "关"), vim.log.levels.INFO)
end, { desc = "切换活动窗口的粗边框" })

schedule()

return M
