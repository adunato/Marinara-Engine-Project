# CR060 alignment contract

## Canonical unit

- Canonical application commit: `367626d4123bad18d46199863a1ab7e95bf33696`
  (`feat: simplify scene command creation`).
- Original nested fork `main` baseline: `7b016a0fa23d2b80ea6aaf1450515c660b2a8200`.
- Local integration: merged into nested application `main` as
  `c9cff9edd787b398b73fca67642f629a8ca3f41e`; the source CR branch was
  retired after integration.
- Dependencies: none; no replay-order constraint beyond applying the commit
  to a compatible fork `main`.

## Replay invariants

- Argument-free `/scene` and its `/rp` alias directly create one linked,
  authorized empty Scene through the existing creation infrastructure. They do
  not open the preferences modal, invoke the planner, add generated scenario,
  premise, setup, or context metadata, or create opening messages.
- Argument-bearing `/scene` and `/rp` invocations retain the established usage
  error and have no creation side effect.
- Participant/persona/connection copying, lorebook inheritance, Scene
  linkage, active-Scene behavior, persistence, authorization, and generic
  default system-prompt behavior remain unchanged.
- The create request has an explicit discriminated intent: `planned` retains
  planner-backed content, while `empty` represents this direct no-content
  command. Preserve that separation when replaying; do not infer behavior from
  optional fields or broaden planner changes.

## Touchpoints and validation

Replay touches the client slash-command dispatcher and Scene creation helper,
the shared Scene-create request types, and the server create-route
normalization/lifecycle. The canonical application validation passed focused
shared/server/client TypeScript checks, the shared build, and the targeted
Scene command/lineage regression. `pnpm build` passed in the primary nested
checkout after local integration. Full `pnpm check` was blocked only by the
broad repository's pre-existing 1,332-file Prettier debt; every CR060
TypeScript file passed Prettier.

## Coupling / uncertainty

Keep planner-backed Scene flows and their generated-content behavior intact.
When future upstream changes alter slash-command dispatch, Scene-create
request contracts, or Scene lineage/lorebook setup, revalidate the `planned` /
`empty` intent boundary and the zero-message/no-generated-metadata invariant.
