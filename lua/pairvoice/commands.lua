local context = require('pairvoice.context')
local prompt = require('pairvoice.prompt')
local providers = require('pairvoice.providers')
local schema = require('pairvoice.schema')
local behavior = require('pairvoice.behavior')
local voice = require('pairvoice.voice')
local float = require('pairvoice.ui.float')
local config = require('pairvoice.config')

local M = {}

local function handle_response(event, raw)
  local cfg = config.get()
  local review, err = schema.validate(raw, { max_spoken_words = cfg.behavior.max_spoken_words })
  if not review then
    vim.notify('PairVoice: invalid provider response: ' .. err, vim.log.levels.ERROR)
    return
  end

  local ok_to_speak, reason_or_key = behavior.should_speak(event, review)
  float.show(review, { reason = ok_to_speak and 'speaking' or reason_or_key })

  if ok_to_speak then
    voice.say(review.spoken, {}, function(err2)
      if err2 then
        vim.notify('PairVoice voice error: ' .. tostring(err2), vim.log.levels.WARN)
      end
    end)
    behavior.mark_spoken(review, reason_or_key)
  end
end

local function run(kind)
  local ctx = context.collect(kind)
  if kind == 'explicit' and not ctx.ai_comment then
    vim.notify('PairVoice: no @ai comment found near cursor; using generic review request', vim.log.levels.INFO)
  end
  local p = prompt.build(ctx)
  vim.notify('PairVoice: asking provider...', vim.log.levels.INFO)
  providers.ask(p, {}, function(err, raw)
    if err then
      vim.notify('PairVoice provider error: ' .. tostring(err), vim.log.levels.ERROR)
      return
    end
    handle_response(kind, raw)
  end)
end

function M.ask()
  run('explicit')
end

function M.review_now()
  run('proactive')
end

return M
