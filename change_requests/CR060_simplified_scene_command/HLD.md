# CR060 - Simplified `/scene` Command

_Status: Draft; awaiting approval._

## 1. Problem

The current `/scene [description]` flow (also exposed through the `/rp` alias)
opens the preferences modal, calls the scene planner, and then calls Scene
creation. Creation currently writes generated metadata together with a
participation guide and assistant-opening messages. Some workflows need the
same Scene infrastructure and lifecycle without supplying scenario
information or initial messages. Empty roleplay-chat persistence is already
supported, so the command should create that empty Scene state without
inventing replacement content.

## 2. Goals

- Simplify `/scene` so it can create a Scene without scenario information.
- Create the Scene without initial messages.
- Preserve the current Scene creation infrastructure, including authorization,
  persistence, relationships, defaults, and lifecycle behavior.
- Preserve existing command behavior for callers that still provide the
  supported inputs unless an approved compatibility decision changes it.
- Keep the change scoped to command handling and the smallest required
  creation-contract adjustments; do not redesign Scene infrastructure.

## 3. Scope and non-goals

### In scope

- The `/scene` command's accepted input and mapping into the existing Scene
  creation flow.
- The Scene creation request/validation boundary needed to represent no
  scenario and no initial messages.
- Focused coverage proving the resulting Scene is created through the normal
  infrastructure and starts without those content sections.

### Out of scope

- Changes to Scene editing, generation, message sending, or post-creation
  population flows.
- Changes to authorization, persistence architecture, Scene relationships,
  provider behavior, or unrelated commands.
- Removing support for existing `/scene` inputs without an explicit approval
  decision.

## 4. Proposed solution

Inspect the current `/scene` command contract and its existing Scene creation
service before selecting implementation files. Add the smallest compatible
command path that invokes the existing creation lifecycle while leaving the
scenario field and initial-message collection absent or empty according to an
approved representation. The command must continue to use the existing
authorization and persistence boundaries, and creation must remain atomic with
the same defaults and relationships as today. Planning must decide whether to
bypass the planner/preferences modal or retain that flow while discarding its
content output.

The implementation must establish whether the simplified command is a new
input form, a no-content form of the existing syntax, or a replacement for
required arguments. Existing callers and any API/UI consumers must be checked
before changing the input contract. Exact empty representation (null versus
omitted versus an empty value) and command-input compatibility are planning
prerequisites, not assumptions of this HLD.

## 5. Invariants and acceptance expectations

- A successful simplified `/scene` invocation creates a normal Scene through
  the existing authorization, persistence, defaults, and relationship flow.
- The created Scene contains no scenario information and no initial messages,
  using the approved empty representation.
- No synthetic placeholder scenario or initial message is generated.
- Existing supported `/scene` behavior remains unchanged unless explicitly
  amended during planning.
- Invalid input and authorization failures retain current error handling.
- Scene creation remains atomic; a failed creation does not leave partial
  records.

## 6. Risks and mitigations

- **Contract ambiguity:** changing required inputs without understanding
  existing callers could break integrations. Inventory command consumers and
  approve the compatibility form before implementation.
- **Incorrect empty state:** null, omitted, and empty values may have different
  persistence or runtime meanings. Confirm the current schema/service
  contracts and add assertions for the chosen representation.
- **Lifecycle bypass:** a new command shortcut could skip authorization,
  defaults, or relationships. Route the simplified form through the existing
  Scene creation boundary and test persisted results.
- **Accidental content creation:** defaults or command parsing could synthesize
  scenario/messages. Add focused regressions that inspect the created Scene's
  content collections and fields.

## 7. Planning approval gates

Before implementation approval, resolve:

1. Whether the simplified form retains `/scene <description>` (and the `/rp`
   alias), becomes argument-free, or supports both forms.
2. Whether the preferences modal/planner is bypassed, retained and ignored, or
   adapted for the simplified flow.
3. Whether “no scenario information” means only omitting `sceneScenario` or
   omitting all generated scene metadata, including the participation guide.
4. The exact empty representation for scenario information and initial
   messages (omitted, `null`, empty collection, or another existing contract).
5. Whether existing non-command Scene creation consumers require any request
   type or validation changes.

## 8. Validation

- Focused command/service regression for a simplified `/scene` creation.
- Persisted-result assertions covering authorization, normal Scene defaults and
  relationships, absent/empty scenario information, and zero initial messages.
- Compatibility regression for the approved existing input form(s), plus
  invalid-input and unauthorized-request behavior.
- Atomicity check confirming failed creation leaves no partial Scene records.
- Changed-surface typecheck/lint or the repository's proportionate baseline
  check, and `git diff --check`.
- If command behavior is user-facing through the UI, decide during planning
  whether focused Playwright coverage is warranted.

## 9. Rollback

Revert the focused CR060 application commit(s). No existing Scene records,
scenario data, or messages should be deleted or rewritten as part of rollback;
the change should be safe to disable at the command/creation-contract layer.
