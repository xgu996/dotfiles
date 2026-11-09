-- blink.cmp 补全配置
local ok, blink = pcall(require, "blink.cmp")
if not ok then return end

blink.setup({
  appearance = {
    use_nvim_cmp_as_default = false,
    nerd_font_variant = "mono",
  },

  completion = {
    accept = {
      auto_brackets = { enabled = true },
    },
    menu = {
      draw = {
        treesitter = { "lsp" },
      },
    },
    documentation = {
      auto_show = true,
      auto_show_delay_ms = 200,
    },
    ghost_text = { enabled = false },
  },

  signature = { enabled = true },

  sources = {
    default = { "lsp", "path", "snippets", "buffer" },
  },

  cmdline = { enabled = false },

  keymap = {
    preset = "enter",
    ["<C-y>"] = { "select_and_accept" },
    ["<C-n>"] = { "select_next", "fallback" },
    ["<C-p>"] = { "select_prev", "fallback" },
    ["<C-b>"] = { "scroll_documentation_up", "fallback" },
    ["<C-f>"] = { "scroll_documentation_down", "fallback" },
    ["<Tab>"] = { "snippet_forward", "fallback" },
    ["<S-Tab>"] = { "snippet_backward", "fallback" },
  },

  fuzzy = {
    -- "lua" = 纯 Lua (无警告)
    -- "prefer_rust" = 优先 Rust，静默回退到 Lua
    -- "prefer_rust_with_warning" = 优先 Rust，回退时显示警告
    implementation = "lua",
  },
})
