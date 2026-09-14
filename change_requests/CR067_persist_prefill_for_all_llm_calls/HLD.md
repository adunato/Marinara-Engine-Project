# CR067 - Persist Prefill for All LLM Calls

_Status: Implementation approved; planning complete; correction ready._

## 1. Problem

CR066 added the connection-level **Apply to all LLM calls** checkbox and the
central provider-wrapper injection path, but the connection editor persists
only the boolean. Assistant Prefill and Assistant Reasoning Prefill remain
generation-route values, so a background call such as character daily-memory
formation resolves an enabled connection with empty prefill strings and sends
no trailing assistant continuation. Phoenix trace `09dcee7eb89ae028` observed
this failure as a request containing only system and user messages.

## 2. Goals

- Persist Assistant Prefill and Assistant Reasoning Prefill with the
  connection-level **Apply to all LLM calls** setting.
- Ensure the existing central wrapper receives those persisted values for
  every compatible registry-routed `chat`/`chatComplete` call when enabled.
- Preserve existing main-generation behavior, per-connection isolation,
  provider capability handling, and disabled behavior.

## 3. Scope and non-goals

### In scope

- Connection default schema/types and file-backed save/load serialization.
- Connection editor load, edit, save, reset, and dirty-state handling for both
  prefill strings alongside the checkbox.
- The shared wrapper's consumption of the persisted values and focused
  regressions for a background call and normal generation.

### Out of scope

- Changing prefill text semantics or the CR066 checkbox label.
- Changing which compatible LLM calls receive enabled prefills.
- Adding prefill to non-chat interfaces such as embeddings.
- Database migrations, release metadata, remote publication, or unrelated
  prompt behavior.

## 4. Base and branch intent

- Application base: nested application `main`; implementation must re-confirm
  the exact base before creating its worktree.
- Planned application branch: `change/CR067-persist-prefill-for-all-llm-calls`.
- Parent CR records remain in this repository; application work must use a
  dedicated nested application worktree.
- The user's direct request to fix and merge this verified regression is
  implementation and integration authority; no separate planning pause is
  required.

## 5. Proposed solution

Extend the existing connection-level `defaultParameters` contract so the
connection editor writes the visible and reasoning prefill strings together
with `applyToAllLlmCalls`. On load, absent values remain empty for backwards
compatibility. The connection-default provider wrapper already centralizes
injection; once it receives the persisted strings, it appends the established
single trailing partial assistant message to enabled compatible calls.

Keep generation-route-only values separate when the checkbox is disabled, and
avoid duplicate injection when the main generation path supplies its existing
prefill. Use the existing provider-capability and serialization behavior.

## 6. Invariants and acceptance expectations

- Existing connections load safely with empty persisted prefill values and the
  checkbox default unchanged.
- Saving an enabled connection preserves both prefill strings across reload.
- An enabled background formation request contains the configured visible
  prefill and, where supported, reasoning prefill metadata.
- Main generation receives at most one continuation and remains unchanged when
  the setting is disabled.
- A different connection cannot inherit another connection's prefill values.
- Non-chat interfaces remain untouched.

## 7. Risks and validation

- **Split state:** verify editor state, API serialization, and wrapper input use
  one connection-scoped source rather than route-local generation state.
- **Duplicate continuation:** exercise main generation with the setting enabled
  and confirm one trailing assistant turn.
- **Compatibility:** run focused persistence/wrapper regressions, shared and
  affected-package checks, and `git diff --check`.

## 8. Rollback

Revert the CR067 application commit(s) as one change. Existing CR066 behavior
and unrelated connection fields must remain intact.

## 9. Handoff

CR067 is a focused correction to CR066. Implementation may proceed directly on
the planned branch, followed by validation and authorized local merge into
nested application `main`. No remote push or PR is authorized by this record.
