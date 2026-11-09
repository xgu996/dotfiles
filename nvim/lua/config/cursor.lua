-- 光标形状 + 配色 —— 跟着主题走
--
-- 为什么要有这个文件: nvim 默认的 guicursor 不给光标指定高亮组, 于是光标颜色
-- 完全由终端 profile 决定 (iTerm2 那边是一个写死的浅灰 #BBBBBB)。结果是
--   · 主题换了光标不跟着换
--   · insert 模式那条竖线只有 25% 字宽, 浅灰压在深色底上基本看不见
-- 这里给每个模式挂一个自己的高亮组, 颜色从 palette 取, 对比度不够就自动推亮。
--
-- ⚠ 竖线 / 下划线光标画的是高亮组的 **bg**, 不是 fg。
--   fg 只对方块光标有意义 —— 方块盖住的那个字符用 fg 画。
--   所以下面 insert / replace 两组只设 bg, 方块那组 fg bg 都要设。

local P = require("config.palette")

-- 模式 → 形状 + 高亮组。三个模式色沿用 smoothcursor 那套分工 (normal 绿 /
-- insert 蓝 / replace 红), 两处看着才是一个东西。
--
-- ver35 而不是默认的 ver25: 那条线本来就细, 再窄两像素在高分屏上真的找不着。
-- insert 单独加了闪烁 —— 竖线比方块难定位, 闪一下是最省事的补偿; 其它模式不闪。
vim.opt.guicursor = table.concat({
  "n-v-c:block-Cursor/lCursor",
  "i-ci-ve:ver35-CursorInsert-blinkwait300-blinkoff450-blinkon400",
  "r-cr:hor20-CursorReplace",
  "o:hor50",
}, ",")

P.on_change(function(c)
  -- 对比度基准用 bg_solid 而不是 bg: 开了透明时 bg 是字符串 "NONE", 算不出亮度,
  -- 而 bg_solid 任何时候都是真实色值 (见 palette.lua 里 M.get 那段)。
  local bg = c.bg_solid

  -- 4.5 是 WCAG AA 的正文下限。光标是块实心色, 要求不比正文低 —— 尤其是竖线,
  -- 面积小, 对比度不够时视觉上衰减得比大色块快得多。
  local function pop(color) return P.readable(color, bg, "light", 4.5) end

  -- 方块: 底色用主题绿, 盖住的字符用底色画 (深字压亮块)
  vim.api.nvim_set_hl(0, "Cursor", { fg = bg, bg = pop(c.green) })
  vim.api.nvim_set_hl(0, "lCursor", { fg = bg, bg = pop(c.green) })

  -- 竖线 / 下划线: 只有 bg 起作用
  vim.api.nvim_set_hl(0, "CursorInsert", { bg = pop(c.blue) })
  vim.api.nvim_set_hl(0, "CursorReplace", { bg = pop(c.red) })
end)
