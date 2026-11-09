-- ============================================================================
-- which-key.nvim · D-HERO keymap hints (デステニーヒーロー · 暗黑英雄書)
-- 游戏王GX Destiny HERO 暗黑风: 暗紫为魂 / 猩红为刃 / 玄铁为甲 / 黄金点缀.
-- helix 贴底横条, 主题化组图标, 键位保持不变.
-- ============================================================================
local ok, wk = pcall(require, "which-key")
if not ok then return end

-- runtime glyph from a codepoint — never stripped by editors, needs a Nerd Font
local function ic(cp) return vim.fn.nr2char(cp) end

wk.setup({
  preset = "helix",        -- 底部紧凑横条 (Helix 风格)
  delay = 250,
  icons = {
    mappings = true,
    colors = true,
    breadcrumb = "»",
    separator = "▸",
    group = "",          -- groups carry their own icon below
    ellipsis = "…",
    keys = {},           -- keep which-key's default special-key glyphs
  },
  win = {
    -- helix 是贴底横条: border/title 基本无效, 只保留仍生效的项
    padding = { 1, 2 },
    wo = { winblend = 0 },
  },
  layout = {
    width = { min = 22, max = 52 },
    spacing = 3,
    align = "center",
  },
  sort = { "local", "order", "group", "alphanum", "mod" },
  show_help = true,
  show_keys = true,
})

-- themed group icon helper
local function g(cp, color) return { icon = ic(cp), color = color } end

