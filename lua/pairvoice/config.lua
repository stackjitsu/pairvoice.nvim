local M = {}

M.defaults = {
  provider = 'shell',
  providers = {
    shell = {
      command = nil,
      timeout_ms = 15000,
    },
  },
  voice = {
    enabled = true,
    backend = 'speech_dispatcher',
    command = 'spd-say -- {text}',
    timeout_ms = 10000,
    speech_dispatcher = {
      application_name = 'PairVoice',
      rate = 5,
      pitch = 0,
      volume = 0,
      voice_type = nil,
      output_module = nil,
      wait = false,
    },
    openai = {
      api_key_env = 'OPENAI_API_KEY',
      model = 'gpt-4o-mini-tts',
      voice = 'alloy',
      response_format = 'mp3',
      speed = 1.05,
    },
    deepgram = {
      api_key_env = 'DEEPGRAM_API_KEY',
      url = 'https://api.deepgram.com/v1/speak',
      model = 'aura-2-odysseus-en',
      encoding = 'linear16',
      sample_rate = 24000,
      container = 'none',
      channels = 1,
      file_extension = '.raw',
    },
    fish = {
      api_key_env = 'FISH_API_KEY',
      url = 'https://api.fish.audio/v1/tts',
      model = 's2.1-pro-free',
      reference_id = nil,
      format = 'mp3',
    },
  },
  behavior = {
    proactive_confidence = 0.75,
    explicit_confidence = 0.0,
    max_spoken_words = 25,
    deep_max_spoken_words = 220,
    global_cooldown_ms = 20000,
    duplicate_window_ms = 30 * 60 * 1000,
  },
  context = {
    max_buffer_lines = 400,
    max_function_lines = 160,
    diagnostic_limit = 30,
  },
  prompts = {
    proactive = 'prompts/proactive_review.md',
    explicit = 'prompts/explicit_comment.md',
  },
}

M.options = vim.deepcopy(M.defaults)

function M.setup(opts)
  M.options = vim.tbl_deep_extend('force', vim.deepcopy(M.defaults), opts or {})
  return M.options
end

function M.get()
  return M.options
end

return M
