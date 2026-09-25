# CR074 — Character Daily Memory Formation Diagnostics

Status: Approved for direct implementation
Owner: Marinara Engine
Scope: Server-side Character Daily Memory formation diagnostics and Phoenix model-span correlation

## Problem

Phoenix can report a successful model call even when a later parse, embedding, memory write, source-status update, or run-finalization step fails. The current failure report does not identify which post-model stage failed, and model spans do not carry stable identifiers for correlating them with a memory run and source.

## Goals

- Correlate each formation model span with opaque character, run, run-source, and source-conversation identifiers.
- Emit structured stage and outcome logs for source discovery, transcript construction, model call, output parsing, embedding, memory persistence, source status, run finalization, and the resulting run outcome.
- Identify the first failing stage without logging character names, prompts, transcripts, model output, memory text, or exception messages that could contain that content.
- Preserve all formation behavior and persisted status semantics.

## Proposed solution

Instrument the server formation service with structured stage logs that include only opaque IDs, stage, outcome, and safe error type. Add opaque run/source IDs to the existing Phoenix chat span through `ChatOptions.traceAttributes`. Log each source-status and run-finalization operation, and emit a final run outcome after the status is stored.

## Invariants

1. Instrumentation does not change generation, persistence, retry, or status behavior.
2. Telemetry contains opaque IDs and stage/result metadata only; it excludes names and story or model content.
3. A successful model span is distinguishable from subsequent parsing, embedding, persistence, source-status, and run-finalization outcomes.

## Risks

- Logs can identify the stage and error class but intentionally omit free-form exception messages to prevent story or secret leakage.
- Historical failures cannot be reconstructed from new instrumentation; it applies to future attempts.

## Validation

- Review the focused server diff and run a proportionate server-side integrity check if available.
- Confirm no prompt/output/memory content or character names are added to telemetry.
