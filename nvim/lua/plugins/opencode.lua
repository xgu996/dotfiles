-- ============================================================================
-- opencode.nvim · OpenCode AI pair-programming (vim.pack)
-- Injects editor context, ask/select prompts, applies & reloads edits.
-- Configured via vim.g.opencode_opts (no setup() call). Requires `opencode` CLI.
-- ============================================================================
local ok = pcall(require, "opencode")
if not ok then return end

---@type opencode.Opts
vim.g.opencode_opts = {}
vim.o.autoread = true -- so opencode's edits reload in the buffer

local map = vim.keymap.set

-- prompt
map({ "n", "x" }, "<leader>oa", function() require("opencode").ask("@this: ") end, { desc = "Ask OpenCode" })
map({ "n", "x" }, "<leader>os", function() require("opencode").select() end,       { desc = "Select prompt" })

-- append range/line to the OpenCode prompt (operator-pending)
map({ "n", "x" }, "go",  function() return require("opencode").operator("@this ") end,        { desc = "Append range", expr = true })
map("n",          "goo", function() return require("opencode").operator("@this ") .. "_" end, { desc = "Append line",  expr = true })

-- scroll the OpenCode TUI without leaving the editor
map("n", "<S-C-u>", function() require("opencode").command("session.half.page.up") end,   { desc = "Scroll up" })
map("n", "<S-C-d>", function() require("opencode").command("session.half.page.down") end, { desc = "Scroll down" })
