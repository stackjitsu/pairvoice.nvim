local M = {
  voice_enabled = true,
  muted_until = nil,
  last_spoken = nil,
  last_spoken_at = 0,
  recent_warnings = {},
  last_review_hash = nil,
  active_provider_job = nil,
}

function M.now_ms()
  return math.floor(vim.loop.hrtime() / 1000000)
end

function M.remember_warning(key)
  M.recent_warnings[key] = M.now_ms()
end

function M.has_recent_warning(key, window_ms)
  local at = M.recent_warnings[key]
  return at ~= nil and (M.now_ms() - at) < window_ms
end

function M.prune(window_ms)
  local now = M.now_ms()
  for key, at in pairs(M.recent_warnings) do
    if now - at > window_ms then
      M.recent_warnings[key] = nil
    end
  end
end

return M
