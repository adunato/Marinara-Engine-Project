# CR048 alignment contract

## Canonical unit

- Candidate commit: `cfb0b4c6dd7dc8d41738c765f6d31995adb3085b`.
- Source commit: `480cd8bacb36da22b920b2d767677f0e4442de03`.
- Baseline: `1a299369ac7025028c3ce1b80cc59f47b7b0691b`.
- Dependencies: compatible with the assembled staging tree; no product CR
  dependency.

## Replay invariants

- Launcher update snapshots never traverse or include capability runtime
  dependency links.
- Startup reuses a valid capability dependency link and repairs only stale or
  dangling links after validating the target; arbitrary symlinks, junctions,
  worktrees, and `node_modules` are not cleaned.
- The live capability runtime still uses the current server dependency
  directory and unrelated backup/storage behavior is unchanged.

## Touchpoints and validation

Touchpoints are launcher snapshot traversal/exclusion and capability runtime
startup link creation. Focused regressions cover valid and dangling
symlink/junction cases and preserve safe warning/error behavior.

## Coupling / uncertainty

Tracker state says standalone/pending while the behavior is present in the
integrated fork. This alignment contract records the implementation without
changing tracker state; resolve that conflict during authorized replacement.
