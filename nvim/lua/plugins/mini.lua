-- mini.nvim 插件配置

-- mini.surround
local ok_surround, surround = pcall(require, "mini.surround")
if ok_surround then
  surround.setup({
    mappings = {
      add = "gsa",          -- Add surrounding in Normal and Visual modes
      delete = "gsd",       -- Delete surrounding
      find = "gsf",         -- Find surrounding (to the right)
      find_left = "gsF",    -- Find surrounding (to the left)
      highlight = "gsh",    -- Highlight surrounding
      replace = "gsr",      -- Replace surrounding
      update_n_lines = "gsn", -- Update `n_lines`
    },
  })
end

-- mini.align
local ok_align, align = pcall(require, "mini.align")
if ok_align then
  align.setup()
end

-- mini.pairs (自动括号)
local ok_pairs, pairs = pcall(require, "mini.pairs")
if ok_pairs then
  pairs.setup({
    modes = { insert = true, command = false, terminal = false },
    mappings = {
      ["("] = { action = "open", pair = "()", neigh_pattern = "[^\\]." },
      ["["] = { action = "open", pair = "[]", neigh_pattern = "[^\\]." },
      ["{"] = { action = "open", pair = "{}", neigh_pattern = "[^\\]." },
      [")"] = { action = "close", pair = "()", neigh_pattern = "[^\\]." },
      ["]"] = { action = "close", pair = "[]", neigh_pattern = "[^\\]." },
      ["}"] = { action = "close", pair = "{}", neigh_pattern = "[^\\]." },
      ['"'] = { action = "closeopen", pair = '""', neigh_pattern = "[^\\].", register = { cr = false } },
      ["'"] = { action = "closeopen", pair = "''", neigh_pattern = "[^%a\\].", register = { cr = false } },
      ["`"] = { action = "closeopen", pair = "``", neigh_pattern = "[^\\].", register = { cr = false } },
    },
  })
end
