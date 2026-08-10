# Architecture

PairVoice.nvim is built around hard module boundaries to reduce implementation entropy.

```text
Neovim events/commands
  -> context collector
  -> prompt builder
  -> provider adapter
  -> response schema validator
  -> behavior policy
  -> UI + voice output
```

## Module responsibilities

- `config.lua`: default configuration and setup merge only.
- `commands.lua`: user commands and orchestration entrypoints.
- `parser.lua`: find and parse `@ai` comments only.
- `context.lua`: collect current Neovim context only.
- `lsp.lua`: diagnostic/client formatting only.
- `treesitter.lua`: current syntax node/function extraction only.
- `prompt.lua`: convert context/request into provider prompt.
- `schema.lua`: parse/validate model response JSON only.
- `behavior.lua`: decide whether a valid response may speak.
- `providers/*`: model adapters. No UI, no voice, no behavior.
- `voice/*`: TTS adapters. No model calls, no context.
- `ui/float.lua`: display response only.

## Invariants

1. AI never edits buffers automatically.
2. Provider output is untrusted until schema validation passes.
3. Proactive speech requires evidence, confidence, priority, cooldown, and dedupe checks.
4. Manual `@ai` requests always produce visual output.
5. All provider/TTS work is async.
