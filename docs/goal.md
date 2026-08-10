# Pinned Goal

Build PairVoice.nvim: a lightweight Neovim pair-programming plugin where the developer codes and communicates through `@ai` comments, while the assistant provides concise visual feedback and short voice warnings through speakers/headsets.

## Current plan

1. Stabilize manual MVP: `:PairAsk`, `:PairReviewNow`, shell provider, shell voice, float UI.
2. Add richer Treesitter current-function support per language.
3. Add configurable providers: Ollama/OpenAI/Anthropic/custom CLI.
4. Add proactive save/idle loop with hashing, cooldowns, and dedupe.
5. Add faster local TTS options and stop/repeat controls.
6. Add eval fixtures to measure hallucination/noise.

## Blockers

- Real AI provider choice/API credentials not configured yet.

## Local TTS status

- `spd-say` / Speech Dispatcher is available on this machine and is now the default backend.
- `espeak-ng` is not installed, but can still be used later through the generic shell backend if installed.

## Safety boundary

PairVoice advises only. It never writes user code automatically.
