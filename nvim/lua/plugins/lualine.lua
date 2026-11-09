-- CosmicInk, adapted from lualine.nvim/examples/cosmicink.lua (Yeeloman, MIT).
-- Keep the CosmicInk layout with a purple-led Dracula palette.
local ok, lualine = pcall(require, "lualine")
if not ok then return end

local P = require("config.palette")
local dracula = require("lualine.themes.dracula")
local colors

local function wide(columns)
  return function() return vim.o.columns >= columns end
end

local function mode_key()
  local first = vim.api.nvim_get_mode().mode:sub(1, 1)
  if first == "i" then return "insert", "I" end
  if first == "v" or first == "V" or first == "\22" then return "visual", "V" end
  if first == "s" or first == "S" or first == "\19" then return "visual", "S" end
  if first == "c" then return "command", "C" end
  if first == "R" or first == "r" then return "replace", "R" end
  if first == "t" or first == "!" then return "terminal", "T" end
  return "normal", "N"
end

local function mode_colors()
  return colors.modes[mode_key()]
end

local function text_on(bg)
  -- Use the theme's foreground or background, whichever contrasts best.
  local fg = (P.contrast(colors.fg, bg) or 0) >= (P.contrast(colors.solid, bg) or 0)
      and colors.fg or colors.solid
  local toward = (P.contrast("#ffffff", bg) or 0) > (P.contrast("#000000", bg) or 0)
      and "light" or "dark"
  return P.readable(fg, bg, toward, 4.5)
end

local function block(content, primary, extra)
  return vim.tbl_extend("force", {
    content,
    color = function()
      local bg = mode_colors()[primary and 1 or 2]
      return { fg = text_on(bg), bg = bg, gui = "bold" }
    end,
  }, extra or {})
end

local function edge(side, primary)
  return {
    function() return side == "left" and "" or "" end,
    color = function() return { fg = mode_colors()[primary and 1 or 2], bg = colors.bg } end,
    padding = 0,
  }
end

local function accent()
  return { fg = mode_colors()[1], bg = colors.bg, gui = "bold" }
end

local icon_sets = {
  { "★", "☆", "✧", "✦", "✶", "✷", "✸", "✹" },
  { "✠", "⛧", "ᛟ", "ᚨ", "ᚱ", "ᚷ", "ᚠ", "ᛉ", "☠", "☾", "✟", "☽" },
  { "❤", "♥", "♡", "❦", "❧" },
  { "≈", "∿", "≋", "≀", "⌀", "≣", "⌇" },
  { "☨", "✟", "♰", "♱", "⛨", "" },
}

