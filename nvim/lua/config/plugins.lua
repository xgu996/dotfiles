-- 插件管理 (Nvim 0.12 vim.pack)
-- 科研工作者配置：流体力学 / 相场方程 / 计算方法

-- ============================================================================
-- 插件列表
-- 注：Neovim 0.12 内置了 treesitter，不再需要 nvim-treesitter 插件
-- ============================================================================

local plugins = {
  -- 主题
  "rose-pine/neovim",
  "catppuccin/nvim",
  "theniceboy/nvim-deus",
  "folke/tokyonight.nvim",
  "ellisonleao/gruvbox.nvim",
  "craftzdog/solarized-osaka.nvim",
  "loctvl842/monokai-pro.nvim",
  "oonamo/ef-themes.nvim",
  "mrpbennett/boo-berry.nvim", -- Helix boo_berry 主题的 nvim 移植
  "D0nw0r/dark2026.nvim",      -- VS Code Dark Modern 2026 移植 (红关键字 / 紫函数)

  -- 补全
  "saghen/blink.lib",             -- blink.cmp v2 依赖
  "saghen/blink.cmp",
  "rafamadriz/friendly-snippets", -- snippets 集合

  -- 编辑增强
  "echasnovski/mini.surround",
  "echasnovski/mini.align",
  "echasnovski/mini.pairs",
  "folke/flash.nvim",
  "numToStr/Comment.nvim",

  -- 文件管理 & 搜索
  "nvim-neo-tree/neo-tree.nvim",
  "MunifTanjim/nui.nvim", -- neo-tree 依赖
  "ibhagwan/fzf-lua",
  "mikavilpas/yazi.nvim",
  "nvim-lua/plenary.nvim",

  -- 科研工具 - LaTeX
  "lervag/vimtex",

  -- 科研工具 - Markdown
  "OXY2DEV/markview.nvim",
  "ellisonleao/glow.nvim",
  "iamcco/markdown-preview.nvim",

  -- 科研工具 - Typst
  "chomosuke/typst-preview.nvim",
  "kaarmu/typst.vim",

  -- 终端 & 代码运行
  "akinsho/toggleterm.nvim", -- 悬浮/分屏终端 + 专用编译终端
  "CRAG666/code_runner.nvim",

  -- AI (需要 claude / opencode CLI)
  "coder/claudecode.nvim",
  "nickjvandyke/opencode.nvim",

  -- Git
  "lewis6991/gitsigns.nvim",

  -- LSP 增强
  "rmagatti/goto-preview", -- 浮窗预览定义/实现/类型 (不跳走)

  -- 注释增强
  "folke/todo-comments.nvim", -- TODO/FIXME/NOTE 关键字染色高亮 (依赖 plenary)

  -- Treesitter (仅用于 parser 管理)
  "nvim-treesitter/nvim-treesitter",

  -- 格式化
  "stevearc/conform.nvim",

  -- UI 增强
  "nvim-tree/nvim-web-devicons",
  "gen740/SmoothCursor.nvim",
  "folke/snacks.nvim",         -- notifier (装饰开关小框) + toggle 系统
  "folke/which-key.nvim",
  "nvim-lualine/lualine.nvim", -- 状态栏
  "AndreM222/copilot-lualine", -- Ghostline 的 Copilot 状态组件
  "arkav/lualine-lsp-progress", -- Ghostline 的 LSP 进度组件
  "akinsho/bufferline.nvim",   -- 顶部缓冲区标签
  "Bekaboo/dropbar.nvim",      -- winbar 面包屑导航
  "goolord/alpha-nvim",        -- 启动页 (Tiga logo)
  "nvim-zh/colorful-winsep.nvim", -- 给活动窗口画一圈彩色边框 (分屏定位)
}

-- ============================================================================
-- 安装插件 (vim.pack)
-- ============================================================================

local function to_url(spec)
  if spec:match("^https://") then
    return spec
  end
  return "https://github.com/" .. spec
end

local urls = vim.tbl_map(to_url, plugins)
vim.pack.add(urls)

-- ============================================================================
-- 加载插件并配置
-- ============================================================================

local packadd_names = {
  ["rose-pine/neovim"] = "neovim",
  ["catppuccin/nvim"] = "nvim",
}

local function get_packadd_name(spec)
  if packadd_names[spec] then
    return packadd_names[spec]
  end
  return spec:match("[^/]+$")
end

local function load_plugins()
  for _, spec in ipairs(plugins) do
    local name = get_packadd_name(spec)
    pcall(vim.cmd.packadd, name)
  end
end

local function setup_plugins()
  -- 先设置主题
  pcall(require, "plugins.colorscheme")

  -- 配置其他插件
  local configs = {
    "plugins.treesitter",
    "plugins.completion",
    "plugins.mini",
    "plugins.flash",
    "plugins.neotree",
    "plugins.fzf-lua",
    "plugins.yazi",
    "plugins.vimtex",
    "plugins.markview",
    "plugins.glow",
    "plugins.markdown-preview",
    "plugins.typst",
    "plugins.toggleterm", -- 必须在 code-runner 之前 (后者以它为后端)
    "plugins.code-runner",
    "plugins.claudecode",
    "plugins.opencode",
    "plugins.learn",
    "plugins.gitsigns",
    "plugins.goto-preview",
    "plugins.todo-comments",
    "plugins.conform",
    "plugins.smoothcursor",
    "plugins.comment",
    "plugins.snacks",
    "plugins.which-key",
    "plugins.ghostline",
    "plugins.bufferline",
    "plugins.dropbar",
    "plugins.alpha",
    "plugins.colorful-winsep",
  }

  for _, config in ipairs(configs) do
    local ok, err = pcall(require, config)
    if not ok then
      vim.notify("Failed to load " .. config .. ": " .. tostring(err), vim.log.levels.WARN)
    end
  end
end

-- 立即加载 treesitter (需要尽早注册 :TSInstall 命令)
pcall(vim.cmd.packadd, "nvim-treesitter")
pcall(require, "plugins.treesitter")

vim.api.nvim_create_autocmd("VimEnter", {
  once = true,
  callback = function()
    vim.schedule(function()
      load_plugins()
      setup_plugins()
    end)
  end,
})

-- ============================================================================
-- 命令
-- ============================================================================

vim.api.nvim_create_user_command("PlugUpdate", function()
  print("Updating plugins...")
  vim.pack.update()
  print("Plugins updated!")
end, { desc = "Update all plugins via vim.pack" })

vim.api.nvim_create_user_command("PlugList", function()
  print("Installed plugins:")
  for _, spec in ipairs(plugins) do
    print("  - " .. spec)
  end
end, { desc = "List all plugins" })
