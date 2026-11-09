-- LSP 配置 (Nvim 0.12 原生)

-- ============================================================================
-- Diagnostic 配置
-- ============================================================================

-- 行内显示 ERROR + WARN,屏蔽 INFO/HINT（风格、现代化建议那一类)
-- min = WARN 即“大于等于警告”。clangd 的编译器警告和 clang-tidy 的 bug 检查
-- 都是 WARN 级 —— 以前这里是 min = ERROR,等于把 --clang-tidy 的结果全挡在
-- 屏幕外了（检查集和编译警告见 dotfiles/clangd/config.yaml）。
-- INFO/HINT 仍然拿得到,只是不上屏:浮窗(下面 float)和 :lua vim.diagnostic.setqflist()
-- 照样能看到全部级别。
local warn_and_above = { min = vim.diagnostic.severity.WARN }

vim.diagnostic.config({
  underline = { severity = warn_and_above },
  update_in_insert = false,
  virtual_text = {
    severity = warn_and_above,
    spacing = 4,
    source = "if_many",
    prefix = "●",
  },
  severity_sort = true,
  signs = {
    severity = warn_and_above,
    text = {
      [vim.diagnostic.severity.ERROR] = " ",
      [vim.diagnostic.severity.WARN] = " ",
      [vim.diagnostic.severity.HINT] = " ",
      [vim.diagnostic.severity.INFO] = " ",
    },
  },
  -- 手动打开的浮窗（<leader> 触发）仍展示全部级别，方便需要时查看
  float = {
    border = "rounded",
    source = true,
  },
})

-- ============================================================================
-- LSP 服务器配置 (Nvim 0.12 新 API)
-- ============================================================================

-- Lua
vim.lsp.config["lua_ls"] = {
  cmd = { "lua-language-server" },
  filetypes = { "lua" },
  root_markers = { ".luarc.json", ".luarc.jsonc", ".luacheckrc", ".stylua.toml", "stylua.toml", "selene.toml", "selene.yml", ".git" },
  settings = {
    Lua = {
      runtime = { version = "LuaJIT" },
      workspace = {
        checkThirdParty = false,
        library = { vim.env.VIMRUNTIME },
      },
      completion = { callSnippet = "Replace" },
      telemetry = { enable = false },
      diagnostics = {
        globals = { "vim" },
      },
    },
  },
}

-- Python (科研计算)
-- pylsp 完整路径，确保 Neovim 能找到
local pylsp_cmd = vim.fn.expand("~/anaconda3/bin/pylsp")
if vim.fn.executable(pylsp_cmd) == 0 then
  pylsp_cmd = "pylsp"  -- fallback to PATH
end

vim.lsp.config["pylsp"] = {
  cmd = { pylsp_cmd },
  filetypes = { "python" },
  root_markers = { "pyproject.toml", "setup.py", "setup.cfg", "requirements.txt", "Pipfile", ".git" },
  settings = {
    pylsp = {
      plugins = {
        -- 代码检查
        pycodestyle = { enabled = false },
        pyflakes = { enabled = true },
        pylint = { enabled = false },
        mccabe = { enabled = false },
        -- 格式化 (用 conform.nvim 代替)
        black = { enabled = false },
        autopep8 = { enabled = false },
        yapf = { enabled = false },
        isort = { enabled = false },
        -- 补全增强
        jedi_completion = {
          enabled = true,
          include_params = true,
          include_class_objects = true,
          fuzzy = true,
        },
        jedi_hover = { enabled = true },
        jedi_references = { enabled = true },
        jedi_signature_help = { enabled = true },
        jedi_symbols = { enabled = true },
        -- rope 重构
        rope_autoimport = { enabled = true },
        rope_completion = { enabled = true },
      },
    },
  },
}

-- 也可以用 pyright (更快)
vim.lsp.config["pyright"] = {
  cmd = { "pyright-langserver", "--stdio" },
  filetypes = { "python" },
  root_markers = { "pyproject.toml", "setup.py", "setup.cfg", "requirements.txt", "Pipfile", "pyrightconfig.json", ".git" },
  settings = {
    python = {
      analysis = {
        autoSearchPaths = true,
        useLibraryCodeForTypes = true,
        diagnosticMode = "openFilesOnly",
      },
    },
  },
}

-- C/C++ (CFD, 数值计算)
-- clangd 选择顺序：Homebrew llvm > Mason > PATH。
-- Mason 下载的 clangd/clangd 官方 release（21.1.0）在 arm64 Mac 上解析 AST
-- 时会内存崩溃（SIGBUS/SIGSEGV，见 ~/Library/Logs/DiagnosticReports 里的
-- clangd-*.ips），且默认 target 是 x86_64；Homebrew 的是原生 arm64 构建。
-- 系统自带的 Apple clangd 老版本处理 C++20 concepts 也会段错误，所以
-- PATH 兜底放最后。
local clangd_bin = "/opt/homebrew/opt/llvm/bin/clangd"
if vim.fn.executable(clangd_bin) == 0 then
  clangd_bin = vim.fn.expand("~/.local/share/nvim/mason/bin/clangd")
