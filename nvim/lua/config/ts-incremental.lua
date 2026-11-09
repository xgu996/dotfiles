-- Treesitter 增量选择 (Incremental Selection)
-- ============================================================================
-- 旧版 nvim-treesitter 的 incremental_selection 模块在新版 (main 分支) 已被移除，
-- 这里用 Neovim 0.12 内置的 vim.treesitter API 重新实现。
--
-- 用法：
--   <Enter>  普通模式：选中光标所在的最小语法节点
--            可视模式：向外扩展到父节点（一层层扩大选区）
--   <BS>     可视模式：收缩回上一次的选区
-- ============================================================================

local M = {}

-- 每个 buffer 记录一个选区节点栈，用于收缩
local selections = {}

-- 判断一个 range 是否严格包含另一个 range
local function range_contains(outer, inner)
  local o_sr, o_sc, o_er, o_ec = outer[1], outer[2], outer[3], outer[4]
  local i_sr, i_sc, i_er, i_ec = inner[1], inner[2], inner[3], inner[4]
  local start_le = o_sr < i_sr or (o_sr == i_sr and o_sc <= i_sc)
  local end_ge = o_er > i_er or (o_er == i_er and o_ec >= i_ec)
  return start_le and end_ge
end

local function range_equal(a, b)
  return a[1] == b[1] and a[2] == b[2] and a[3] == b[3] and a[4] == b[4]
end

-- 用 v 可视模式选中一个 (0-indexed) range
local function select_range(range)
  local sr, sc, er, ec = range[1], range[2], range[3], range[4]
  -- treesitter 的 end 列是 exclusive，可视模式的 end 是 inclusive，需要 -1
  if ec > 0 then
    ec = ec - 1
  else
    -- end 落在行首，退回上一行行尾
    er = er - 1
    ec = vim.fn.col({ er + 1, "$" }) - 1
    if ec < 0 then ec = 0 end
  end

  vim.fn.setpos("'<", { 0, sr + 1, sc + 1, 0 })
  vim.fn.setpos("'>", { 0, er + 1, ec + 1, 0 })
  vim.cmd("normal! gv")
end

-- 获取当前可视选区的 (0-indexed, end-exclusive) range
local function get_visual_range()
  local s = vim.fn.getpos("v")
  local e = vim.fn.getpos(".")
  local sr, sc = s[2] - 1, s[3] - 1
  local er, ec = e[2] - 1, e[3] - 1
  -- 规范化：保证 start 在前
  if sr > er or (sr == er and sc > ec) then
    sr, sc, er, ec = er, ec, sr, sc
  end
  -- 转成 end-exclusive
  return { sr, sc, er, ec + 1 }
end

-- 开始/扩展选择
function M.init_or_expand()
  local buf = vim.api.nvim_get_current_buf()
  local mode = vim.fn.mode()

  local ok, parser = pcall(vim.treesitter.get_parser, buf)
  if not ok or not parser then
    -- 没有 parser，退回普通行为
    return
  end

  local node
  if mode:match("[vV\22]") then
    -- 已在可视模式：以当前选区为基准，找到能真正扩大选区的祖先节点
    local vr = get_visual_range()
    local cur = vim.treesitter.get_node({ bufnr = buf, pos = { vr[1], vr[2] } })
    while cur do
      local r = { cur:range() }
      if range_contains(r, vr) and not range_equal(r, vr) then
        break
      end
      cur = cur:parent()
    end
    node = cur
  else
    -- 普通模式：选中光标处最小节点
    node = vim.treesitter.get_node({ bufnr = buf })
    selections[buf] = {}
  end

  if not node then
    return
  end

  selections[buf] = selections[buf] or {}
  local range = { node:range() }
  table.insert(selections[buf], range)
  select_range(range)
end

-- 收缩选择
function M.shrink()
  local buf = vim.api.nvim_get_current_buf()
  local stack = selections[buf]
  if not stack or #stack <= 1 then
    return
  end
  table.remove(stack) -- 弹出当前
  local range = stack[#stack]
  select_range(range)
end

function M.setup()
  -- 只在有 treesitter parser 的普通文件缓冲区里映射，
  -- 避免覆盖 quickfix / help / 终端等特殊缓冲区里 <CR> 的默认行为。
  vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("TSIncrementalSelection", { clear = true }),
    callback = function(args)
      local buf = args.buf
      if vim.bo[buf].buftype ~= "" then
        return
      end
      if not pcall(vim.treesitter.get_parser, buf) then
        return
      end

      local opts = { buffer = buf, silent = true }
      vim.keymap.set("n", "<CR>", M.init_or_expand,
        vim.tbl_extend("force", opts, { desc = "Treesitter: 开始块选中" }))
      vim.keymap.set("x", "<CR>", M.init_or_expand,
        vim.tbl_extend("force", opts, { desc = "Treesitter: 扩展块选中" }))
      vim.keymap.set("x", "<BS>", M.shrink,
        vim.tbl_extend("force", opts, { desc = "Treesitter: 收缩块选中" }))
    end,
  })
end

return M
