# 08 performance: week REPORT (builder, branch `wk-08-performance`)

Base: `int-week` `046385f62` (int-n36 `502fba491` + main's week docs). One builder runs all three lanes of the
plan in the plan's two-lane order (PLAN 3, "If the director gives this area only two lanes"). The machine is shared
by 8 builders: every figure below is a count unless it says "perf window".

## Items

| Item | State | Bar | Measured |
|---|---|---|---|
| PF-10 texture lint + inventory | DONE (the plug-in runs once 09 CH-05's loader merges) | lint passes with the baseline; a lossless fixture under `features/characters/art` and a 5000 px fixture fail | `node --test tools/lint/textures.test.mjs` 7/7; `node tools/lint/textures.mjs` ok on this tree |

### PF-10 Texture policy lint and inventory

- `tools/perf/textures.mjs`: the inventory (GPU MB per folder and format if resident, largest files, `.ctex`
  bytes). On `046385f62`: 2,255 imports, 4,722 MB GPU if all resident, 872 MB `.ctex` on disk; lossless 1,387 files
  4,345 MB, BC7 840 files 371 MB, DXT 28 files 5 MB. `features/characters/art` lossless alone: 502 files, 3,302 MB.
- `tools/lint/textures.mjs` (rules), `tools/lint/checks/textures.mjs` (the CH-05 plug-in),
  `tools/lint/texture_policy.json` (BC7 folders, lossless and no-mips folders, AST-05 4096 px / 32 MB, exceptions
  that name a decision), `tools/lint/texture_baseline.json` (635 files frozen: bc7 602, no-mips 19,
  compress-to 9, ast05-mb 7, ast05-side 5). A baseline entry that no longer breaks prints `tighten:`; `--prune`
  drops it. AST-03 is an advisory count (713 imports generate mipmaps).
- Not registered in `tools/lint/lint.mjs` (09 owns it): the plug-in file is picked up by 09's loader.

## Flags added

None yet.

## Decision lines

- [2026-12-02] DECISION perf/texture-lint: lint check `textures` (a 09 CH-05 plug-in, `tools/lint/checks/textures.mjs`) holds every `*.png.import` to `tools/lint/texture_policy.json`: BC7 under `features/{characters,city,vehicles}/art` (the n9 owner call), lossless and no mips for HUD/menus/pad glyphs, lossless for `features/fx/art`, AST-05 4096 px and 32 MB, AST-04 `detect_3d/compress_to=0`; the 635 files that break it on `046385f62` sit in a shrink-only `tools/lint/texture_baseline.json`. Why: new art defaulted to lossless in BC7 folders and nothing held the policy. Rejected: checking only staged `.import` files (the plug-in contract has no staged list; a frozen baseline gives the same result on every tree), and failing on a stale baseline entry (another area's fix would break its lint; it prints `tighten:` instead). Re-check: the OC-2 verdict (05 GA-09 rewrites the 602 `bc7` entries) and the first AST-05 exception line.

## Needs

- 09: the CH-05 loader, so `tools/lint/checks/textures.mjs` runs inside `lint.mjs`.
- 05, 07: AST-05 exception lines (traffic sheets, the 4030 px strips) or splits; the policy's `exceptions` list takes
  them with the decision they name.

## For the owner

Nothing yet.
