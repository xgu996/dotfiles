-- ============================================================================
-- snacks.nvim · notifier (装饰开关的漂亮小框) + toggle 系统
-- 只开 notifier / toggle，其余模块交给已有的专门插件
-- (lualine / bufferline / dropbar / neo-tree ...)
-- ============================================================================
local ok, Snacks = pcall(require, "snacks")
if not ok then return end

Snacks.setup({
  notifier = {
    enabled = true,
    timeout = 2000,      -- 通知停留毫秒
    style = "compact",   -- 紧凑小框
    top_down = true,     -- true = 右上角往下堆; false = 右下角往上堆
  },
})

-- ============================================================================
-- 通知框配色 · 跟随主题
--
-- snacks 默认把 SnacksNotifier* link 到 Diagnostic* / DiagnosticVirtualText*,
-- 那套在多数主题里是"给行内诊断用的"低对比配色, 塞进右上角的小框会糊成一团。
-- 这里给小框自己的实色底 + 语义色边框, 换主题跟着走。
-- ============================================================================
require("config.palette").on_change(function(c)
  local set = vim.api.nvim_set_hl
  local box = c.bg_float

  -- level → 语义色。border/icon/title 用彩色, 正文一律用主题正文色
  for level, color in pairs({
    Info = c.info, Warn = c.warn, Error = c.error, Debug = c.comment, Trace = c.accent2,
  }) do
    set(0, "SnacksNotifier" .. level,        { fg = c.fg, bg = box })
    set(0, "SnacksNotifierBorder" .. level,  { fg = color, bg = box })
    set(0, "SnacksNotifierIcon" .. level,    { fg = color, bg = box })
    set(0, "SnacksNotifierTitle" .. level,   { fg = color, bg = box, bold = true })
    set(0, "SnacksNotifierFooter" .. level,  { fg = c.comment, bg = box })
  end

  set(0, "SnacksNormal",      { fg = c.fg, bg = box })
  set(0, "SnacksNormalNC",    { fg = c.fg, bg = box })
  set(0, "SnacksWinBar",      { fg = c.accent, bg = box, bold = true })
  set(0, "SnacksBackdrop",    { bg = c.bg_solid })

  -- picker (目前没开, 留着以后 <leader>u 那套换过去时不用再回来补)
  set(0, "SnacksPickerMatch",     { fg = c.accent, bold = true })
  set(0, "SnacksPickerDir",       { fg = c.comment })
  set(0, "SnacksPickerPrompt",    { fg = c.accent, bold = true })
  set(0, "SnacksPickerBorder",    { fg = c.border, bg = box })
  set(0, "SnacksPickerTitle",     { fg = c.accent2, bg = box, bold = true })
end)

-- ============================================================================
-- 装饰开关 —— 统一走 <leader>u 前缀，切换时右上角弹出漂亮小框
-- ============================================================================
Snacks.toggle.inlay_hints():map("<leader>uh")             -- inlay hints (默认关)
Snacks.toggle.diagnostics():map("<leader>ud")             -- 诊断
Snacks.toggle.line_number():map("<leader>ul")             -- 行号
Snacks.toggle.treesitter():map("<leader>uT")              -- treesitter 高亮
Snacks.toggle.option("wrap", { name = "Wrap" }):map("<leader>uw")
Snacks.toggle.option("spell", { name = "Spell" }):map("<leader>us")
Snacks.toggle.option("relativenumber", { name = "Relative Number" }):map("<leader>ur")
