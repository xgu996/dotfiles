-- dropbar.nvim · winbar 面包屑导航 (LSP / treesitter 符号路径)
-- 依赖 Nvim 0.10+，本配置基于 0.12 原生 LSP
local ok, dropbar = pcall(require, "dropbar")
if not ok then return end

-- 复制菜单中光标所在符号对应的源码（普通 y 对菜单浮窗无效，故自定义）
-- 优先用符号的 range 从源 buffer 取实际文本（如 LaTeX 整段公式），
-- 取不到再退回复制符号名。
local function yank_symbol()
  local menu = require("dropbar.api").get_current_dropbar_menu()
  if not menu then return end
  local row = vim.api.nvim_win_get_cursor(menu.win)[1]
  local entry = menu.entries[row]
  local comp = entry and entry.components and entry.components[#entry.components]
  if not comp then return end

  local text
  local r = comp.range
  if r and comp.buf and vim.api.nvim_buf_is_valid(comp.buf) then
    local ok, lines = pcall(
      vim.api.nvim_buf_get_text,
      comp.buf,
      r.start.line, r.start.character,
      r["end"].line, r["end"].character,
      {}
    )
    if ok and lines and #lines > 0 then
      text = table.concat(lines, "\n")
    end
  end
  text = text or comp.name -- 退回符号名

  if text and text ~= "" then
    vim.fn.setreg("+", text)
    vim.fn.setreg('"', text)
    local preview = text:gsub("%s+", " ")
    if #preview > 50 then preview = preview:sub(1, 50) .. "…" end
    vim.notify("已复制: " .. preview)
  end
end

dropbar.setup({
  menu = {
    -- 保留默认键位，仅新增复制键
    keymaps = {
      ["y"] = yank_symbol,
    },
  },
  bar = {
    -- 特殊文件类型不显示面包屑
    enable = function(buf, win, _)
      if not vim.api.nvim_buf_is_valid(buf) or not vim.api.nvim_win_is_valid(win) then
        return false
      end
      local ft = vim.bo[buf].filetype
      local exclude = { "neo-tree", "alpha", "help", "qf", "TelescopePrompt", "fzf" }
      if vim.tbl_contains(exclude, ft) then return false end
      return vim.bo[buf].buftype == ""
        and vim.api.nvim_buf_get_name(buf) ~= ""
        and not vim.wo[win].diff
    end,
  },
})

-- ============================================================================
-- 面包屑配色 · 跟随主题
--
-- dropbar 的 DropBarIconKind* 有几十个 (每种 LSP 符号类型一个), 它自己默认 link
-- 到 @lsp / CmpItemKind 那套 —— 主题给不给这些组全看运气, colors/ 下那三套自定义
-- 主题就都没给。这里不逐个枚举, 按语义分几类批量上色: 容器类 / 可调用类 / 值类 /
-- 类型类, 每类一个主题色。
-- ============================================================================
require("config.palette").on_change(function(c)
  local set = vim.api.nvim_set_hl

  -- 符号类型 → 语义色。分组依据是"读代码时它扮演什么角色", 不是 LSP 的编号顺序
  local kinds = {
    [c.accent2] = { "Module", "Namespace", "Package", "File", "Folder", "Class",
                    "Struct", "Interface", "Object" },
    [c.accent]  = { "Function", "Method", "Constructor", "Event", "Operator" },
    [c.orange]  = { "Variable", "Field", "Property", "Parameter", "EnumMember",
                    "Constant", "Number", "String", "Boolean", "Array", "Key", "Null" },
    [c.accent3] = { "Type", "TypeParameter", "Enum", "Reference", "Specifier",
                    "Keyword", "Macro", "Repeat", "Statement", "Terminal", "Unit", "Value" },
  }
  for color, names in pairs(kinds) do
    for _, name in ipairs(names) do
      set(0, "DropBarIconKind" .. name, { fg = color })
      set(0, "DropBarKind" .. name, { fg = color })
    end
  end

  -- 路径本身: 分隔符压暗, 当前所在的那一节点亮
  set(0, "DropBarIconUISeparator",   { fg = c.comment })
  set(0, "DropBarIconUIIndicator",   { fg = c.accent })
  set(0, "DropBarIconUIPickPivot",   { fg = c.error, bold = true })
  set(0, "DropBarCurrentContext",    { fg = c.fg_bright, bold = true })
  set(0, "DropBarCurrentContextName",{ fg = c.fg_bright, bold = true })
  set(0, "DropBarCurrentContextIcon",{ fg = c.accent })
  set(0, "DropBarHover",             { fg = c.accent, bold = true })

  -- 下拉菜单
  set(0, "DropBarMenuNormalFloat",  { fg = c.fg, bg = c.bg_float })
  set(0, "DropBarMenuFloatBorder",  { fg = c.border, bg = c.bg_float })
  set(0, "DropBarMenuCurrentContext", { bg = c.bg_sel })
  set(0, "DropBarMenuHoverEntry",   { bg = c.bg_sel, bold = true })
  set(0, "DropBarMenuHoverIcon",    { fg = c.accent, bold = true })
  set(0, "DropBarMenuHoverSymbol",  { fg = c.fg_bright, bold = true })
end)

-- 快捷键
local api = require("dropbar.api")
vim.keymap.set("n", "<leader>;", api.pick, { desc = "[Dropbar] 交互选择符号" })
vim.keymap.set("n", "[;", api.goto_context_start, { desc = "[Dropbar] 跳到当前符号起点" })
vim.keymap.set("n", "];", api.select_next_context, { desc = "[Dropbar] 选中下一层符号" })
