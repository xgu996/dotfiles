-- ============================================================================
-- vimtex 配置 (LaTeX) · 面向数学 / 科研工作者
-- ----------------------------------------------------------------------------
-- 统一前置键: 在 tex buffer 内, 用 <localleader> (本配置 = 空格) 作为 LaTeX 总入口,
-- which-key 会把编译 / 环境 / 定界符 / 命令 分组显示, 一处即可查看全部键位.
--
--   <space>l…  build  编译 / 预览 / 目录 / 报错 …   (VimTeX 命令)
--   <space>e…  env    环绕 / 新建 / 改删切 环境
--   <space>d…  delim  定界符 \left\right / 改删
--   <space>m…  math   \frac / 命令改删 / 命令化
--
-- VimTeX 原生的裸键仍然保留 (肌肉记忆):
--   环境 cse改 dse删 tse切 tss切星  ·  行内式 cs$ ds$ ts$
--   命令 csc dsc tsc  ·  定界符 csd dsd tsd/tsD  ·  分式 tsf  ·  换行 tsb
--   环绕 <F6>  ·  新建命令 <F7>
--   文本对象 ie/ae 环境 · i$/a$ 行内式 · id/ad 定界符 · ic/ac 命令
-- ============================================================================

-- ---- 预览 (Skim, macOS) ----
vim.g.vimtex_view_method = "skim"
vim.g.vimtex_view_skim_sync = 1
vim.g.vimtex_view_skim_activate = 1

