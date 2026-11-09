-- Adapt the legacy progress component to Neovim's LspProgress event. Keep the
-- native handler intact so other LSP progress consumers continue to receive it.
local Progress = require("lualine.components.lsp_progress")
local register_progress = Progress.register_progress

function Progress:register_progress()
  local handler = vim.lsp.handlers["$/progress"]
  register_progress(self)
  vim.lsp.handlers["$/progress"] = handler

  vim.api.nvim_create_autocmd("LspProgress", {
    group = vim.api.nvim_create_augroup("ghostline_progress", { clear = true }),
    callback = function(event)
      local data = event.data
      local value = data.params.value
      if type(value) == "table" and value.kind and vim.lsp.get_client_by_id(data.client_id) then
        self.progress_callback(nil, data.params, { client_id = data.client_id })
      end
    end,
  })
end

-- Advance with statusline refreshes instead of allocating an unclosed timer
-- each time lualine rebuilds its components after a colorscheme change.
function Progress:setup_spinner()
  self.spinner = { symbol = self.options.spinner_symbols[1] }
end

function Progress:update_status()
  if self.spinner then
    local tick = math.floor(vim.uv.hrtime() / (self.options.timer.spinner * 1e6))
    self.spinner.symbol = self.options.spinner_symbols[tick % #self.options.spinner_symbols + 1]
  end
  self:update_progress()
  return self.progress_message
end

return Progress
