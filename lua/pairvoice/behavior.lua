local config = require('pairvoice.config')
local state = require('pairvoice.state')

local M = {}

local rank = { none = 0, low = 1, medium = 2, high = 3 }

local function normalize_key(review)
  local text = (review.spoken ~= '' and review.spoken or review.details):lower()
  text = text:gsub('%s+', ' '):gsub('[^%w%s%.]', '')
  return vim.trim(text)
end

function M.should_speak(event, review)
  local cfg = config.get()
  state.prune(cfg.behavior.duplicate_window_ms)

  if not state.voice_enabled then
    return false, 'voice disabled'
  end
  if state.muted_until and state.now_ms() < state.muted_until then
    return false, 'muted'
  end
  local mode = review.mode or 'alert'
  local proactive = event ~= 'explicit'

  if proactive and mode == 'deep' then
    return false, 'deep requests must be explicit'
  end
  if not review.should_speak then
    return false, 'model chose silence'
  end
  if not review.spoken or review.spoken == '' then
    return false, 'empty spoken text'
  end
  local max_words = mode == 'deep' and cfg.behavior.deep_max_spoken_words or cfg.behavior.max_spoken_words
  if review.spoken_word_count and review.spoken_word_count > max_words then
    return false, 'spoken text too long'
  end

  local min_conf = proactive and cfg.behavior.proactive_confidence or cfg.behavior.explicit_confidence
  if review.confidence < min_conf then
    return false, 'low confidence'
  end
  if proactive and rank[review.priority] < rank.medium then
    return false, 'low priority'
  end
  if proactive and #review.evidence == 0 then
    return false, 'missing evidence'
  end

  local now = state.now_ms()
  if proactive and state.last_spoken_at > 0 and (now - state.last_spoken_at) < cfg.behavior.global_cooldown_ms then
    return false, 'cooldown'
  end

  local key = normalize_key(review)
  if key ~= '' and state.has_recent_warning(key, cfg.behavior.duplicate_window_ms) then
    return false, 'duplicate'
  end

  return true, key
end

function M.mark_spoken(review, key)
  state.last_spoken = review.spoken
  state.last_spoken_at = state.now_ms()
  if key and key ~= '' then
    state.remember_warning(key)
  end
end

return M
