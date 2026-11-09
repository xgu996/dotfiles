-- fzf-lua 模糊搜索
local ok, fzf = pcall(require, "fzf-lua")
if not ok then return end

fzf.setup({
  "default",  -- 使用默认配置

  -- fzf 进程内那几行 (prompt / pointer / 匹配高亮 / 边框) 的配色。true = 每次开窗
  -- 时从 FzfLua* 高亮组现场解析, 而不是把色值固化在 setup 里 —— 换主题后下一次
  -- 打开搜索窗就是新配色。那些组本身在文件末尾按 palette 上色
  fzf_colors = true,

  winopts = {
    height = 0.85,
    width = 0.80,
    row = 0.35,
    col = 0.50,
    border = "rounded",
    preview = {
      border = "rounded",
      wrap = "nowrap",
      hidden = "nohidden",
      vertical = "down:45%",
      horizontal = "right:50%",
      layout = "flex",
      flip_columns = 120,
    },
  },
  keymap = {
    fzf = {
      ["ctrl-q"] = "select-all+accept",  -- 选中所有发送到 quickfix
    },
  },
  files = {
    prompt = "Files❯ ",
    cwd_prompt = false,
  },
  grep = {
    prompt = "Grep❯ ",
  },
  oldfiles = {
    prompt = "History❯ ",
    cwd_only = false,
    include_current_session = true,
  },
  buffers = {
    prompt = "Buffers❯ ",
    sort_lastused = true,
  },
})

-- ============================================================================
-- 快捷键 (LazyVim 风格)
-- ============================================================================

local map = vim.keymap.set

-- ============================================================================
-- 以项目根为搜索起点
--
-- fzf-lua 不传 cwd 时用的是 Neovim 的 cwd —— 那是"你从哪个目录敲的 nvim",
-- 和你正在编辑的文件常常不是一个项目 (从 ~ 启动, 然后 :e 一个深路径下的文件,
-- <leader>ff 就会去扫整个 home)。改成 config/root.lua 探到的项目根, 和
-- neo-tree、LSP 认的是同一个。
--
-- 提示语里带上根的短名, 免得搜出一堆结果还不知道自己在哪个范围里搜。
-- 想临时回到 cwd 搜: <leader>fF。
--
-- 只包了 files。grep 那几个 (<leader>fg / <leader>/ / <leader>fw) 还是 cwd,
-- 要一起改就照 at_root 包一层: at_root(fzf.live_grep, "Grep")。
-- ============================================================================
local root = require("config.root")

--- 把 fzf-lua 的某个 picker 包成"从项目根开始"
local function at_root(picker, prompt)
  return function()
    local dir = root.get()
    picker({ cwd = dir, prompt = ("%s [%s]❯ "):format(prompt, vim.fs.basename(dir)) })
  end
end

-- 文件查找
map("n", "<leader>ff", at_root(fzf.files, "Files"), { desc = "Find files (项目根)" })
map("n", "<leader><leader>", at_root(fzf.files, "Files"), { desc = "Find files (项目根)" })
map("n", "<leader>fF", fzf.files, { desc = "Find files (cwd)" })

-- 最近文件 / 历史
map("n", "<leader>fr", fzf.oldfiles, { desc = "Recent files" })
map("n", "<leader>fh", fzf.oldfiles, { desc = "File history" })

-- Buffers
map("n", "<leader>fb", fzf.buffers, { desc = "Buffers" })
map("n", "<leader>,", fzf.buffers, { desc = "Buffers" })

-- Grep 搜索
map("n", "<leader>fg", fzf.live_grep, { desc = "Live grep" })
map("n", "<leader>/", fzf.live_grep, { desc = "Live grep" })
map("n", "<leader>fw", fzf.grep_cword, { desc = "Grep word under cursor" })
map("v", "<leader>fw", fzf.grep_visual, { desc = "Grep selection" })

