# Fork housekeeping replay contract

This contract records the briefing-free housekeeping candidate and its verified
2026-09-22 local upstream alignment for the maintained Marinara Engine fork.
Published remotes were not moved.

## Fixed evidence

- Housekeeping baseline: `1a299369ac7025028c3ce1b80cc59f47b7b0691b`.
- Pre-rebaseline nested `main`: `6ac53cf838fc47db977fc1c8a204f92150f99599`.
- Candidate branch: `housekeep/2026-09-22-6ac53cf8`.
- Candidate tip: `8b21556e7`.
- Candidate worktree: `candidate-rebaseline`.
- Candidate application tree is the pre-rebaseline tree with Character Briefing
  functionality removed and the shared daily-memory tool caller rehomed to
  `tools`; no other application surface was intentionally removed.

## Canonical replay order

Replay from the fixed baseline in dependency order. The candidate retains all
non-briefing behavior that was present on the pre-rebaseline `main`, including
Phoenix tracing, character daily memories, expression/emotion state, staging
compatibility, capability-runtime safety, session-memory management, Professor
Mari settings, streamed-provider diagnostics, cross-chat awareness, scene
lineage/context, prefill, and Conversation Lorebook Keeper behavior.

The logical retained units are:

1. CR027 Phoenix tracing — candidate `560699faf`.
2. CR042 character daily memories — `8005a99da`.
3. CR045 expression/emotion state — `723e17719`; CR046 staging typecheck —
   `8e5620298`.
4. CR047 retained shared retrieval/privacy projection — `ad3e3f20a`, including
   the generic CR050 embedding-redaction behavior. Its Character Briefing
   caller is removed by the final cleanup unit.
5. CR048 capability-runtime safety — `828d6cbbe`; shared staging prerequisites
   — `3bd16559a`; CR051 Professor Mari settings — `c8b22daf3`; CR049 session
   memories — `ac5463a6c`.
6. CR053 retained generic OpenAI-compatible stream-error parser and Phoenix
   diagnostics — `73cf632b5`. Briefing-only stream callers/tests are removed by
   the final cleanup unit.
7. CR057 roleplay daily-memory retrieval — `156f0a7b7`; CR058 conversation
   daily-memory parity — `3044c2713`.
8. CR059 feature and replay/source-context safety — `06b56b440`, `910fc896c`;
   CR060 scene command — `143e11c1e`; CR061 editable scene context —
   `8c64af299`; provisional emotion-handoff repair — `bc87e8e28`.
9. CR064 retained day grouping for Preview, conversation, roleplay, game, and
   memory-tool paths — `1862cb05a`.
10. CR066 prefill — `d58756fa6`; CR067 persistence — `799c0ab81`; CR068 final
    Phoenix prefill tracing with temporary diagnostics removed — `40e118452`,
    `fc57eb124`, `c99367be8`; CR069 Conversation Lorebook Keeper — `fc82a92be`;
    CR070 settings — `228b61f62`.
11. Rebaseline cleanup removing all Character Briefing behavior — `79dfe1d0f`.
12. CR064/tool contract fixture alignment — `9f56e460a`, `d876e1e5c`,
    `81b786f2c`, `90edcdbd4`, `32e01288d`, `8b21556e7`.

The candidate was constructed from the baseline by replaying application
history and then applying the explicit cleanup unit; it was not produced by
subtracting commits from `main`. The intermediate source commits for CR044,
CR052, CR054/CR055, CR056, CR062, CR063, and CR065 are historical inputs only;
their final behavior is omitted by `79dfe1d0f` and must not be treated as
retained replay units.

## Briefing omissions and boundaries

The final candidate intentionally omits:

- CR044 Character Briefing, including its UI, settings, prompt/injection,
  persistence, routes, exports, and tests;
- the Character Briefing portion of CR050 (generic memory-tool projection is
  retained in CR047);
- CR052 NanoGPT Character Briefing streaming;
- CR054 reasoning settings and folded CR055 finalization;
- CR056 Roleplay Character Briefing injection;
- CR062 injection toggle/editable latest briefing;
- CR063 briefing conversation context;
- CR065 briefing conversation-context simplification and source-day follow-up.

CR064 remains retained only as the generic day-grouping contract. Its callers
are Preview, conversation, roleplay, game, and supported memory-tool paths;
there is no Character Briefing caller. CR066 remains generic connection-level
prefill and retains daily-memory formation, scene, summary, and other
compatible LLM calls; it has no Character Briefing dependency or caller.

## Replay invariants and proof

- Character Briefing names, routes, storage/schema tables, shared exports,
  client settings/UI, prompt blocks, and briefing-specific tests are absent
  from the candidate tree.
- Daily-memory retrieval preserves selection, ranking, filtering, day grouping,
  and safe model-facing projection for Preview, conversation, roleplay, game,
  and tools.
- Generic stream-error parsing/Phoenix diagnostics, prefill, cross-chat
  awareness, scene behavior, emotions, session memories, and Lorebook Keeper
  remain available.
