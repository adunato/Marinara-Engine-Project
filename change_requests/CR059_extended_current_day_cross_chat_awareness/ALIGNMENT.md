# CR059 alignment contract

## Canonical unit

- Canonical candidate commits: `c7b04a0bb7d147cd8e32437da1925558945fdf93`
  (feature) followed by `94427256ae4db93bd4046ad4256edbb95c90a9a2`
  (ordered replay/source-context safety follow-up).
- Source implementation commits: `6aab3ccc0` (feature), `3d43fa89e`
  (atomic overflow diagnostic fix), and `a4ae30e18` (source-context fix).
- Housekeeping baseline: `1a299369ac7025028c3ce1b80cc59f47b7b0691b`.
- Replay baseline: candidate CR058 commit `a410b143663c42df72eb22c9a08bab89f4e1c295`.
- Dependencies: CR058 and current shared generation/context contracts. Replay
  after any future changes that alter awareness, chat
  source relations, generation context fitting, or prompt-provider limits.

## Replay invariants

- Conversation automatic awareness discovers eligible peer Conversations that
  share active characters and contributes only visible messages from each
  source chat's current logical day, using source-local timezone and rollover.
- Roleplay and Scene source chats are explicit, directional, editable links.
  Sources may be compatible Conversation, Roleplay, or Game chats; they never
  receive reciprocal context. The target chat is always excluded.
- Both paths use the shared current-day compiler with source/speaker
  attribution, deterministic ordering, sanitization, untrusted-reference
  framing, hidden-message exclusion, and safe skipping of invalid sources.
- The payload is messages-only: no summaries, Daily Memories, briefings, or
  other persisted memory sections are added by this unit.
- Full messages are retained where context allows. Overflow degrades only at
  deterministic whole-message/source boundaries and reports diagnostics;
  arbitrary fragments are never silently emitted.
- Explicit source context is retained on replay/impersonation generation
  paths; automatic Conversation awareness remains skipped on those paths.
- Phoenix diagnostics remain fail-safe and must not expose source content.
- Source relations and picker APIs enforce the existing ownership/access
  boundary, reject self/duplicate/incompatible links, cap explicit sources at
  50, and preserve selection order. The first UI has no reorder control.

## Touchpoints and validation

Replay touches the shared current-day context compiler and Conversation
awareness service, normal generation assembly and context-fit diagnostics,
directional chat-source storage/routes/types, and the Roleplay/Scene setup and
settings picker. The original canonical source validation passed the shared
build, focused current-day/context-fit regressions, server lint, and server
TypeScript checks. The follow-up replay fix passed the focused
current-day/context-fit retry regressions. Full `pnpm check` remains blocked
by the repository's pre-existing formatter failures (1,335 files); no
database push was applicable because storage is file-backed and
`pnpm db:push` is absent.

## Coupling / uncertainty

The historical CR010/CR014/CR036 source implementations are not assumed to
exist on this fork; this unit re-establishes their approved messages-only
current-day behavior at the maintained branch's actual seams. Profile-aware
session segregation from CR038 remains future hardening because the current
branch has no profile infrastructure. Revalidate prompt-capacity diagnostics
and source compatibility if later provider/context-budget work changes these
interfaces.
