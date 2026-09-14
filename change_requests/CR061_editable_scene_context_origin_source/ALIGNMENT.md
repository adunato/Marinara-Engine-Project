# CR061 alignment contract

## Canonical unit

- Canonical candidate commit: `be3335944ef7e43a65891207e9fd5d28a870fd39`.
- Source application commit: `500ec620e0b44a406ba5f55b1dec872cc78f9b41`.
- Housekeeping replay baseline: CR060 candidate commit
  `96b1a1abebcd00f6867584f905d8f147e6c16d5b`.
- Local integration: included in final candidate/local nested `main`
  `641bd83f530cdba5dd894ed6e7797d65f76670cf`; no remote publication.
- Dependencies: CR059 and CR060. Replay after the CR059 source-relation and
  current-day context contracts and the CR060 Scene-create intent boundary.

## Replay invariants

- `/scene [description]` and `/rp [description]` retain the existing
  preferences modal and user inputs. Direct simplified creation remains
  planner-free and creates zero messages; argument-free invocation remains
  valid.
- Direct creation stores only a deterministic, labelled, escaped template of
  user description, POV, tense, and extra instructions in the editable
  `sceneSystemPrompt`. It adds no generated scenario/premise/setup text and
  no transcript; generic Scene instructions continue to apply.
- Every new Scene with an originating Conversation initializes one
  directional CR059 source (`Scene -> Conversation`) while preserving the
  existing Scene origin/lifecycle link. The source is editable, creates no
  reciprocal relation, and uses CR059 ownership/access and source rules.
- Scene generation resolves origin context live through CR059: visible
  current-day messages only, source attribution, sanitization, hidden-message
  exclusion, source-local timezone/rollover, and existing overflow policy.
  Do not copy a static transcript into the editable instructions.
- Newly planned Scenes do not persist a duplicate `sceneConversationContext`
  snapshot once the origin source is established. Other planner-generated
  metadata and initial messages remain unchanged, and existing legacy Scenes
  remain readable without migration.
- Scene authorization, participant/persona/connection and lorebook
  inheritance, linkage, active-state behavior, and unrelated creation flows
  remain intact. Source/Scene creation failures must not leave partial CR061
  records or mutate the originating chat.

## Touchpoints and validation

Replay touches Scene slash-command/preferences restoration and direct-create
normalization, the editable Scene instruction settings copy, Scene creation
origin/source initialization, CR059 source compilation during generation, and
planned-Scene legacy-context handling. The canonical application validation
passed the focused lineage regression plus shared/server/client builds, lint,
and targeted Prettier checks. Primary `pnpm build` passed. Full `pnpm check`
remains blocked only by unrelated repository-wide Prettier debt (1,334 files);
CR061 TypeScript files passed targeted Prettier validation.

## Coupling / uncertainty

Preserve CR059 source ordering, compatibility, visibility, attribution,
sanitization, current-day, and overflow behavior. Preserve CR060's explicit
`planned`/`empty` Scene-create intent boundary. If future upstream changes
alter Scene creation, source relations, prompt assembly, or legacy context
reads, revalidate direct/planned separation, default origin-source creation,
live source context, editable instructions, and zero-message direct creation.
