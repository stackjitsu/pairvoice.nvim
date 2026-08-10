local M = {}

function M.show(review, meta)
  meta = meta or {}
  local lines = {}
  table.insert(lines, '# PairVoice')
  table.insert(lines, '')
  table.insert(lines, ('Mode: `%s`  Priority: `%s`  Confidence: `%.2f`'):format(review.mode or 'alert', review.priority or 'none', review.confidence or 0))
  if meta.reason then
    table.insert(lines, ('Voice: `%s`'):format(meta.reason))
  end
  if review.spoken and review.spoken ~= '' then
    table.insert(lines, '')
    table.insert(lines, '## Spoken')
    table.insert(lines, review.spoken)
  end
  if review.details and review.details ~= '' then
    table.insert(lines, '')
    table.insert(lines, '## Details')
    vim.list_extend(lines, vim.split(review.details, '\n', { plain = true }))
  end
  if review.suggestion and review.suggestion ~= '' then
    table.insert(lines, '')
    table.insert(lines, '## Suggestion')
    vim.list_extend(lines, vim.split(review.suggestion, '\n', { plain = true }))
  end
  if review.evidence and #review.evidence > 0 then
    table.insert(lines, '')
    table.insert(lines, '## Evidence')
    for _, e in ipairs(review.evidence) do
      table.insert(lines, ('- line %s: %s'):format(tostring(e.line or '?'), tostring(e.reason or '')))
    end
  end

  local buf = vim.api.nvim_create_buf(false, true)
  vim.bo[buf].filetype = 'markdown'
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false

  local width = math.min(84, math.floor(vim.o.columns * 0.8))
  local height = math.min(#lines + 2, math.floor(vim.o.lines * 0.7))
  local win = vim.api.nvim_open_win(buf, true, {
    relative = 'editor',
    width = width,
    height = height,
    row = math.floor((vim.o.lines - height) / 2),
    col = math.floor((vim.o.columns - width) / 2),
    style = 'minimal',
    border = 'rounded',
    title = ' PairVoice ',
  })
  vim.keymap.set('n', 'q', function()
    if vim.api.nvim_win_is_valid(win) then
      vim.api.nvim_win_close(win, true)
    end
  end, { buffer = buf, nowait = true })
  return buf, win
end

return M
