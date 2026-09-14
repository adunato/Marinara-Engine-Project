# CR063 alignment contract

## Canonical unit

- Canonical candidate commits, in replay order:
  `a31e0cb6788a2d052ba800fd8f1595a3777fb56e` (`feat(CR063): add briefing
  conversation context`) and `e6e396a6db396de5f88281528b9c90516ded5852`
  (`fix(CR063): honor briefing conversation start markers`).
- Source application commits: `9ab6664121e149df76970b870eb6743546c0f1d1`
  and `8c4483fd4fc4df46214c8f7297214b04029c225d`.
- Application base: nested fork `main` at the CR062 candidate
  `a2ded2ed2f9978ba18d886a068d8416bcde076fb`.
- Local integration: included in final candidate/local nested `main`
  `641bd83f530cdba5dd894ed6e7797d65f76670cf`. The CR worktree and branch
  were retired after integration.
  No remote push, pull request, release, or upstream alignment was performed.
- Dependencies and replay order: replay after CR059 and CR062, preserving the
  CR059 source-selection/handover semantics and CR062 Character Briefing
  generation/replacement seam.

## Replay invariants

- The latest Character Briefing editor textarea defaults to sixteen rows;
  existing Save, Generate, toggle, and multiline behavior remains intact.
- Only Character Briefing generation/replacement for a concrete target
  character receives the additional context. It contains every eligible
  preceding-logical-day message from authorized Conversations whose
  `chats.characterIds` includes that target, filtered and ordered using the
  established source membership, visibility, role, timezone, and
  `createdAt,id` rules.
- Context is emitted once as tagged, sanitized, untrusted reference material
  with source Conversation, source day, message, role/speaker, and
  target-character attribution. CR063 adds no cap or truncation. When target
  start markers exist, only messages after the latest marker are included;
  pre-marker messages are excluded.
- Conversation, Roleplay, Game, regeneration, impersonation, and all other
  non-briefing prompts receive no CR063 Conversation block. CR058 Daily Memory
  retrieval, injection, and the explicit memory tool remain unchanged.

## Touchpoints and validation

Replay touches the Character Briefing editor, the Character Briefing service
prompt assembly, and the focused selector/formatter regression. The focused
CR063 regression passed; existing Character Briefing regressions passed (8/8).
Shared, server, and client builds passed in the primary checkout. Broad
`pnpm check` remains limited by 1,337 pre-existing formatting failures before
the remaining stages; the primary build emitted only the existing non-blocking
Vite circular-chunk warning. No database schema change or E2E coverage was
introduced; `pnpm db:push` was not applicable.

## Coupling / uncertainty

Future changes to CR059 source membership, logical-day/timezone or handover
boundaries, CR062 Character Briefing generation, or the briefing editor must
preserve the briefing-only prompt boundary and complete untruncated context
contract. Revalidate both the positive briefing request and negative ordinary
prompt paths when those touchpoints change.
