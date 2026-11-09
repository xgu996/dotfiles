-- ============================================================================
-- toggleterm.nvim · 随开随用的终端 + 专用编译终端
--   <C-\>        悬浮终端开关 (2<C-\> 开第 2 个, 编号终端各自独立且常驻)
--   <leader>T*   终端菜单 (悬浮/下方/右侧/lazygit/REPL/发送代码)
--   <leader>r*   编译运行 (rb 编译项目 / rB 重新配置 / rl 重跑上次)
-- 配色沿用 which-key 的 D-HERO 暗紫魂焰
-- ============================================================================
local ok, toggleterm = pcall(require, "toggleterm")
if not ok then return end

local Terminal = require("toggleterm.terminal").Terminal
local uv = vim.uv

toggleterm.setup({
  -- 水平占 35% 高, 垂直占 40% 宽
  size = function(term)
    if term.direction == "horizontal" then
      return math.floor(vim.o.lines * 0.35)
    elseif term.direction == "vertical" then
      return math.floor(vim.o.columns * 0.4)
    end
  end,
  open_mapping = [[<c-\>]],
  terminal_mappings = false,   -- 终端内不抢 <C-\><C-n>, 保留原生退出方式
  insert_mappings = true,      -- 插入模式也能按 <C-\> 唤出
  start_in_insert = true,
  persist_size = true,
  persist_mode = true,         -- 切回来时记得上次在插入还是普通模式
  direction = "float",
  close_on_exit = true,
  shade_terminals = false,     -- 不压暗, 交给下面的高亮控制
  auto_scroll = true,
  float_opts = {
    border = "rounded",
    winblend = 0,
    title_pos = "center",
  },
  highlights = {
    Normal = { link = "Normal" },
    NormalFloat = { link = "Normal" },
    -- 不写死色值: toggleterm 把 highlights 在 setup 时就固化进自己的 config,
    -- 之后换主题不会重读。链到一个自己维护的组, 颜色就能在下面随主题改。
    FloatBorder = { link = "ToggleTermAccentBorder" },
  },
})

-- 浮窗边框 · 强调色 (原先写死为 D-HERO 的暗紫魂焰)
require("config.palette").on_change(function(c)
  vim.api.nvim_set_hl(0, "ToggleTermAccentBorder", { fg = c.accent2 })
end)

-- 终端 buffer 内的局部键位 (全局的 <esc><esc> / <C-hjkl> 见 config/keymaps.lua)
vim.api.nvim_create_autocmd("TermOpen", {
  group = vim.api.nvim_create_augroup("toggleterm_local_keys", { clear = true }),
  pattern = "term://*toggleterm#*",
  callback = function(ev)
    local opts = { buffer = ev.buf, silent = true }
    vim.keymap.set("t", "<C-q>", "<cmd>close<cr>", opts)           -- 只关窗口, 进程留着
    vim.keymap.set("n", "q", "<cmd>close<cr>", opts)
    vim.opt_local.number = false
    vim.opt_local.relativenumber = false
    vim.opt_local.signcolumn = "no"
  end,
})

-- ============================================================================
-- 项目根 & 编译命令探测
-- ============================================================================

local function project_root()
  return vim.fs.root(0, {
    "CMakeLists.txt", "Makefile", "Cargo.toml", "pyproject.toml", ".git",
  }) or vim.fn.getcwd()
end

local function exists(path)
  return uv.fs_stat(path) ~= nil
end

--- 返回该项目的编译命令; fresh=true 时强制重新 configure (CMake)
local function build_cmd(root, fresh)
  local build_dir = root .. "/build"

  if exists(root .. "/CMakeLists.txt") then
    local generator = vim.fn.executable("ninja") == 1 and " -G Ninja" or ""
    local configure = ("cmake -S %s -B %s%s -DCMAKE_BUILD_TYPE=RelWithDebInfo -DCMAKE_EXPORT_COMPILE_COMMANDS=ON")
      :format(vim.fn.shellescape(root), vim.fn.shellescape(build_dir), generator)
    local compile = ("cmake --build %s -j"):format(vim.fn.shellescape(build_dir))
    -- 已 configure 过就只增量编译, 快得多
    if exists(build_dir .. "/CMakeCache.txt") and not fresh then
      return compile
    end
    return configure .. " && " .. compile
  end

  if exists(root .. "/Makefile") or exists(root .. "/makefile") then
    return "make -j"
  end

  if exists(root .. "/Cargo.toml") then
    return "cargo build"
  end

  return nil
end

-- ============================================================================
-- 编译终端 —— 单例, 下方常驻, 编译失败不自动关(留着看报错)
-- ============================================================================

local build_term = nil
local last_build = nil   -- { cmd, dir }