local function sigil(index)
  local icons = icon_sets[index]
  return {
    function() return icons[math.random(#icons)] end,
    color = function()
      return { fg = colors.rainbow[math.random(#colors.rainbow)], bg = colors.bg }
    end,
    padding = { left = 0, right = 1 },
    cond = wide(index <= 3 and 130 or 170),
  }
end

local function braid()
  return {
    function() return "" end,
    color = function() return { fg = mode_colors()[2], bg = colors.bg } end,
    padding = { left = 1, right = 1 },
    cond = wide(130),
  }
end

local function lsp_clients()
  local names = {}
  for _, client in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do
    names[#names + 1] = client.name
  end
  table.sort(names)
  return table.concat(names, ", ")
end

local function branch_name(branch)
  local parts = vim.split(branch, "/", { plain = true })
  if #parts > 1 then
    for i = 1, #parts - 1 do parts[i] = vim.fn.strcharpart(parts[i], 0, 1) end
    branch = table.concat(parts, "", 1, #parts - 1) .. "›" .. parts[#parts]
  end
  return vim.fn.strchars(branch) > 20 and vim.fn.strcharpart(branch, 0, 19) .. "…" or branch
end

local function setup()
  -- The statusline keeps Dracula colors when the editor theme changes.
  -- Read the bundled theme so its mode colors stay consistent with lualine.
  local purple = dracula.normal.a.bg
  local c = {
    is_dark = true,
    bg_solid = dracula.normal.a.fg,
    bg_panel = P.transparent and "NONE" or dracula.normal.a.fg,
    fg = dracula.normal.c.fg,
    sl_nc_fg = dracula.inactive.c.fg,
    sl_nc_bg = P.transparent and "NONE" or dracula.inactive.c.bg,
    purple = purple,
    green = dracula.insert.a.bg,
    yellow = dracula.visual.a.bg,
    red = dracula.replace.a.bg,
    orange = dracula.command.a.bg,
    cyan = "#8be9fd",
    pink = "#ff79c6",
  }
  c.added, c.changed, c.removed = c.green, c.yellow, c.red
  c.error, c.warn, c.info, c.hint = c.red, c.yellow, c.cyan, purple
  c.rainbow = { purple, purple, c.pink, c.cyan }
  local direction = c.is_dark and "light" or "dark"
  local function ink(color) return P.readable(color, c.bg_solid, direction, 4.5) end
  colors = {
    bg = c.bg_panel, solid = c.bg_solid, fg = c.fg,
    rainbow = {},
    modes = {
      normal = { ink(purple), ink(purple) },
      insert = { ink(c.green), ink(purple) },
      visual = { ink(c.yellow), ink(purple) },
      command = { ink(c.orange), ink(purple) },
      replace = { ink(c.red), ink(purple) },
      terminal = { ink(c.green), ink(purple) },
    },
  }
  for _, color in ipairs(c.rainbow) do colors.rainbow[#colors.rainbow + 1] = ink(color) end

  local left = {
    block(function() local _, label = mode_key(); return label end, true),
    edge("left", true),
    {
      function() return vim.fn.fnamemodify(vim.fn.getcwd(), ":t") end,
      icon = "", color = accent, cond = wide(100),
    },
    edge("right", false),
    block("filename", false, {
      path = 0, symbols = { modified = " ●", readonly = " ", unnamed = "[No Name]" },
    }),
    edge("left", false),
    braid(),
    {
      "diff", cond = wide(100),
      diff_color = { added = { fg = ink(c.added) }, modified = { fg = ink(c.changed) }, removed = { fg = ink(c.removed) } },
    },
  }
  for i = 1, #icon_sets do left[#left + 1] = sigil(i) end
  left[#left + 1] = { "searchcount", color = { fg = ink(c.green), gui = "bold" } }

  local right = {
    {
      function() return "REC @" .. vim.fn.reg_recording() end,
      cond = function() return vim.fn.reg_recording() ~= "" end,
      color = { fg = ink(c.red), gui = "bold" },
    },
    { "selectioncount", color = { fg = ink(c.green), gui = "bold" } },
  }
  for i = #icon_sets, 1, -1 do right[#right + 1] = sigil(i) end
  vim.list_extend(right, {
    {
      "diagnostics", sources = { "nvim_diagnostic" },
      diagnostics_color = { error = { fg = ink(c.error) }, warn = { fg = ink(c.warn) }, info = { fg = ink(c.info) }, hint = { fg = ink(c.hint) } },
      symbols = { error = " ", warn = " ", info = " ", hint = "󰌵 " },
    },
    { lsp_clients, icon = "", color = { fg = ink(c.yellow), gui = "bold" }, cond = wide(120) },
    braid(),
    edge("right", false),
    block("location", false),
    edge("left", false),
    { "branch", icon = "", fmt = branch_name, color = accent, cond = wide(90) },
    edge("right", false),
    block("progress", false),
  })

  lualine.setup({
    options = {
      globalstatus = true,
      component_separators = "", section_separators = "",
      theme = {
        normal = { c = { fg = c.fg, bg = colors.bg } },
        inactive = { c = { fg = c.sl_nc_fg, bg = c.sl_nc_bg } },
      },
      disabled_filetypes = { statusline = { "alpha" } },
    },
    sections = { lualine_a = {}, lualine_b = {}, lualine_c = left, lualine_x = right, lualine_y = {}, lualine_z = {} },
    inactive_sections = { lualine_c = { "filename" }, lualine_x = { "location" } },
    extensions = { "neo-tree" },
  })
end

P.on_change(setup)
