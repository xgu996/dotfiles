-- C/C++ 尖括号匹配 —— 用 treesitter 判定, 不用正则
--
-- 为什么不直接 `set matchpairs+=<:>`:
--   那是纯字符匹配, `a < b`、`cout << x`、`a >> 1` 全会被当成括号, 误报比不报还烦。
--
-- treesitter 的 cpp 语法树里, 两种 `<` 是分开的节点:
--   template_parameter_list  < >   ←  template <typename T>
--   template_argument_list   < >   ←  std::vector<std::pair<int, T>>
--   binary_expression        <     ←  a < b            (要排除的就是它)
-- 而且嵌套模板结尾的 `>>` 会被拆成两个独立的 `>` 节点, 正则永远做不对的这一档
-- 它天然是对的。
--
-- 本模块提供三层, 都在 after/ftplugin/{c,cpp}.lua 里 buffer 局部启用:
--   1. `%` 跳转      —— 尖括号上跳配对, 其它情况原样交回内置 `%`
--   2. 配对高亮      —— 内置 matchparen 只认 matchpairs, 这里自己画
--   3. `<` 自动配对  —— 启发式(见下), 可用 g:cpp_auto_angle 关掉

local M = {}

local TEMPLATE_LISTS = {
  template_parameter_list = true, -- template <typename T>
  template_argument_list = true,  -- vector<int>
}

-- ============================================================================
-- 1. 核心: 光标位置的尖括号 -> 配对位置
-- ============================================================================

--- 求 (row, col) 处尖括号的配对位置。
--- row/col 都是 0-based。不是模板尖括号(或不在尖括号上)时返回 nil。
---@return integer[]|nil pos 配对括号的 {row, col}
---@return integer[]|nil cur 当前括号自身的 {row, col}
function M.pair(bufnr, row, col)
  local line = vim.api.nvim_buf_get_lines(bufnr, row, row + 1, false)[1]
  if not line then return nil end
  local ch = line:sub(col + 1, col + 1)
  if ch ~= "<" and ch ~= ">" then return nil end

  local ok, parser = pcall(vim.treesitter.get_parser, bufnr)
  if not ok or not parser then return nil end
  local ok_tree, trees = pcall(parser.parse, parser)
  if not ok_tree or type(trees) ~= "table" or not trees[1] then return nil end

  -- descendant_for_range 连匿名节点一起给, 所以这里直接拿到 `<` / `>` 这个 token
  -- 本身, 看它父节点是不是模板列表就够了, 不用爬祖先。
  -- 顺带: `a >> 1` / `cout << x` 里是单个 `>>` / `<<` token, 挂在 binary_expression
  -- 下, 这一步天然排除。
  local node = trees[1]:root():descendant_for_range(row, col, row, col + 1)
  if not node then return nil end
  local t = node:type()
  if t ~= "<" and t ~= ">" then return nil end

  local list = node:parent()
  if not list or not TEMPLATE_LISTS[list:type()] then return nil end

  -- 在同一个列表节点里找另一半 (嵌套模板各是各的节点, 不会串)
  local want = (t == "<") and ">" or "<"
  for child in list:iter_children() do
    if child:type() == want then
      local crow, ccol = child:start()
      return { crow, ccol }, { row, col }
    end
  end
  return nil
end

--- 光标处(或插入模式下光标左边一格)的尖括号配对。
---@param insert boolean 是否也看光标左边一格 (插入模式的 matchparen 语义)
function M.pair_at_cursor(insert)
  local win = vim.api.nvim_get_current_win()
  local buf = vim.api.nvim_win_get_buf(win)
  local cur = vim.api.nvim_win_get_cursor(win)
  local row, col = cur[1] - 1, cur[2]

  local target, self = M.pair(buf, row, col)
  if target then return target, self end
  if insert and col > 0 then return M.pair(buf, row, col - 1) end
  return nil
end

-- ============================================================================
-- 2. `%` 跳转
-- ============================================================================

--- Normal / Visual 模式的 `%`: 是模板尖括号就跳, 否则把 `%` 原样喂回去。
function M.jump()
  local target = M.pair_at_cursor(false)
  if target then
    vim.api.nvim_win_set_cursor(0, { target[1] + 1, target[2] })
  else
    -- 'n' = 不再触发映射, 免得递归
    vim.api.nvim_feedkeys("%", "n", false)
  end
end

--- Operator-pending 模式的 `%`。返回要执行的按键。
--- 前面那个 `v` 是把「移动到某位置」变成 inclusive, 这样 `d%` 会把配对的 `>`
--- 本身也删掉 —— 和内置 `%` 对 `()` 的行为一致。
function M.jump_opfunc()
  local target = M.pair_at_cursor(false)
  if not target then return "%" end
  return string.format("v<Cmd>call cursor(%d, %d)<CR>", target[1] + 1, target[2] + 1)
end

-- ============================================================================
-- 3. 配对高亮
-- ============================================================================

local ns = vim.api.nvim_create_namespace("cpp_angle_matchparen")

local function highlight(bufnr)
  vim.api.nvim_buf_clear_namespace(bufnr, ns, 0, -1)
  -- 下面读的是「当前窗口」的光标, 所以只给当前 buffer 画 (清空则不限)
  if bufnr ~= vim.api.nvim_get_current_buf() then return end

  local target, self = M.pair_at_cursor(vim.fn.mode():find("^i") ~= nil)
  if not target then return end

  for _, pos in ipairs({ target, self }) do
    pcall(vim.api.nvim_buf_set_extmark, bufnr, ns, pos[1], pos[2], {
      end_col = pos[2] + 1,
      hl_group = "MatchParen",
      priority = 200, -- 盖过普通高亮, 和内置 matchparen 一个量级
    })
  end
