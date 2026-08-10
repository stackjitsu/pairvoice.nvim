# UX Rule

Keep PairVoice dead simple.

## Main flow

```text
write @ai comment
run :Pair
hear + read response
```

## Avoid

- mode toggles in the user's face;
- configuration-heavy workflows;
- autonomous edits;
- chat UI complexity;
- noisy proactive speech.

## Depth control

Depth is inferred from the comment text, not from toggles:

```text
@ai review ...       -> short
@ai brainstorm ...   -> longer
@ai deep ...         -> longer
@ai design ...       -> longer
@ai discuss ...      -> longer
```
