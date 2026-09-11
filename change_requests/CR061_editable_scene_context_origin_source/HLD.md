# CR061 - Editable Scene Context and Origin Source

_Status: Approved; ready for implementation._

## 1. Problem

CR060 simplified `/scene` and `/rp` creation by removing the planner, user
preferences, description input, and initial generated messages. That removed
useful user-authored direction along with the LLM-generated scenario text.
Separately, CR059 provides a directional, editable source-chat relation and a
runtime compiler for live current-day messages, but newly created Scenes do
not yet automatically select their originating Conversation as a source.

The result is that a simplified Scene cannot retain the user's description,
point of view, tense, or extra instructions in an editable form, and Scene
generation cannot consistently use the live context of the Conversation that
originated it. Planned Scenes may also retain a duplicate legacy bounded
`sceneConversationContext` snapshot after CR059 makes the origin source
available.

## 2. Goals

- Restore `/scene [description]` and `/rp [description]` together with the
  existing POV, tense, and extra-instructions preferences modal.
- Keep simplified creation free of the LLM planner and create the Scene with
  zero messages.
- Compile the description and preferences into a labelled, escaped,
  application-owned template stored in the editable `sceneSystemPrompt`.
  The template augments the generic Scene instructions and remains editable in
  Chat Settings.
- Automatically create the first directional CR059 source link from every
  newly created Scene to its originating Conversation, while preserving the
  existing Scene lifecycle/linkage relation.
- Resolve origin context at generation time through CR059's live visible
  current-day source compiler rather than copying a transcript into the
  Scene's editable instructions.
- Stop newly planned Scenes from writing a duplicate generated bounded
  `sceneConversationContext` snapshot once the origin source is present, while
  preserving other planner-generated Scene content, messages, and compatibility
  for existing Scenes.
- Update Scene-instruction help text so users understand that the field is
  editable user-authored direction rather than only planner-generated text.

## 3. Scope and non-goals

### In scope

- The `/scene` and `/rp` command dispatch and existing preferences modal input
  path.
- Procedural construction and persistence of the editable Scene instruction
  template for the simplified direct-create path.
- Server-side creation of the directional Scene-to-origin source relation for
  all new Scenes, with safe atomic behavior and existing ownership/access
  checks.
- Scene generation integration with CR059's source relation/compiler and
  removal of duplicate legacy snapshot creation for newly planned Scenes.
- Chat Settings copy/help text and focused server/shared/client regressions.

### Out of scope

- Reintroducing any LLM planner call for simplified argument-free creation.
- Generating a scenario, premise, setup summary, guide narrator, assistant
  opener, or other generated initial content for the simplified path.
- Copying a static origin transcript into `sceneSystemPrompt` or persisting a
  second transcript representation.
- Redesigning CR059 source selection, source ordering, overflow, sanitization,
  or mode compatibility rules.
- Rewriting existing Scene records or removing legacy context from old Scenes;
  they retain compatibility and are handled only by existing runtime behavior.
- Changing unrelated Scene creation flows, authorization policy, providers,
  persistence architecture, or database behavior beyond the source relation
  needed by the approved contract.

## 4. Proposed solution

The existing `/scene` and `/rp` command path should again accept an optional
description and open the established preferences modal. The simplified
creation branch still bypasses the LLM planner and creates no initial
messages. Instead, the server or shared creation helper builds a deterministic
template from the user inputs and stores it in the Scene's editable
`sceneSystemPrompt`. The template must use clear labels and the established
escaping/delimiter rules, for example:

```text
User-provided scene direction:
<description>

Writing preferences:
- Point of view: <pov>
- Tense: <tense>
- Additional instructions: <extra instructions>
```

Empty fields are omitted or represented according to the existing preferences
contract. The stored value augments the generic Scene instructions and is
visible/editable through Chat Settings. It is not emitted as a message and is
not treated as an LLM-generated scenario or premise.

During creation, resolve the originating Conversation and atomically persist
the first directional CR059 source relation (`Scene -> Conversation`) along
with the new Scene. Validate ownership/access, reject self or invalid source
references, preserve the existing Scene origin/lifecycle link, and avoid
leaving a Scene without a consistent source relation after partial failure.
The relation remains editable through CR059's existing source settings; users
may remove it or add other sources without changing the origin link.

