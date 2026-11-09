-- nvim-treesitter 配置 (新版 API，仅用于 parser 管理)
-- Neovim 0.12 内置 treesitter 高亮，此插件仅负责安装/更新 parser
-- 需要安装: brew install tree-sitter

local ok, ts = pcall(require, "nvim-treesitter")
if not ok then
  return
end

-- 新版 API: require("nvim-treesitter").setup({ ... })
ts.setup({
  -- 自动安装缺失的 parser
  auto_install = true,
})

-- 手动确保安装的 parser
-- 内置: bash, c, lua, markdown, markdown_inline, python, query, vim, vimdoc
local ensure_installed = {
  "cpp",
  "latex",
  "typst",
  "json",
  "yaml",
  "toml",
  "bibtex",
}

-- 异步安装缺失的 parser
vim.defer_fn(function()
  local installed = ts.get_installed()
  local installed_set = {}
  for _, lang in ipairs(installed) do
    installed_set[lang] = true
  end

  for _, lang in ipairs(ensure_installed) do
    if not installed_set[lang] then
      ts.install(lang)
    end
  end
end, 1000)