end

-- ============================================================================
-- 4. `<` 自动配对 (启发式)
-- ============================================================================
--
-- 判定规则(前一个字符):
--   `vector<` / `template<` / `unique_ptr<`  → 标识符字符结尾, 补 `>`
--   `a < b` / `cout << x`                    → 空格或 `<` 结尾, 不补
--   `#include ` + `<`                        → 特判, 补
-- 代价: `i<n` 这种没空格的比较会被误补成 `i<n>`。clang-format 会给二元运算符
-- 加空格, 所以格式化过的代码里基本碰不到; 真碰到 <BS> 一下就成对删掉。
-- 不想要就在 init.lua 里 `vim.g.cpp_auto_angle = false`。

local function setup_autopair(buf)
  local ok, MiniPairs = pcall(require, "mini.pairs")
  if not ok then return false end

  -- map_buf 除了建映射, 还会把这对括号注册进 <BS>/<CR> 的表里 —— 下面虽然把 `<`
  -- 的映射覆盖掉了, 注册仍然有效, 所以 <BS> 依然能一次删掉 `<>`。
  MiniPairs.map_buf(buf, "i", "<", { action = "open", pair = "<>", neigh_pattern = "[%w_]." })
  MiniPairs.map_buf(buf, "i", ">", { action = "close", pair = "<>", neigh_pattern = ".." })

  -- 覆盖 `<`: 通用规则之外再放行 `#include `。
  -- replace_keycodes = false 是必须的: MiniPairs.open 返回的串里已经是原始 termcode
  -- (`<Left>` 即 \128kl), 而 vim.keymap.set 的 expr 默认还要再转义一遍, 屏幕上就会
  -- 吐出 `<80>kl` 这种乱码。mini 自己的映射走 vimscript 的 v:lua.MiniPairs.open(),
  -- 本来就不过这一层。
  vim.keymap.set("i", "<", function()
    local col = vim.fn.col(".") - 1
    local before = vim.api.nvim_get_current_line():sub(1, col)
    if before:match("^%s*#%s*include%s*$") then return MiniPairs.open("<>", "..") end
    return MiniPairs.open("<>", "[%w_].")
  end, { buffer = buf, expr = true, replace_keycodes = false, desc = "mini.pairs: <> (模板/include 才配对)" })
  return true
end

-- ============================================================================
-- 入口
-- ============================================================================

--- 在当前 buffer 上启用三层。由 after/ftplugin/{c,cpp}.lua 调用。
function M.setup_buffer(buf)
  -- 注意不能写 `buf or current`: 调用方惯例传 0 表示「当前 buffer」, 而 Lua 里
  -- 0 是真值。不换成真实 buffer 号的话, 每个 C++ buffer 的 augroup 都叫
  -- ...Match0, 而它是 clear = true —— 打开第二个 C++ 文件就会把第一个的高亮
  -- autocmd 清掉。
  if buf == nil or buf == 0 then buf = vim.api.nvim_get_current_buf() end

  vim.keymap.set({ "n", "x" }, "%", M.jump, { buffer = buf, desc = "跳到配对括号 (认模板 <>)" })
  vim.keymap.set("o", "%", M.jump_opfunc, { buffer = buf, expr = true, desc = "跳到配对括号 (认模板 <>)" })

  local group = vim.api.nvim_create_augroup("CppAngleMatch" .. buf, { clear = true })
  -- BufEnter / WinEnter 是必须的: 离开 buffer 时下面那条会清掉高亮, 而切回来时
  -- 光标位置没变 → CursorMoved 不触发 → 会一直不亮, 直到你手动挪一下光标。
  -- (开 toggleterm / neo-tree / fzf / claudecode 再回来走的都是这条路径。)
  -- TextChanged 则是让编辑之后立刻重算, 不用等光标移动。
  vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI", "InsertLeave", "TextChanged", "TextChangedI" }, {
    group = group,
    buffer = buf,
    callback = function(ev) highlight(ev.buf) end,
  })
  -- 这两个要 schedule: BufEnter/WinEnter 触发时光标还没恢复到该 buffer 上次的位置,
  -- 当场算等于在 (1,0) 上算, 什么都匹配不到。
  vim.api.nvim_create_autocmd({ "BufEnter", "WinEnter" }, {
    group = group,
    buffer = buf,
    callback = function(ev) vim.schedule(function() highlight(ev.buf) end) end,
  })
  vim.api.nvim_create_autocmd("BufLeave", {
    group = group,
    buffer = buf,
    callback = function(ev) vim.api.nvim_buf_clear_namespace(ev.buf, ns, 0, -1) end,
  })

  -- 启动时直接打开 .cpp 的话, ftplugin 比 vim.pack 的插件加载早(后者在 VimEnter
  -- 里 schedule), mini.pairs 还没 require 到。这时挂到第一次 InsertEnter 上补设 ——
  -- 那时插件必然已就位, 且映射在真正开始打字之前就生效。
  if vim.g.cpp_auto_angle ~= false and not setup_autopair(buf) then
    vim.api.nvim_create_autocmd("InsertEnter", {
      group = group,
      buffer = buf,
      once = true,
      callback = function(ev) setup_autopair(ev.buf) end,
    })
  end
end

return M