-- ---- 编译 / quickfix ----
vim.g.vimtex_quickfix_enabled = 1
vim.g.vimtex_quickfix_mode = 0            -- 编译后不自动弹 quickfix, 手动 <space>le 查看
vim.g.vimtex_quickfix_open_on_warning = 0 -- 只有报错才提示 (数学论文警告多)
vim.g.vimtex_mappings_enabled = 1         -- 保留 VimTeX 全部原生键位
vim.g.vimtex_imaps_enabled = 1            -- 保留行内数学速写 (如 `a → \alpha)

-- ============================================================================
-- 插入"常用环境" · 数学工作者高频清单
-- 光标落在环境体中间, 自动进入插入模式, 保持当前缩进
-- ============================================================================
local common_envs = {
  "equation", "equation*", "align", "align*", "gather", "gather*",
  "multline", "split", "cases", "aligned",
  "matrix", "bmatrix", "pmatrix", "vmatrix", "Vmatrix", "array",
  "theorem", "lemma", "proposition", "corollary", "definition",
  "remark", "example", "proof",
  "itemize", "enumerate", "description",
  "figure", "table", "tabular", "frame",
}

local function insert_env(name)
  if not name or name == "" then return end
  local row = vim.api.nvim_win_get_cursor(0)[1]
  local indent = vim.fn.getline("."):match("^%s*") or ""
  local body_indent = indent .. "  "
  local lines = {
    indent .. "\\begin{" .. name .. "}",
    body_indent,
    indent .. "\\end{" .. name .. "}",
  }
  vim.api.nvim_buf_set_lines(0, row, row, false, lines)
  vim.api.nvim_win_set_cursor(0, { row + 2, #body_indent })
  vim.cmd("startinsert!")
end

local function pick_env()
  vim.ui.select(common_envs, { prompt = "LaTeX 环境:" }, function(choice)
    if choice then insert_env(choice) end
  end)
end

local function prompt_env()
  vim.ui.input({ prompt = "环境名: " }, insert_env)
end

-- ============================================================================
-- FileType: tex — 在 buffer 内挂 <localleader> 统一菜单 + which-key 分组
-- ============================================================================
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "tex", "plaintex", "latex" },
  callback = function(ev)
    local buf = ev.buf

    -- cmd/func 键位 (无需 remap)
    local function map(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = buf, silent = true, desc = desc })
    end
    -- <plug> 键位 (需要 remap 才能展开)
    local function pmap(mode, lhs, plug, desc)
      vim.keymap.set(mode, lhs, "<plug>(vimtex-" .. plug .. ")",
        { buffer = buf, silent = true, remap = true, desc = desc })
    end

    -- K 键恢复为快速上移 (与全局习惯一致)
    map("n", "K", "5k", "Move up 5")

    -- ---- <space>l… build: 编译 / 预览 / 导航 ----
    map("n", "<localleader>ll", "<cmd>VimtexCompile<cr>",     "Compile 连续编译开关")
    map("n", "<localleader>lo", "<cmd>VimtexCompileSS<cr>",   "Compile once 单次")
    map("n", "<localleader>lv", "<cmd>VimtexView<cr>",        "View PDF 正向搜索")
    map("n", "<localleader>lk", "<cmd>VimtexStop<cr>",        "Stop 停止编译")
    map("n", "<localleader>lc", "<cmd>VimtexClean<cr>",       "Clean 辅助文件")
    map("n", "<localleader>lC", "<cmd>VimtexClean!<cr>",      "Clean! 含 PDF")
    map("n", "<localleader>le", "<cmd>VimtexErrors<cr>",      "Errors 日志 quickfix")
    map("n", "<localleader>lt", "<cmd>VimtexTocToggle<cr>",   "TOC 目录开关")
    map("n", "<localleader>lg", "<cmd>VimtexCountWords<cr>",  "Count words 字数")
    map("n", "<localleader>li", "<cmd>VimtexInfo<cr>",        "Info 工程信息")
    map("n", "<localleader>ls", "<cmd>VimtexToggleMain<cr>",  "切换主文件")
    map("n", "<localleader>lr", "<cmd>VimtexReload<cr>",      "Reload VimTeX")
    map("n", "<localleader>lm", "<cmd>VimtexContextMenu<cr>", "Context menu 上下文")

    -- ---- <space>e… env: 环绕 / 新建 / 改删切 (用户要的"快捷加周围环境") ----
    pmap("n", "<localleader>es", "env-surround-line",   "环绕当前行 → 环境")
    pmap("x", "<localleader>es", "env-surround-visual", "环绕选区 → 环境")
    map("n", "<localleader>ee", pick_env,   "新建环境 (选单)")
    map("n", "<localleader>eE", prompt_env, "新建环境 (输入名)")
    pmap("n", "<localleader>ec", "env-change",       "改环境名 (=cse)")
    pmap("n", "<localleader>ed", "env-delete",       "删环境 (=dse)")
    pmap("n", "<localleader>et", "env-toggle",       "切环境 (=tse)")
    pmap("n", "<localleader>eT", "env-toggle-star",  "切星号 * (=tss)")
    pmap("n", "<localleader>em", "env-toggle-math",  "行内 ↔ 行间公式 (=ts$)")

    -- ---- <space>d… delim: 定界符 ----
    pmap("n", "<localleader>dc", "delim-change-math",       "改定界符 (=csd)")
    pmap("n", "<localleader>dd", "delim-delete",            "删定界符 (=dsd)")
    pmap({ "n", "x" }, "<localleader>dt", "delim-toggle-modifier",         "加 \\left\\right (=tsd)")
    pmap({ "n", "x" }, "<localleader>dT", "delim-toggle-modifier-reverse", "定界符减小 (=tsD)")

    -- ---- <space>m… math/command: 分式 / 命令 ----
    pmap({ "n", "x" }, "<localleader>mf", "cmd-toggle-frac", "切 \\frac ↔ 行内 (=tsf)")
    pmap("n", "<localleader>mb", "cmd-toggle-break", "切公式换行 (=tsb)")
    pmap("n", "<localleader>mc", "cmd-change",       "改命令名 (=csc)")
    pmap("n", "<localleader>md", "cmd-delete",       "删命令留参数 (=dsc)")
    pmap("n", "<localleader>mn", "cmd-create",       "命令化当前词 (=<F7>)")

    -- ---- which-key: 分组图标 (仅 tex buffer 生效) ----
    local wk_ok, wk = pcall(require, "which-key")
    if wk_ok then
      wk.add({
        buffer = buf,
        { "<localleader>l", group = "latex · build",  icon = { icon = "", color = "grey" } },
        { "<localleader>e", group = "latex · env",    icon = { icon = "", color = "purple" }, mode = { "n", "x" } },
        { "<localleader>d", group = "latex · delim",  icon = { icon = "", color = "cyan" },   mode = { "n", "x" } },
        { "<localleader>m", group = "latex · math",   icon = { icon = "", color = "yellow" }, mode = { "n", "x" } },
      })
    end
  end,
})
