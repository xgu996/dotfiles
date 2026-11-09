-- colorscheme configuration

-- 本文件末尾的"注释可读性下限"要用它算对比度。这里 require 是安全的: palette 是
-- 个不依赖任何插件的纯模块, 而本文件是 plugins.lua 里第一个被加载的
local P = require("config.palette")

-- 透明底开关 (<leader>ub)。必须在这里、在 palette 之后、在文件末尾
-- :colorscheme 那句之前 require:
--   · 在 palette 之后 —— 它的 ColorScheme autocmd 要注册得比 palette 晚, 才能
--     每轮都跑在 palette 重刷之后 (谁最后写谁说了算)
--   · 在 :colorscheme 之前 —— 它在 require 时就把 P.transparent 置好, 这样启动
--     时第一次上色就是对的, 不用再手动补一遍 apply
require("config.transparent")
require("config.deus").setup()

-- rose-pine (former default)
local ok_rose, rose = pcall(require, "rose-pine")
if ok_rose then
  rose.setup({
    variant = "auto",
    dark_variant = "main",
    styles = {
      bold = true,
      italic = true,
      transparency = false,
    },
  })
end

-- catppuccin
local ok_cat, cat = pcall(require, "catppuccin")
if ok_cat then
  cat.setup({
    flavour = "mocha",
    transparent_background = false,
  })
end

