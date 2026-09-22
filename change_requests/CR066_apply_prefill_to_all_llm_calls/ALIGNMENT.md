# CR066 Alignment Contract

## Canonical application patch

- Source behavior: `bee53d2d903c6a70ea2e590fb1db46e35b6df175`.
- Candidate replay commit: `d58756fa6`.
- Follow-ups: CR067 `799c0ab81`; CR068 `40e118452`, `fc57eb124`,
  `c99367be8`.
- Housekeeping baseline: `1a299369ac7025028c3ce1b80cc59f47b7b0691b`.
- Final candidate: `housekeep/2026-09-22-6ac53cf8` at `8b21556e7`.

## Replay contract

Preserve the connection-level **Apply to all LLM calls** setting and its
default-off behavior. When enabled, append configured Assistant Prefill and
supported Assistant Reasoning Prefill as one trailing partial assistant
continuation to every compatible registry-routed `chat` and `chatComplete`
request made through that connection. This includes main generation, `/scene`
planning/conclusion, automatic summaries, daily-memory formation, and other
compatible callers. Embeddings and non-chat interfaces remain unchanged.

Preserve trimmed values, provider-specific serialization, reasoning-provider
capabilities, connection isolation, and at-most-once deduplication. Existing
records need no migration. Character Briefing formation is deliberately not a
retained caller after the rebaseline and must not be reintroduced as a hidden
dependency.

## Validation evidence

- Shared, server, and client builds passed on the candidate worktree.
- The connection-prefill regression remains present in the candidate and was
  included in the retained-path validation plan.
- No database, release, remote, or server-start changes are part of this CR.
