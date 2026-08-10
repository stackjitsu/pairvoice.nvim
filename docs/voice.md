# Voice Strategy

Speech quality matters more than raw TTS availability. Robotic voices make the system feel like an alert daemon instead of a pair programmer.

## Backend tiers

1. **Neural cloud TTS**: best feel, network/API latency.
   - Deepgram Aura backend exists.
   - Fish Audio S2.1 Pro Free backend exists.
   - OpenAI TTS backend exists.
   - Future: ElevenLabs, Cartesia.
2. **Neural local TTS**: best privacy/latency balance if installed.
   - Future: Kokoro/Piper-compatible shell backend.
3. **Speech Dispatcher / espeak**: fast fallback, low quality.

## Current recommendation

Use `voice.backend = 'deepgram'` for the product voice while we prototype behavior. Use `voice.backend = 'fish'` to evaluate Fish Audio's free developer TTS tier.

The pasted Deepgram agent settings include `listen` and `think`; PairVoice currently uses only `speak`, because the developer replies through `@ai` comments rather than microphone input.

```lua
require('pairvoice').setup({
  voice = {
    enabled = true,
    backend = 'deepgram',
    deepgram = {
      api_key_env = 'DEEPGRAM_API_KEY',
      model = 'aura-2-odysseus-en',
      encoding = 'linear16',
      sample_rate = 24000,
      container = 'none',
    },
  },
})
```

```lua
require('pairvoice').setup({
  voice = {
    enabled = true,
    backend = 'fish',
    fish = {
      api_key_env = 'FISH_API_KEY',
      model = 's2.1-pro-free',
      reference_id = 'your_model_id',
      format = 'mp3',
    },
  },
})
```

```lua
require('pairvoice').setup({
  voice = {
    enabled = true,
    backend = 'openai',
    openai = {
      api_key_env = 'OPENAI_API_KEY',
      model = 'gpt-4o-mini-tts',
      voice = 'alloy',
      speed = 1.05,
    },
  },
})
```

## Design requirement

Voice backend must support:

- `say(text, opts, callback)`
- `stop(job)`

The behavior engine decides whether speech is allowed. Voice backends only synthesize/play audio.
