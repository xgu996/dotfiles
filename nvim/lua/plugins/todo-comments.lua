-- ============================================================================
-- todo-comments.nvim · TODO / FIXME / NOTE 关键字染色高亮 + 跳转 + 搜索
-- ============================================================================
local ok, todo = pcall(require, "todo-comments")
if not ok then return end

todo.setup({
  signs = true,       -- 侧边 sign 列显示图标
  -- 关键字用默认: TODO FIX FIXME HACK WARN PERF NOTE TEST
})

local map = vim.keymap.set

-- 跳转 (] 下一个 / [ 上一个)
map("n", "]t", function() todo.jump_next() end, { desc = "Next TODO" })
map("n", "[t", function() todo.jump_prev() end, { desc = "Prev TODO" })

-- 搜索全项目 TODO (优先 fzf-lua, 回退 quickfix)
map("n", "<leader>fT", function()
  if vim.fn.exists(":TodoFzfLua") == 2 then
    vim.cmd("TodoFzfLua")
  else
    vim.cmd("TodoQuickFix")
  end
end, { desc = "Find TODOs" })
