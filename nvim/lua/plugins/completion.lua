-- blink.cmp 补全配置 (高颜值版)

local ok, blink = pcall(require, "blink.cmp")
if not ok then return end

-- 自定义图标 (Nerd Font)
local kind_icons = {
  Text = "󰉿",
  Method = "󰊕",
  Function = "󰊕",
  Constructor = "",
  Field = "󰜢",
  Variable = "󰀫",
  Class = "󰠱",
  Interface = "",
  Module = "",
  Property = "󰜢",
  Unit = "󰑭",
  Value = "󰎠",
  Enum = "",
  Keyword = "󰌋",
  Snippet = "",
  Color = "󰏘",
  File = "󰈙",
  Reference = "󰈇",
  Folder = "󰉋",
  EnumMember = "",
  Constant = "󰏿",
  Struct = "󰙅",
  Event = "",
  Operator = "󰆕",
  TypeParameter = "",
  Copilot = "",
}

blink.setup({
  -- 按键映射
  keymap = {
    preset = "default",
    ["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
    ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
    ["<CR>"] = { "accept", "fallback" },
    ["<C-Space>"] = { "show", "show_documentation", "hide_documentation" },
    ["<C-e>"] = { "cancel", "fallback" },
    ["<C-b>"] = { "scroll_documentation_up", "fallback" },
    ["<C-f>"] = { "scroll_documentation_down", "fallback" },
    ["<C-k>"] = { "show_signature", "hide_signature", "fallback" },
  },

  -- 补全源
  sources = {
    default = { "lsp", "path", "snippets", "buffer" },
    per_filetype = {
      lua = { "lsp", "path", "snippets", "buffer" },
      python = { "lsp", "path", "snippets", "buffer" },
      tex = { "lsp", "path", "snippets", "buffer" },
    },
  },

  -- 关键词范围 (修复 snippet 重复问题)
  completion = {
    keyword = {
      range = "full",  -- 匹配光标前后的完整关键词
    },
    accept = {
      auto_brackets = { enabled = true },
    },
    menu = {
      border = "rounded",
      winblend = 0,
      scrollbar = true,
      draw = {
        treesitter = { "lsp" },
        columns = {
          { "kind_icon", gap = 1 },
          { "label", "label_description", gap = 1 },
          { "source_name" },
        },
        components = {
          kind_icon = {
            text = function(ctx)
              return (kind_icons[ctx.kind] or "") .. " "
            end,
            highlight = function(ctx)
              return "BlinkCmpKind" .. ctx.kind
            end,
          },
          source_name = {
            text = function(ctx)
              local source_map = {
                lsp = "[LSP]",
                path = "[Path]",
                snippets = "[Snip]",
                buffer = "[Buf]",
              }
              return source_map[ctx.source_name] or ("[" .. ctx.source_name .. "]")
            end,
            highlight = "Comment",
          },
        },
      },
    },
    documentation = {
      auto_show = true,
      auto_show_delay_ms = 100,
      window = {
        border = "rounded",
        winblend = 0,
        max_width = 80,
        max_height = 20,
      },
    },
    ghost_text = {
      enabled = true,
    },
    list = {
      selection = {
        preselect = true,
        auto_insert = false,
      },
    },
  },

  -- 模糊匹配
  fuzzy = {
    implementation = "lua",
  },

  -- 签名帮助
  signature = {
    enabled = true,
    window = {
      border = "rounded",
      winblend = 0,
    },
  },

  -- snippets
  snippets = {
    preset = "default",
    expand = function(snippet)
      vim.snippet.expand(snippet)
    end,
    active = function(filter)
      return vim.snippet.active(filter)
    end,
    jump = function(direction)
      vim.snippet.jump(direction)
    end,
  },

  -- 外观
  appearance = {
    use_nvim_cmp_as_default = false,
    nerd_font_variant = "mono",
    kind_icons = kind_icons,
  },
})

-- 高亮组 (跟随主题: on_change 立即上色一次, 之后每次换主题重刷)
require("config.palette").on_change(function(c)
  local set = vim.api.nvim_set_hl
  -- 菜单背景
  set(0, "BlinkCmpMenu", { link = "NormalFloat" })
  set(0, "BlinkCmpMenuBorder", { link = "FloatBorder" })
  -- 选中项
  set(0, "BlinkCmpMenuSelection", { link = "PmenuSel" })
  -- 匹配字符 (原先写死为一个青绿色)
  set(0, "BlinkCmpLabelMatch", { fg = c.accent3, bold = true })
  -- 文档
  set(0, "BlinkCmpDoc", { link = "NormalFloat" })
  set(0, "BlinkCmpDocBorder", { link = "FloatBorder" })
end)