-- Git (浏览器；lazygit/hunk 操作见 gitsigns.lua)
map("n", "<leader>gf", fzf.git_files, { desc = "Git files" })
map("n", "<leader>gc", fzf.git_commits, { desc = "Git commits (repo)" })
map("n", "<leader>gC", fzf.git_bcommits, { desc = "Git commits (buffer)" })
map("n", "<leader>gs", fzf.git_status, { desc = "Git status" })
map("n", "<leader>gb", fzf.git_branches, { desc = "Git branches" })
map("n", "<leader>gS", fzf.git_stash, { desc = "Git stash" })

-- LSP
map("n", "<leader>fs", fzf.lsp_document_symbols, { desc = "Document symbols" })
map("n", "<leader>fS", fzf.lsp_workspace_symbols, { desc = "Workspace symbols" })

-- 帮助 & 命令
map("n", "<leader>f?", fzf.help_tags, { desc = "Help tags" })
map("n", "<leader>fc", fzf.commands, { desc = "Commands" })
map("n", "<leader>fk", fzf.keymaps, { desc = "Keymaps" })

-- 搜索历史
map("n", "<leader>f:", fzf.command_history, { desc = "Command history" })
map("n", "<leader>f/", fzf.search_history, { desc = "Search history" })

-- Resume 上次搜索
map("n", "<leader>fR", fzf.resume, { desc = "Resume last search" })

-- ============================================================================
-- 搜索浮窗配色 · 跟随主题
--
-- fzf-lua 分两层: Neovim 这边的浮窗 (FzfLua* 高亮组) 和 fzf 进程那边的 TUI
-- (只认 --color 传进去的十六进制值)。只改前者的话, 换主题后窗口边框跟着变了,
-- 窗口里那几行 fzf 自己画的 prompt / pointer / 匹配高亮还停在旧色 —— 所以两边
-- 都得重设。fzf 那边靠 setup 重跑来更新, 下一次打开搜索窗就是新色。
-- ============================================================================
require("config.palette").on_change(function(c)
  local set = vim.api.nvim_set_hl

  set(0, "FzfLuaNormal",      { fg = c.fg, bg = c.bg_float })
  set(0, "FzfLuaBorder",      { fg = c.border, bg = c.bg_float })
  set(0, "FzfLuaTitle",       { fg = c.accent, bg = c.bg_float, bold = true })
  set(0, "FzfLuaTitleFlags",  { fg = c.warn, bg = c.bg_float })
  set(0, "FzfLuaPreviewNormal", { fg = c.fg, bg = c.bg_float })
  set(0, "FzfLuaPreviewBorder", { fg = c.border, bg = c.bg_float })
  set(0, "FzfLuaPreviewTitle",  { fg = c.accent2, bg = c.bg_float, bold = true })
  set(0, "FzfLuaCursor",      { fg = c.bg_solid, bg = c.accent })
  set(0, "FzfLuaCursorLine",  { bg = c.bg_sel, bold = true })
  set(0, "FzfLuaCursorLineNr",{ fg = c.accent, bg = c.bg_sel, bold = true })
  set(0, "FzfLuaSearch",      { fg = c.bg_solid, bg = c.warn, bold = true })
  set(0, "FzfLuaScrollBorderFull",  { fg = c.accent, bg = c.bg_float })
  set(0, "FzfLuaScrollBorderEmpty", { fg = c.border, bg = c.bg_float })
  set(0, "FzfLuaHeaderBind",  { fg = c.accent2, bold = true })
  set(0, "FzfLuaHeaderText",  { fg = c.comment })
  set(0, "FzfLuaPathColNr",   { fg = c.cyan })
  set(0, "FzfLuaPathLineNr",  { fg = c.added })
  set(0, "FzfLuaBufName",     { fg = c.accent2 })
  set(0, "FzfLuaBufNr",       { fg = c.warn })
  set(0, "FzfLuaTabTitle",    { fg = c.info, bold = true })
  set(0, "FzfLuaLiveSym",     { fg = c.error })

  -- fzf 进程那一侧不用在这里管: setup 里开了 fzf_colors = true, fzf-lua 会在每次
  -- 开搜索窗时现从上面这些 FzfLua* 组解析出 fzf 的 --color 参数, 天然跟着主题走
end)
