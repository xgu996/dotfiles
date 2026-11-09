-- markdown-preview.nvim 浏览器预览 (支持公式)

-- 页面宽度和样式配置
vim.g.mkdp_preview_options = {
  mkit = {},
  katex = {},  -- KaTeX 公式支持
  uml = {},
  maid = {},
  disable_sync_scroll = 0,
  sync_scroll_type = "middle",
  hide_yaml_meta = 1,
  sequence_diagrams = {},
  flowchart_diagrams = {},
  content_editable = false,
  disable_filename = 0,
  toc = {},
}

-- 页面宽度 (百分比或像素)
vim.g.mkdp_page_title = "${name}"
vim.g.mkdp_theme = "light"  -- dark 或 light
vim.g.mkdp_auto_close = 0  -- 切换文件时不自动关闭

-- 自定义 CSS (高逼格暗色主题)
vim.g.mkdp_markdown_css = vim.fn.expand("~/.config/nvim/markdown-preview/custom.css")
vim.g.mkdp_highlight_css = ""

-- 浏览器
vim.g.mkdp_browser = ""  -- 空 = 默认浏览器

-- 快捷键
vim.keymap.set("n", "<leader>mP", "<cmd>MarkdownPreviewToggle<cr>", { desc = "Markdown Preview (Browser)" })
