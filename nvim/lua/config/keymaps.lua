-- 快捷键配置 (保持 LazyVim 习惯)
local map = vim.keymap.set

-- ============================================================================
-- 基础移动 (你原来的习惯)
-- ============================================================================

-- 更好的上下移动 (处理 wrap)
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })
map({ "n", "x" }, "<Down>", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })
map({ "n", "x" }, "<Up>", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })

-- 快速移动 (5步)
map({ "n", "v" }, "H", "5h", { desc = "Move left 5" })
map({ "n", "v" }, "J", "5j", { desc = "Move down 5" })
map({ "n", "v" }, "K", "5k", { desc = "Move up 5" })
map({ "n", "v" }, "L", "5l", { desc = "Move right 5" })
map({ "n", "v" }, "W", "5w", { desc = "Move 5 words forward" })
map({ "n", "v" }, "B", "5b", { desc = "Move 5 words backward" })

-- 移动行
map("n", "<LocalLeader>j", "<cmd>m .+1<cr>==", { desc = "Move line down" })
map("n", "<LocalLeader>k", "<cmd>m .-2<cr>==", { desc = "Move line up" })
map("v", "<LocalLeader>j", ":m '>+1<cr>gv=gv", { desc = "Move selection down" })
map("v", "<LocalLeader>k", ":m '<-2<cr>gv=gv", { desc = "Move selection up" })

-- ============================================================================
-- 窗口操作
-- ============================================================================

-- 窗口移动
map("n", "<S-Up>", "<C-w>k", { desc = "Go to upper window" })
map("n", "<S-Down>", "<C-w>j", { desc = "Go to lower window" })
map("n", "<S-Left>", "<C-w>h", { desc = "Go to left window" })
map("n", "<S-Right>", "<C-w>l", { desc = "Go to right window" })

-- 也支持 <C-hjkl> (LazyVim 风格)
map("n", "<C-h>", "<C-w>h", { desc = "Go to left window" })
map("n", "<C-j>", "<C-w>j", { desc = "Go to lower window" })
map("n", "<C-k>", "<C-w>k", { desc = "Go to upper window" })
map("n", "<C-l>", "<C-w>l", { desc = "Go to right window" })

-- 调整窗口大小
map("n", "<C-Up>", "<cmd>resize +2<cr>", { desc = "Increase window height" })
map("n", "<C-Down>", "<cmd>resize -2<cr>", { desc = "Decrease window height" })
map("n", "<C-Left>", "<cmd>vertical resize -2<cr>", { desc = "Decrease window width" })
map("n", "<C-Right>", "<cmd>vertical resize +2<cr>", { desc = "Increase window width" })

-- 分屏 (你原来的习惯)
map("n", "sr", ":set splitright<cr>:vsplit<cr>", { desc = "Split right" })
map("n", "sl", ":set nosplitright<cr>:vsplit<cr>", { desc = "Split left" })
map("n", "su", ":set nosplitbelow<cr>:split<cr>", { desc = "Split up" })
map("n", "sb", ":set splitbelow<cr>:split<cr>", { desc = "Split below" })

-- ============================================================================
-- Buffer 操作 (LazyVim 风格)
-- ============================================================================

map("n", "<leader>bb", "<cmd>e #<cr>", { desc = "Switch to other buffer" })
map("n", "<leader>bd", "<cmd>bdelete<cr>", { desc = "Delete buffer" })
map("n", "<leader>bo", "<cmd>BufferLineCloseOthers<cr>", { desc = "Close other buffers" })
map("n", "<leader>bh", "<cmd>BufferLineCloseLeft<cr>", { desc = "Close buffers to the left" })
map("n", "<leader>bl", "<cmd>BufferLineCloseRight<cr>", { desc = "Close buffers to the right" })
map("n", "<leader>bp", "<cmd>BufferLineTogglePin<cr>", { desc = "Toggle pin buffer" })
map("n", "<leader>bP", "<cmd>BufferLineGroupClose ungrouped<cr>", { desc = "Close unpinned buffers" })

-- 移动 buffer 标签位置
map("n", "<leader>b<", "<cmd>BufferLineMovePrev<cr>", { desc = "Move buffer left" })
map("n", "<leader>b>", "<cmd>BufferLineMoveNext<cr>", { desc = "Move buffer right" })

-- 快速跳转 / 切换 (注: <S-h>/<S-l> 已用于左右移动五格, 不占用)
map("n", "[b", "<cmd>BufferLineCyclePrev<cr>", { desc = "Prev buffer" })
map("n", "]b", "<cmd>BufferLineCycleNext<cr>", { desc = "Next buffer" })

-- ============================================================================
-- 编辑增强
-- ============================================================================

-- 更好的缩进
map("v", "<", "<gv", { desc = "Indent left and reselect" })
map("v", ">", ">gv", { desc = "Indent right and reselect" })

-- 数字增减 (内置 <C-a>/<C-x>, 但常被 tmux 抢走, 这里改用 +/-)
map({ "n", "x" }, "+", "<C-a>", { desc = "增加数字" })
map({ "n", "x" }, "-", "<C-x>", { desc = "减少数字" })
-- 可视模式选中多行数字后, 生成递增/递减序列 (1,2,3...)
map("x", "g+", "g<C-a>", { desc = "递增序列" })
map("x", "g-", "g<C-x>", { desc = "递减序列" })

