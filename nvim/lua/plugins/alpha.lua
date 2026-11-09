-- ============================================================================
-- alpha-nvim · blood-d horror dashboard (死者の書)
-- Braille skull header (assets/skull.txt) + blood title + crypt-style menu
--   + epitaph footer.
-- Menu icons are standard Nerd Font codepoints, byte-escaped so the editor
-- can't strip them:
--   search U+F002  history U+F1DA  eye U+F06E  file U+F15B  folder U+F07B
--   cog U+F013  skull U+EF0E
-- ============================================================================
local ok, alpha = pcall(require, "alpha")
if not ok then return end
local ok2, dashboard = pcall(require, "alpha.themes.dashboard")
if not ok2 then return end

-- ---- highlights (跟随主题, 原先是一组写死的 blood-d 骨白/酒红/violet) ----
require("config.palette").on_change(function(c)
  local set = vim.api.nvim_set_hl
  set(0, "AlphaSkull",    { fg = c.fg_bright, bold = true })    -- 骷髅 · 最亮
  set(0, "AlphaTitle",    { fg = c.accent, bold = true })       -- 标题 · 主强调色
  set(0, "AlphaSub",      { fg = c.comment, italic = true })    -- 副标题 · 灰烬
  set(0, "AlphaButton",   { fg = c.fg })                        -- 菜单项
  set(0, "AlphaShortcut", { fg = c.accent2, bold = true })      -- 快捷键
  set(0, "AlphaFooter",   { fg = c.accent3, italic = true })    -- 墓志铭
end)

-- ---- braille skull header (chafa: Nerd Font skull glyph -> braille) ----
local function load_art()
  local path = vim.fn.stdpath("config") .. "/assets/skull.txt"
  local lines = {}
  local f = io.open(path, "r")
  if f then
    for line in f:lines() do
      lines[#lines + 1] = line
    end
    f:close()
  end
  if #lines == 0 then lines = { "x_x" } end
  return lines
end

dashboard.section.header.val = load_art()
dashboard.section.header.opts.hl = "AlphaSkull"

-- ---- title / subtitle (custom text sections) ----
local title = {
  type = "text",
  val = { "\238\188\142    B L O O D · D    \238\188\142" }, -- skull BLOOD·D skull
  opts = { position = "center", hl = "AlphaTitle" },
}
local subtitle = {
  type = "text",
  val = { "死者の書 — the editor of the dead" }, -- shisha no sho: book of the dead
  opts = { position = "center", hl = "AlphaSub" },
}

-- ---- crypt-style menu (byte-escaped icons) ----
dashboard.section.buttons.val = {
  dashboard.button("f", "\239\128\130   Hunt files",       ":FzfLua files<CR>"),
  dashboard.button("r", "\239\135\154   Recent graves",    ":FzfLua oldfiles<CR>"),
  dashboard.button("g", "\239\129\174   Séance · grep",    ":FzfLua live_grep<CR>"),
  dashboard.button("n", "\239\133\155   New ritual",       ":ene <BAR> startinsert<CR>"),
  dashboard.button("e", "\239\129\187   Open the crypt",   ":Neotree toggle<CR>"),
  dashboard.button("c", "\239\128\147   Grimoire · config",":e $MYVIMRC<CR>"),
  dashboard.button("q", "\238\188\142   Rest in peace",    ":qa<CR>"),
}
for _, b in ipairs(dashboard.section.buttons.val) do
  b.opts.hl = "AlphaButton"
  b.opts.hl_shortcut = "AlphaShortcut"
end

-- ---- epitaph footer ----
dashboard.section.footer.val = "\238\188\142  abandon all bugs, ye who enter here  \238\188\142"
dashboard.section.footer.opts.hl = "AlphaFooter"

-- ---- layout ----
dashboard.opts.layout = {
  { type = "padding", val = 2 },
  dashboard.section.header,
  { type = "padding", val = 1 },
  title,
  subtitle,
  { type = "padding", val = 2 },
  dashboard.section.buttons,
  { type = "padding", val = 1 },
  dashboard.section.footer,
}
dashboard.opts.opts.noautocmd = true

alpha.setup(dashboard.opts)

-- plugins load after VimEnter; draw the dashboard when started with no args
-- on an empty buffer
if vim.fn.argc() == 0
  and vim.api.nvim_buf_get_name(0) == ""
  and vim.api.nvim_buf_line_count(0) <= 1
  and (vim.api.nvim_buf_get_lines(0, 0, 1, false)[1] or "") == ""
then
  vim.cmd("Alpha")
end
