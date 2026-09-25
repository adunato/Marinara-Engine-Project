# CR074 Alignment Contract

- Canonical application commit: `fcd807869fa6389977578933f9426d991e0f44c1`.
- Base: nested application `main` at `e342726db5cb06f35809def02b4d4edddc90cf09`; the canonical commit was fast-forwarded into local nested `main`.
- Dependencies and replay: no CR dependency; replay as one commit. The formation service is also a touchpoint for CR073, so reconcile that service if both changes are replayed together.
- Behavior to preserve: each character daily-memory model span carries opaque character, day, run, run-source, and source-conversation IDs. Structured stage logs identify outcomes and safe error types through model parsing, embedding, memory persistence, source status, and run finalization. Failed and partial run outcomes log at warning level; successful and empty outcomes use info. Generation and persistence semantics do not change.
- Design choice: omit free-form exception messages and all names, prompts, transcripts, model output, and memory text from the new diagnostics. The Phoenix model span ends at the provider call; later stages are correlated by IDs in structured server logs.
- Integration touchpoint: `packages/server/src/services/character-daily-memories/formation.service.ts`, including `ChatOptions.traceAttributes` on the formation provider call.
- Validation: server lint/typecheck, focused Prettier check, and `git diff --check` passed on the completed branch. No live generation or E2E run was performed.
