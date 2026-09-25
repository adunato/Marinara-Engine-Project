# CR072 Implementation Plan - Character Memories UI Localization Labels

_Status: Implemented and integrated into local nested `main`; broad
`pnpm check` remains incomplete._

## 1. Prerequisites and authority

- Nested application base was `fe0798346...`; implementation was committed
  in the dedicated worktree on `change/CR072-character-memories-ui-labels`.
- Read the application contribution guidance and
  `packages/client/.instructions.md` before editing client code.
- Confirm the Character Memories UI call sites and English resource shape.
- Preserve current memory behavior, data flow, and translation fallback rules.

## 2. Atomic implementation tasks

1. Correct the three erroneous key lookups in `CharacterMemoriesTab.tsx` and
   add the 28 missing Character Memories entries to `en.json`.
2. Add a regression script checking 50 component key lookups.
3. Run the focused regression, `node scripts/check-locales.mjs`, and
   changed-file Prettier, client lint and typecheck, and `git diff --check`;
   all passed.
4. `pnpm check` stopped on pre-existing unrelated server formatting, so broad
   validation remains incomplete.
5. After integration into primary nested `main`, production `pnpm build`
   passed; Vite emitted a circular-chunk warning.

## 3. Expected affected files and surfaces

Implemented application scope is:

- `CharacterMemoriesTab.tsx`: three corrected translation lookups.
- `en.json`: 28 added Character Memories strings. English is bundled as the
  fallback for external locale packs.
- A regression script covering 50 component key lookups.

No server, shared API contract, database, persistence, dependency, release,
or unrelated Character Editor changes are expected.

## 4. Verification and acceptance cases

- The regression script covering 50 Character Memories component key lookups
  passed.
- `node scripts/check-locales.mjs` passed.
- Changed-file Prettier, client lint, and client typecheck passed.
- `git diff --check` passed.
- `pnpm check` stopped on pre-existing unrelated server formatting; broad
  validation is incomplete.
- The user chose not to add Playwright E2E coverage; independent review found
  no confirmed substantive defect.
- The implementation preserves existing memory actions and data flow.
- The primary-checkout production build passed after integration; Vite emitted
  a circular-chunk warning.

## 5. Rollback

Revert only the CR072 application commit, restoring the prior component/key
mapping without changing stored memories or localization infrastructure.

## 6. Handoff and escalation

Application implementation commit `e342726db5cb06f35809def02b4d4edddc90cf09`
was fast-forwarded into local nested `main` from
`fe0798346af90e66d0c16516041f597252752484`; the branch is
retained. Escalate if new evidence
requires shared localization infrastructure, server/API changes, database
changes, or translation migration beyond the Character Memories UI.
