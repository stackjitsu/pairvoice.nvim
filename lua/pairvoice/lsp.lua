local M = {}

local severities = {
  [vim.diagnostic.severity.ERROR] = 'ERROR',
  [vim.diagnostic.severity.WARN] = 'WARN',
  [vim.diagnostic.severity.INFO] = 'INFO',
  [vim.diagnostic.severity.HINT] = 'HINT',
}

function M.clients(bufnr)
  local out = {}
  for _, client in ipairs(vim.lsp.get_clients({ bufnr = bufnr })) do
    table.insert(out, client.name)
  end
  return out
end

function M.diagnostics(bufnr, limit)
  local out = {}
  for _, d in ipairs(vim.diagnostic.get(bufnr)) do
    table.insert(out, {
      line = d.lnum + 1,
      col = d.col + 1,
      severity = severities[d.severity] or tostring(d.severity),
      source = d.source,
      message = d.message,
      code = d.code,
    })
    if limit and #out >= limit then
      break
    end
  end
  return out
end

return M
