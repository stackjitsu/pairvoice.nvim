local config = require('pairvoice.config')

local M = {}
local active_playback

local function tmp(ext)
  return vim.fn.tempname() .. ext
end

local function api_key(cfg)
  return cfg.api_key or vim.env[cfg.api_key_env or 'FISH_API_KEY']
end

function M.is_available()
  return vim.fn.executable('curl') == 1 and (vim.fn.executable('mpv') == 1 or vim.fn.executable('ffplay') == 1)
end

local function play_file(path, callback)
  local cmd
  if vim.fn.executable('mpv') == 1 then
    cmd = { 'mpv', '--really-quiet', '--no-video', path }
  else
    cmd = { 'ffplay', '-nodisp', '-autoexit', '-loglevel', 'error', path }
  end
  active_playback = vim.system(cmd, { text = true }, function(result)
    pcall(vim.fn.delete, path)
    if callback then
      vim.schedule(function()
        if result.code == 0 then
          callback(nil, result)
        else
          callback(result.stderr or ('audio player exited ' .. result.code), nil)
        end
      end)
    end
  end)
  return active_playback
end

function M.say(text, _opts, callback)
  local cfg = config.get().voice.fish or {}
  local key = api_key(cfg)
  if not key or key == '' then
    if callback then callback('FISH_API_KEY is not set') end
    return nil
  end
  if vim.fn.executable('curl') ~= 1 then
    if callback then callback('curl executable not found') end
    return nil
  end

  local format = cfg.format or 'mp3'
  local body_path = tmp('.json')
  local audio_path = tmp('.' .. format)
  local body = {
    text = text,
    format = format,
  }
  if cfg.reference_id and cfg.reference_id ~= '' then
    body.reference_id = cfg.reference_id
  end
  if cfg.normalize ~= nil then body.normalize = cfg.normalize end
  if cfg.latency ~= nil then body.latency = cfg.latency end
  vim.fn.writefile({ vim.json.encode(body) }, body_path)

  local curl_cmd = {
    'curl', '--fail', '--silent', '--show-error',
    cfg.url or 'https://api.fish.audio/v1/tts',
    '-H', 'Authorization: Bearer ' .. key,
    '-H', 'Content-Type: application/json',
    '-H', 'model: ' .. (cfg.model or 's2.1-pro-free'),
    '--data-binary', '@' .. body_path,
    '--output', audio_path,
  }

  return vim.system(curl_cmd, { text = true }, function(result)
    pcall(vim.fn.delete, body_path)
    if result.code ~= 0 then
      pcall(vim.fn.delete, audio_path)
      if callback then
        vim.schedule(function()
          callback(result.stderr or ('fish tts exited ' .. result.code), nil)
        end)
      end
      return
    end
    play_file(audio_path, callback)
  end)
end

function M.stop(job)
  if active_playback and active_playback.kill then
    pcall(function() active_playback:kill(15) end)
  end
  if job and job.kill then
    pcall(function() job:kill(15) end)
  end
end

return M