-- 搜索高亮切换
map("n", "<Leader>h", ":set hlsearch!<CR>", { noremap = true, silent = true, desc = "Toggle search highlight" })

-- 保存文件 (LazyVim 风格)
map({ "i", "x", "n", "s" }, "<C-s>", "<cmd>w<cr><esc>", { desc = "Save file" })

-- 退出
map("n", "<leader>qq", "<cmd>qa<cr>", { desc = "Quit all" })

-- 取消搜索高亮
map({ "i", "n" }, "<esc>", "<cmd>noh<cr><esc>", { desc = "Escape and clear hlsearch" })

-- ============================================================================
-- LSP 快捷键 (LazyVim 风格 + Nvim 0.12 默认)
-- ============================================================================

-- 注：Nvim 0.12 默认: gra=code action, grn=rename, grr=references, grt=type def
-- 以下保持你原来的习惯

map("n", "gd", vim.lsp.buf.definition, { desc = "Goto Definition" })
map("n", "gr", vim.lsp.buf.references, { desc = "References" })
map("n", "gI", vim.lsp.buf.implementation, { desc = "Goto Implementation" })
map("n", "gy", vim.lsp.buf.type_definition, { desc = "Goto Type Definition" })
map("n", "gD", vim.lsp.buf.declaration, { desc = "Goto Declaration" })
map("n", "gK", vim.lsp.buf.signature_help, { desc = "Signature Help" })
map("i", "<C-k>", vim.lsp.buf.signature_help, { desc = "Signature Help" })

-- Hover：光标停在函数上，弹窗看它的签名、参数、文档 (K 已被改为移动，故用 gh)
map("n", "gh", function() vim.lsp.buf.hover({ border = "rounded" }) end, { desc = "Hover 签名/文档" })

-- Code actions (保持 LazyVim 习惯)
map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, { desc = "Code Action" })
map("n", "<leader>cr", vim.lsp.buf.rename, { desc = "Rename" })
map("n", "<leader>cl", "<cmd>LspInfo<cr>", { desc = "Lsp Info" })

-- 注：<leader>u* 装饰开关 (inlay hints / wrap / spell ...) 由 snacks.nvim 统一管理
--     见 lua/plugins/snacks.lua

-- Diagnostic
map("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Line Diagnostics" })
map("n", "]d", vim.diagnostic.goto_next, { desc = "Next Diagnostic" })
map("n", "[d", vim.diagnostic.goto_prev, { desc = "Prev Diagnostic" })
map("n", "]e", function() vim.diagnostic.goto_next({ severity = vim.diagnostic.severity.ERROR }) end,
  { desc = "Next Error" })
map("n", "[e", function() vim.diagnostic.goto_prev({ severity = vim.diagnostic.severity.ERROR }) end,
  { desc = "Prev Error" })
map("n", "]w", function() vim.diagnostic.goto_next({ severity = vim.diagnostic.severity.WARN }) end,
  { desc = "Next Warning" })
map("n", "[w", function() vim.diagnostic.goto_prev({ severity = vim.diagnostic.severity.WARN }) end,
  { desc = "Prev Warning" })

-- ============================================================================
-- 终端 (LazyVim 风格)
-- ============================================================================

map("n", "<leader>ft", "<cmd>terminal<cr>", { desc = "Terminal (cwd)" })
map("t", "<esc><esc>", "<c-\\><c-n>", { desc = "Enter Normal Mode" })
map("t", "<C-h>", "<cmd>wincmd h<cr>", { desc = "Go to left window" })
map("t", "<C-j>", "<cmd>wincmd j<cr>", { desc = "Go to lower window" })
map("t", "<C-k>", "<cmd>wincmd k<cr>", { desc = "Go to upper window" })
map("t", "<C-l>", "<cmd>wincmd l<cr>", { desc = "Go to right window" })

-- ============================================================================
-- Python 辅助 (你原来的)
-- ============================================================================

-- 设置 PYTHONPATH
function SetPythonPath()
  local targets = {
    dirs = { "src" },
    files = { "pyproject.toml" },
  }

  for _, dir in ipairs(targets.dirs) do
    local dir_path = vim.fn.finddir(dir, ".;")
    if dir_path ~= "" then
      local project_root = vim.fn.fnamemodify(dir_path, ":h")
      vim.env.PYTHONPATH = vim.fn.expand(project_root)
      print("PYTHONPATH set to " .. vim.env.PYTHONPATH)
      return
    end
  end

  for _, file in ipairs(targets.files) do
    local file_path = vim.fn.findfile(file, ".;")
    if file_path ~= "" then
      local project_root = vim.fn.fnamemodify(file_path, ":h")
      vim.env.PYTHONPATH = vim.fn.expand(project_root)
      print("PYTHONPATH set to " .. vim.env.PYTHONPATH)
      return
    end
  end

  print("No suitable project root found (e.g., src or pyproject.toml)")
end

map("n", "<leader>p", ":lua SetPythonPath()<CR>", { noremap = true, silent = true, desc = "Set PYTHONPATH" })

-- ============================================================================
-- 文件浏览 (neo-tree 配置在 plugins/neotree.lua)
-- ============================================================================
-- <C-e>      -> Neo-tree 开关文件树
-- <leader>e  -> Neo-tree 开关文件树
-- <leader>fe -> Neo-tree 定位当前文件