local function run_build(cmd, dir)
  last_build = { cmd = cmd, dir = dir }

  -- 复用同一个编译终端: 已存在就先关掉旧进程再起新的, 避免堆一堆窗口
  if build_term and build_term:is_open() then
    build_term:shutdown()
  end

  build_term = Terminal:new({
    cmd = cmd,
    dir = dir,
    direction = "horizontal",
    count = 99,
    close_on_exit = false,        -- 报错留在屏幕上
    start_in_insert = false,
    display_name = "build",
    on_exit = function(_, _, code)
      if code == 0 then
        vim.notify("编译成功  " .. cmd, vim.log.levels.INFO, { title = "build" })
      else
        vim.notify("编译失败 (exit " .. code .. ")", vim.log.levels.ERROR, { title = "build" })
      end
    end,
  })
  build_term:toggle()
  vim.notify(cmd, vim.log.levels.INFO, { title = "building…" })
end

--- <leader>rb / <leader>rB 的入口
local function build_project(fresh)
  local root = project_root()
  local cmd = build_cmd(root, fresh)
  if not cmd then
    vim.notify(
      "没在 " .. vim.fn.fnamemodify(root, ":~") .. " 找到 CMakeLists.txt / Makefile / Cargo.toml\n"
        .. "单文件请用 <leader>r (code_runner)",
      vim.log.levels.WARN,
      { title = "build" }
    )
    return
  end
  vim.cmd("silent! wall")   -- 编译前存盘
  run_build(cmd, root)
end

-- ============================================================================
-- 常用终端 (各自独立 count, 互不干扰, 关掉后进程还在)
-- ============================================================================

local function make_term(opts)
  local term = Terminal:new(vim.tbl_extend("force", { hidden = true }, opts))
  return function() term:toggle() end
end

local lazygit = make_term({
  cmd = "lazygit",
  count = 90,
  direction = "float",
  float_opts = { border = "rounded", width = function() return math.floor(vim.o.columns * 0.92) end,
                 height = function() return math.floor(vim.o.lines * 0.9) end },
  on_open = function(term)
    vim.keymap.set("t", "q", "<cmd>close<cr>", { buffer = term.bufnr, silent = true })
  end,
})

local python_repl = make_term({
  cmd = vim.fn.executable("ipython") == 1 and "ipython" or "python3",
  count = 91,
  direction = "vertical",
  display_name = "python",
})

local julia_repl = make_term({
  cmd = "julia",
  count = 92,
  direction = "vertical",
  display_name = "julia",
})

-- ============================================================================
-- 键位
-- ============================================================================
local map = vim.keymap.set

-- 终端菜单 (<leader>t 已被 typst 占用, 终端走大写 T)
map("n", "<leader>Tf", "<cmd>ToggleTerm direction=float<cr>",           { desc = "[Term] 悬浮" })
map("n", "<leader>Th", "<cmd>ToggleTerm direction=horizontal<cr>",      { desc = "[Term] 下方分屏" })
map("n", "<leader>Tv", "<cmd>ToggleTerm direction=vertical<cr>",        { desc = "[Term] 右侧分屏" })
map("n", "<leader>Ta", "<cmd>ToggleTermToggleAll<cr>",                  { desc = "[Term] 全开/全关" })
map("n", "<leader>Tg", lazygit,                                          { desc = "[Term] lazygit" })
map("n", "<leader>Tp", python_repl,                                      { desc = "[Term] Python REPL" })
map("n", "<leader>Tj", julia_repl,                                       { desc = "[Term] Julia REPL" })
map("n", "<leader>Ts", "<cmd>ToggleTermSendCurrentLine<cr>",             { desc = "[Term] 发送当前行" })
map("x", "<leader>Ts", "<cmd>ToggleTermSendVisualSelection<cr>",         { desc = "[Term] 发送选区" })

-- 编译 (挂在已有的 <leader>r "run" 组下)
map("n", "<leader>rb", function() build_project(false) end,              { desc = "[Build] 编译项目 (增量)" })
map("n", "<leader>rB", function() build_project(true) end,               { desc = "[Build] 重新 configure + 编译" })
map("n", "<leader>rl", function()
  if not last_build then
    vim.notify("还没编译过, 先按 <leader>rb", vim.log.levels.WARN, { title = "build" })
    return
  end
  vim.cmd("silent! wall")
  run_build(last_build.cmd, last_build.dir)
end, { desc = "[Build] 重跑上次编译" })

-- 自定义编译命令 (例如 :Build ctest --output-on-failure)
vim.api.nvim_create_user_command("Build", function(o)
  vim.cmd("silent! wall")
  run_build(o.args ~= "" and o.args or (build_cmd(project_root(), false) or "echo 无可用编译命令"), project_root())
end, { nargs = "*", desc = "在编译终端里跑命令 (默认为项目编译命令)" })
