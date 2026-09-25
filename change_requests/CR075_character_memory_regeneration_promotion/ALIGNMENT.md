# CR075 Replay Contract

- Canonical application commit: `db33f8e7f3a3ae73813273474d8b6e4c2231347a` (`fix: promote finalized character memory regenerations`). This commit consolidates implementation and review-fix history while preserving the original author.
- Base: nested fork `main` at `fcd807869fa6389977578933f9426d991e0f44c1`, including CR074 diagnostics. Replay after CR074 when retaining that diagnostic unit.
- Preserve the rule that regeneration promotes only a persisted `complete` or `empty` replacement. The day active-run pointer and day status change together only when the predecessor pointer still matches. Failed or partial replacements leave the current active run untouched.
- A successful promotion remains successful if deleting the superseded run fails; cleanup failure is logged with opaque IDs and error type only, and the refreshed day is returned.
- Touchpoints: character daily-memory formation service, its file-backed storage service, and the focused server regression registered under `regression:character-daily-memories`.
- Validation: focused character daily-memory regressions passed (picker and promotion, 2/2); server lint/typecheck passed; targeted Prettier and `git diff --check` passed on `bbff51761aeec17f9fc3721c07500311119e4d30`. Canonicalization changed commit metadata only; application tree is unchanged.