At normal Scene generation time, CR059 compiles the selected origin source's
live visible current-day messages using its source-local timezone and rollover
configuration. No transcript snapshot is added to `sceneSystemPrompt`.
For newly planned Scenes, stop persisting the duplicate generated bounded
`sceneConversationContext` once the CR059 origin source is established, while
retaining all other planned metadata and initial messages. Existing Scenes
with that field continue to load safely.

## 5. Invariants and acceptance expectations

- `/scene <description>` and `/rp <description>` preserve the existing modal
  and preference inputs; argument-free invocation remains valid.
- Simplified direct creation never invokes the LLM planner and creates zero
  messages.
- Simplified direct creation stores only procedural, labelled user direction
  in the editable Scene instruction field; no generated scenario/premise/setup
  or transcript is added.
- Scene instructions remain editable in Chat Settings and continue to augment
  generic Scene instructions.
- Every new Scene has, when an originating Conversation exists, one initial
  directional CR059 source link to that Conversation; the link is editable and
  does not create a reciprocal source relation.
- Origin context is live, visible, current-day, source-attributed, sanitized,
  and compiled by CR059 at normal generation time.
- Newly planned Scenes do not persist duplicate `sceneConversationContext`,
  while planner-generated non-context metadata and messages remain unchanged.
- Existing Scenes with legacy context remain readable and do not require a
  migration.
- Invalid or inaccessible origins fail safely without partial source/Scene
  records, and source relation writes do not mutate the originating chat.
- Existing Scene authorization, participant/persona/connection copying,
  lorebook inheritance, linkage, active-state behavior, and other creation
  flows remain intact.

## 6. Risks and mitigations

- **Input loss or prompt ambiguity:** use the existing modal contract,
  labelled sections, escaping, and prompt-boundary regression assertions;
  preserve empty-field behavior explicitly.
- **Duplicate or stale origin context:** persist only a directional source ID
  and rely on CR059's live compiler; stop new snapshot writes while retaining
  legacy read compatibility.
- **Partial source creation:** perform Scene and initial source-link writes in
  one transaction or equivalent atomic boundary, with failure cleanup and
  authorization checks.
- **Flow regression:** keep the simplified direct path distinct from planner-
  backed flows and test both direct and planned creation behavior.
- **Privacy leakage:** re-use CR059's server-side ownership/access, hidden
  message, sanitization, and target-exclusion rules rather than trusting
  client-selected IDs.
- **Prompt growth:** retain CR059's current-day and overflow policy; do not
  copy or summarize source transcripts into editable instructions.
- **Legacy compatibility:** preserve safe reads for existing
  `sceneConversationContext` values and avoid destructive migrations.

## 7. Validation

- Focused command/client regressions for description restoration, modal POV,
  tense, and extra-instruction capture; direct planner bypass; argument and
  alias behavior; and editable instruction persistence.
- Focused server/shared regressions for deterministic template construction,
  escaping, empty fields, default instruction augmentation, zero direct-create
  messages, and absence of generated metadata.
- Source relation regressions proving atomic Scene/origin-link creation,
  ownership/access validation, directional semantics, editable source lists,
  live current-day compilation, and no static transcript copy.
- Planned-Scene regression proving the duplicate new
  `sceneConversationContext` snapshot is not written while other generated
  content/messages remain intact; legacy Scenes remain readable.
- Scene generation regressions proving origin source attribution, hidden
  message exclusion, source-local day behavior, and preservation of CR059
  source exclusions/overflow policy.
- Run focused checks, changed-surface typecheck/lint, `pnpm check`, and
  `git diff --check`; run `pnpm db:push` if relation/schema verification is
  required. Build the primary checkout after integration. Discuss focused
  Playwright E2E coverage for the user-facing command/settings behavior.

## 8. Rollback

Revert the focused CR061 application commits and retire the temporary
worktree. Preserve existing Scenes, messages, editable prompts, and legacy
`sceneConversationContext` data; no destructive migration or transcript
cleanup is part of rollback. If relation writes require rollback cleanup,
remove only CR061-created links through a reviewed, bounded operation and
leave source chats untouched.

