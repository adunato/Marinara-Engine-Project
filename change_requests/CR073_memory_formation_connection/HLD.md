# CR073 — Character memory formation connection selection

Status: Approved for immediate investigation and implementation; local-main integration authorized
Owner: Marinara Engine
Scope: Character Daily Memories formation connection selection and use

## Problem

The user reports that memory formation connects through a different LLM connection than the one selected in the Character Memories UI. The selection, persisted value, server-side resolution, and connection actually used have not yet been traced, so the cause and intended fallback behavior remain to be confirmed.

## Goals

- Trace the selected connection from the Character Memories UI through persistence and the formation request to the LLM provider call.
- Make the connection selected for memory formation the connection actually used, subject to the confirmed existing fallback contract.
- Keep the displayed/saved selection and runtime connection identity consistent.
- Add focused regression coverage for the diagnosed mismatch.

## Proposed solution

Investigate the end-to-end connection flow before choosing a code change. Compare the UI's selected connection ID with the saved character setting, the server's resolved formation connection, and the provider connection used for the formation call. Check any separate embedding connection resolution only if evidence shows it is part of the reported mismatch. Correct the smallest responsible boundary and preserve intentional fallback behavior once confirmed from current code and behavior.

## Invariants

1. A saved, valid formation connection selection resolves to that connection for memory formation.
2. UI selection, persisted identity, and runtime provider identity agree, except where a documented and confirmed fallback applies.
3. Missing or unavailable selections follow the existing intended fallback behavior; this behavior must be established during diagnosis rather than assumed.
4. Unrelated memory formation, retrieval, and data behavior remains unchanged.

## Risks

- The reported mismatch may arise in UI state, persistence, server resolution, or provider dispatch; changing only one layer without tracing the full path may mask the issue.
- Historical CR042 design notes describe a character-scoped connection fallback, but do not establish that current runtime behavior follows that contract or that source-conversation connections are the cause.
- Embedding configuration may be separate from the formation LLM connection and should not be conflated without evidence.

## Validation and acceptance

- Record the selected, persisted, resolved, and provider-used connection identities for the relevant formation path.
- Add or update a focused regression that fails for the observed mismatch and passes after the correction.
- Run the narrowest relevant app checks once and report any broader check limitation.
- Integrate the verified fix into local nested `main` as directly authorized. Do not publish or change remotes.
