# CR072 - Character Memories UI Localization Labels

_Status: Planning._

## 1. Problem

The Character Memories UI renders raw translation-key identifiers such as
`ui.characters...` in user-visible labels. This makes the memories controls
and surrounding UI confusing or unusable instead of showing readable,
localized text. The exact affected components and key paths have not yet been
confirmed and must be identified during planning.

## 2. Goals

- Ensure every user-visible label in the affected Character Memories UI
  resolves to a human-readable localized string.
- Identify and correct the namespace, key path, resource entry, or component
  usage responsible for exposing raw `ui.characters...` identifiers.
- Preserve the existing Character Memories behavior, layout, controls,
  persistence, and accessibility semantics while correcting labels.
- Add focused regression coverage for the affected UI surface and its
  localization resolution.

## 3. Scope and non-goals

### In scope

- Character Memories UI labels, headings, buttons, controls, empty states, and
  related visible text that currently expose raw translation keys.
- The corresponding client translation resources and focused UI tests, once
  the exact files and keys are confirmed during planning.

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

During planning, trace the affected Character Memories rendering path and
localization calls, enumerate each raw key that reaches the UI, and compare
those calls with the canonical client translation resource structure. Correct
the smallest responsible seam: use the existing Character Memories namespace
and keys when they exist, or add narrowly scoped localized resource entries
when a key is genuinely missing. Keep interpolation, pluralization, locale
fallback, and accessibility labels consistent with the surrounding UI.

Add a focused regression that renders the affected memories surface and asserts
that visible labels are resolved human-readable strings rather than raw
translation-key identifiers. Confirm that existing memory behavior and
unsupported/adjacent surfaces remain unchanged.

## 6. Invariants and acceptance expectations

- No user-visible Character Memories label displays a raw i18n key such as
  `ui.characters...` in supported locales.
- Labels use the established localization mechanism and preserve locale
  fallback behavior.
- Existing memory actions and data flow are unchanged.
- The fix is limited to the confirmed affected memories UI and required
  translation resources/tests.

## 7. Risks and validation

- **Unknown key/component boundary:** planning must inspect the current
  Character Memories UI and identify the exact components and translation
  resources before implementation.
- **Namespace mismatch:** changing call sites without checking resource files
  could fix one locale while breaking fallback; validate at least the default
  supported locale and the resource key shape.
- **Incomplete label audit:** enumerate all visible controls in the affected
  surface and cover them with focused regression assertions.
- **Scope drift:** if the defect requires shared localization infrastructure,
  server changes, or a broader translation migration, report that as a design
  conflict before expanding this CR.

## 8. Validation expectations

- Focused client/UI localization regression passes for all affected Character
  Memories labels.
- Targeted client type/lint or repository-equivalent checks pass for changed
  files.
- `git diff --check` passes and the diff contains no unrelated localization or
  generated changes.
- The primary application production build passes after local integration, as
  required by repository guidance.
- No database, release, or broad E2E validation is expected unless planning
  finds a behavior-bearing boundary that warrants it.

## 9. Rollback

Revert the single CR072 application commit to restore the previous Character
Memories UI label wiring. No data or schema rollback should be required.

## 10. Planning decision

Planning approval is required before implementation because the user reported
the visible symptom but the exact Character Memories components, translation
namespace, and affected keys remain to be confirmed.
