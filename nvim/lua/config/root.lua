-- ============================================================================
-- 项目根探测 · 一处定义, 大家共用
--
-- 起因: 文件树和搜索原来各自为政 —— neo-tree 以"当前文件所在目录"为根 (在
-- src/detail/ 里打开就只看得见那一层), fzf 的 files/grep 用的是 Neovim 的 cwd
-- (从哪儿启动的就是哪儿, 跟你正在编辑的文件常常不是一个项目)。
--
-- 探测顺序, 从最准到最糙:
--   1. LSP 的 root_dir —— 最可信。clangd 会顺着 compile_commands.json 找,
--      pyright 顺着 pyproject.toml, 都是 config/lsp.lua 里那几组 root_markers
--      的结果, 语言本身的项目定义
--   2. 从当前文件往上找标记文件 (下面 markers 那张表)
--   3. 都没有就用 cwd
--
-- 注: .git 放在 markers 的最后。monorepo 里子项目自己有 CMakeLists.txt /
-- pyproject.toml, 而 .git 在最外层 —— 先匹配到的是更靠近文件的那个, 所以顺序
-- 决定了你拿到的是子项目还是整个仓库。想要整个仓库就把 .git 提到最前面。
-- ============================================================================

local M = {}

M.markers = {
  ".project-root",       -- 手动钉一个根: 在想当根的目录 touch 这个文件
  "CMakeLists.txt",
  "compile_commands.json",
  "Makefile",
  "Cargo.toml",
  "pyproject.toml",
  "setup.py",
  "package.json",
  "go.mod",
  ".git",
}

--- buffer 对应的真实文件路径; 无名 buffer / oil:// 之类的伪 buffer 返回 nil
local function buf_path(buf)
  local name = vim.api.nvim_buf_get_name(buf)
  if name == "" or name:match("^%a[%w+.-]*://") then return nil end
  return vim.fs.normalize(name)
end

--- 当前 (或指定) buffer 所属的项目根, 一定返回一个存在的目录
---@param buf integer|nil 默认当前 buffer
---@return string
function M.get(buf)
  buf = (buf == nil or buf == 0) and vim.api.nvim_get_current_buf() or buf

  for _, client in ipairs(vim.lsp.get_clients({ bufnr = buf })) do
    local dir = client.config and client.config.root_dir
    if type(dir) == "string" and dir ~= "" then
      return vim.fs.normalize(dir)
    end
  end

  local path = buf_path(buf)
  if path then
    local found = vim.fs.root(path, M.markers)
    if found then return vim.fs.normalize(found) end
    -- 文件在项目外 (打开的是 /tmp 下的散文件): 就用它自己所在的目录
    return vim.fs.dirname(path)
  end

  local found = vim.fs.root(vim.uv.cwd(), M.markers)
  return found and vim.fs.normalize(found) or vim.uv.cwd()
end

--- 项目根的短名, 给提示语用 (~/Codes/complex_fluid -> complex_fluid)
function M.name(buf)
  return vim.fs.basename(M.get(buf))
end

-- 看一眼当前认到的是哪个根, 以及是谁给的
vim.api.nvim_create_user_command("ProjectRoot", function()
  local buf = vim.api.nvim_get_current_buf()
  local via = "markers"
  for _, client in ipairs(vim.lsp.get_clients({ bufnr = buf })) do
    if client.config and client.config.root_dir then
      via = "LSP · " .. client.name
      break
    end
  end
  vim.notify(("%s\n(%s)"):format(M.get(buf), via), vim.log.levels.INFO, { title = "Project root" })
end, { desc = "显示当前 buffer 认到的项目根" })

return M
