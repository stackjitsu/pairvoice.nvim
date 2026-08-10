local config = require('pairvoice.config')
local parser = require('pairvoice.parser')
local lsp = require('pairvoice.lsp')
local ts = require('pairvoice.treesitter')

local M = {}

local function buffer_sample(bufnr, max_lines)
  local line_count = vim.api.nvim_buf_line_count(bufnr)
  local end_line = math.min(line_count, max_lines)
  local lines = vim.api.nvim_buf_get_lines(bufnr, 0, end_line, false)
  return table.concat(lines, '\n'), line_count > end_line
end

function M.collect(kind)
  local cfg = config.get()
  local bufnr = vim.api.nvim_get_current_buf()
  local cursor = vim.api.nvim_win_get_cursor(0)
  local buffer_text, truncated = buffer_sample(bufnr, cfg.context.max_buffer_lines)
  local ai_comment = parser.find_nearest(bufnr, cursor[1])
  local current_node = ts.current_node_context(bufnr, cfg.context.max_function_lines)

  return {
    kind = kind or 'explicit',
    voice_mode = ai_comment and ai_comment.mode or 'alert',
    file_path = vim.api.nvim_buf_get_name(bufnr),
    filetype = vim.bo[bufnr].filetype,
    cursor = { line = cursor[1], col = cursor[2] + 1 },
    ai_comment = ai_comment,
    current_node = current_node,
    lsp_clients = lsp.clients(bufnr),
    diagnostics = lsp.diagnostics(bufnr, cfg.context.diagnostic_limit),
    buffer = {
      text = buffer_text,
      truncated = truncated,
      line_count = vim.api.nvim_buf_line_count(bufnr),
    },
  }
end

return M
