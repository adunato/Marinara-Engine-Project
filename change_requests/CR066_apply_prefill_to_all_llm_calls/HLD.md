# CR066 - Apply Prefill to All LLM Calls

_Status: HLD approved; planning complete; implementation-ready._

## 1. Problem

Connection settings currently expose Assistant Prefill and Assistant
Reasoning Prefill, but their effect is limited to the main conversation
generation path. Other LLM-backed workflows that use the same connection—such
as `/scene` planning and automatic scene summaries, Character Briefing
formation, and daily character-memory formation—do not receive the configured
prefill. This makes the connection settings inconsistent across the
application's LLM requests.

## 2. Goals

- Add a connection setting checkbox labeled exactly **Apply to all LLM calls**.
- When enabled, apply the configured Assistant Prefill and Assistant
  Reasoning Prefill to every compatible registry-routed `chat` and
  `chatComplete` LLM call made through that connection.
- Include the setting's behavior in the main conversation path and in other
  connection-backed generation workflows, including `/scene` plan/conclude
  calls and automatic scene summary, Character Briefing formation, daily
  character-memory formation, and every other compatible message call.
- Keep the behavior connection-scoped and disabled when the checkbox is off.
- Preserve the existing prefill values, trailing assistant-continuation
  semantics, and provider-specific request serialization while extending the
  point at which the behavior is applied.

## 3. Scope and non-goals

### In scope

- Persisting and exposing the new connection-level checkbox.
- Centralizing prefill application at the shared connection LLM interface so
  all supported chat/completion requests inherit the setting.
- Applying both configured prefill fields to compatible requests, including
  internal/background generation calls that use the connection.
- Focused regressions proving enabled and disabled behavior across the main
  generation, scene, Character Briefing, and daily-memory workflows, plus
  provider payload serialization.

### Out of scope

- Changing the text entered in Assistant Prefill or Assistant Reasoning
  Prefill, or changing their existing meaning when the new checkbox is off.
- Adding prefill to APIs that do not accept chat/completion assistant-message
  input, such as embeddings or other non-chat interfaces where no assistant
  continuation can be represented.
- Changing unrelated prompt content, memory selection, briefing content,
  scene behavior, model selection, or provider retry policy.
- Release metadata, database migration, or remote publication unless later
  planning identifies a required persistence mechanism.

## 4. Base and branch intent

- Application base: nested application `main`; implementation must re-confirm
  the exact base before creating its worktree.
- Planned application branch: `change/CR066-apply-prefill-to-all-llm-calls`.
- Parent CR documentation remains in this repository. Implementation, if
  approved, must use a dedicated nested application worktree.
- No application worktree or product-code change is created by intake.

## 5. Proposed solution

The current shared boundary is
`Marinara-Engine/packages/server/src/services/llm/connection-default-provider.ts`,
created by `withConnectionDefaultParameters` in
`packages/server/src/services/llm/provider-registry.ts`. It currently binds
connection custom parameters only, and the main generation route separately
appends a final partial assistant message in
`packages/server/src/routes/generate/generate-route-utils.ts`.

Add a persisted connection-level boolean represented in the UI by the exact
label **Apply to all LLM calls**. Store it alongside the existing prefill
values in the `defaultParameters` JSON object; an absent key is `false`, so
existing records need no database migration. The existing connection-default
save endpoint and editor must preserve this root object even when no numeric
custom default is enabled.

When true, `ConnectionDefaultProvider` augments every compatible
registry-routed `chat` and `chatComplete` request with the configured Assistant
Prefill and Assistant Reasoning Prefill using the same trailing partial
assistant-message contract currently used by the main generation path. This
covers main generation, `/scene` plan/conclude and automatic-summary calls,
Character Briefing formation, daily character-memory formation, and other
message calls that use the registry boundary. The centralized boundary
operates after a workflow has assembled its messages and before the concrete
provider serializes them. It must be instantiated even when custom parameters
are empty. Non-message APIs, including `embed`, are excluded only for the
technical reason that they have no assistant-message payload surface and must
remain untouched.

