local M = {}

local priorities = { none = true, low = true, medium = true, high = true }

local function word_count(text)
  local n = 0
  for _ in tostring(text or ''):gmatch('%S+') do
    n = n + 1
  end
  return n
end

local function extract_json(text)
  text = vim.trim(text or '')
  text = text:gsub('^```json%s*', ''):gsub('^```%s*', ''):gsub('%s*```$', '')
  local first = text:find('{', 1, true)
  local last = text:match('^.*()};?%s*$') or text:match('^.*()}%s*$')
  if first and last then
    return text:sub(first, last)
  end
  return text
end

function M.validate(raw, opts)
  opts = opts or {}
  local json_text = type(raw) == 'string' and extract_json(raw) or raw
  local ok, decoded = pcall(function()
    if type(json_text) == 'string' then
      return vim.json.decode(json_text)
    end
    return json_text
  end)
  if not ok or type(decoded) ~= 'table' then
    return nil, 'invalid json'
  end

  local r = decoded
  if type(r.should_speak) ~= 'boolean' then
    return nil, 'should_speak must be boolean'
  end
  if r.mode ~= nil and r.mode ~= 'alert' and r.mode ~= 'deep' then
    return nil, 'invalid mode'
  end
  r.mode = r.mode or 'alert'
  if not priorities[r.priority] then
    return nil, 'invalid priority'
  end
  if type(r.confidence) ~= 'number' then
    return nil, 'confidence must be number'
  end
  r.spoken_summary = tostring(r.spoken_summary or '')
  r.spoken_full = tostring(r.spoken_full or '')
  r.spoken = tostring(r.spoken or '')
  if r.spoken == '' then
    r.spoken = r.mode == 'deep' and r.spoken_full or r.spoken_summary
  end
  if r.spoken == '' then
    r.spoken = r.spoken_summary ~= '' and r.spoken_summary or r.spoken_full
  end
  r.details = tostring(r.details or '')
  r.suggestion = tostring(r.suggestion or '')
  if r.evidence == nil then
    r.evidence = {}
  end
  if type(r.evidence) ~= 'table' then
    return nil, 'evidence must be array'
  end
  r.spoken_word_count = word_count(r.spoken)
  if opts.max_spoken_words and r.spoken_word_count > opts.max_spoken_words then
    r.should_speak = false
  end
  return r, nil
end

return M
