-- gitsigns.nvim Git 集成
local ok, gitsigns = pcall(require, "gitsigns")
if not ok then return end

gitsigns.setup({
  signs = {
    add = { text = "▎" },
    change = { text = "▎" },
    delete = { text = "" },
    topdelete = { text = "" },
    changedelete = { text = "▎" },
    untracked = { text = "▎" },
  },
  signs_staged = {
    add = { text = "▎" },
    change = { text = "▎" },
    delete = { text = "" },
    topdelete = { text = "" },
    changedelete = { text = "▎" },
  },
  on_attach = function(buffer)
    local gs = package.loaded.gitsigns

    local function map(mode, l, r, desc)
      vim.keymap.set(mode, l, r, { buffer = buffer, desc = desc })
    end

    -- Navigation
    map("n", "]h", function()
      if vim.wo.diff then
        vim.cmd.normal({ "]c", bang = true })
      else
        gs.nav_hunk("next")
      end
    end, "Next Hunk")

    map("n", "[h", function()
      if vim.wo.diff then
        vim.cmd.normal({ "[c", bang = true })
      else
        gs.nav_hunk("prev")
      end
    end, "Prev Hunk")

    -- Actions
    map("n", "<leader>ghs", gs.stage_hunk, "Stage Hunk")
    map("n", "<leader>ghr", gs.reset_hunk, "Reset Hunk")
    map("v", "<leader>ghs", function() gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, "Stage Hunk")
    map("v", "<leader>ghr", function() gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, "Reset Hunk")
    map("n", "<leader>ghS", gs.stage_buffer, "Stage Buffer")
    map("n", "<leader>ghu", gs.undo_stage_hunk, "Undo Stage Hunk")
    map("n", "<leader>ghR", gs.reset_buffer, "Reset Buffer")
    map("n", "<leader>ghp", gs.preview_hunk_inline, "Preview Hunk Inline")
    map("n", "<leader>ghb", function() gs.blame_line({ full = true }) end, "Blame Line")
    map("n", "<leader>ghB", function() gs.blame() end, "Blame Buffer")
    map("n", "<leader>ghd", gs.diffthis, "Diff This")
    map("n", "<leader>ghD", function() gs.diffthis("~") end, "Diff This ~")

    -- Toggles
    map("n", "<leader>gtb", gs.toggle_current_line_blame, "Toggle line blame")
    map("n", "<leader>gtd", gs.toggle_deleted, "Toggle deleted")
    map("n", "<leader>gtw", gs.toggle_word_diff, "Toggle word diff")
  end,
})

-- ============================================================================
-- lazygit 浮窗 (全功能 Git UI)
-- ============================================================================

local function lazygit_float()
  if vim.fn.executable("lazygit") == 0 then
    vim.notify("lazygit 未安装：brew install lazygit", vim.log.levels.ERROR)
    return
  end

  local buf = vim.api.nvim_create_buf(false, true)
  local width = math.floor(vim.o.columns * 0.9)
  local height = math.floor(vim.o.lines * 0.9)
  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    row = math.floor((vim.o.lines - height) / 2),
    col = math.floor((vim.o.columns - width) / 2),
    style = "minimal",
    border = "rounded",
    title = " 󰊢 lazygit ",
    title_pos = "center",
  })
  vim.wo[win].winblend = 0

  vim.fn.jobstart({ "lazygit" }, {
    term = true,
    on_exit = function()
      if vim.api.nvim_win_is_valid(win) then
        vim.api.nvim_win_close(win, true)
      end
      -- lazygit 退出后刷新 gitsigns 标记
      pcall(function() require("gitsigns").refresh() end)
    end,
  })
  vim.cmd.startinsert()
end

vim.keymap.set("n", "<leader>gg", lazygit_float, { desc = "Lazygit" })

-- ============================================================================
-- 改动标记配色 · 跟随主题
--
-- gitsigns 默认 link 到 Diff* (DiffAdd/DiffChange/DiffDelete)。那三个组是给
-- diff 视图整行铺底用的, 多数主题给的是"底色", 前景基本没定义 —— 于是 signcolumn
-- 里那根 ▎ 拿到的常常是主题的 diff 底色而不是可读的前景色, 淡到看不见。
-- palette 的 added/changed/removed 才是主题作者给"改动"定的前景色。
-- ============================================================================
require("config.palette").on_change(function(c)
  local set = vim.api.nvim_set_hl

  for group, color in pairs({
    Add = c.added, Change = c.changed, Delete = c.removed,
    Topdelete = c.removed, Changedelete = c.changed, Untracked = c.comment,
  }) do
    set(0, "GitSigns" .. group,   { fg = color })
    set(0, "GitSigns" .. group .. "Nr", { fg = color })
    set(0, "GitSigns" .. group .. "Ln", { bg = c.bg_sel })
    -- 暂存过的 hunk 压暗一档, 和未暂存的区分开
    set(0, "GitSignsStaged" .. group, { fg = c.comment })
  end

  set(0, "GitSignsCurrentLineBlame", { fg = c.comment, italic = true })
  set(0, "GitSignsAddInline",    { bg = c.bg_visual })
  set(0, "GitSignsDeleteInline", { bg = c.bg_visual })
  set(0, "GitSignsChangeInline", { bg = c.bg_visual })
end)
