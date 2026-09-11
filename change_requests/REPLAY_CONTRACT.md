# Fork housekeeping replay contract

This document records the non-destructive housekeeping result for the maintained
Marinara Engine fork. It is the index for replaying the retained application
change-request units; the per-CR `ALIGNMENT.md` files contain the detailed
contracts.

## Fixed evidence

- Housekeeping baseline: `1a299369ac7025028c3ce1b80cc59f47b7b0691b`.
- Final local fork `main`: `1bf28cd145bb670cec1a48ed68e46827135a6821`.
- Reconstructed candidate: `housekeep/2026-09-11-recent-crs-packed` at
  `1bf28cd145bb670cec1a48ed68e46827135a6821`.
- Candidate and source final trees are identical at
  `ea8d6b2f1e06fa3b46dc7191e1aa70e355ad8d72`.

## Exact candidate replay order

Starting at the fixed baseline, replay these candidate commits in order:

1. CR027 — `ce5a48d1aede285ecc72629cf254f99e3ffb67cb` (source `80f688df2`).
2. CR042 — `2cb6113206b4ccd41f33fa76505eaadda2915a56` (source `4ef545309`, `02a92c9c3`, `faa48ffc0`,
   `be9f92b91`, `49ddc81ef`, `71e9204b5`; folded `024da2b29`).
3. CR044 + folded CR050 correction — `efb8c56b173502f256393897bf1d21eb1bb4722c` (source `564147a4a`, `9f9d5041f`, `736e9873b`,
   `b1316bd71`, `2d43e0410`; includes the CR050 regression).
4. CR045 — `add0413fc709656e8cc4e746871a50633bcec627` (source `e01207c0f`, `2e9506b5e`; folded
   `cac782f1b`, `46c3eeacc`, `95f12b8da`, `29edd141d`).
5. CR046 — `21be8da1a22ba0117d9451ec41afc786da14a0d7` (source `2c43888de`).
6. CR047 — `13e28d83817c6326f6173b9a9dd7d5ac3e8797c1` (source `f6d017398`, `934e07d6d`).
7. CR048 — `cfb0b4c6dd7dc8d41738c765f6d31995adb3085b` (source `480cd8bac`).
8. Shared server/staging prerequisites — `29dd90bbd1b458463dfdea2372c7fcdbc4d35139` (source
   `15f69a1af`, `9ccba44d1`, `2a3ea0d78`, `70e7027d2`, `a8cf3c041`,
   `3641ad505`, `37380e525`; provisional ownership).
9. CR051 — `64277f56e7002bf1483dc7087151aac4d8efea96` (source `c0b4317f8`).
10. CR049 — `ece7ab21e62af172e35bf9a7b59a9b16404b1139` (source `ab017e344`).
11. CR052 — `da0524bf9912ccff360da0ebc8e942979a6369f8` (source `9605197c9`, `38cc138ab`).
12. CR053 — `b2a4cb3004fd8b2d7d5d8b821417eedb2da67a4a` (source `5f0ab6499`, `fcaafd818`).
13. CR054 + folded CR055 finalization follow-up — `d651b54b86c07c6578f2aef16d4e36f26063b4c4` (source `e1fa68f9d`, `899d61a51`; includes the finalization regression).
14. CR057 — `e090db1fa66af3c3d7bb098916c21fd290dca108` (source `a6886412c`).
15. CR056 — `979b2fbec10d7f999e5b8300a7f5631473adfd57` (source `c1930c34b`).
16. CR058 — `2e89a3c70ad0354276b5c7a1bca6993bbc53e3dc` (source `b392527a0`).
17. CR059 (feature) — `b4ffacb4f1a77424e8c00adff18890fafd882d62` (source feature `6aab3ccc0`; folded atomic-overflow diagnostic fix `3d43fa89e`).
18. CR059 (ordered replay/source-context safety follow-up) — `7f8a8edefe5f2dd6a2dd7adc1829918bc70ca6da` (source `a4ae30e18`).
19. CR060 — `3f34dd0c99a5e65bf26d6bd265ed6cc2efbe527b` (source `367626d4123bad18d46199863a1ab7e95bf33696`; integration merge `c9cff9edd` omitted).
20. CR061 — `1bf28cd145bb670cec1a48ed68e46827135a6821` (source `500ec620e0b44a406ba5f55b1dec872cc78f9b41`).

The dependency constraints are: CR042 precedes CR044; CR044 precedes CR052,
CR054, and CR056; CR052 precedes CR053; CR042 precedes CR047, which precedes
CR057 and CR058. CR055 is a folded CR054 follow-up, not a separate replay
unit. CR059's two commits remain ordered (feature, then replay/source-context
safety follow-up); CR060 follows CR059 and CR061 follows CR060. CR045 relies on upstream CR035/CR041
staging behavior. CR046 is a compatibility prerequisite for the staging tree.
The replay order above is the proven candidate order, not numeric CR order.

## History classification and omissions

The candidate folds fixup, review, debug, mechanical commits, the CR050
correction, and the CR055 finalization follow-up into 20 linear units. The
original integration merges are not
replayed as independent behavior: `187093fbc` (CR049), `c4fac6058` (CR052),
`eb53f1a4d` (CR053), `ab286489a` (CR054), `c9cff9edd` (CR060), and the
former-main merge `c7f043109` (CR058). Their final trees are represented by the ordered candidate
units; the authorized replacement is preserved by the archive tags below.

The seven shared server/staging commits are retained as one provisional
compatibility unit because no safe CR owner was established. CR050 is not an
orphan: its embedding-redaction behavior and regression are folded into the
CR044 canonical unit as a memory-tool output projection/privacy correction.
No CR050 directory or tracker row is created.

CR027's maintained unit is the standalone Phoenix integration documented in
`change_requests/CR027_phoenix_integration/`; the archived raw-stream HLD and
the older tracker wording do not by themselves establish the same unit. CR027
therefore receives an explicit replay contract with that scope and uncertainty.
CR048 tracker state conflicts with integrated application behavior. CR055 is
retained as a directory for its design/test evidence, but its implementation
is recorded here and in CR054's contract as a folded follow-up; no lifecycle
row or directory is removed.
CR027's older archived documentation also has a historical commit reference
that differs from the retained source mapping and is left unchanged.

## Validation and authority

The 20-unit candidate was reconstructed from the fixed baseline, validated, and
installed as local nested `main`; its final tree is
`93646152`. Archive tag
`archive/2026-09-11/main-before-recent-cr-pack` preserves `500ec620`; the earlier
`archive/2026-09-11/main-before-cr055-fold` preserves `7b016a0f`; the earlier
`archive/2026-09-11/main-before-cr050-fold` preserves `cbf6a09d`, and
`archive/2026-09-11/main-before-housekeeping` preserves `c7f043109`. The
remote `origin/main` remains `c7f043109` and `upstream-main` remains
`1a299369a`; no push or remote update occurred.
