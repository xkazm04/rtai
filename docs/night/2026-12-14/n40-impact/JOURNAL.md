# n40 impact: JOURNAL

Lane: hits and deaths. Flag `--impact-n40` (also on under `--n40=on`; `--impact-n40=off` wins).
Worktree `gtai-wt/n40-impact`, branch `n40-impact`, cut from `int-n40` `af74b436e`.

## Design note

- **What I saw on main under `--n40=on`** (windowed gauntlet, seed 1, bot average, 2400 frames,
  `--hitch-log`, a timing probe in `GroundDropShowcase._outline`): the n39 `StripReadback` keeps ONE
  strip, and the dropped rifle's own showcase picture is read right after the body's strip, so the
  kept copy is replaced at once. The second death on the same strip read it back again anyway:
  `cop_patrol_smg_stitch` 21.7 ms (frame 479) and 22.6 ms (frame 585), `dead_contractor` 14.4 +
  12.3 ms, `cop_patrol_pistol_snap` 24.6 ms, and 2.2-3.0 ms of polygon trace even when the pixels
  were kept. Eleven lookups, about 110 ms of main-thread work, every one on the frame of a kill.
  On the hitch log: frames 480, 586, 1573, 1628 at 35-50 ms wall.
- **Worst things a player notices in my area:** (1) the kill-frame stutter when a dropped gun lands
  beside a body (the moment a kill should feel heaviest is the one that drops a frame); (2) the
  King's perfect-parry beat crowded under all of n39 (next cycle: refilm, then one flare, one
  deflect, one star, one teal ring); (3) hits on foot in free roam (only if the roam lane lands).
- **Approaches weighed for (1):** keep more strips in memory (an LRU of 35 MB images: memory, and the
  first read stays); read on a worker thread (n39 found the readback not thread-safe here); read
  every strip at load (25 ms each times 166 strips: a 4 s load); trace from the source PNG at
  runtime (the PNGs are not in an export). **Chosen:** an offline bake. `KillOutlineCensus` names
  every strip cell `_outline` can ask for from the data (signature_kills grids, every `*_fall.png`,
  the plan dead strips, the pickup showcase and the ground rifle); a dev scene traces each with the
  same function the game uses (`KillOutlines.measure`, moved out of the shared file) and writes
  `data/generated/kill_outlines.json` (polygons as base64 int16, canonical JSON, md5 per strip).
  At runtime the lookup is a dictionary read and a decode (40-90 us). A miss (a new strip, or a
  size change) falls back to the read, so nothing breaks when art moves; a unit test fails on a
  stale md5 and names the re-bake command.

## Cycle 1 (00:38-01:10): the baked outline table

- Built `KillOutlines` (measure / bake lookup / encode), `KillOutlineCensus`, `ImpactN40` (flag),
  the bake (`node tools/dev/run.mjs bake_kill_outlines --windowed`), the flag row, one hook in
  `GroundDropShowcase._outline` (the trace moved to `KillOutlines.measure`; the shared file is 9
  lines shorter) and one in `FightWarm.attach` (the table parses behind the load).
- **The bake must run windowed.** The plan dead strips (`plan/dead_*.png`) are VRAM-compressed; a
  verification probe in a windowed game (baked vs the live GPU read, every lookup) said `same=true`
  for all eleven lookups only after the probe decompressed like the game does. The bake refuses to
  run headless anyway: a headless run loads another of the import's formats.
- 166 strips, 825 cells, 1.04 MB. Bake 12.7 s.
- **Measured** (same line as the design note, 2400 frames): every lookup baked, 37-87 us each
  (was 2.2-24.6 ms). Hitch frames: 480 41.0 -> 29.4 ms wall (what is left is a pipeline compile),
  586 34.9 -> gone, 1573 50.5 -> gone, 1628 36.1 -> gone, 1572 26.1 -> gone. Frames over 25 ms in the
  run: 36 -> 30; their summed wall 1384 -> 1082 ms. Left: 2317-2318 (script, not an outline: the
  lookup there took 64 us) and the wave-2 cluster at ticks 1402-1491 (script/pipeline, not mine yet).
- Gates: `run_unit --changed` reached the FULL suite (the flag table feeds the LaunchArgs autoload):
  7456 passed, 0 failed, 3 skipped. Lint: gdformat (my test, fixed) and debt-ratchet (fight_warm past
  200 lines: trimmed its header by one line; the dev bake scene: accepted as a deliberate rise) were
  the two reds; every other check ok. No sim code moved (`sim: false`, view only).