-- ============================================================================
-- tokyonight
--
-- 常用的一套, 所以配得细一些。改动的出发点是实测出来的一个数字: 原样的
-- tokyonight-night 在 47 个常见语法组上只用到 15 种颜色, 而且严重偏蓝 ——
-- #2ac3de×8 (Type/Special) + #7dcfff×7 (Keyword/PreProc 系) + #7aa2f7×4
-- (Function) + #89ddff×3 (Operator/标点), 四种蓝青占掉 22 席; 暖色这边黄色只有
-- 1 席, 红色 0 席。看久了就是"整屏一个色调"。
--
-- 注: 试过换 moon 变体, 它并不更花 —— 实测平均饱和度 0.488, 反而低于 night 的
-- 0.539, 只是整体更亮更粉彩。所以不动变体, 改在色相分配上。
--
-- 下面 on_highlights 做的事就一件: 把几个高频语法组从蓝青区挪到没人用的色相上,
-- 顺带让它们区分得更有意义 (控制流 / 内置类型 / 装饰器各自一个色), 而不是单纯
-- 为了花。改的是分配, 不是调色板本身 —— 色值全部来自主题自己的 c.*, 所以
-- storm / night / moon / day 四个变体各自都成立。
--
-- 这些颜色也会顺着 config/palette.lua 流到状态栏标签栏侧栏上, 不用单独再配。
-- ============================================================================
local ok_tokyo, tokyo = pcall(require, "tokyonight")
if ok_tokyo then
  tokyo.setup({
    -- 跟实际在用的 tokyonight-moon 对齐。注意 :colorscheme tokyonight-moon 会用
    -- 主题文件里的 style 覆盖这里, 所以这行只影响不带后缀的 :colorscheme
    -- tokyonight —— 对齐了才不会出现"两个名字两种样子"
    style = "moon",
    light_style = "day",
    transparent = false,
    terminal_colors = true,

    -- moon 的底色偏亮 (#222436, 亮度比 night 的 #1a1b26 高一截)。整体压深一档,
    -- 色相不动, 只降亮度 —— 前景色全部原样, 对比度只升不降。用 bg 值判断是不是
    -- moon, 免得 night/day 也被拖下水
    on_colors = function(c)
      -- 注释换成暖褐, 不再是灰蓝。原来的 #565f89 是"底色掺一点蓝"调出来的, 本质
      -- 就是屏幕上的一块灰 —— 注释占屏比例又高 (见文件末尾那段实测), 一大片无彩
      -- 色看着最累。换个真有色相的暖褐, 而且是这套配色里没人占的一格: 绿=字符串、
      -- 青=引用、黄=类型/公式、橙=数字、紫红=关键字, 暖褐谁都不撞。
      --
      -- 亮度按"明显低于正文、又不低于可读线"选: 在压深后的 moon 底 #14151f 上是
      -- 5.4:1 (正文 8~10), 层次还在。浅色的 day 变体上这个值会偏亮, 交给文件末尾
      -- 的可读性下限自动往暗推 —— 那段只调亮度不动色相, 暖褐仍然是暖褐
      c.comment = "#a8907c"

      if c.bg == "#222436" then
        c.bg = "#14151f"
        c.bg_dark = "#0f1016"        -- 侧栏/浮窗的底, 保持比 bg 再深一档
        c.bg_float = c.bg_dark
        c.bg_sidebar = c.bg_dark
        c.bg_statusline = c.bg_dark
      end
    end,

    styles = {
      comments = { italic = true },
      keywords = { italic = true },
      functions = { bold = true },  -- 函数名加粗: 调用点在长表达式里更好找
      variables = {},
      sidebars = "dark",
      floats = "dark",
    },

    on_highlights = function(hl, c)
      -- ---- 控制流: 从"跟普通关键字一个色"里拆出来 ----------------------------
      -- return / throw 是读代码时的落点, 原来跟 if/for/while 一样都是 @keyword
      -- 的紫色。红色这一格在整套主题里本来空着 (47 组里 0 席), 正好给它们
      hl["@keyword.return"]    = { fg = c.red, italic = true, bold = true }
      hl["@keyword.exception"] = { fg = c.red, italic = true }
      -- 分支/循环用品红, 和普通关键字的紫拉开一档
      hl["@keyword.conditional"] = { fg = c.magenta, italic = true }
      hl["@keyword.repeat"]      = { fg = c.magenta, italic = true }
      -- import / #include 从 PreProc 那堆青色里挪到蓝绿, 文件头一眼扫得出来
      hl["@keyword.import"] = { fg = c.teal, italic = true }

      -- ---- 内置类型 / 内置函数: 和用户自定义的分开 --------------------------
      -- @type.builtin 原来是 blend_bg(blue1, 0.8), 压得比 Type 还暗, 在 C++ 里
      -- int/double/size_t 这些满屏都是, 等于一片看不见的暗青。给暖黄, 数值代码
      -- 立刻有暖色
      hl["@type.builtin"] = { fg = c.yellow }
      -- 内置函数原来 = Special = blue1, 和 Type 完全同色, 分不出"这是类型还是
      -- 调用"。挪到 teal
      hl["@function.builtin"] = { fg = c.teal, bold = true }
      hl["@constant.builtin"] = { fg = c.orange, bold = true }

      -- ---- 装饰器 / 属性标注 -------------------------------------------------
      -- Python 的 @decorator、C++ 的 [[attribute]] 原来跟着 PreProc 走青色,
      -- 和 #include 混在一起。给金黄, 它本来就是"贴在定义上方的标记"
      hl["@attribute"] = { fg = c.yellow, italic = true }

      -- ---- 科学计算: 数字是主角 ---------------------------------------------
      -- 默认 Number → Constant → orange, 和其它常量共用。单独拎出来加粗, 公式和
      -- 参数表里的字面量更好认
      hl["@number"]       = { fg = c.orange, bold = true }
      hl["@number.float"] = { fg = c.orange, bold = true }

      -- ---- LaTeX ------------------------------------------------------------
      -- tex 这边的病和代码一样但更重: latex 查询把 \section 命令和 \begin\end 都
      -- 打到 @module (Include→青), 普通命令 @function.macro (Macro→青), 公式整体
      -- @markup.math (Special→蓝青) —— 一篇 tex 除了正文白字全是蓝青。下面全部用
      -- .latex 后缀限定作用域, markdown / typst 的同名组不受影响。
      --
      -- 公式是数学论文的主角, 给暖黄 (和上面"数字是主角"一个思路); 公式里嵌套的
      -- \frac \sum 会被下面的命令色盖住, 数字仍是 orange 加粗, 暖色里自带层次
      hl["@markup.math.latex"] = { fg = c.yellow }
      -- 命令就是 tex 的"关键字", 颜色也向代码里的关键字看齐 (紫), 顺便把青色让出来
      hl["@function.macro.latex"] = { fg = c.magenta }
      -- \section \begin \end 这类结构脚手架: 收暗成紫斜体, 让位给标题文字本身
      hl["@module.latex"] = { fg = c.purple, italic = true }
      -- 标题按层级走暖→冷: 扫一眼颜色就知道在第几层, 不用数命令名
      hl["@markup.heading.1.latex"] = { fg = c.red,    bold = true } -- \title
      hl["@markup.heading.2.latex"] = { fg = c.orange, bold = true } -- \part \chapter
      hl["@markup.heading.3.latex"] = { fg = c.yellow, bold = true } -- \section
      hl["@markup.heading.4.latex"] = { fg = c.green,  bold = true } -- \subsection
      hl["@markup.heading.5.latex"] = { fg = c.teal,   bold = true } -- \subsubsection
      hl["@markup.heading.6.latex"] = { fg = c.blue,   bold = true } -- \paragraph
      -- \label 和 \ref \cite 的参数统一 teal, 和 @markup.link (本来就是 teal) 归成
      -- 一族: 屏幕上 teal = 交叉引用
      hl["@label.latex"] = { fg = c.teal }
    end,
  })
end

-- gruvbox
local ok_gruvbox, gruvbox = pcall(require, "gruvbox")
if ok_gruvbox then
  gruvbox.setup({
    -- 插件默认五项里已经有四项是 true, 只有 operators 是 false ——
    -- 写全是为了一眼看得出哪些在斜体, 不用回去翻源码的 default_config。
    italic = {
      strings = true,
      emphasis = true,
      comments = true,
      operators = true,   -- 唯一和插件默认不同的一项
      folds = true,
    },
    transparent_mode = false,
  })
end

local ok_solarize, solarize = pcall(require, "solarized-osaka")
if ok_solarize then
  solarize.setup({
    transparent_mode = false,
  })
end

-- boo-berry: Helix 自带的 boo_berry 主题 (berry 紫底) 的 nvim 移植。
-- 注意它不是 Helix 的默认主题 —— 默认那套是 colors/helix.lua
local ok_boo, boo = pcall(require, "boo-berry")
if ok_boo then
  boo.setup({})
end

local ok_monokai, monokai = pcall(require, "monokai-pro")
if ok_monokai then
  monokai.setup({
    transparent_background = false,
  })
end

-- ============================================================================
-- 主题选择与记忆
--
-- 选过的主题记在 state 目录里, 下次启动直接用 —— 不用回来改这个文件。
-- 状态栏/标签栏/仪表盘那些配色会跟着一起变, 见 config/palette.lua。
--
--   <leader>uc  挑主题 (列出所有可用的: ef-themes 34 套 + colors/ 里的自定义)
--   :colorscheme <名字>  手打也一样会被记住
-- ============================================================================

-- 没选过时的默认主题
local DEFAULT = "catppuccin-mocha"

local state_file = vim.fs.joinpath(vim.fn.stdpath("state"), "colorscheme.txt")

local function remember(name)
  pcall(vim.fn.writefile, { name }, state_file)
end

local function recall()
  local ok, lines = pcall(vim.fn.readfile, state_file)
  if ok and type(lines) == "table" and type(lines[1]) == "string" and lines[1] ~= "" then
    return lines[1]
  end
  return DEFAULT
end

-- 记住每一次切换, 不管是从选择器还是手打 :colorscheme 来的
vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("colorscheme_remember", { clear = true }),
  callback = function(ev)
    if type(ev.match) == "string" and ev.match ~= "" then remember(ev.match) end
  end,
})

