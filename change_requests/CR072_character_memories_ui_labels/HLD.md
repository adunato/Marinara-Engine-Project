# CR072 - Character Memories UI Localization Labels

_Status: Implemented, validated, and integrated into local nested `main`._

## 1. Problem

The Character Memories UI renders raw translation-key identifiers such as
`ui.characters...` in user-visible labels. This makes the memories controls
and surrounding UI confusing or unusable instead of showing readable,
localized text. The affected surface was confirmed in `CharacterMemoriesTab.tsx`:
three incorrect lookup keys exposed the `ui.characters...` namespace. The
English resource lacked 28 Character Memories entries used by the surface.

## 2. Goals

- Ensure every user-visible label in the affected Character Memories UI
  resolves to a human-readable localized string.
- Correct the three affected translation key lookups and add the 28 missing
  English Character Memories resource entries.
- Preserve the existing Character Memories behavior, layout, controls,
  persistence, and accessibility semantics while correcting labels.
- Add focused regression coverage for the affected UI surface and its
  localization resolution.

## 3. Scope and non-goals

### In scope

- Character Memories UI labels, headings, buttons, controls, empty states, and
  related visible text that currently expose raw translation keys.
- The corresponding client translation resources and focused regression.

### Out of scope

- Changes to memory formation, retrieval, ranking, grouping, persistence, or
  APIs.
- Renaming unrelated translation namespaces or broad localization cleanup.
- Changes to database schema, dependencies, release metadata, or unrelated
  Character Editor surfaces.

## 4. Base and branch intent

- Application base: nested application `main`; implementation must re-confirm
  the exact base before creating its worktree.
- Planned application branch: `change/CR072-character-memories-ui-labels`.
- Parent CR documentation remains in this repository; implementation must use
  a dedicated nested application worktree.

## 5. Proposed solution

The implementation corrected three lookup keys in
`CharacterMemoriesTab.tsx` and added 28 English strings to `en.json`. English
is the bundled fallback for external locale packs, so those packs can continue
to fall back to readable labels without requiring synchronized translations.
No memory actions or data flow changed.

The focused regression script checks 50 component key lookups for the Character
Memories surface. The script, locale checker, changed-file Prettier, client
lint and typecheck, and `git diff --check` passed. A broad `pnpm check` stopped
on pre-existing unrelated server formatting, so that broad check remains
incomplete. The user chose not to add Playwright E2E coverage. Independent
review found no confirmed substantive defect.

## 6. Invariants and acceptance expectations

- No user-visible Character Memories label displays a raw i18n key such as
  `ui.characters...` in supported locales.
- Labels use the established localization mechanism and preserve locale
  fallback behavior.
- Existing memory actions and data flow are unchanged.
- The fix is limited to the confirmed affected memories UI and required
  translation resources/tests.

## 7. Risks and validation

- **External locale coverage:** English is bundled as fallback for external
  packs; localized overrides for those packs remain outside this change.
- **Incomplete broad validation:** focused checks passed, while broad
  `pnpm check` stopped on unrelated existing server formatting.
- **Scope drift:** if the defect requires shared localization infrastructure,
  server changes, or a broader translation migration, report that as a design
  conflict before expanding this CR.

## 8. Validation expectations

- Focused regression script covering 50 Character Memories component key
  lookups, locale check, changed-file Prettier, client lint and typecheck pass.
- Broad `pnpm check` stopped at pre-existing unrelated server formatting and
  remains incomplete.
- Playwright E2E coverage was declined by the user.
- `git diff --check` passes and the diff contains no unrelated localization or
  generated changes.
- The primary application production build passes after local integration, as
  required by repository guidance.
- No database, release, or broad E2E validation is expected unless planning
  finds a behavior-bearing boundary that warrants it.

## 9. Rollback

Revert the single CR072 application commit to restore the previous Character
Memories UI label wiring. No data or schema rollback should be required.

## 10. Implementation decision

The user authorized implementation after CR intake. The affected component,
three incorrect lookups, and 28 missing English resource entries were
confirmed and implemented in application commit
`e342726db5cb06f35809def02b4d4edddc90cf09` on
`change/CR072-character-memories-ui-labels`. It was fast-forwarded into local
nested `main` from `fe0798346af90e66d0c16516041f597252752484`; the primary
production build passed after integration.
