-- ============================================================================
-- colorful-winsep.nvim · 给活动窗口画一圈强调色边框
--
-- 解决的痛点: laststatus=3 之后整个界面只剩一条全局状态栏, 分屏之间就只有一根细
-- 线, 活动窗口和非活动窗口长得一模一样, 窗口一多就得靠找光标定位焦点。
--
-- 为什么用它而不是自己改 fillchars / WinSeparator (原来的 config/winborder.lua):
--
--   分隔线不属于它两边的窗口, 而是由左边/上边那个窗口画出来的。靠改
--   fillchars + winhighlight 有两个绕不过去的坎:
--     1. 两个窗口的布局下给不出任何信号 —— 两块窗口之间只有一根线, 它同时是两边
--        的边框, 不管焦点在哪边都是"活动窗口的边框", 恒定被点亮。
--     2. winhighlight 只有 WinSeparator 一个键, 分不了横竖方向, 邻居窗口画的另一
--        个方向的线会被一起染色。
--
--   这个插件改用浮动窗口画边框 (relative="editor", zindex=1, focusable=false),
--   四条边各一个浮窗盖在分隔线位置上, 于是画的是真正围着活动窗口的一圈框, 跟
--   "分隔线归谁画"彻底解耦, 还能画出 ╔╗╚╝ 转角。
--   两窗口的歧义它是这么破的: 只点亮半截分隔线 —— 焦点在左点上半截、在右点下半
--   截 (上下分屏则是左半/右半), 再在半截的端点放一个箭头指向活动窗口。
--
--   zindex=1 远低于普通浮窗的默认 50, 所以不会盖住 fzf-lua / which-key / 诊断
--   浮窗那些弹窗。
-- ============================================================================

local ok, winsep = pcall(require, "colorful-winsep")
if not ok then return end

local P = require("config.palette")

-- 活动边框 / 非活动分隔线的色值不再写死 (原先是粉 #ff69b4 + 绿 #50fa7b, 换什么
-- 主题都是这两个色)。改从主题取, 但保住原来那层功能性对比: 活动边框用主题最抢眼
-- 的强调色, 非活动分隔线用压暗的边框色 —— 两者拉开档次, "一眼找到焦点"这个作用
-- 不受影响。
local function active_fg(c) return c.accent end

--- 非活动分隔线: 比活动边框沉一档, 又不能沉到看不见 (不少主题的 border 已经很淡,
--- 直接用会跟正文糊在一起) —— 取 border 和 comment 里更亮的那个
local function inactive_fg(c) return c.border or c.comment end

-- 全局分隔线也换成双线, 这样非活动窗口才有一圈看得见的"边框", 而不是一根细线;
-- 字形也跟活动窗口那圈粉框对上 (插件的 border="double" 画的是同一套 ═║╔╗╚╝)。
--
-- 注意 horiz* 那几个只在 laststatus=3 时才参与绘制 (laststatus=2 时窗口之间是状态
-- 栏不是分隔线), 本配置正是 3。
-- pcall: 'ambiwidth' 为 double 时这些框线字符算双宽, 会报 E1512
pcall(function()
  vim.opt.fillchars:append({
    vert = "║", vertleft = "╣", vertright = "╠",
    horiz = "═", horizup = "╩", horizdown = "╦", verthoriz = "╬",
  })
end)

winsep.setup({
  -- 双线而不是默认的 bold (┃━┏┓)。iTerm2 默认用内置字形画框线, 把重线和细线画成
  -- 一样粗, 双线 ═║╔╗ 才看得出来。换 kitty / WezTerm 的话 "bold" 更好看
  border = "double",

  -- 传函数而不是色值字符串: 插件在 ColorScheme 上会重新调用它 (init.lua:248),
  -- 每次换主题都会拿到当时的 palette, 不需要我们再 setup 一遍
  highlight = function()
    local c = P.get()
    vim.api.nvim_set_hl(0, "ColorfulWinSep", { fg = active_fg(c), bg = c.bg })
  end,

  -- 关掉边框的生长动画。默认 "shift" 每次切窗口都要跑 15 帧 × 16ms, 在分屏之间
  -- 来回跳的时候是视觉噪音; 想要的话改成 "shift"
  animate = { enabled = false },

  -- 两个窗口时在半截分隔线的端点放箭头, 指向活动窗口 (需要 Nerd Font)。
  -- position: "center" | "start" | "end" | "both" | false
  indicator_for_2wins = { position = "center" },

  -- 保持插件默认值。这三个本配置都没装 (用的是 fzf-lua / vim.pack / 原生 LSP),
  -- 等于不排除任何 filetype —— 焦点落到哪个窗口都画边框, 包括 neo-tree 和启动页。
  -- 排除某个 ft 意味着焦点在它上面时没有边框, 反而制造了"这时候看不出焦点"的盲区
  excluded_ft = { "packer", "TelescopePrompt", "mason" },
})

-- 非活动窗口的边框 = 普通分隔线, 染绿。不少主题的 WinSeparator 直接 link 到
-- Normal, 那样分隔线跟正文一个颜色, 根本看不出是条边框。
--
-- 挂在 palette 的 on_change 上而不是设一次就完 —— 换主题会重刷所有高亮组, 不跟着
-- 重设的话绿色会被新主题冲掉。
--
-- ⚠ 这里不能用 nvim_get_hl 去读 WinSeparator 当前是什么色再改 —— 当前窗口挂着
-- winhighlight=WinSeparator:X 的时候 (neo-tree 就会挂), 读回来的是重映射之后的 X,
-- 不是 WinSeparator 本身。所以只做单向覆盖, 不试图记忆原值
P.on_change(function(c)
  local INACTIVE = inactive_fg(c)
  vim.api.nvim_set_hl(0, "WinSeparator", { fg = INACTIVE })

  -- neo-tree 在自己的窗口上挂了 winhighlight=...,WinSeparator:NeoTreeWinSeparator
  -- (renderer.lua 里写死的), 而 colors/ 下的 tiga / dark-tiga / blood-d 三套主题给
  -- 这个组单独配了色 —— 不一起改的话, 侧边栏那条边不会跟着主题走。
  -- neo-tree 自己只用 `highlight default link` 兜底, 不会覆盖我们的显式设置。
  --
  -- 侧栏底色比正文暗, 所以只换前景, bg 沿用侧栏那一层。主题没给这个组时读回来是
  -- 空表, 退回 palette 的 bg_dim —— 那正是 plugins/neotree.lua 给侧栏定的底色。
  -- 读这个组是安全的: winhighlight 污染的是被映射的源名 (WinSeparator), 不是目标名
  local nt = vim.api.nvim_get_hl(0, { name = "NeoTreeWinSeparator", link = false })
  vim.api.nvim_set_hl(0, "NeoTreeWinSeparator", { fg = INACTIVE, bg = nt.bg or c.bg_dim })
end)

-- 插件有 enable/disable/toggle, 但没注册命令
vim.api.nvim_create_user_command("WinSepToggle", function()
  winsep.toggle()
  vim.notify("活动窗口边框: " .. (winsep.enabled and "开" or "关"), vim.log.levels.INFO)
end, { desc = "切换活动窗口的彩色边框" })
