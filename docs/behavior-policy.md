# Behavior Policy

Silence is a feature.

## Speak only when

- voice is enabled and not muted;
- user is not actively typing;
- response validates against schema;
- priority is `medium` or `high` for proactive events;
- confidence is above configured threshold;
- spoken text is short;
- evidence exists for proactive events;
- same warning has not already been spoken recently;
- global and per-context cooldowns have passed.

## Never speak for

- low-confidence guesses;
- pure style opinions unless explicitly requested;
- repeated warnings;
- long explanations;
- invalid provider output.

## Manual requests

Manual `@ai` requests are allowed to produce visual detail even when they should not speak. The user asked directly, so the system should answer, but the spoken line remains short and optional.
