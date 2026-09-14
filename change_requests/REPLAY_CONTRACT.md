# Fork housekeeping replay contract

This document records the non-destructive housekeeping result for the maintained
Marinara Engine fork. It is the index for replaying the retained application
change-request units; the per-CR `ALIGNMENT.md` files contain the detailed
contracts.

## Fixed evidence

- Housekeeping baseline: `1a299369ac7025028c3ce1b80cc59f47b7b0691b`.
- Final local fork `main`: `641bd83f530cdba5dd894ed6e7797d65f76670cf`.
- Reconstructed candidate: `housekeep/2026-09-14-bee53d2` at
  `641bd83f530cdba5dd894ed6e7797d65f76670cf`.
- Candidate and source final trees are identical at
  `98e860e8d8fb7baecd6563754dfeed2da355eeb6`.

## Exact candidate replay order

Starting at the fixed baseline, replay these candidate commits in order:

1. CR027 — `444dd12de7bad928d700e00242ec299de687cc69` (source `80f688df2`).
2. CR042 — `344e4b51b4c68fe5720722ff16823fb026e4aeb7` (source `4ef545309`, `02a92c9c3`, `faa48ffc0`,
   `be9f92b91`, `49ddc81ef`, `71e9204b5`; folded `024da2b29`).
3. CR044 + folded CR050 correction — `6d3e748ab4890d54379e91a9614b3ceaf7fead74` (source `564147a4a`, `9f9d5041f`, `736e9873b`,
   `b1316bd71`, `2d43e0410`; includes the CR050 regression).
4. CR045 — `ab056c1bf488e61edacf7e038c1323612e44eb73` (source `e01207c0f`, `2e9506b5e`; folded
   `cac782f1b`, `46c3eeacc`, `95f12b8da`, `29edd141d`).
5. CR046 — `b34e8be176e5c9509985f2a8f8b74570cef79ab4` (source `2c43888de`).
6. CR047 — `cdeab33bc3079a8839c7feb099b7117e9881ccb6` (source `f6d017398`, `934e07d6d`).
7. CR048 — `a29b312263f873cc68c5b660e58859fe66fcb783` (source `480cd8bac`).
8. Shared server/staging prerequisites — `83f19cbd0b3866a34b02ce22b625f8502612e689` (source
   `15f69a1af`, `9ccba44d1`, `2a3ea0d78`, `70e7027d2`, `a8cf3c041`,
   `3641ad505`, `37380e525`; provisional ownership).
9. CR051 — `0c7beb358e207a4866207ffe032fd5b930147281` (source `c0b4317f8`).
10. CR049 — `28a5965c3f6f77d69b23716e7c96f044078cfe9a` (source `ab017e344`).
11. CR052 — `8be11a66b5b1a7f90e8b670512b19319a151422c` (source `9605197c9`, `38cc138ab`).
12. CR053 — `8b5850450948efd580a838febf6056dcbeede744` (source `5f0ab6499`, `fcaafd818`).
13. CR054 + folded CR055 finalization follow-up — `384fa1dde8bca3c0d7333d503d32dd8c8ec840cf` (source `e1fa68f9d`, `899d61a51`; includes the finalization regression).
14. CR057 — `030f3d4902e314e6de5ba1858679361b0a4f5197` (source `a6886412c`).
15. CR056 — `64f15c3420038a2acbf4edb6562f04fdb2896ae2` (source `c1930c34b`).
16. CR058 — `a410b143663c42df72eb22c9a08bab89f4e1c295` (source `b392527a0`).
17. CR059 (feature) — `c7b04a0bb7d147cd8e32437da1925558945fdf93` (source feature `6aab3ccc0`; folded atomic-overflow diagnostic fix `3d43fa89e`).
18. CR059 (ordered replay/source-context safety follow-up) — `94427256ae4db93bd4046ad4256edbb95c90a9a2` (source `a4ae30e18`).
19. CR060 — `96b1a1abebcd00f6867584f905d8f147e6c16d5b` (source `367626d4123bad18d46199863a1ab7e95bf33696`; integration merge `c9cff9edd` omitted).
20. CR061 — `be3335944ef7e43a65891207e9fd5d28a870fd39` (source `500ec620e0b44a406ba5f55b1dec872cc78f9b41`).
21. Provisional roleplay emotion-handoff repair — `f54b2b6c1cf6601d2342614712ce9c195f50dea4` (source `0c5291df3`; no CR owner established).
22. CR062 — `a2ded2ed2f9978ba18d886a068d8416bcde076fb` (source `4f8bb0265`).
23. CR063 — `a31e0cb6788a2d052ba800fd8f1595a3777fb56e` (source `9ab666412`).
24. CR063 start-marker follow-up — `e6e396a6db396de5f88281528b9c90516ded5852` (source `8c4483fd4`).
25. CR065 — `0fef5bfc700f8be7a7f57e54da4679bfc02438d2` (source `029db3ab5`).
26. CR065 source-day follow-up — `61d47b53874fde223d03cb10969cf1fe347693fa` (source `2fa753925`).
27. CR064 — `84608717e06f9a62fe2c1e9ffb50dd3e5a0674a7` (source `364130012`).
28. CR066 — `641bd83f530cdba5dd894ed6e7797d65f76670cf` (source `bee53d2`; final pre-housekeeping main tip).

The dependency constraints are: CR042 precedes CR044; CR044 precedes CR052,
CR054, and CR056; CR052 precedes CR053; CR042 precedes CR047, which precedes
CR057 and CR058. CR055 is a folded CR054 follow-up, not a separate replay
unit. CR059's two commits remain ordered (feature, then replay/source-context
safety follow-up); CR060 follows CR059 and CR061 follows CR060. CR045 relies on upstream CR035/CR041
staging behavior. CR046 is a compatibility prerequisite for the staging tree.
The replay order above is the proven candidate order, not numeric CR order.

## History classification and omissions

The candidate contains 28 linear replay units. It folds the CR050 correction
and CR055 finalization follow-up into their owning contracts, while retaining
the two provisional units (`29dd90bbd` shared server/staging prerequisites and
`0c5291df3` roleplay emotion-handoff repair) because no safe CR owner was
established. The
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

The 28-unit candidate was reconstructed from the fixed baseline, validated, and
installed as local nested `main`; its final tree is
`98e860e8d8fb7baecd6563754dfeed2da355eeb6`. Archive tag
`archive/2026-09-14/main-before-housekeeping` preserves `bee53d2d903c6a70ea2e590fb1db46e35b6df175`.
The candidate branch remains retained. The remote `origin/main` and local
`upstream-main` were not changed; no push or remote update occurred.
