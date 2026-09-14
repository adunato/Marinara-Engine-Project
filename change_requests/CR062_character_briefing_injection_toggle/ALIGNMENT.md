# CR062 alignment contract

## Canonical unit

- Canonical candidate commit: `a2ded2ed2f9978ba18d886a068d8416bcde076fb`.
- Source application commit: `4f8bb0265734728df558a62b62fa847f45ce4e01`
  (`feat(CR062): add editable briefing injection toggle`).
- Housekeeping replay baseline: provisional roleplay emotion-handoff candidate
  `f54b2b6c1cf6601d2342614712ce9c195f50dea4` (source `0c5291df3`).
- Local integration: included in final candidate/local nested `main`
  `641bd83f530cdba5dd894ed6e7797d65f76670cf`; no remote publication, pull
  request, or release was performed.
- Dependencies and replay order: replay after CR044 and CR056, preserving
  their Character Briefing authoring and Conversation/Roleplay injection
  seams. No additional CR062 dependency is required.

## Replay invariants

- The character-owned saved injection toggle defaults to enabled for fresh and
  legacy rows. Only an explicitly saved `false` suppresses additive Latest
  Briefing context; disabling injection never deletes or changes the stored
  briefing or generation metadata.
- The existing Character Briefing editor Save action persists both the toggle
  and the controlled latest-briefing text. Omitted text preserves the stored
  value, while an explicit empty string clears it; multiline text is retained
  verbatim. Manual edits survive configuration saves and are intentionally
  replaced only by a successful later briefing generation.
- The shared Character Briefing context gate remains the common Conversation
  and applicable Roleplay seam: enabled plus non-empty saved text injects the
  existing block, while disabled or empty text injects nothing. Target
  resolution, deduplication, optional-context error isolation, prompt order,
  and all other generation/context behavior remain unchanged.

## Touchpoints and validation

Replay touches the character-briefing file-backed schema/storage and GET/PATCH
contract, shared state/patch schemas, the shared Conversation+Roleplay context
helper, and the Character Briefing editor's saved toggle/latest-briefing
textarea and localization. The canonical implementation passed the focused
CR062 regression (1/1), client/server/shared lint, and `git diff --check`.
After integration, the primary nested checkout `pnpm build` passed for the
shared, server, client, and PWA packages. `pnpm db:push` was not applicable:
the application has no such script or Drizzle workflow. Broad `pnpm check`
remains limited by 1,333 unrelated pre-existing formatting failures.

## Coupling / uncertainty

Future changes to CR044/CR056 briefing storage, the shared context helper, or
the Character Briefing editor must preserve the legacy-enabled default,
omitted-versus-explicit-empty patch semantics, manual-edit/generation
replacement boundary, and the common Conversation+Roleplay gate. Revalidate
both modes and the editor Save/reload path if those touchpoints change.