- `pnpm install --frozen-lockfile` completed in the candidate worktree.
- `pnpm build:shared`, server build, and client build passed.
- Focused daily-memory retrieval and tool-projection regressions passed.
- Candidate status was clean after the final candidate commit. The remaining
  broader focused regression set was interrupted before completion and is a
  residual validation risk.

No local nested `main`, `origin/main`, `upstream-main`, remote ref, or remote
publication was changed during the initial housekeeping candidate. The later
local alignment cutover is recorded below; the parent documentation update is
separate from the candidate application history.

## 2026-09-22 upstream alignment attempt

- Fetch recorded Pasta-Devs `upstream/main` at
  `12a0acd5b7823abeaf3e05ad39a3a07d957e9ffc` (2026-09-21 commit); the prior
  local baseline was `1a299369ac7025028c3ce1b80cc59f47b7b0691b`.
- Local `upstream-main` was refreshed to the fetched tip. Adunato
  `origin/upstream-main` remains at the old tip because remote publication was
  not authorized.
- Candidate worktree/branch: `align/2026-09-22-12a0acd5`.
- Verified replay so far: CR027 adapted with one current-upstream changelog
  conflict; CR042 adapted at the Character Editor section boundary. Candidate
  tip: `b2f0c9ef078e0b637c774a272dc4e4fd11c8858f`.
- CR042 focused validation passed:
  `pnpm --filter @marinara-engine/server exec tsx
  ../../scripts/regressions/character-daily-memories-conversation-picker.regression.ts`.
  Shared build and CR027 server typecheck/diff checks passed after dependency
  installation.
- Replay is paused before CR045. Current upstream changed the Character
  Editor, generation/retry routes, shared message types, and macro engine;
  CR045 introduces a cross-cutting emotion-state contract across those seams.
  This requires a bounded adaptation design before replay can continue.
- Nested `main` and all `origin/*`/`upstream` remote refs were left unchanged;
  no local cutover or push occurred.

## 2026-09-22 verified local upstream alignment

- Fetched `upstream/main` at `12a0acd5b7823abeaf3e05ad39a3a07d957e9ffc` and
  refreshed local `upstream-main` to the same tip. `origin/upstream-main`
  remains deliberately stale at `1a299369ac7025028c3ce1b80cc59f47b7b0691b`;
  `origin/main` remains `6ac53cf838fc47db977fc1c8a204f92150f99599`.
- Candidate branch/worktree: `align/2026-09-22-12a0acd5`, final
  `1981883328c14a075116a3140253bb2516f236cc`. Local nested `main` was moved to
  that exact verified candidate; the candidate branch/worktree is retained.
- Replay classifications and application evidence:
  CR027 adapted `35897b4c`; CR042 adapted `b2f0c9ef`; CR045 adapted
  `b6289ea5`; CR046 reapplied `4e77dbe9`; CR047 adapted `8fd4c5cb`; CR048
  adapted `2690244e` plus staging prerequisite `36c3f483`; CR051 adapted
  `07b94b81`; CR049 adapted `56b1f223`; CR053 adapted `afef8eba`; CR057
  adapted `302ce0cb`; CR058 reapplied `d02910fb`; CR059 adapted
  `646287a7` and `1b705669`; CR060 adapted `7fadcdd2`; CR061 adapted
  `162e3f4a`; provisional emotion handoff adapted `8197d7a9`; CR064 adapted
  `bb12c621`; CR066 reapplied `2f324a39`; CR067 adapted `ea58f53b`; CR068
  adapted `ab2aa781`, reapplied `10d900bc`, and reapplied cleanup
  `234acccb`; CR069 reapplied `8e8b07ad`; CR070 reapplied `e30619c7`.
  The explicit cleanup unit `79dfe1d0` was adapted as `326e387c` and removes
  all Character Briefing behavior. The six fixture units reapplied as
  `a386870e`, `b0c8ef5a`, `266a324d`, `04631736`, `c4ca42d9`, and `a4a98bbb`.
  Final bounded adaptations are tool dispatch `058fdf75`, locale ordering
  `fadd2f25`, formatting `9fad27d7`, and server compile cleanup `19818833`.
- Verification performed: `pnpm build:shared`; focused emotion, regeneration,
  current-day, generic memory-tool, and related regression checks; full
  `pnpm check` including shared/client/server type and lint lanes, E2E and
  token-estimation types, and production client/server builds; `git diff --check`;
  clean candidate status. The generic memory retrieval regressions that import
  Phoenix currently remain environment-blocked by missing installed
  `@opentelemetry/sdk-trace-base`; this is recorded as residual environment
  risk, not a replay blocker. The client lint lane reports one existing warning
  in `GameNarration.tsx` and no errors.
- Archive `archive/2026-09-22/main-before-alignment` preserves the exact
  pre-alignment nested `main` `8b21556e770e310ab5e9548d9089185b4e98d15d`.
  The older `archive/2026-09-22/main-before-rebaseline` tag remains untouched
  and points to the fetched `origin/main` tip `6ac53cf8`.
- Publication status: local only. No push, no `origin/*` ref update, and no
  remote mirror repair was authorized or performed.
