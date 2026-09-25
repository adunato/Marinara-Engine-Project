# CR072 Alignment Contract

- Canonical application commit: `e342726db5cb06f35809def02b4d4edddc90cf09`.
- Baseline: nested application `main` at
  `fe0798346af90e66d0c16516041f597252752484` before CR072; the
  canonical commit was fast-forwarded into local nested `main`.
- Dependencies: none; replay as one commit.
- Behavior to preserve: Character Memories labels resolve to readable strings
  instead of raw `ui.characters...` keys. English remains the bundled fallback
  for external locale packs. Memory actions, persistence, and data flow do not
  change.
- Design choice: correct the three component lookups and supply the 28 missing
  English entries through the existing localization mechanism; no shared
  localization infrastructure or external locale-pack migration is required.
- Integration touchpoints: `packages/client/src/components/characters/CharacterMemoriesTab.tsx`,
  `packages/client/src/localization/locales/en.json`, and the focused
  Character Memories localization regression.
- Validation: 50-key focused regression, locale checker, changed-file
  formatting, client lint/typecheck, and `git diff --check` passed. Primary
  `pnpm build` passed after local integration (with a Vite circular-chunk
  warning). Broad `pnpm check` stopped on pre-existing unrelated server
  formatting; no Playwright E2E was added at the user's direction.
