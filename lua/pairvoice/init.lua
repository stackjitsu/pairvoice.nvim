local config = require('pairvoice.config')
local state = require('pairvoice.state')

local M = {}

function M.setup(opts)
  local cfg = config.setup(opts)
  state.voice_enabled = cfg.voice.enabled ~= false
end

function M.voice_on()
  state.voice_enabled = true
  vim.notify('PairVoice: voice on', vim.log.levels.INFO)
end

function M.voice_off()
  state.voice_enabled = false
  vim.notify('PairVoice: voice off', vim.log.levels.INFO)
end

function M.repeat_last()
  if not state.last_spoken or state.last_spoken == '' then
    vim.notify('PairVoice: nothing to repeat', vim.log.levels.WARN)
    return
  end
  require('pairvoice.voice').say(state.last_spoken, { force = true })
end

return M
