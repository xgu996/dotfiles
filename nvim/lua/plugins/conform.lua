-- conform.nvim 格式化配置
local ok, conform = pcall(require, "conform")
if not ok then return end

-- 注:*.inc 的 C++ 识别在 config/options.lua —— filetype 规则必须在启动读缓冲区
-- 之前注册,而本文件要到 VimEnter 之后才加载。

conform.setup({
  formatters_by_ft = {
    -- Python
    python = { "black", "isort" },

    -- C/C++
    c = { "clang-format" },
    cpp = { "clang-format" },

    -- LaTeX：tex-fmt-merge（合并短行 → tex-fmt 折行、缩进、对齐表格 → 对齐公式 &）
    -- 脚本和规则在 ~/dotfiles/tex-fmt/，和 Emacs 的 \cf 共用
    tex = { "tex-fmt-merge" },
    latex = { "tex-fmt-merge" },

    -- Markdown
    markdown = { "prettier" },

    -- 其他常用
    lua = { "stylua" },
    json = { "prettier" },
    yaml = { "prettier" },
    toml = { "taplo" },
    typst = { "typstfmt" },
  },

  -- ==========================================================================
  -- 格式化器参数
  -- ==========================================================================
  formatters = {
    ["clang-format"] = {
      -- --style=file  : 从当前文件往上找项目的 .clang-format(项目说了算)
      -- --fallback-style=Google : 找不到时用 Google,而不是 clang-format 默认的
      --                           LLVM —— 这就是"没配置过"时格式跑偏的原因
      prepend_args = { "--style=file", "--fallback-style=Google" },
    },
    ["tex-fmt-merge"] = {
      -- 脚本里固定调用 Homebrew 的 tex-fmt(0.5.7+):Mason 里的 0.5.6 不认识
      -- format-tables,会默默不对齐表格。出错时脚本返回非 0,conform 不改缓冲区。
      command = "python3",
      args = { "-I", vim.fn.expand("~/dotfiles/tex-fmt/tex-fmt-merge") },
      stdin = true,
    },
  },

  -- 格式化选项
  format_on_save = nil,  -- 不自动保存时格式化 (手动触发)

  -- 格式化超时
  format_after_save = nil,
})

-- 快捷键
--
-- C/C++ 多做一步:先让 clangd 补齐遗漏的 #include、删掉没用的,再交给
-- clang-format 按 Google 顺序重排(main header → std → project,组内字母序)。
-- 「忘了 include」和「include 放哪」于是都不再是写代码时要想的事。
-- 实现见 config/cpp-includes.lua;normal 模式全缓冲区才走这条路,选区格式化
-- (visual)和其它语言仍是纯 conform。
local CPP_FT = { c = true, cpp = true, objc = true, objcpp = true, cuda = true }

vim.keymap.set({ "n", "v" }, "<leader>cf", function()
  local plain = function()
    conform.format({
      lsp_fallback = true,
      async = true,  -- 异步格式化，不阻塞
      timeout_ms = 10000,  -- 10秒超时
    })
  end

  if vim.fn.mode() ~= "n" or not CPP_FT[vim.bo.filetype] then
    return plain()
  end

  local has_cpp_includes, cpp = pcall(require, "config.cpp-includes")
  if not has_cpp_includes then
    return plain()
  end
  -- organize 内部在编辑应用完之后会自己调用 conform.format
  cpp.organize(0, { quiet = true })
end, { desc = "Format file/selection (C++: 先整理 #include)" })

-- 也可以用 gq 触发
vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"
