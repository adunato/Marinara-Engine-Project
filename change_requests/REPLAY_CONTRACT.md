# Fork housekeeping replay contract

This document records the non-destructive housekeeping result for the maintained
Marinara Engine fork. It is the index for replaying the retained application
change-request units; the per-CR `ALIGNMENT.md` files contain the detailed
contracts.

## Fixed evidence

- Housekeeping baseline: `1a299369ac7025028c3ce1b80cc59f47b7b0691b`.
- Final local fork `main`: `61bfe36fc150cd665641a1ffad80177f8b4b7798`.
- Reconstructed candidate: `housekeep/2026-09-11-cr055-folded` at
  `61bfe36fc150cd665641a1ffad80177f8b4b7798`.
- Candidate and source final trees are identical at
  `ea8d6b2f1e06fa3b46dc7191e1aa70e355ad8d72`.

## Exact candidate replay order

Starting at the fixed baseline, replay these candidate commits in order:

1. CR027 — `ca230c678d255327663c33c9439290d21237c143` (source `80f688df2`).
2. CR042 — `a5dfda5f4d4fead45832ce380e0554a2cb6c5caf` (source `4ef545309`, `02a92c9c3`, `faa48ffc0`,
   `be9f92b91`, `49ddc81ef`, `71e9204b5`; folded `024da2b29`).
3. CR044 + folded CR050 correction — `188c98b2395d52455e0fd2bad685db12067e278e` (source `564147a4a`, `9f9d5041f`, `736e9873b`,
   `b1316bd71`, `2d43e0410`; includes the CR050 regression).
4. CR045 — `f25e7dc28a6db4c9e59a3bd09bd17a1de87cc99c` (source `e01207c0f`, `2e9506b5e`; folded
   `cac782f1b`, `46c3eeacc`, `95f12b8da`, `29edd141d`).
5. CR046 — `6c74cee3990b145585c3a769718e6b27dc1a4c5a` (source `2c43888de`).
6. CR047 — `9e0b4b21b1d1873c233b82a1a19d49ab12eda791` (source `f6d017398`, `934e07d6d`).
7. CR048 — `a527dd87a8fc76d144e9fab6fb0d289f6d3c306f` (source `480cd8bac`).
8. Shared server/staging prerequisites — `dfa629e11cff5d0af8c9bc984d9df55f315f9d82` (source
   `15f69a1af`, `9ccba44d1`, `2a3ea0d78`, `70e7027d2`, `a8cf3c041`,
   `3641ad505`, `37380e525`; provisional ownership).
9. CR051 — `2a82182810aaf226cc0eccd752234ef4001913e8` (source `c0b4317f8`).
10. CR049 — `e94b33c12039a8b29df844ae50ae719df75e857c` (source `ab017e344`).
11. CR052 — `1d05eb0ced1c9bc9ba7d4c82f6f59638ef406fd3` (source `9605197c9`, `38cc138ab`).
12. CR053 — `49fa43559c7d7505aadb484a07b7fae6ee36cb45` (source `5f0ab6499`, `fcaafd818`).
13. CR054 + folded CR055 finalization follow-up — `d5c2a050ede0b4f4220674d4c5db3ecc642d8a1b` (source `e1fa68f9d`, `899d61a51`; includes the finalization regression).
14. CR057 — `b20b0dc3652f2acec0e598230fade2d75a12ecad` (source `a6886412c`).
15. CR056 — `c16aec1e69f457242d08baff739a994226cbc9d9` (source `c1930c34b`).
16. CR058 — `61bfe36fc150cd665641a1ffad80177f8b4b7798` (source `b392527a0`).

The dependency constraints are: CR042 precedes CR044; CR044 precedes CR052,
CR054, and CR056; CR052 precedes CR053; CR042 precedes CR047, which precedes
CR057 and CR058. CR055 is a folded CR054 follow-up, not a separate replay
unit. CR045 relies on upstream CR035/CR041
staging behavior. CR046 is a compatibility prerequisite for the staging tree.
The replay order above is the proven candidate order, not numeric CR order.

## History classification and omissions

The candidate folds fixup, review, debug, mechanical commits, the CR050
correction, and the CR055 finalization follow-up into 16 linear units. The
original integration merges are not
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
CR048 tracker state conflicts with integrated application behavior. CR055 is
retained as a directory for its design/test evidence, but its implementation
is recorded here and in CR054's contract as a folded follow-up; no lifecycle
row or directory is removed.
CR027's older archived documentation also has a historical commit reference
that differs from the retained source mapping and is left unchanged.

## Validation and authority

The 16-unit candidate was reconstructed from the fixed baseline, validated, and
installed as local nested `main`; its final tree is
`ea8d6b2f1e06fa3b46dc7191e1aa70e355ad8d72`. Archive tag
`archive/2026-09-11/main-before-cr055-fold` preserves `7b016a0f`; the earlier
`archive/2026-09-11/main-before-cr050-fold` preserves `cbf6a09d`, and
`archive/2026-09-11/main-before-housekeeping` preserves `c7f043109`. The
remote `origin/main` remains `c7f043109` and `upstream-main` remains
`1a299369a`; no push or remote update occurred.
