-- ============================================================================
-- learn.lua · one-key AI programming tutor (師匠)
-- Not a plugin — a thin, provider-aware wrapper. Generate exercises, learn a
-- topic, or get a mentor review, sent to Claude (default) or OpenCode.
--   <leader>ale  exercises for a topic (solutions withheld until you try)
--   <leader>alt  teach a topic from first principles + tiny exercises
--   <leader>alr  mentor review of the current file + a practice task
--   <leader>alp  pick the AI provider (claude / opencode)
-- Default provider is Claude: opens the `claude` CLI in a split, seeded with
-- the prompt, so you can keep asking for hints. OpenCode routes via its TUI.
-- ============================================================================

vim.g.learn_provider = vim.g.learn_provider or "claude"

-- send a fully-formed prompt to the active provider
local function send(prompt)
  if vim.g.learn_provider == "opencode" then
    local ok, oc = pcall(require, "opencode")
    if not ok then
      vim.notify("opencode.nvim not available", vim.log.levels.WARN)
      return
    end
    oc.prompt(prompt)
  else -- claude (default): interactive CLI in a right split, seeded with prompt
    if vim.fn.executable("claude") == 0 then
      vim.notify("claude CLI not found in PATH", vim.log.levels.WARN)
      return
    end
    vim.cmd("botright vsplit")
    vim.cmd("vertical resize " .. math.max(60, math.floor(vim.o.columns * 0.42)))
    vim.cmd("terminal claude " .. vim.fn.shellescape(prompt))
    vim.cmd("startinsert")
  end
end

-- current buffer language (captured before any split is opened)
local function lang()
  local ft = vim.bo.filetype
  return (ft ~= nil and ft ~= "") and ft or "programming"
end

local map = vim.keymap.set

-- one-key: generate practice exercises
map("n", "<leader>ale", function()
  local l = lang()
  vim.ui.input({ prompt = "Exercises · topic (blank = " .. l .. " basics): " }, function(topic)
    if topic == nil then return end
    local subject = (topic ~= "") and topic or (l .. " fundamentals")
    send(([[You are a strict but encouraging %s tutor. Generate 5 progressively harder
practice exercises on: %s. For each: a clear problem statement, expected input/output,
and a difficulty tag (easy/medium/hard). Do NOT reveal solutions yet — I will attempt
them first. After listing them, ask whether I want a hint or the full solution.]]):format(l, subject))
  end)
end, { desc = "Learn: exercises" })

-- one-key: learn a topic from scratch
map("n", "<leader>alt", function()
  local l = lang()
  vim.ui.input({ prompt = "Teach me · topic: " }, function(topic)
    if not topic or topic == "" then return end
    send(([[You are a friendly %s teacher. Teach me "%s" from first principles:
a one-paragraph intuition, one minimal runnable example, the two most common pitfalls,
then 3 tiny exercises (problems only; hide solutions until I ask).]]):format(l, topic))
  end)
end, { desc = "Learn: teach a topic" })

-- one-key: mentor review of the current file
map("n", "<leader>alr", function()
  local path = vim.fn.expand("%:p")
  if path == "" then
    vim.notify("No file to review", vim.log.levels.WARN)
    return
  end
  send(([[Act as a senior %s mentor. Read the file `%s` and: (1) explain what it does,
(2) point out idioms and patterns worth learning, (3) propose ONE small refactoring
exercise for me to practice. Be concise and encouraging.]]):format(lang(), path))
end, { desc = "Learn: mentor review (file)" })

-- switch provider
map("n", "<leader>alp", function()
  vim.ui.select({ "claude", "opencode" }, {
    prompt = "AI provider for Learn (current: " .. vim.g.learn_provider .. ")",
  }, function(choice)
    if choice then
      vim.g.learn_provider = choice
      vim.notify("Learn provider → " .. choice, vim.log.levels.INFO)
    end
  end)
end, { desc = "Learn: pick provider" })