-- ============================================================================
-- 注释可读性下限 · 跟随主题
--
-- 起因是一次实测: 拿 ~/Codes/complex_fluid/mimir 下的真实头文件逐字符统计, 屏幕上
-- 有 72.5% 的可见字符是 @comment.documentation —— 那套代码是头文件-only + Doxygen
-- 重注释的风格, 注释就是内容主体。而 tokyonight-night 的注释色 #565f89 压在底色
-- #1a1b26 上只有 2.76:1 的对比度, 连 WCAG 的"大字 3.0"都不到 (正文要求 4.5)。
--
-- 也就是说这不是审美问题: 占屏七成的正文长期低于可读阈值。
--
-- 处理方式是设下限而不是改色: 只有算出来不达标的主题才往亮/暗推, 达标的原样不动
-- (ef-themes 的暖灰注释在纯黑底上本来就有 7:1, 碰都不碰)。推的方向按背景明暗定,
-- 浅色主题往暗推。
--
-- 注释仍然明显低于正文 —— 目标是 4.5, 正文一般在 8~10, 层次不会被抹平。
-- ============================================================================
local MIN_COMMENT_CONTRAST = 4.5

P.on_change(function(c)
  local base = c.bg_solid
  local dir = c.is_dark and "light" or "dark"
  local fixed = P.readable(c.comment, base, dir, MIN_COMMENT_CONTRAST)
  if fixed == c.comment then return end   -- 本来就够, 不碰

  local set = vim.api.nvim_set_hl
  set(0, "Comment", { fg = fixed, italic = true })
  -- @comment.documentation 是 /** */ 文档注释, 和普通 // 注释分属两个组;
  -- 上面那 72.5% 走的正是这一个, 不单独设的话它 link 回 Comment 也能跟上, 但
  -- 显式写出来更清楚, 也留了以后给文档注释单独配色的口子
  set(0, "@comment", { link = "Comment" })
  set(0, "@comment.documentation", { link = "Comment" })
end)

-- 主题选择器: getcompletion 列的是 runtimepath 上全部可用主题, 所以 ef-themes
-- 的 34 套和 colors/ 里的 blood-d / tiga / dark-tiga / helix 都在里面
vim.keymap.set("n", "<leader>uc", function()
  local themes = vim.fn.getcompletion("", "color")
  vim.ui.select(themes, { prompt = "Colorscheme:" }, function(choice)
    if choice then vim.cmd.colorscheme(choice) end
  end)
end, { desc = "colorscheme · 挑主题" })

-- 上次选的主题, 没有就用默认。主题不在了 (插件删了/改名了) 就退回默认, 免得
-- 配置在启动时就炸在这一行
local saved = recall()
if not pcall(vim.cmd.colorscheme, saved) then
  vim.cmd.colorscheme(DEFAULT)
end