The existing main-generation injection must be removed or coordinated with the
shared helper so an enabled request receives one continuation and disabled
behavior remains unchanged. Existing impersonation, Gemini regeneration,
empty-value, output-prefix accounting, and provider-capability rules remain
explicit and tested. Provider serializers retain responsibility for converting
the internal assistant turn to OpenAI-compatible, Anthropic, Google,
subscription, or other provider payloads.

The implementation plan must verify the complete set of connection-backed
chat/completion entry points and the provider formats/capabilities involved.
The setting must reach `/scene` plan/conclude and automatic-summary calls,
Character Briefing formation, daily character-memory formation, main
conversation generation, and any other compatible registry-routed message
request. Non-message APIs remain outside the behavior only because they do not
have an assistant-message payload surface.

## 6. Invariants and acceptance expectations

- The checkbox label is exactly **Apply to all LLM calls**.
- With the checkbox off, current behavior is unchanged: only the existing
  main-generation path applies prefill according to its current rules.
- With the checkbox on, every supported chat/completion request made through
  the configured connection receives the configured Assistant Prefill and,
  where configured and representable by the provider, Assistant Reasoning
  Prefill.
- Enabled behavior includes main conversation generation, `/scene` plan/conclude
  and automatic summary, Character Briefing formation, daily character-memory
  formation, and other compatible registry-routed message calls.
- Prefill is applied centrally and at most once per request, after the
  workflow's assembled messages and before provider-specific serialization.
- Existing trailing assistant continuation and reasoning metadata semantics
  remain intact, including empty-value handling and provider serialization.
- Requests using interfaces without assistant-message chat/completion input
  are not modified and do not fail because the setting is enabled.
- The setting is scoped to the selected connection and does not affect other
  connections.

## 7. Risks and planning questions

- **Incomplete central coverage:** some internal calls may bypass the current
  wrapper. Inventory all message-call sites and either route them through the
  shared boundary or document a concrete interface limitation. Named scene,
  briefing, and memory workflows must not be excluded.
- **Provider payload differences:** planning must confirm how visible and
  reasoning prefills serialize for every supported provider and preserve the
  current capability behavior.
- **Structured/background request contracts:** enabled behavior is explicitly
  intended for these calls; focused tests must confirm their expected output
  contracts remain valid with the configured continuation payload.
- **Persistence compatibility:** the current connection defaults are stored in
  the file-backed JSON `defaultParameters` field. Verify the shared parser,
  existing save endpoint, editor state, and export/import behavior preserve the
  new boolean and prefill values without a schema migration.

## 8. Validation expectations

- Focused settings/API tests prove the checkbox persists, defaults safely for
  existing connections, and is honored per connection.
- Focused shared-interface tests prove both prefill fields are appended to
  enabled chat/completion requests and absent when disabled.
- Workflow regressions cover main generation, scene planning, scene
  auto-summary, Character Briefing formation, daily character-memory
  formation, and at least one additional compatible call.
- Provider payload tests verify the resulting assistant continuation and
  reasoning metadata for supported provider formats.
- Run `pnpm build:shared`, focused server/shared regressions, changed-surface
  typecheck/lint/build validation, and `git diff --check`; run the proportionate
  `pnpm check` and report known baseline formatting failures separately.
- `pnpm db:push` is not expected because persistence uses the existing
  file-backed JSON field; implementation must confirm this. Focused Playwright
  E2E coverage remains a Validation-stage decision requiring agreement.

## 9. Rollback

Disable or revert the connection setting, shared injection logic, persistence
changes, and focused regressions as one change. Existing Assistant Prefill
and Assistant Reasoning Prefill values and unrelated prompt workflows must be
preserved.

## 10. Approval and handoff

The user directly authorized implementation and specified the exact checkbox
label and broad all-compatible-LLM-call scope. That direct instruction is the
HLD approval. Planning inspected the shared provider facade, registry binding,
connection-default JSON/save path, connection editor, and current main-route
prefill assembly. Implementation is ready on
`change/CR066-apply-prefill-to-all-llm-calls`, subject to re-verifying nested
`main` and creating the required dedicated application worktree. No remote
push, PR, release, or history rewrite is authorized by this record.
