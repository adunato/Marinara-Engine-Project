# CR072 Implementation Plan - Character Memories UI Localization Labels

_Status: Planning; implementation not approved._

## 1. Prerequisites and authority

- Re-confirm nested application `main` and create the dedicated worktree and
  branch `change/CR072-character-memories-ui-labels` only after planning
  approval.
- Read the application contribution guidance and
  `packages/client/.instructions.md` before editing client code.
- Inspect the Character Memories UI entry points, all visible label call sites,
  the client translation resource structure, and existing localization tests.
- Preserve current memory behavior, data flow, and translation fallback rules.

## 2. Atomic implementation tasks

1. Trace the Character Memories UI and inventory every visible label currently
   rendering a raw `ui.characters...` key or another unresolved identifier.
2. Map each affected call site to the canonical translation namespace and
   resource entries; determine whether the defect is an incorrect key path,
   missing resource entry, or an invalid translation lookup.
3. Apply the smallest client/resource correction for the confirmed labels,
   retaining interpolation, pluralization, accessibility names, and locale
   fallback behavior.
4. Add or update focused UI/localization regression coverage that proves all
   affected labels render readable text and no raw translation-key identifier
   is exposed.
5. Inspect the focused diff, run targeted client checks, and run
   `git diff --check`.
6. After local integration into the primary nested checkout, run the required
   production build before handoff.

## 3. Expected affected files and surfaces

Exact paths must be confirmed during planning. Expected scope is:

- Character Memories UI component(s) in `packages/client` that render the
  affected controls and labels.
- The established client localization resource file(s) containing the
  Character Memories strings, only if entries or namespace paths are wrong or
  missing.
- A focused client/UI localization regression adjacent to the existing test
  surface, if the repository has suitable coverage.

No server, shared API contract, database, persistence, dependency, release,
or unrelated Character Editor changes are expected.

## 4. Verification and acceptance cases

- Render the affected Character Memories UI and verify every visible label is
  human-readable in the default locale.
- Verify no affected label contains an unresolved `ui.characters...` key.
- Verify existing memories actions, empty/loading states, and accessible names
  remain usable.
- Verify locale fallback/resource loading remains valid for the supported
  translation path.
- Run focused client type/lint or equivalent checks, `git diff --check`, and
  the primary-checkout production build after integration.

## 5. Rollback

Revert only the CR072 application commit, restoring the prior component/key
mapping without changing stored memories or localization infrastructure.

## 6. Handoff and escalation

After planning approval, hand off to worktree/implementation. Escalate if the
defect requires shared localization infrastructure, server/API changes,
database changes, or a broader translation migration beyond the Character
Memories UI.
