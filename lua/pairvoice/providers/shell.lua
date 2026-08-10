local config = require('pairvoice.config')

local M = {}

function M.ask(prompt, opts, callback)
  local cfg = config.get()
  local pcfg = vim.tbl_deep_extend('force', cfg.providers.shell or {}, opts or {})
  if not pcfg.command or pcfg.command == '' then
    vim.schedule(function()
      callback('shell provider command is not configured', nil)
    end)
    return nil
  end

  local done = false
  local timer
  local cmd = { 'sh', '-lc', pcfg.command }
  local job = vim.system(cmd, { text = true, stdin = prompt }, function(result)
    if done then
      return
    end
    done = true
    if timer then
      timer:stop()
      timer:close()
    end
    vim.schedule(function()
      if result.code ~= 0 then
        callback((result.stderr or '') ~= '' and result.stderr or ('provider exited ' .. result.code), nil)
      else
        callback(nil, result.stdout or '')
      end
    end)
  end)

  if pcfg.timeout_ms then
    timer = vim.loop.new_timer()
    timer:start(pcfg.timeout_ms, 0, function()
      if done then return end
      done = true
      pcall(function() job:kill(15) end)
      vim.schedule(function()
        callback('provider timed out', nil)
      end)
    end)
  end

  return job
end

return M