-- D-HERO 暗黑调色: purple=魂 · red=刃 · grey=甲 · yellow/orange=黄金 · cyan=秘术
wk.add({
  -- ---- leader groups (alphabetical, D-HERO 卡名后缀) ----
  { "<leader><leader>", group = "flash · Plasma",   icon = g(0xF0241, "yellow") },  -- 闪 · D-HERO Plasma
  { "<leader>a",        group = "ai · Malicious",   icon = g(0xF068C, "red")    },  -- 骷髅 · D-HERO Malicious
  { "<leader>al",       group = "learn · Diehard",  icon = g(0xF19D,  "purple") },  -- 学士帽 · D-HERO Diehard
  { "<leader>b",        group = "buffer · Double",  icon = g(0xF0219, "purple") },  -- 卡组叠层 · D-HERO Double
  { "<leader>c",        group = "code · Dogma",     icon = g(0xF04E5, "purple") },  -- 剑 · D-HERO Dogma
  { "<leader>f",        group = "find · Diamond",   icon = g(0xF0349, "cyan")   },  -- 放大镜 · D-HERO Diamond
  { "<leader>g",        group = "git · Bloo-D",     icon = g(0xF02A2, "red")    },  -- 血脉 · D-HERO Bloo-D
  { "<leader>gh",       group = "git hunk",         icon = g(0xF440,  "red")    },
  { "<leader>gt",       group = "git toggle",       icon = g(0xF0208, "yellow") },  -- 开关
  -- 注: LaTeX 键位改到 tex buffer 内的 <localleader> (空格) 菜单, 见 plugins/vimtex.lua
  { "<leader>m",        group = "markdown",         icon = g(0xE73E,  "purple") },
  { "<leader>o",        group = "opencode · Departed",icon = g(0xF02A0, "purple") },  -- 幽灵 · D-HERO Departed
  { "<leader>q",        group = "quit · Doom",      icon = g(0xF068D, "red")    },  -- 骷髅十字 · D-HERO Doom Lord
  { "<leader>r",        group = "run · Dasher",     icon = g(0xF0238, "orange") },  -- 火焰 · D-HERO Dasher
  { "<leader>t",        group = "typst",            icon = g(0xF15C,  "purple") },
  { "<leader>T",        group = "term · Drilldark", icon = g(0xF489,  "cyan")   },  -- 终端 · D-HERO Drilldark
  { "<leader>u",        group = "ui · Dystopia",    icon = g(0xF0208, "yellow") },  -- 开关 · D-HERO Dystopia

  -- ---- Claude Code keys (icon overlay; behavior lives in claudecode.lua) ----
  { "<leader>ac", icon = g(0xF075,  "red")    },  -- toggle
  { "<leader>af", icon = g(0xF05B,  "purple") },  -- focus
  { "<leader>ar", icon = g(0xF1DA,  "grey")   },  -- resume
  { "<leader>aC", icon = g(0xF050,  "grey")   },  -- continue
  { "<leader>am", icon = g(0xF1B2,  "purple") },  -- model
  { "<leader>ab", icon = g(0xF067,  "cyan")   },  -- add buffer
  { "<leader>as", icon = g(0xF1D8,  "cyan")   },  -- send selection
  { "<leader>aa", icon = g(0xF00C,  "green")  },  -- accept diff (保留语义绿)
  { "<leader>ad", icon = g(0xF00D,  "red")    },  -- deny diff

  -- ---- Learn keys (learn.lua) ----
  { "<leader>ale", icon = g(0xF0AE, "purple") },  -- exercises
  { "<leader>alt", icon = g(0xF0EB, "yellow") },  -- teach
  { "<leader>alr", icon = g(0xF002, "cyan")   },  -- review
  { "<leader>alp", icon = g(0xF1DE, "grey")   },  -- provider

  -- ---- OpenCode keys (opencode.lua) ----
  { "<leader>oa", icon = g(0xF075, "purple")  },  -- ask
  { "<leader>os", icon = g(0xF0CA, "purple")  },  -- select prompt

  -- ---- buffer keys (buffer.lua / keymaps) ----
  { "<leader>bb", icon = g(0xF0EC, "cyan")   },  -- switch (exchange)
  { "<leader>bd", icon = g(0xF014, "red")    },  -- delete (trash)
  { "<leader>bo", icon = g(0xF05E, "red")    },  -- close others (ban)

  -- ---- git top-level keys (gitsigns.lua / fzf-lua.lua) ----
  { "<leader>gg", icon = g(0xF02A2, "red")    },  -- lazygit
  { "<leader>gs", icon = g(0xF0456, "cyan")   },  -- status
  { "<leader>gc", icon = g(0xF0718, "purple") },  -- commits (repo)
  { "<leader>gC", icon = g(0xF0718, "cyan")   },  -- commits (buffer)
  { "<leader>gf", icon = g(0xF0224, "purple") },  -- git files
  { "<leader>gb", icon = g(0xF062C, "purple") },  -- branches
  { "<leader>gS", icon = g(0xF0A7A, "yellow") },  -- stash

  -- ---- dropbar navigation (dropbar.lua) ----
  { "<leader>;", icon = g(0xF14E, "cyan") },  -- pick symbol (compass)

  -- ---- standalone leader keys (icon overlay; desc comes from the mapping) ----
  { "<leader>e", icon = g(0xF07C, "purple") },
  { "<leader>p", icon = g(0xE73C, "yellow") },
  { "<leader>h", icon = g(0xF0EB, "yellow") },

  -- ---- LSP peek / hover (goto-preview.lua / keymaps.lua) ----
  { "gp", group = "peek",  icon = g(0xF06D0, "purple") },  -- 浮窗预览 · 魔眼
  { "gpd", icon = g(0xF0770, "purple") },  -- 定义
  { "gpt", icon = g(0xF0AC7, "cyan")   },  -- 类型
  { "gpi", icon = g(0xF06D0, "purple") },  -- 实现
  { "gpD", icon = g(0xF0770, "grey")   },  -- 声明
  { "gpc", icon = g(0xF05AD, "red")    },  -- 关闭
  { "gh",  icon = g(0xF02FD, "cyan")   },  -- hover 信息

  -- ---- todo-comments (todo-comments.lua) ----
  { "<leader>fT", icon = g(0xF0F73, "yellow") },  -- 搜索 TODO
  { "]t",         icon = g(0xF0F73, "yellow") },  -- 下一个 TODO
  { "[t",         icon = g(0xF0F73, "yellow") },  -- 上一个 TODO

  -- ---- bracket-motion hints ----
  { "[", group = "prev",  icon = g(0xF0D9, "grey")   },
  { "]", group = "next",  icon = g(0xF0DA, "grey")   },
  { "g", group = "goto",  icon = g(0xF0E7, "purple") },
})

-- ============================================================================
-- 面板高亮 · 跟随主题
--
-- 保留 D-HERO 那套角色分工 (键位最亮 / 组名用魂色 / 分隔符是刃), 但色值改从
-- config.palette 取 —— 原先是七个写死的十六进制常量, 换主题后这块面板会是唯一
-- 还留着暗紫猩红的地方。
-- ============================================================================
local P = require("config.palette")

P.on_change(function(c)
  local set = vim.api.nvim_set_hl
  set(0, "WhichKeyNormal",    { bg = c.bg_float, fg = c.fg })
  set(0, "WhichKeyBorder",    { bg = c.bg_float, fg = c.border })
  set(0, "WhichKeyTitle",     { bg = c.bg_float, fg = c.accent2, bold = true })
  set(0, "WhichKey",          { fg = c.yellow, bold = true })     -- 键位 · 最抢眼
  set(0, "WhichKeyGroup",     { fg = c.accent2, bold = true })    -- 组名 · 魂
  set(0, "WhichKeyDesc",      { fg = c.fg })                      -- 描述
  set(0, "WhichKeySeparator", { fg = c.red })                     -- ▸ 刃
  set(0, "WhichKeyValue",     { fg = c.comment })
end)
