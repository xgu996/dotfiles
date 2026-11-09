-- code_runner.nvim 代码运行
local ok, runner = pcall(require, "code_runner")
if not ok then return end

runner.setup({
  filetype = {
    python = "python -u",
    julia = "julia",
    lua = "lua",
    cpp = {
      "cd $dir &&",
      "g++ -std=c++20 -O2 -Wall $fileName -o",
      "$fileNameWithoutExt",
      "&& ./$fileNameWithoutExt",
    },
    c = {
      "cd $dir &&",
      "gcc $fileName -o",
      "$fileNameWithoutExt",
      "&& ./$fileNameWithoutExt",
    },
    sh = "bash",
  },
  -- 用 toggleterm 当后端: 运行结果落在悬浮终端里, 可反复开关不丢历史
  mode = "toggleterm",
  focus = true,
  startinsert = true,
})

-- 快捷键
vim.keymap.set("n", "<leader>r", "<cmd>RunCode<cr>", { desc = "[Code Runner] Run" })
vim.keymap.set("n", "<leader>rf", "<cmd>RunFile<cr>", { desc = "[Code Runner] Run file" })
vim.keymap.set("n", "<leader>rc", "<cmd>RunClose<cr>", { desc = "[Code Runner] Close" })
