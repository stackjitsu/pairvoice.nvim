local M = {}

local function strip_comment_prefix(line)
  return line:gsub('^%s*[/%-%-%#;%*]+%s*', '')
end

function M.parse_ai_comment(line)
  local stripped = strip_comment_prefix(line or '')
  local start = stripped:find('@ai', 1, true)
  if not start then
    return nil
  end
  local instruction = vim.trim(stripped:sub(start + 3))
  instruction = instruction:gsub('^[:%.]%s*', '')
  local mode = 'alert'
  local lowered = instruction:lower()
  if lowered:match('^deep[%s:]') or lowered:match('^brainstorm[%s:]') or lowered:match('^design[%s:]') or lowered:match('^discuss[%s:]') then
    mode = 'deep'
  end
  return {
    raw = line,
    instruction = instruction ~= '' and instruction or 'review this',
    mode = mode,
  }
end

function M.find_nearest(bufnr, cursor_line)
  bufnr = bufnr or 0
  local line_count = vim.api.nvim_buf_line_count(bufnr)
  cursor_line = cursor_line or vim.api.nvim_win_get_cursor(0)[1]
  local max_distance = math.max(line_count, 1)

  for distance = 0, max_distance do
    local up = cursor_line - distance
    if up >= 1 then
      local parsed = M.parse_ai_comment(vim.api.nvim_buf_get_lines(bufnr, up - 1, up, false)[1])
      if parsed then
        parsed.line = up
        return parsed
      end
    end

    local down = cursor_line + distance
    if distance > 0 and down <= line_count then
      local parsed = M.parse_ai_comment(vim.api.nvim_buf_get_lines(bufnr, down - 1, down, false)[1])
      if parsed then
        parsed.line = down
        return parsed
      end
    end
  end

  return nil
end

return M
