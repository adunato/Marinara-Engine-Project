# Fork housekeeping replay contract

This document records the non-destructive housekeeping result for the maintained
Marinara Engine fork. It is the index for replaying the retained application
change-request units; the per-CR `ALIGNMENT.md` files contain the detailed
contracts.

## Fixed evidence

- Housekeeping baseline: `1a299369ac7025028c3ce1b80cc59f47b7b0691b`.
- Source fork `main`: `c7f0431099385ab60f24683b9fd9daf7a4caf0e9`.
- Reconstructed candidate: `housekeep/2026-09-10-c7f043109` at
  `cbf6a09d472c7ff9ed1e424ab126031094af5a41`.
- Candidate and source final trees are identical at
  `ea8d6b2f1e06fa3b46dc7191e1aa70e355ad8d72`.

## Exact candidate replay order

Starting at the fixed baseline, replay these candidate commits in order:

1. CR027 — `0d439fd5e` (source `80f688df2`).
2. CR042 — `8984443dc` (source `4ef545309`, `02a92c9c3`, `faa48ffc0`,
   `be9f92b91`, `49ddc81ef`, `71e9204b5`; folded `024da2b29`).
3. CR044 — `6d0a36360` (source `564147a4a`, `9f9d5041f`, `736e9873b`,
   `b1316bd71`).
4. CR045 — `8f2f80b3d` (source `e01207c0f`, `2e9506b5e`; folded
   `cac782f1b`, `46c3eeacc`, `95f12b8da`, `29edd141d`).
5. CR046 — `55c686835` (source `2c43888de`).
6. CR047 — `6e9ecaa8d` (source `f6d017398`, `934e07d6d`).
7. CR048 — `00a664579` (source `480cd8bac`).
8. Shared server/staging prerequisites — `6f0c80a46` (source
   `15f69a1af`, `9ccba44d1`, `2a3ea0d78`, `70e7027d2`, `a8cf3c041`,
   `3641ad505`, `37380e525`; provisional ownership).
9. Provisional CR050 orphan — `be19e4126` (source `2d43e0410`).
10. CR051 — `9dfe45670` (source `c0b4317f8`).
11. CR049 — `8938d617f` (source `ab017e344`).
12. CR052 — `8aa5b40cb` (source `9605197c9`, `38cc138ab`).
13. CR053 — `49ae22bbc` (source `5f0ab6499`, `fcaafd818`).
14. CR054 — `68b676f51` (source `e1fa68f9d`).
15. CR055 — `89f6910d0` (source `899d61a51`).
16. CR057 — `e25001c39` (source `a6886412c`).
17. CR056 — `5e5ccee4a` (source `c1930c34b`).
18. CR058 — `cbf6a09d4` (source `b392527a0`).

The dependency constraints are: CR042 precedes CR044; CR044 precedes CR052,
CR054, and CR056; CR052 precedes CR053; CR054 precedes CR055; CR042 precedes
CR047, which precedes CR057 and CR058. CR045 relies on upstream CR035/CR041
staging behavior. CR046 is a compatibility prerequisite for the staging tree.
The replay order above is the proven candidate order, not numeric CR order.

## History classification and omissions

The candidate folds fixup, review, debug, and mechanical commits into the
owning unit as identified above. The original integration merges are not
replayed as independent behavior: `187093fbc` (CR049), `c4fac6058` (CR052),
`eb53f1a4d` (CR053), `ab286489a` (CR054), and `c7f043109` (CR058). Their
final trees are represented by the ordered candidate units.

The seven shared server/staging commits are retained as one provisional
compatibility unit because no safe CR owner was established. CR050's
embedding-redaction commit is retained as a provisional orphan record; no
CR050 directory or tracker row is created by this housekeeping pass.

CR027's maintained unit is the standalone Phoenix integration documented in
`change_requests/CR027_phoenix_integration/`; the archived raw-stream HLD and
the older tracker wording do not by themselves establish the same unit. CR027
therefore receives an explicit replay contract with that scope and uncertainty.
CR048 and CR055 tracker states conflict with their integrated application
behavior; this contract records the conflict without changing the tracker.
CR027's older archived documentation also has a historical commit reference
that differs from the retained source mapping and is left unchanged.

## Validation and authority

The candidate was reconstructed from the fixed baseline, its worktree was
clean, and its final tree matched source `main` exactly. The integrated
`pnpm check` was not run because the temporary candidate worktree had no
installed dependencies. No history replacement, archive tag, branch movement,
fetch, pull, push, or tracker update occurred.
