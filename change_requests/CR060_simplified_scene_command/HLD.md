# CR060 - Simplified `/scene` Command

_Status: Approved; ready for implementation._

## 1. Problem

The current `/scene [description]` flow (also exposed through the `/rp` alias)
opens the preferences modal, calls the LLM planner, and then calls Scene
creation. Creation currently writes generated scenario metadata together with
a participation-guide narrator message and an assistant-opening message. The
approved command should create the same kind of Scene without any generated
scenario/premise/setup/context metadata or initial messages.

## 2. Goals

- Make `/scene` and `/rp` argument-free commands.
- Bypass the preferences modal and LLM planner for these commands.
- Create a Scene through the existing direct creation infrastructure with zero
  messages and no generated scenario, premise, setup, or context metadata.
- Preserve authorization, participant/persona/connection copying, lorebook
  inheritance, Scene linkage, active-Scene behavior, and existing server/default
  system-prompt behavior without generated prompt content.
- Reject supplied command arguments using the existing command usage/error
  convention and do not create a Scene for those invocations.
- Preserve other Scene planning/creation flows and unrelated commands.

## 3. Scope and non-goals

### In scope

- Client slash-command dispatch and its Scene creation/generation helper.
- The Scene-create request/shared types and server route normalization only as
  needed for the direct no-content request.
- Focused command and integration/regression coverage for direct creation,
  rejected arguments, and preserved Scene infrastructure.
- User-facing documentation updates required by the implementation workflow.

### Out of scope

- Changes to the preferences modal, LLM planner, or other flows when they are
  used outside the argument-free `/scene` and `/rp` command path.
- Changes to Scene editing, later generation, message sending, authorization
  policy, persistence architecture, provider behavior, or unrelated commands.
- Generated prompt content, scenario/premise/setup/context metadata, guide
  narrator messages, or assistant-opening messages for successful simplified
  command invocations.

## 4. Approved solution

When the slash-command dispatcher receives `/scene` or `/rp` with no
arguments, it should invoke the existing Scene creation lifecycle directly.
The command must not open the preferences modal or call the LLM planner. The
direct request should use the existing authorization and creation boundaries,
including participant/persona/connection copying, lorebook inheritance,
linkage, active-Scene behavior, and normal persistence/default handling.

The successful direct request creates zero messages. It stores no generated
scenario, premise, setup, or context metadata. The existing server/default
system prompt behavior remains available, but no generated prompt content is
introduced by this command.

If `/scene` or `/rp` is supplied an argument, the dispatcher must use the
existing command usage/error convention and must not open the modal, call the
planner, or create a Scene. Existing planner-backed or other Scene creation
flows remain unchanged. The implementation should adapt shared request types
or server route normalization only where the current direct request contract
requires it; it must not redesign Scene creation.

## 5. Invariants and acceptance expectations

- `/scene` with no arguments creates one normal Scene through the existing
  authorized lifecycle.
- `/rp` with no arguments has the same direct-creation behavior.
- Neither successful command opens the preferences modal or invokes the LLM
  planner.
- Successful simplified creation produces zero messages: no guide narrator and
  no assistant opener.
- Successful simplified creation stores no generated scenario, premise, setup,
  or context metadata.
- Participant/persona/connection copying, lorebook inheritance, Scene linkage,
  active-Scene behavior, persistence, and default system-prompt behavior stay
  intact.
- `/scene <argument>` and `/rp <argument>` follow the existing usage/error
  convention and create no Scene.
- Other Scene planning/creation flows preserve their existing behavior.
- Authorization failures and other creation failures retain current handling
  and do not leave partial records.

## 6. Risks and mitigations

- **Command-path regression:** bypassing the modal/planner could accidentally
  skip creation setup. Exercise the existing authorization, copying,
  inheritance, linkage, active-state, and persistence assertions in focused
  integration coverage.
- **Unexpected generated content:** shared defaults or server normalization
  could recreate metadata or messages. Assert persisted metadata and message
  counts, while separately asserting retained default system-prompt behavior.
- **Argument compatibility:** callers may still send descriptions. Use the
  established usage/error response and assert that argument-bearing commands
  have no creation side effect.
- **Flow contamination:** changing shared creation code could affect planner-
  backed flows. Keep the direct request path explicit and regression-test an
  existing planner-backed flow where practical.

## 7. Validation

- Focused client slash-command regression proving argument-free `/scene` and
  `/rp` dispatch directly and argument-bearing forms use the existing error
  convention without creation.
- Focused server/integration regression proving authorization, participant/
  persona/connection copying, lorebook inheritance, linkage, active-Scene
  behavior, persistence, zero messages, and absence of generated metadata.
- Regression proving the existing server/default system prompt behavior remains
  available without generated prompt content.
- Regression for unauthorized/failing creation and preservation of another
  Scene planning/creation flow.
- Run the focused integration/regression checks and `pnpm check`, followed by
  `git diff --check`.
- After implementation, discuss with the user whether focused Playwright E2E
  validation is wanted for the user-facing slash-command behavior.

## 8. Rollback

Revert the focused CR060 application commit(s) and remove the temporary
application worktree after successful validation. Do not delete or rewrite
existing Scenes, messages, metadata, or user-owned data as part of rollback.
