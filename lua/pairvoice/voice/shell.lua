local config = require('pairvoice.config')

local M = {}

local function build_command(template, text)
  local escaped = vim.fn.shellescape(text)
  return (template or ''):gsub('{text}', escaped)
end

function M.say(text, _opts, callback)
  local cfg = config.get()
  local command = build_command(cfg.voice.command, text)
  if command == '' then
    if callback then callback('voice command is not configured') end
    return nil
  end
  return vim.system({ 'sh', '-lc', command }, { text = true }, function(result)
    if callback then
      vim.schedule(function()
        if result.code == 0 then
          callback(nil, result)
        else
          callback(result.stderr or ('voice exited ' .. result.code), nil)
        end
      end)
    end
  end)
end

function M.stop(job)
  if job and job.kill then
    pcall(function() job:kill(15) end)
  end
end

return M
