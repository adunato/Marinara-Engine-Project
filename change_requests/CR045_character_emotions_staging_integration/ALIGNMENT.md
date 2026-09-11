# CR045 alignment contract

## Canonical unit

- Candidate commit: `add0413fc709656e8cc4e746871a50633bcec627`.
- Source commits: `e01207c0f`, `2e9506b5e`; folded fixes `cac782f1b`,
  `46c3eeacc`, `95f12b8da`, `29edd141d`.
- Baseline: `1a299369ac7025028c3ce1b80cc59f47b7b0691b`.
- Dependencies: upstream CR035 and CR041 staging behavior; CR046 follows as
  a compatibility repair.

## Replay invariants

- Port the completed Character Emotion States/Expression Integration and
  per-message Generation Emotion Labels behavior onto the target upstream
  staging code without changing either contract.
- Preserve native expression selection, emotion persistence/display, next-turn
  conditionals, and per-swipe avatar behavior.
- Keep conversation render context fields non-duplicated.

## Touchpoints and validation

Touchpoints are the character expression/emotion editor/settings, generation
pipeline and persistence/display paths, and focused emotion regressions. Source
validation recorded independent build, lint, regression, and diff checks.

## Coupling / uncertainty

This unit depends on upstream CR035/CR041 behavior rather than a local CR. Do
not reinterpret it as new emotion functionality during replay.
