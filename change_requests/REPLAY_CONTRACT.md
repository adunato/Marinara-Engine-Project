# Fork housekeeping replay contract

This document records the non-destructive housekeeping result for the maintained
Marinara Engine fork. It is the index for replaying the retained application
change-request units; the per-CR `ALIGNMENT.md` files contain the detailed
contracts.

## Fixed evidence

- Housekeeping baseline: `1a299369ac7025028c3ce1b80cc59f47b7b0691b`.
- Final local fork `main`: `7b016a0fa23d2b80ea6aaf1450515c660b2a8200`.
- Reconstructed candidate: `housekeep/2026-09-11-cr050-folded` at
  `7b016a0fa23d2b80ea6aaf1450515c660b2a8200`.
- Candidate and source final trees are identical at
  `ea8d6b2f1e06fa3b46dc7191e1aa70e355ad8d72`.

## Exact candidate replay order

Starting at the fixed baseline, replay these candidate commits in order:

1. CR027 — `9faeea3c6c97f82b35129d8562fb342245015b58` (source `80f688df2`).
2. CR042 — `c26c850e42e79bdb3337981c101235178c67b2c9` (source `4ef545309`, `02a92c9c3`, `faa48ffc0`,
   `be9f92b91`, `49ddc81ef`, `71e9204b5`; folded `024da2b29`).
3. CR044 + folded CR050 correction — `6f0b0a91001133178d3437961074bf61f207e399` (source `564147a4a`, `9f9d5041f`, `736e9873b`,
   `b1316bd71`, `2d43e0410`; includes the CR050 regression).
4. CR045 — `ff0b0dc351b37d070806d777b19cfc28c4342f7b` (source `e01207c0f`, `2e9506b5e`; folded
   `cac782f1b`, `46c3eeacc`, `95f12b8da`, `29edd141d`).
5. CR046 — `b7c65c84fc0737996028fd1d8079b1be816c22e9` (source `2c43888de`).
6. CR047 — `ff7da1564ea5be8909e3cb4c1ba9640a64d528b8` (source `f6d017398`, `934e07d6d`).
7. CR048 — `6e33270eb59cb231d37876fb4a024a94258b61c1` (source `480cd8bac`).
8. Shared server/staging prerequisites — `45ddcb91fc2e8e7b7d74708aa0dca94ffa05144f` (source
   `15f69a1af`, `9ccba44d1`, `2a3ea0d78`, `70e7027d2`, `a8cf3c041`,
   `3641ad505`, `37380e525`; provisional ownership).
9. CR051 — `510417108d7def3dda84cf2898637bc9b2f0cfcc` (source `c0b4317f8`).
10. CR049 — `860f04725387783c55daec7303a471113a7c88a3` (source `ab017e344`).
11. CR052 — `88b201f15bf34fc7b907d2f94a64c5ef9af6bdb6` (source `9605197c9`, `38cc138ab`).
12. CR053 — `f7412094687a56d3c7dc8961398469c02e70d584` (source `5f0ab6499`, `fcaafd818`).
13. CR054 — `84b96c790709d69a2757c1fa0c3eb1b06d1b5aaa` (source `e1fa68f9d`).
14. CR055 — `6bd775f51baefc5f8cceee008e3093e29c0b01f0` (source `899d61a51`).
15. CR057 — `297e4cd4a9ac611ae1eaa481f67bb920e1c56014` (source `a6886412c`).
16. CR056 — `07bbfec106c3f35d8d53075dbff6a4f49aa51f38` (source `c1930c34b`).
17. CR058 — `7b016a0fa23d2b80ea6aaf1450515c660b2a8200` (source `b392527a0`).

The dependency constraints are: CR042 precedes CR044; CR044 precedes CR052,
CR054, and CR056; CR052 precedes CR053; CR054 precedes CR055; CR042 precedes
CR047, which precedes CR057 and CR058. CR045 relies on upstream CR035/CR041
staging behavior. CR046 is a compatibility prerequisite for the staging tree.
The replay order above is the proven candidate order, not numeric CR order.

## History classification and omissions

The candidate folds fixup, review, debug, mechanical commits, and the CR050
correction into 17 linear units. The original integration merges are not
replayed as independent behavior: `187093fbc` (CR049), `c4fac6058` (CR052),
`eb53f1a4d` (CR053), `ab286489a` (CR054), and the former-main merge
`c7f043109` (CR058). Their final trees are represented by the ordered candidate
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
CR048 and CR055 tracker states conflict with their integrated application
behavior; this contract records the conflict without changing the tracker.
CR027's older archived documentation also has a historical commit reference
that differs from the retained source mapping and is left unchanged.

## Validation and authority

The 17-unit candidate was reconstructed from the fixed baseline, validated, and
installed as local nested `main`; its final tree is
`ea8d6b2f1e06fa3b46dc7191e1aa70e355ad8d72`. Archive tag
`archive/2026-09-11/main-before-cr050-fold` preserves `cbf6a09d`; the earlier
`archive/2026-09-11/main-before-housekeeping` preserves `c7f043109`. The
remote `origin/main` remains `c7f043109` and `upstream-main` remains
`1a299369a`; no push or remote update occurred.
