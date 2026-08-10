local config = require('pairvoice.config')

local M = {}
local active_playback

local function tmp(ext)
  return vim.fn.tempname() .. ext
end

local function api_key(cfg)
  return cfg.api_key or vim.env[cfg.api_key_env or 'DEEPGRAM_API_KEY']
end

function M.is_available()
  return vim.fn.executable('curl') == 1 and (vim.fn.executable('mpv') == 1 or vim.fn.executable('ffplay') == 1)
end

local function play_file(path, audio_cfg, callback)
  audio_cfg = audio_cfg or {}
  local cmd
  if audio_cfg.container == 'none' and audio_cfg.encoding == 'linear16' then
    cmd = {
      'ffplay', '-nodisp', '-autoexit', '-loglevel', 'error',
      '-f', 's16le',
      '-ar', tostring(audio_cfg.sample_rate or 24000),
      '-ac', tostring(audio_cfg.channels or 1),
      path,
    }
  elseif vim.fn.executable('mpv') == 1 then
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

local function build_url(cfg)
  local url = cfg.url or 'https://api.deepgram.com/v1/speak'
  local query = {}
  if cfg.model then
    table.insert(query, 'model=' .. vim.uri_encode(cfg.model))
  end
  if cfg.encoding then
    table.insert(query, 'encoding=' .. vim.uri_encode(cfg.encoding))
  end
  if cfg.sample_rate then
    table.insert(query, 'sample_rate=' .. vim.uri_encode(tostring(cfg.sample_rate)))
  end
  if cfg.container then
    table.insert(query, 'container=' .. vim.uri_encode(cfg.container))
  end
  if #query > 0 then
    return url .. '?' .. table.concat(query, '&')
  end
  return url
end

function M.say(text, _opts, callback)
  local cfg = config.get().voice.deepgram or {}
  local key = api_key(cfg)
  if not key or key == '' then
    if callback then callback('DEEPGRAM_API_KEY is not set') end
    return nil
  end
  if vim.fn.executable('curl') ~= 1 then
    if callback then callback('curl executable not found') end
    return nil
  end

  local ext = cfg.file_extension or ((cfg.container == 'none' and cfg.encoding == 'linear16') and '.raw' or '.mp3')
  local body_path = tmp('.json')
  local audio_path = tmp(ext)
  vim.fn.writefile({ vim.json.encode({ text = text }) }, body_path)

  local curl_cmd = {
    'curl', '--fail', '--silent', '--show-error',
    build_url(cfg),
    '-H', 'Authorization: Token ' .. key,
    '-H', 'Content-Type: application/json',
    '--data-binary', '@' .. body_path,
    '--output', audio_path,
  }

  return vim.system(curl_cmd, { text = true }, function(result)
    pcall(vim.fn.delete, body_path)
    if result.code ~= 0 then
      pcall(vim.fn.delete, audio_path)
      if callback then
        vim.schedule(function()
          callback(result.stderr or ('deepgram tts exited ' .. result.code), nil)
        end)
      end
      return
    end
    play_file(audio_path, cfg, callback)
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
