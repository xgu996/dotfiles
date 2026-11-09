-- C/C++ include 卫生:补齐遗漏的 #include、删掉没用的,然后交给 clang-format 排序
--
-- 为什么需要这个:clangd 的 include-cleaner 会诊断出「用了某个符号却没直接
-- include 它的头」(missing-includes)和「include 了却没用」(unused-includes),
-- 每条都自带 code action。但 nvim 内置的 vim.lsp.buf.code_action 只看**光标处**
-- 那一条,而遗漏的 include 往往散落在整个文件。这里一次性把全缓冲区的都收上来、
-- 一起应用,再跑格式化把 include 放回 Google 顺序里。
--
-- 前提(缺一不可):
--   · Diagnostics.MissingIncludes / UnusedIncludes 开着 —— 现在全局 clangd 配置
--     (dotfiles/clangd/config.yaml)里就开了,不再要求每个项目根自带 .clangd;
--   · clangd 已 attach(见 config/lsp.lua)。
--
-- 注意:这两类诊断是 warning 级的,config/lsp.lua 现在行内显示到 WARN,所以它们
-- 会直接出现在屏幕上。嫌吵的话过滤掉 code 为 missing-includes/unused-includes
-- 的那两条即可,本模块走 vim.diagnostic.get(),不受显示过滤影响。

local M = {}

local CLEANER_CODES = {
  ["missing-includes"] = "缺失",
  ["unused-includes"] = "多余",
}

--- 该缓冲区里所有 include-cleaner 诊断,转回 LSP 形态(code action 的 context 要用)。
local function cleaner_diagnostics(bufnr)
  local out = {}
  for _, d in ipairs(vim.diagnostic.get(bufnr)) do
    local lsp = d.user_data and d.user_data.lsp
    if lsp and CLEANER_CODES[tostring(lsp.code)] then
      table.insert(out, lsp)
    end
  end
  return out
end

--- 把一个 code action 里属于本缓冲区的 TextEdit 抽出来。
local function edits_for_buffer(action, uri)
  local edit = action.edit
  if not edit then
    return {}
  end
  if edit.changes and edit.changes[uri] then
    return edit.changes[uri]
  end
  local out = {}
  for _, change in ipairs(edit.documentChanges or {}) do
    if change.textDocument and change.textDocument.uri == uri then
      vim.list_extend(out, change.edits or {})
    end
  end
  return out
end

--- 补齐/清理 include,完成后可选地跑格式化。
---@param bufnr integer|nil
---@param opts table|nil  { format = boolean, quiet = boolean }
function M.organize(bufnr, opts)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  opts = opts or {}

  local clients = vim.lsp.get_clients({ bufnr = bufnr, name = "clangd" })
  if #clients == 0 then
    if not opts.quiet then
      vim.notify("clangd 没有 attach 到这个缓冲区", vim.log.levels.WARN)
    end
    return
  end
  local client = clients[1]

  local diagnostics = cleaner_diagnostics(bufnr)
  if #diagnostics == 0 then
    if opts.format then
      require("conform").format({ bufnr = bufnr, lsp_fallback = true })
    end
    if not opts.quiet then
      vim.notify("include 已经是干净的", vim.log.levels.INFO)
    end
    return
  end

  -- 一次请求覆盖整个文件:把所有 cleaner 诊断塞进 context,range 取全缓冲区。
  -- 逐条请求也行,但每应用一次行号就偏移一次,反而更容易出错。
  local last = vim.api.nvim_buf_line_count(bufnr)
  local params = {
    textDocument = vim.lsp.util.make_text_document_params(bufnr),
    range = {
      start = { line = 0, character = 0 },
      ["end"] = { line = math.max(last - 1, 0), character = 0 },
    },
    context = { diagnostics = diagnostics, only = { "quickfix" } },
  }

  client:request("textDocument/codeAction", params, function(err, actions)
    if err or not actions or #actions == 0 then
      if not opts.quiet then
        vim.notify("clangd 没给出可应用的 include 修复", vim.log.levels.WARN)
      end
      return
    end

    local uri = vim.uri_from_bufnr(bufnr)
    local all, added, removed = {}, 0, 0

    for _, action in ipairs(actions) do
      local title = action.title or ""
      -- clangd 的标题形如 `#include "foo.h"` / `remove #include <bar>`
      local is_add = title:match("^#include")
      local is_remove = title:lower():match("^remove")
      if is_add or is_remove then
        local edits = edits_for_buffer(action, uri)
        if #edits > 0 then
          vim.list_extend(all, edits)
          if is_add then
            added = added + 1
          else
            removed = removed + 1
          end
        end
      end
    end

    if #all == 0 then
      if not opts.quiet then
        vim.notify("clangd 报了问题但没给出编辑", vim.log.levels.WARN)
      end
      return
    end

    -- apply_text_edits 内部会按位置倒序应用,所以多条插入不会互相打乱行号。
    vim.lsp.util.apply_text_edits(all, bufnr, client.offset_encoding)

    if opts.format ~= false then
      require("conform").format({ bufnr = bufnr, lsp_fallback = true })
    end

    if not opts.quiet then
      vim.notify(
        string.format("include:补齐 %d 条,删除 %d 条,已重新排序", added, removed),
        vim.log.levels.INFO
      )
    end
  end, bufnr)
end

-- ============================================================================
-- 命令与快捷键
-- ============================================================================

vim.api.nvim_create_user_command("CppOrganizeIncludes", function()
  M.organize()
end, { desc = "补齐/清理 #include 并按 Google 顺序重排" })

-- 只想看看有哪些 include 问题(因为全局诊断被过滤成只显示 ERROR,平时看不见)
vim.api.nvim_create_user_command("CppIncludeDiagnostics", function()
  local diags = cleaner_diagnostics(0)
  if #diags == 0 then
    vim.notify("include 已经是干净的", vim.log.levels.INFO)
    return
  end
  local lines = {}
  for _, d in ipairs(diags) do
    table.insert(
      lines,
      string.format(
        "  %-4s L%d  %s",
        CLEANER_CODES[tostring(d.code)],
        (d.range.start.line or 0) + 1,
        (d.message or ""):gsub("\n.*", "")
      )
    )
  end
  vim.notify(("include 问题 %d 条:\n"):format(#diags) .. table.concat(lines, "\n"))
end, { desc = "列出 clangd 的 include-cleaner 诊断" })

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("cpp_includes", { clear = true }),
  pattern = { "c", "cpp", "objc", "objcpp", "cuda" },
  callback = function(event)
    vim.keymap.set("n", "<leader>ci", function()
      M.organize(event.buf)
    end, { buffer = event.buf, desc = "Organize #includes (clangd + clang-format)" })
    vim.keymap.set("n", "<leader>cI", "<Cmd>CppIncludeDiagnostics<CR>",
      { buffer = event.buf, desc = "List include-cleaner diagnostics" })
  end,
})

return M
