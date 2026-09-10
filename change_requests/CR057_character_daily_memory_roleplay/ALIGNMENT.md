# CR057 alignment contract

## Canonical unit

- Candidate commit: `e25001c3940d08168c42faba01042fbad4a754fc`.
- Source commit: `a6886412cee540a4d4a4f9d995cfba01efec886f`.
- Baseline: `1a299369ac7025028c3ce1b80cc59f47b7b0691b`.
- Dependencies: CR042 and CR047; CR058 depends on this unit.

## Replay invariants

- Normal single-character Roleplay can retrieve applicable Character Daily
  Memories through host-managed pre-generation context without requiring the
  user-facing generic Tool Use loop.
- The latest non-empty user message is the retrieval query; multi-character
  Roleplay is skipped when attribution is ambiguous.
- Insert exactly one explicitly delimited memory block at the approved prompt
  boundary, preserving cards, summaries, session memories, scene/source context,
  trackers, emotions, dialogue, and generic Tool Use behavior.

## Touchpoints and validation

Touchpoints are Roleplay target resolution, Daily Memory retrieval invocation,
and prompt assembly. Focused build, server TypeScript, regression, formatting,
and diff checks passed; full check was limited by pre-existing formatter drift.

## Coupling / uncertainty

CR058 adds parity behavior after this unit. Keep Daily Memories distinct from
generic recall and legacy `extensions.characterMemories` session summaries.
