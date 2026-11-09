-- neo-tree.nvim 文件树
local ok, neotree = pcall(require, "neo-tree")
if not ok then return end

neotree.setup({
  close_if_last_window = true,      -- 若为最后一个窗口则关闭
  popup_border_style = "rounded",
  enable_git_status = true,
  enable_diagnostics = true,
  filesystem = {
    follow_current_file = { enabled = true },  -- 跟随当前文件
    use_libuv_file_watcher = true,             -- 自动刷新
    filtered_items = {
      hide_dotfiles = false,
      hide_gitignored = false,
    },
  },
  window = {
    width = 32,
    mappings = {
      ["<space>"] = "none",
    },
  },
})

-- ============================================================================
-- 侧栏配色 · 跟随主题
--
-- neo-tree 自己只用 `highlight default link` 兜底 (link 到 Normal / Directory
-- 那些), 所以主题不专门给 NeoTree* 上色的话, 侧栏就是一片跟正文同色的灰 —— 树
-- 结构、git 状态、根目录名全糊在一起。ef-themes 和各大主题插件带集成, colors/
-- 下的 blood-d / tiga / dark-tiga 也自己配了一份, 但 dropbar / snacks 那些没有。
-- 这里统一从 palette 取, 谁都不用指望。
--
-- 侧栏底色用 bg_dim 而不是 bg: 比正文暗一档, 一眼分得出这是侧栏不是正文。
-- ============================================================================
require("config.palette").on_change(function(c)
  local set = vim.api.nvim_set_hl
  local side = c.bg_dim

  set(0, "NeoTreeNormal",        { fg = c.fg, bg = side })
  set(0, "NeoTreeNormalNC",      { fg = c.fg, bg = side })
  set(0, "NeoTreeEndOfBuffer",   { fg = side, bg = side })   -- 藏掉波浪线
  set(0, "NeoTreeVertSplit",     { fg = c.border, bg = side })
  set(0, "NeoTreeFloatBorder",   { fg = c.border, bg = c.bg_float })
  set(0, "NeoTreeFloatNormal",   { fg = c.fg, bg = c.bg_float })
  set(0, "NeoTreeTitleBar",      { fg = c.bg_solid, bg = c.accent, bold = true })

  set(0, "NeoTreeRootName",      { fg = c.accent, bold = true })
  set(0, "NeoTreeDirectoryName", { fg = c.accent2 })
  set(0, "NeoTreeDirectoryIcon", { fg = c.accent2 })
  set(0, "NeoTreeFileName",      { fg = c.fg })
  set(0, "NeoTreeFileNameOpened",{ fg = c.fg_bright, bold = true })
  set(0, "NeoTreeIndentMarker",  { fg = c.comment })
  set(0, "NeoTreeExpander",      { fg = c.comment })
  set(0, "NeoTreeDotfile",       { fg = c.comment })
  set(0, "NeoTreeCursorLine",    { bg = c.bg_sel, bold = true })
  set(0, "NeoTreeFilterTerm",    { fg = c.accent, bold = true })

  set(0, "NeoTreeGitAdded",     { fg = c.added })
  set(0, "NeoTreeGitModified",  { fg = c.changed })
  set(0, "NeoTreeGitDeleted",   { fg = c.removed })
  set(0, "NeoTreeGitConflict",  { fg = c.error, bold = true })
  set(0, "NeoTreeGitUntracked", { fg = c.warn, italic = true })
  set(0, "NeoTreeGitIgnored",   { fg = c.comment, italic = true })
  set(0, "NeoTreeGitStaged",    { fg = c.added })

  set(0, "NeoTreeTabActive",       { fg = c.fg_bright, bg = c.bg_sel, bold = true })
  set(0, "NeoTreeTabInactive",     { fg = c.comment, bg = side })
  set(0, "NeoTreeTabSeparatorActive",   { fg = c.bg_sel, bg = c.bg_sel })
  set(0, "NeoTreeTabSeparatorInactive", { fg = side, bg = side })
end)

-- ============================================================================
-- 开关 · 以项目根为根
--
-- 原来是拿"当前文件所在目录"当根, 在 src/detail/ 里打开一个文件, 树就只剩那一
-- 层, 想跳到隔壁 include/ 得先按一串 <BS> 往上退。改成 config/root.lua 探到的
-- 项目根 (LSP 的 root_dir 优先, 其次往上找 CMakeLists/pyproject/.git 那些),
-- 树的根就跟 LSP、编译命令认的是同一个项目了。
--
-- reveal = true: 打开的同时展开到当前文件并把光标放上去 —— 根提上去了, 但你还
-- 是一眼看到自己在哪。
--
-- 旧行为 (以当前文件目录为根) 挪到 <leader>E, 偶尔想只看一层时还在。
-- ============================================================================
local root = require("config.root")

local function toggle_at_root()
  require("neo-tree.command").execute({
    toggle = true,
    dir = root.get(),
    reveal = true,
    reveal_force_cwd = true,   -- 当前文件在根之外时也照样定位, 不弹确认
  })
end

local function toggle_at_current_dir()
  local dir = vim.fn.expand("%:p:h")
  if dir == "" then dir = vim.uv.cwd() end
  require("neo-tree.command").execute({ toggle = true, dir = dir })
end

-- 快捷键
vim.keymap.set("n", "<C-e>", toggle_at_root, { desc = "[Neo-tree] Toggle (项目根)" })
vim.keymap.set("n", "<leader>e", toggle_at_root, { desc = "[Neo-tree] Toggle (项目根)" })
vim.keymap.set("n", "<leader>E", toggle_at_current_dir, { desc = "[Neo-tree] Toggle (当前文件目录)" })
vim.keymap.set("n", "<leader>fe", "<cmd>Neotree reveal<cr>", { desc = "[Neo-tree] Reveal current file" })
