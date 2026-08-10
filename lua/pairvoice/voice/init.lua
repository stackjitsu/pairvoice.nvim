local config = require('pairvoice.config')

local M = {}
local active

function M.say(text, opts, callback)
  opts = opts or {}
  local cfg = config.get()
  if cfg.voice.enabled == false and not opts.force then
    if callback then callback(nil, nil) end
    return nil
  end
  local backend_name = cfg.voice.backend or 'shell'
  local backend = require('pairvoice.voice.' .. backend_name)
  active = backend.say(text, opts, callback or function() end)
  return active
end

function M.stop()
  local cfg = config.get()
  local backend = require('pairvoice.voice.' .. (cfg.voice.backend or 'shell'))
  if backend.stop then
    backend.stop(active)
  elseif active and active.kill then
    pcall(function() active:kill(15) end)
  end
end

return M
