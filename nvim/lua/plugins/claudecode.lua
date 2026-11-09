-- ============================================================================
-- claudecode.nvim · Claude Code IDE integration (vim.pack)
-- The first Neovim IDE integration for Anthropic's Claude Code — native diffs,
-- selection-aware prompts, file context. Requires the `claude` CLI.
-- Optional: folke/snacks.nvim for a nicer terminal (falls back to native split).
-- ============================================================================
local ok, claudecode = pcall(require, "claudecode")
if not ok then return end

claudecode.setup({})

local map = vim.keymap.set

-- session
map("n", "<leader>ac", "<cmd>ClaudeCode<cr>",            { desc = "Toggle Claude" })
map("n", "<leader>af", "<cmd>ClaudeCodeFocus<cr>",       { desc = "Focus Claude" })
map("n", "<leader>ar", "<cmd>ClaudeCode --resume<cr>",   { desc = "Resume session" })
map("n", "<leader>aC", "<cmd>ClaudeCode --continue<cr>", { desc = "Continue session" })
map("n", "<leader>am", "<cmd>ClaudeCodeSelectModel<cr>", { desc = "Select model" })

-- context
map("n", "<leader>ab", "<cmd>ClaudeCodeAdd %<cr>",       { desc = "Add current buffer" })
map("x", "<leader>as", "<cmd>ClaudeCodeSend<cr>",        { desc = "Send selection" })

-- diff review
map("n", "<leader>aa", "<cmd>ClaudeCodeDiffAccept<cr>",  { desc = "Accept diff" })
map("n", "<leader>ad", "<cmd>ClaudeCodeDiffDeny<cr>",    { desc = "Deny diff" })

-- inside neo-tree, <leader>as adds the file under the cursor to Claude's context
vim.api.nvim_create_autocmd("FileType", {
  pattern = "neo-tree",
  callback = function(ev)
    vim.keymap.set("n", "<leader>as", "<cmd>ClaudeCodeTreeAdd<cr>",
      { buffer = ev.buf, desc = "Add file to Claude" })
  end,
})
