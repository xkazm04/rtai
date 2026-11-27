# n32 ghost 09b: does a Tonnage dump's death feed hitch the frame?

Probe `res://dev/ghost_n32/ghost_cost_take.tscn`, seed 3, `--from=1000 --waves=4` (dumps at tick 1227 = 8 kills, 1708 = 9 kills), windowed d3d12, vsync off, fixed 60 fps, 1080p, arms on / off (`--kill-feed=off`) alternating, 3 rounds each. Raw: `build/n32/s09b/{on,off}-{1,2,3}.json` (git-ignored); table `evidence/n32/ghost/09b-dump-cost.md` + `.json`. Window: 12 frames from one before to 10 after the first frame at the dump tick; the kill frame is frame +1 (the first frame of the next tick).

## Kill frame (frame +1), script ms / wall ms per round (rounds 1/2/3)

| dump | on | off | median on - off script |
|---|---|---|---|
| 1227 (8 kills, first use) | 3.5/112.6, 5.3/47.9, 2.9/37.0 | 7.4/39.5, 9.5/50.8, 6.2/36.3 | -3.9 ms (wall +8.5) |
| 1708 (9 kills, second use) | 3.8/70.0, 6.3/60.4, 4.0/44.0 | 377.7/410.3, 80.6/115.1, 48.8/81.3 | off spiked (-76.6); on is calm |

Max over the 12-frame window of the per-frame median (on - off): script +0.2 ms (dump 1) / +0.8 ms (dump 2); wall +8.4 / +6.4 ms. Frames over 25 ms wall in the whole window, per round: on 467/746/423, off 217/106/319 (machine contended, see below).

## Verdict
- dump kill frame script on - off = -3.9 ms (first use) / -76.6 ms (second use) at the kill frame; worst frame in the window +0.2 ms (first use) / +0.8 ms (second use). No feed cost found.
- bar 1 ms p99: met for the script side (on is not above off by 1 ms on any dump frame in median); not provable for wall, which is noise-dominated here.

The call 09 reading (on 22 / 4 / 33 ms at tick 3281) did not reproduce on either dump with 8 and 9 kills. Both arms spike on the dump's own frame (36-112 ms wall, off arm up to 377 ms script): that is the deploy impact, the press and the wave of deaths in the standard path, shared by both arms and in this run bigger in the off arm. Not a per-kill cost (9 kills cost no more than 8), and not a first use cost at 1227 (the first signature kill of the session happened at tick 265, so the loads were paid before).

## Cause (read only)
A `blowback` kill row (`tonnage_wave`, `dent_shove`: `signature_kills.json`) runs `SignatureKills.on_kill` (one gib throw plus one mark) and then `KillStyles.parts` -> `GibCut.parts(rig, whole=true)`: one Node2D per piece id, and a duplicate of every Sprite2D of the victim's rig into the BODY group (the hat into HAT), so the node count is the rig's sprite count (about 10-20) per kill, 8-9 kills in one frame on a dump. `KillExitWound.attach` is skipped because these two rows have no `wound_m`; no texture is loaded (the sprites share the rig's textures), no particles, no shader. Nothing here is a first-use load beyond the exit-wound preload, which `tonnage_wave` never reaches. If a cost did show on a real machine, the single data value that would make it cheaper is `style` in the `tonnage_wave` row (and `dent_shove`): a style with fewer pieces than `body`+`hat` copies, or `pieces` reduced to `["body"]`, which drops the second copy of the head sprites. NEED for the director: none while the numbers stand; only if a quiet-machine re-run (below) shows a script gap above 1 ms.

## CONTENDED
Yes. Whole-CPU busy 92-100 % in every run (other lanes' Godots ran at the same time, 10+ Godot processes seen); the bench lock `gtai-n32\bench.lock` was not taken (lane Godot lock `build/n32/godot.lock` was, per run, as "09b <pid>"). The off arm's 377 ms script at tick 1709 round 1 is contention, not content.

## Not done
No quiet-machine re-run, no rounds beyond 3, no check of the wave-5 tick 3281 two-kill frame (the brief's window was 1000-4 waves), no GPU/draw-call comparison.