end
if vim.fn.executable(clangd_bin) == 0 then
  clangd_bin = "clangd"
end
vim.lsp.config["clangd"] = {
  cmd = {
    clangd_bin,
    "--background-index",
    "--clang-tidy",
    "--header-insertion=iwyu",
    "--completion-style=detailed",
    "--function-arg-placeholders",
    "--fallback-style=llvm",
  },
  filetypes = { "c", "cpp", "objc", "objcpp", "cuda", "proto" },
  root_markers = { ".clangd", ".clang-tidy", ".clang-format", "compile_commands.json", "compile_flags.txt", ".git" },
}

-- LaTeX
vim.lsp.config["texlab"] = {
  cmd = { "texlab" },
  filetypes = { "tex", "plaintex", "bib" },
  root_markers = { ".latexmkrc", ".texlabroot", "texlabroot", "Tectonic.toml", ".git" },
  settings = {
    texlab = {
      build = {
        executable = "latexmk",
        args = { "-pdf", "-interaction=nonstopmode", "-synctex=1", "%f" },
        onSave = false,
      },
      forwardSearch = {
        executable = "skim",
        args = { "--synctex-forward", "%l:1:%f", "%p" },
      },
    },
  },
  -- texlab 本来就查“定义了但没被引用的 label”(\label 没有对应的
  -- \ref/\eqref/\cref),但它发的是 HINT 级 + Unnecessary tag,而上面的
  -- warn_and_above 把 HINT 挡在屏幕外了 —— 结果看起来就是“没这个提示”。
  -- 这里把这一类提到 WARN,让它和别的诊断一样上 virtual_text / sign / 下划线。
  -- code 见 texlab 的 DiagnosticCode:9 = Unused label。想让没被 \cite 的 .bib
  -- 条目也上屏,把 10 / "Unused entry" 一起加进下面的判断(paper-main.tex 上
  -- 会多出 50+ 条,所以默认不开)。
  -- 注意:未引用是**整个工程**范围的判断,texlab 要能看到主文件才准 ——
  -- 单独打开一个被 \input 的片段时,别处的引用它看不见,会误报。
  handlers = {
    ["textDocument/publishDiagnostics"] = function(err, result, ctx)
      if result and result.diagnostics then
        for _, d in ipairs(result.diagnostics) do
          if d.severity == vim.diagnostic.severity.HINT
            and (d.code == 9 or d.message == "Unused label")
          then
            d.severity = vim.diagnostic.severity.WARN
          end
        end
      end
      return vim.lsp.handlers["textDocument/publishDiagnostics"](err, result, ctx)
    end,
  },
}

-- Typst
vim.lsp.config["typst_lsp"] = {
  cmd = { "typst-lsp" },
  filetypes = { "typst" },
  root_markers = { ".git" },
}

-- tinymist (Typst 替代)
vim.lsp.config["tinymist"] = {
  cmd = { "tinymist" },
  filetypes = { "typst" },
  root_markers = { ".git" },
}

-- Markdown
vim.lsp.config["marksman"] = {
  cmd = { "marksman", "server" },
  filetypes = { "markdown" },
  root_markers = { ".marksman.toml", ".git" },
}

-- JSON
vim.lsp.config["jsonls"] = {
  cmd = { "vscode-json-language-server", "--stdio" },
  filetypes = { "json", "jsonc" },
}

-- YAML
vim.lsp.config["yamlls"] = {
  cmd = { "yaml-language-server", "--stdio" },
  filetypes = { "yaml", "yaml.docker-compose" },
}

-- ============================================================================
-- 启用 LSP 服务器
-- ============================================================================

-- 仅在对应可执行文件存在时才启用，避免“已启用但没装”导致的静默失败
local function enable_if_installed(server, exe)
  if vim.fn.executable(exe) == 1 then
    vim.lsp.enable(server)
  end
end

enable_if_installed("lua_ls", "lua-language-server")
enable_if_installed("pyright", "pyright-langserver")  -- 推荐：更快，类型推断更好
-- enable_if_installed("pylsp", "pylsp")              -- 备选：支持更多插件
enable_if_installed("clangd", clangd_bin)
enable_if_installed("texlab", "texlab")
enable_if_installed("tinymist", "tinymist")           -- 或 typst-lsp
enable_if_installed("marksman", "marksman")
-- enable_if_installed("jsonls", "vscode-json-language-server")
-- enable_if_installed("yamlls", "yaml-language-server")

-- ============================================================================
-- LSP Attach 回调
-- ============================================================================

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("lsp_attach", { clear = true }),
  callback = function(event)
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if not client then return end

    -- inlay hints 默认关闭 (用 <leader>uh 切换)
    if client:supports_method("textDocument/inlayHint") then
      vim.lsp.inlay_hint.enable(false, { bufnr = event.buf })
    end

    -- 格式化快捷键
    if client:supports_method("textDocument/formatting") then
      vim.keymap.set("n", "<leader>cf", function()
        vim.lsp.buf.format({ async = true })
      end, { buffer = event.buf, desc = "Format" })
    end
  end,
})
