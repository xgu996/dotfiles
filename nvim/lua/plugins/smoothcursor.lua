-- SmoothCursor.nvim 光标动画
local ok, smoothcursor = pcall(require, "smoothcursor")
if not ok then return end

local P = require("config.palette")

-- 三个模式色改从主题取 (原先写死为 绿/红/蓝 三个十六进制值)
-- on_change 会立即回调一次, 所以下面这行之后 c 必定有值
local c
P.on_change(function(new) c = new end)

-- 按当前模式给光标上色
local function paint()
  local mode = vim.fn.mode()
  if mode == "n" then
    vim.api.nvim_set_hl(0, "SmoothCursor", { fg = c.green })
    vim.fn.sign_define("smoothcursor", { text = "" })
  elseif mode == "v" or mode == "V" or mode == "\22" then
    vim.api.nvim_set_hl(0, "SmoothCursor", { fg = c.red })
    vim.fn.sign_define("smoothcursor", { text = "" })
  elseif mode == "i" then
    vim.api.nvim_set_hl(0, "SmoothCursor", { fg = c.blue })
    vim.fn.sign_define("smoothcursor", { text = "" })
  end

  -- 拖尾的七节。下面 fancy.body 里逐节引用的就是这七个组, 插件自带的默认值是一组
  -- 写死的纯色 (SmoothCursorRed 恒为 #ff0000), 从来不跟主题 —— 光标头已经跟着
  -- palette 走了, 尾巴还挂着别的主题的红黄蓝, 拖动时最扎眼。
  --
  -- 越靠近光标头的越亮, 越往后越沉进背景, 拖尾才有"衰减"的样子: 前三节用主题原色,
  -- 后四节逐级压暗
  local trail = {
    SmoothCursorRed    = c.red,
    SmoothCursorOrange = c.orange,
    SmoothCursorYellow = c.yellow,
    SmoothCursorGreen  = P.darken(c.green, 0.25),
    SmoothCursorAqua   = P.darken(c.cyan, 0.40),
    SmoothCursorBlue   = P.darken(c.blue, 0.55),
    SmoothCursorPurple = P.darken(c.magenta, 0.70),
  }
  for group, color in pairs(trail) do
    vim.api.nvim_set_hl(0, group, { fg = color })
  end
end

vim.api.nvim_create_autocmd("ModeChanged", { callback = paint })

-- 换主题时不等下一次模式切换, 当场重画
vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("smoothcursor_recolor", { clear = true }),
  callback = vim.schedule_wrap(paint),
})

smoothcursor.setup({
  type = "default",
  cursor = "",
  texthl = "SmoothCursor",
  fancy = {
    enable = true,
    head = { cursor = "▷", texthl = "SmoothCursor", linehl = nil },
    body = {
      { cursor = "󰝥", texthl = "SmoothCursorRed" },
      { cursor = "󰝥", texthl = "SmoothCursorOrange" },
      { cursor = "●", texthl = "SmoothCursorYellow" },
      { cursor = "●", texthl = "SmoothCursorGreen" },
      { cursor = "•", texthl = "SmoothCursorAqua" },
      { cursor = ".", texthl = "SmoothCursorBlue" },
      { cursor = ".", texthl = "SmoothCursorPurple" },
    },
    tail = { cursor = nil, texthl = "SmoothCursor" },
  },
  autostart = true,
  always_redraw = true,
  speed = 25,
  intervals = 35,
  priority = 10,
  timeout = 3000,
  threshold = 3,
  disable_float_win = false,
})
