# PairVoice.nvim

Dead-simple voice pair programmer for Neovim.

You code. You leave an `@ai` comment. PairVoice replies in a floating window and speaks through your headset.

```ts
// @ai review this for bugs
// @ai brainstorm: is this parser design good long term?
```

## Principle

No autonomous edits. No complicated toggles. No noisy assistant.

```text
@ai comment -> gather Neovim context -> ask provider -> show + speak
```

## Minimal setup

```lua
require('pairvoice').setup({
  provider = 'shell',
  providers = {
    shell = {
      -- command receives prompt on stdin and prints PairVoice JSON
      command = '/path/to/pairvoice-ai',
    },
  },
  voice = {
    -- Deepgram is the current product voice.
    backend = 'deepgram',
    deepgram = {
      api_key_env = 'DEEPGRAM_API_KEY',
      model = 'aura-2-odysseus-en',
      encoding = 'linear16',
      sample_rate = 24000,
      container = 'none',
    },

    -- Fish Audio free dev tier alternative:
    -- backend = 'fish',
    -- fish = {
    --   api_key_env = 'FISH_API_KEY',
    --   model = 's2.1-pro-free',
    --   -- optional; omit to use Fish default voice
    --   reference_id = nil,
    --   format = 'mp3',
    -- },
  },
})
```

## Commands

Use one command most of the time:

```vim
:Pair
```

Useful extras:

```vim
:PairReviewNow      " review current context now
:PairStopSpeaking   " stop current audio
:PairRepeat         " repeat last spoken message
```

`@ai brainstorm`, `@ai deep`, `@ai design`, and `@ai discuss` allow longer spoken responses. Everything else stays short.

## Provider response

Provider output is strict JSON:

```json
{
  "mode": "alert",
  "should_speak": true,
  "priority": "high",
  "confidence": 0.86,
  "spoken": "Possible nil bug before accessing user.name.",
  "details": "getUser can return nil, but user.name is accessed directly.",
  "suggestion": "Add a guard before reading name.",
  "evidence": [{ "line": 42, "reason": "getUser may return nil" }]
}
```

## Fish Audio free TTS

Fish S2.1 Pro Free uses:

```text
POST https://api.fish.audio/v1/tts
Authorization: Bearer <FISH_API_KEY>
Content-Type: application/json
model: s2.1-pro-free
```

Body:

```json
{
  "text": "Hello, world!",
  "format": "mp3",
  "reference_id": "optional_voice_model_id"
}
```

PairVoice config:

```lua
voice = {
  backend = 'fish',
  fish = {
    api_key_env = 'FISH_API_KEY',
    model = 's2.1-pro-free',
    -- optional; omit to use Fish default voice
    reference_id = nil,
    format = 'mp3',
  },
}
```

## Smoke-test provider

```lua
require('pairvoice').setup({
  providers = {
    shell = {
      command = vim.fn.getcwd() .. '/bin/pairvoice-fake-provider',
    },
  },
})
```
