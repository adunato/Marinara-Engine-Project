# CR068 - Prefill Diagnostic Console Logging

_Status: Implementation approved; planning complete; correction ready._

## 1. Problem

The connection-level **Apply to all LLM calls** behavior is enabled for a
connection, but a fresh character-formation Phoenix trace still shows no
trailing assistant prefill message. The failure boundary is unknown: the
formation call may select stale connection settings, bypass the centralized
wrapper, or lose the appended message before Phoenix captures the provider
request.

## 2. Goals

- Add temporary console diagnostics that identify where the prefill disappears.
- Report only safe metadata: connection/provider identity, enabled state,
  prefill presence and lengths, message counts, tail role, and content length.
- Cover formation selection, `ConnectionDefaultProvider` entry/exit, and the
  concrete provider handoff.

## 3. Scope and non-goals

### In scope

- Server-side console logging at the three diagnostic boundaries.
- A focused regression or inspection check proving the diagnostics are
  content-safe and report before/after message counts.

### Out of scope

- Logging prompt text, prefill text, memory/character content, responses,
  credentials, API keys, or other secrets.
- Changing prefill semantics, provider routing, Phoenix payloads, or user-facing
  settings.
- Permanent observability infrastructure; these logs are temporary and should
  be removed after the live failure is resolved.

## 4. Base and branch intent

- Application base: nested application `main`; implementation must re-confirm
  the exact base before creating its worktree.
- Planned application branch: `change/CR068-prefill-diagnostic-logging`.
- Application work must use a dedicated nested application worktree.
- The user's direct request authorizes implementation, local integration, and
  a primary-checkout build after the diagnostic change. No remote push or PR is
  authorized.

## 5. Proposed solution

Emit concise structured console lines at each handoff. Each line should include
the safe provider/model or connection identifier, `applyToAllLlmCalls`, visible
and reasoning prefill lengths/presence, and message count. Wrapper entry and
exit additionally report the tail message role and content length. The
provider-handoff line reports the final message shape immediately before the
provider call. Never include message or prefill contents.

## 6. Invariants and acceptance expectations

- Diagnostics appear for the character-formation request at all reachable
  boundaries.
- The logs make it possible to distinguish stale settings, wrapper bypass, and
  post-wrapper message loss.
- No prompt, prefill, memory, response, credential, or key text is printed.
- Logging does not alter request messages, provider options, or response
  behavior.
- Disabled/empty-prefill calls remain diagnostically visible without receiving
  an injected assistant message.

## 7. Risks and validation

- **Sensitive logging:** review every field and test that only metadata/lengths
  are emitted.
- **Diagnostic distortion:** use read-only logging around existing values and
  run a focused regression/diff check.
- **Temporary code retention:** mark the instrumentation clearly for removal
  once the new trace identifies the defect.

## 8. Rollback

Revert the single CR068 application commit to remove the temporary diagnostics;
CR066/CR067 behavior remains unchanged.

## 9. Handoff

Implementation may proceed directly on the planned branch, followed by focused
validation, authorized local merge into nested application `main`, and a
primary-checkout build. The user will restart the server manually and provide
the resulting console output/trace.
