# CR068 Implementation Plan - Prefill Diagnostic Console Logging

_Status: Approved; implementation-ready._

## 1. Prerequisites and authority

- Depends on CR066's centralized all-call wrapper and CR067's persisted
  prefill fields.
- Re-confirm nested application `main`, then use a dedicated worktree and
  branch `change/CR068-prefill-diagnostic-logging`.
- Read application contribution guidance before edits.
- Do not change product behavior or log sensitive content.

## 2. Atomic tasks

1. Locate the character-formation connection-selection boundary and add a
   metadata-only console diagnostic.
2. Add wrapper entry/exit diagnostics showing safe identity, settings presence/
   lengths, message counts, tail role, and tail content length.
3. Add the concrete provider-handoff diagnostic immediately before the provider
   request is serialized/sent.
4. Add or update a focused check that guards against content/secret logging and
   confirms before/after message-count evidence.
5. Run focused validation and `git diff --check`; commit the application work
   and report exact evidence.

## 3. Expected surfaces

- Character daily-memory/formation service or route where its connection is
  selected.
- `packages/server/src/services/llm/connection-default-provider.ts`.
- The shared/provider handoff path used by NanoGPT/OpenAI-compatible calls.
- Focused regression or diagnostic test/script.

Do not edit prefill behavior, connection persistence, Phoenix serialization, or
formation prompt construction unless the diagnostics prove a minimal logging
placement requires it; report any such conflict before expanding scope.

## 4. Verification

- Focused diagnostic test/check passes.
- `git diff --check` passes.
- A manually triggered formation call produces boundary lines with counts and
  lengths but no prompt, prefill, response, credential, or key text.
- The primary checkout is built after local integration, and no server is left
  running by the agent.

## 5. Rollback

Revert the CR068 application commit, removing all temporary console lines and
leaving CR066/CR067 behavior intact.

## 6. Handoff

After the build, hand the user the exact log markers to watch for. The user
restarts the server and triggers character formation; the next trace/log output
will identify the failing boundary.
