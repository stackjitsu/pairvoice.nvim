local config = require('pairvoice.config')

local M = {}

function M.current()
  local cfg = config.get()
  local name = cfg.provider
  local ok, provider = pcall(require, 'pairvoice.providers.' .. name)
  if not ok then
    error('PairVoice provider not found: ' .. tostring(name))
  end
  return provider
end

function M.ask(prompt, opts, callback)
  return M.current().ask(prompt, opts or {}, callback)
end

return M
