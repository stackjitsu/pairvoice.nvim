local config = require('pairvoice.config')

local M = {}

local function plugin_root()
  local source = debug.getinfo(1, 'S').source:sub(2)
  return vim.fn.fnamemodify(source, ':h:h:h')
end

local function read_prompt(kind)
  local cfg = config.get()
  local rel = kind == 'proactive' and cfg.prompts.proactive or cfg.prompts.explicit
  local path = plugin_root() .. '/' .. rel
  local ok, lines = pcall(vim.fn.readfile, path)
  if not ok then
    return ''
  end
  return table.concat(lines, '\n')
end

function M.build(ctx)
  local kind = ctx.kind == 'proactive' and 'proactive' or 'explicit'
  local system = read_prompt(kind)
  local payload = vim.json.encode(ctx)
  return table.concat({
    system,
    '',
    'Neovim context JSON:',
    payload,
    '',
    'Return strict JSON only. No markdown fences.',
  }, '\n')
end

return M
