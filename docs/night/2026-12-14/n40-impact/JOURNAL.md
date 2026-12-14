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

## Cycle 2 (01:12-01:40): the King's perfect-parry beat, one picture

- **Filmed under `--n40=on`** (`tools/bosses/take.mjs --boss=king --bot=duel --ppm=48`, seed 1): perfect
  parries at ticks 256, 550, 734, 1028, 1447. Stills 255-262, then the same with `--impact=off` and with
  `--rivet-feel=off` to name every mark. On the beat, from three layers: the impact row's clash flare
  (a long four-point star at Rivet's guard edge), its 30 sparks and 12 focus lines, AND its double ring
  (3 m, 13 ticks); BossParryFlash's nine-point star AND its ring (16 ticks, growing round Rivet's shins);
  Rivet's own blade sweep (rivet-feel, the deflect); the soul chain round the King (teal). Two white rings
  over two more circles (the chain, the King's own thin tell ring at 255-256) is what read as crowded:
  four concentric circles in five ticks, the eye cannot find the contact.
- **Change (flag on only):** `ImpactN40.quiet_ring("perfect")` skips ClashArt's ring for the boss perfect
  row (the street's `perfect_street` row keeps its one ring); `ImpactN40.parry_ring(perfect)` skips
  BossParryFlash's ring on a perfect parry (a plain parry keeps ring and star). Hook lines:
  `clash_art.gd` 1 line, `boss_parry_flash.gd` 1 line + indent.
- **On film (after):** 256 flare and sparks at the guard, the small star at his shins, focus lines; 257
  the chain closes; 259-260 the deflect sweep under the answer's spray at the King's hand. One flare,
  one deflect, one star, one teal ring. The King's own thin ring at 255-256 is his tell (both arms, the
  bossart / duel lanes' drawing), left alone.
- Held frames untouched (owner plays first). Takes: `c2_king_perfect_beat_before_after.png`, `.mp4`.
- Tests: `test_impact_n40_beat` (4). 12/12 with the outline tests.

## Cycle 3 (01:40-01:55): hits on foot in free roam (the roam lane's fight)

- The roam lane landed `n40(roam)` `d1643d80a` on its branch. Applied its diff to my tree only for a
  take (`git apply`, filmed, `git apply -R`; nothing of it committed here): `tools/film/take.mjs
  res://dev/n40_roam/roam_probe.tscn -- --n40=on --roam-take=pin`, frames 1020-1859.
- **How it reads:** the roam fight is drawn by quest 1's `CollectCallView`, so it already carries the
  shared hit feel: FxView (TypeSparks -> ImpactFx), FeelCam + MeleeFeel (camera kick and stop on the
  city view), the kill views and the blood. On film the claw kill reads as in the gauntlet: the cream
  swipe, blood, the officer falls and lies in his pool. Rounds are small amber tracers; a hit on Rivet is
  a small white spark. The city camera is farther out than the gauntlet's, so every mark is smaller, but
  they are sized in metres and stay in proportion to the bodies.
- Nothing to fix on my side tonight: no hook needed, nothing misses. Still: at the city zoom a deflect
  star is about 8 px; if the owner finds the roam fight hard to read, the answer is the roam camera's
  zoom while a pocket is open (the roam lane's call), not bigger marks. Still: `c3_roam_fight_claw_kill_tiles.png`.
