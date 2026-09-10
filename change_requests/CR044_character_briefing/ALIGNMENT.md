# CR044 alignment contract

## Canonical unit

- Candidate commit: `6d0a36360a1e0d7e030e5bb2f7298beeb3ff04e1`.
- Source commits: `564147a4a`, `9f9d5041f`, `736e9873b`, `b1316bd71`.
- Baseline: `1a299369ac7025028c3ce1b80cc59f47b7b0691b`.
- Dependencies: CR042; later CR052, CR054, CR055, and CR056 depend on it.

## Replay invariants

- Briefing is character-owned, editable, additive context and is independent of
  any particular Conversation.
- V1 uses manual generation, a source template, latest-briefing persistence,
  constrained `search_character_daily_memories`, and Conversation injection.
- Existing Conversation context, provider behavior, and unrelated tools remain
  unchanged; tool rounds and final publication preserve the documented atomic
  boundary.
- Entity/reference parsing respects instruction boundaries and accepts valid
  final references adjacent to the enclosing terminator.

## Touchpoints and validation

Replay covers briefing shared types/storage/routes/service, agent-tool wiring,
entity/reference parsing, generation context assembly, and Character Editor UI.
Source evidence records focused parser/regression checks and a staging
production build passing.

## Coupling / uncertainty

CR042 retrieval is the only intended memory dependency. CR052/054/055 alter
provider-round behavior later and must replay after this unit.
