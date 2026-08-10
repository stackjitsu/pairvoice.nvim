local config = require('pairvoice.config')

local M = {}

local function args_for(text)
  local cfg = config.get().voice.speech_dispatcher or {}
  local args = { 'spd-say', '-N', cfg.application_name or 'PairVoice' }
  if cfg.wait then
    table.insert(args, '-w')
  end
  if cfg.rate then
    table.insert(args, '-r')
    table.insert(args, tostring(cfg.rate))
  end
  if cfg.pitch then
    table.insert(args, '-p')
    table.insert(args, tostring(cfg.pitch))
  end
  if cfg.volume then
    table.insert(args, '-i')
    table.insert(args, tostring(cfg.volume))
  end
  if cfg.voice_type then
    table.insert(args, '-t')
    table.insert(args, cfg.voice_type)
  end
  if cfg.output_module then
    table.insert(args, '-o')
    table.insert(args, cfg.output_module)
  end
  table.insert(args, text)
  return args
end

function M.is_available()
  return vim.fn.executable('spd-say') == 1
end

function M.say(text, _opts, callback)
  if not M.is_available() then
    if callback then callback('spd-say executable not found') end
    return nil
  end
  return vim.system(args_for(text), { text = true }, function(result)
    if callback then
      vim.schedule(function()
        if result.code == 0 then
          callback(nil, result)
        else
          callback(result.stderr or ('spd-say exited ' .. result.code), nil)
        end
      end)
    end
  end)
end

function M.stop(_job)
  if M.is_available() then
    vim.system({ 'spd-say', '-C' }, { text = true }, function() end)
  end
end

return M
