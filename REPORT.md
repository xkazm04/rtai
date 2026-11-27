# n32 lane `ground`: props as big as they block, the prologue's two moves, walks that plant

Branch `n32-ground` (worktree `gtai-wt/n23-controls`), cut from `main` `71ef7a745`. Run n32, 2026-11-26 23:59 to 2026-11-27 08:00.
Director: Opus (this session); builders: Claude sub-agents (sonnet / opus), briefs `evidence/briefs/n32-g*.md`. IMAGES 9/60.
Films and stills: `C:\Users\kazda\kiro\gtai-masters\n32\ground\` (`frames.json`, per-item folders `item1` to `item4`).
Gate: `node tools/gate/run.mjs --rev=HEAD` on `12764692b` (every code commit of the lane; the commits after it are docs and evidence only), 05:43-06:13: `gate: PASS; C:\Users\kazda\kiro\gtai-wt\n23-controls\build\gate\12764692bc10\gate.json` (lint 19/19, unit 4608 passed 0 failed, scenarios 68 passed, parity bit-exact, selftest, export-audit 1029 loaded 0 failed).

## What works

### Item 1: the five gauntlet stalls and the kiosk fill their collision box
- **Before (main):** the plaza kiosk's drawn base was 1.67 m wide in a 4 x 4 m box, the four stalls' base 0.25 m in 2.3 x 1.8 m boxes (an umbrella cart on a post). Rivet stopped 1.48 / 2.05 m (kiosk W / E) and 1.61 / 1.64 m (stalls) from the drawing (`evidence/n32-ground/g01_strip_before.md`, `evidence/n32-ground/g03_prop_take.md`).
- **Change:** `5c3f16139` two new gauntlet-only art ids from two Codex images: `street_kiosk` (a closed wooden booth to the ground) and `market_stall` (crates and a counter to the ground under an awning). Collision unchanged. Drawn base kiosk 1.67 -> 3.92 m (4 m box), stalls 0.25 -> 2.22 m (2.3 m box), W/E/S edges within 0.04 m (`evidence/n32-ground/g01_strip_after.md`).
- **Prop take (Rivet driven by the move actions):** stop distance to the drawing on all four probes 1.48-2.05 m -> **0.64 m** (gap 0.04 m, bar 0.15), the same as the untouched control.
- **Pin:** `55c1d4d55` + `077470769` `PropBase.shapes()` pure, 9 tests on what it draws; mutate 0 % -> **76.5 %** (13/17) (`evidence/n32-ground/g02_mutate.md`).
- **Play take:** gauntlet seed 10 (stalls and kiosk on screen), bot, wheel controls, `--pick-view`, 32 px/m, main | HEAD: `item1/g03_play_seed10_side.mp4` (30 s), prop walk `item1/g03_prop_walk_side.mp4` (22.6 s), stills `item1/g03_play_{main,head}_900.png`.
- **What a player feels:** Rivet now stops against the stall counter and the kiosk wall instead of 1.5-2 m short of an umbrella cart, so cover behind a stall is where it looks to be.

### Item 2: the yard press and forklift collision trimmed to the drawing
- **Before:** the drawing filled 54 % (press) / 58 % (forklift) of its solid box; empty floor beside the forklift cab up to 1.22 m (`evidence/n32-ground/g04_yard_before.md`).
- **Change:** `92b1fb1f6` + `0355ff679` the default (`arched_line`) rows get `solid` rects: press 1 box -> 4, forklift 1 -> 3; worst empty-floor side 1.22 -> **0.16 m** (bar 0.25), drawn share 0.71-0.96 (`evidence/n32-ground/g04_yard_after.md`). `9f4887524` `PrologueYard.clear_spot`: a dropped pistol inside a trimmed pocket moves clear of the solids (it stalled the seed-7 pilot; cause `evidence/n32-ground/g06_seed7_cause.md`).
- **Prop take:** `item2/g08_yard_prop_walk_side.mp4` (30.7 s), `item2/g08_forklift_64_main_head.png`, `item2/g08_press_64_main_head.png` (`evidence/n32-ground/g08_yard_take.md`). Probe limit: the placer walks the centre line, so the cab-side gain is in the rects but not walked.
- **What a player feels:** Rivet walks up to the forklift's forks instead of stopping a body short of them, and the machine no longer sits in a square of shadow.

### Item 3: the prologue's two moves (FIGHT / TRAVEL), pilot re-pinned once for items 2 and 3
- **Change:** `9be868705` the foes patch applied (yard patrol FIGHT 0.45 x speed may fire, TRAVEL gun down, no round beyond range or out of sight, urgent inside 4 m or on a morale break); `--foe-moves=legacy` keeps the old behaviour.
- **Yard rounds, 5 seeds, legacy | HEAD** (`evidence/n32-ground/g05_rounds.md`): rounds fired while Rivet is inside 4 m 5/4/34/6/18 -> **0/0/0/0/0**; all rounds 303 -> 139.
- **Re-pin:** `b2b297a42` ONE re-pin for items 2+3 (`arched_line` pilot ticks 9040/10442/8320/10952/10358, pump tell 5742), decisions line. `62ac7589b` the pilot bot routes on its own map (it was bumping the squad's route budget, so a Continue replay without the bot diverged); `prologue_handover` green again, pins unchanged.
- **Deaths, scripted pilot, 5 seeds:** main 2 of 5 (3 deaths) -> HEAD **0 of 5** (lowest hp 36 / 1.3 / 44 / 76 / 36) (`evidence/n32-ground/g05_prologue.md`).
- **Play take:** quest 1 from Start, bot, seed 1, ticks 1955-4055, main | HEAD: `item3/` side film 35.0 s (`evidence/n32-ground/g11_quest1_take.md`). Same seed: first patrol within 8 m at 2195, first round 2212 on both; wave cleared main 6415 (94 rounds, 22 inside 4 m) vs HEAD 4308 (29 rounds, 0 inside 4 m).
- **What a player feels:** the yard cops now run in with their guns down and stop to shoot from range, so nothing fires at you point blank, and the first wave goes down about 35 s sooner.

### Item 4: walks that plant (Rivet)
- **Cause (`d772bcb6b`, `evidence/n32-ground/g10_run_cause.md`):** the run hop is not drawn (0 of 912 planted cells over 4 px). 13 of 19 armed p70 run sheets and their walk sheets had no `rivet_bob.json` row, so the drawn body pump showed undamped.
- **Change:** `f09b42d73` 26 rows (26 -> 52 grids, the old ones unchanged), a test that every shipped p70 run/walk sheet has a row. No images.
- **Delivered frames (lift probe, sprint, 8 octants, 32 px/m):** worst helmet travel gloria 19.0 -> **3.0** px, molotov 19.0 -> **3.0** px, bare control 3.0 -> 3.0; planted lift about 0 (`evidence/n32-ground/g12_bob.md`).
- **Play take:** gauntlet seed 7 with `--pick-filter=ghost_` (`28e13cd43`; wave 1 offers Speed / Kerf / Electro Baton), ticks 700-1900, before `d772bcb6b` | after `f09b42d73`: `item4/rivet_armed_side.mp4` (20 s) (`evidence/n32-ground/g17_rivet_armed_take.md`). **The two arms are byte-identical** (stills at 1000 / 1300 / 1600, helmet range 6 px in both). I looked at the crops: Rivet runs holding a short weapon, same pose in both. So the take does not show the change. Cause (g18, read-only, `build/n32/g18/cause.md`, untracked): with a prefix excluded, `BotPick` takes the highest profile score (`test_player.json` `pick_values`), and +10 % Speed (4 + 1) beats Electro Baton (3 + 0), so Rivet kept the starting claw, which runs on the bare grids whose rows did not change. The "short weapon" in the crops is the claw spike. Each arm had its own table (separate snapshots), so the take is honest, just of the wrong weapon. With one prefix, no wave 1 offer lets the bot pick a weapon that has a new row (stats score 5-7, ghosts 6-9, those weapons 3), and there is no loadout flag. g14 found no armed seed either (`evidence/n32-ground/g14_rivet_take.md`).
- **What a player feels:** not shown in play. The lab says an armed sprint no longer pumps the whole figure up and down (19 -> 3 px). The play take does not confirm it, so I do not claim it.

### Item 4: walks that plant (cops' S and N columns)
- **Before:** the p70 patrol walk's S and N columns had no forward step, so a cop walking straight up or down the screen glided and its boots skated **22.1 px a stance** at 32 px/m (`evidence/n32-ground/g09_walk.md`).
- **Change:** `4349a6b6a` the S and N columns redrawn with a step (g07, Codex edit of the shipped sheet, one column a job), `StreetPatrolPose` glides them at share 0.25 (was full glide) and puts an S/N stance's contact sole on the stance point. E/W and the four diagonals are bit-identical. Two `test_cast_patrol_feet.gd` expectations moved to the new registration (cause `build/n32/g09d/cause.md`; no tolerance widened); new `test_street_patrol_step.gd`; full unit 4592 pass. Decisions line in `e658d412e`.
- **Delivered frames (probe, 32 px/m, 3.2 m/s, 6 stances):** boot slide per stance S/N 22.1 -> **5.5 / 5.3 px**, head travel 3.5 / 3.3 px, planted boot to contact disc max 21.4 / 25.4 -> **9.7 / 9.8 px** (the shipped side walk reads 19 on that metric). Rejected: share 0 (boot planted 0.0 px but head 4.7 px and the boot 21-25 px off its disc: worse than the glide), share 0.5 (slide 11 px).
- **Play take:** gauntlet seed 7 wave 1, main | HEAD, 25 s, `item4/cops_w1_side.mp4`, crops `item4/pair_00322.png`, `item4/pair_00334.png` (`evidence/n32-ground/g15_cop_take.md`). I looked at the crops: the four cops there face and walk west / south-west, on the side and diagonal columns, which this change does not touch, so main and HEAD look the same (g15's md says "toward the camera": they move down-left, the card shows the side). I did not find a straight S/N walk in the 25 s (sampled every 2 s, tile scale, so a short one can hide): in the horizontal gauntlet street a cop mostly closes in sideways or on a diagonal.
- **What a player feels:** almost nothing yet in the gauntlet street: a cop that walks straight at the camera now steps instead of sliding, but most cops close in sideways or on a diagonal, and those columns still glide. The diagonals are the next redraw.

## What does not
- **Cops' walk:** only S and N are redrawn; the four diagonals (what a cop mostly shows while closing in on the gauntlet street) still glide at `GLIDE_SHARE`, so the owner's "cops glide" is fixed for a small share of what he sees. The S/N step is a blend (share 0.25), not a full plant: the full foot lock (share 0) planted the boot but made the head jump 4.7 px and left the boot 21-25 px off its shadow, because the drawn S steps are uneven (23 / 20 / 10 cell px).
- No 64 px/m look at the S/N step in play (the re-check trigger of the decisions line), and no delivered-frame slide measure on a cop in play (g15's tracker drifted; the 5.5 px is the probe's).
- Item 1's new props are plainer than main's at 32 px/m (no goods on the counter, no stools); they read as low cover the size they block.
- Item 2's prop take walks the centre line only; the 1.22 m -> 0.16 m cab-side gain is measured on the rects, not walked.

## What blocked or slowed you
- Lane Godot shared by two builders: about 15 min of lock wait in session 1 (g03), and the g11b 64 px/m take timed out waiting.
- g11 filmed the opening dialogue instead of the fight (`--limit` is the end tick): one bounced call, 16 min.
- The prologue handover leak (bot route budget) took one extra call (29 min).
- The cop S/N walk took five calls (g09a-d, 53 min): the full foot lock failed a head bar, then the ship hit two test expectations outside its brief's allowlist (13 min bounced).
- No armed seed for the Rivet take (g14, 19 min bounced) until a `--pick-filter` passthrough landed (g16, 10 min).

## Calls for the owner
- **Prologue difficulty after items 2+3:** scripted pilot deaths main 2/5 -> HEAD 0/5; yard rounds 303 -> 139 on 5 seeds; quest 1 seed 1 first wave cleared 35 s sooner. You keep the difficulty and judge it in play: `item3/` film. A harder yard is one value away (`--foe-moves=legacy` restores the old fire).

## Merge notes
- Ground touched `project/dev/bots/prologue_bot.gd` (`62ac7589b`, the bot's own route map): no other lane branch touches `dev/bots` since main.
- Foes `d3ffd7ea9` keeps the prologue on legacy cover through the `max_shooters` seam; after the merge re-run `prologue_pilot`: if its pins move, the prologue squad went sticky.
- `JOURNAL.md` / `REPORT.md`: add/add conflicts, keep each lane's own.

## Next steps
- Cops: redraw the patrol walk's four diagonal columns with a step (the g07 method: Codex edit of the shipped sheet, one column a job, the shipped cells as reference), then the same share 0.25 + stance-point contact; those are the columns a player sees while cops close in on the street.
- Cops S/N: redraw the S steps at even intervals (now 23 / 20 / 10 cell px) so the full foot lock (share 0) plants without the head jump; then share 0.
- A `down` direction in `project/dev/cast/cast_foot_film.gd` (2 lines) for a scripted S/N cop film at 32 and 64 px/m, main | HEAD: the 64 px/m look the decisions line asks for.
- Mutate owed: `street_patrol_pose.gd` after `4349a6b6a` (`--tests=test_street_patrol_step,test_cast_patrol_feet,test_street_cop_walk --max=20`), `prologue_panic.gd` (item 3), and the n31 survivors of item 5 (`print_stage.gd`, `rivet_bob.gd`, `rig_cast_shadows.gd`), not started tonight.
- Item 1: a 64 px/m main | HEAD still pair of the kiosk and a stall (only 32 px/m pairs exist). Item 2: a prop-walk probe beside the forklift cab (the 1.22 -> 0.16 m gain is measured on the rects, not walked).
- Armed Rivet in play: a dev flag that gives Rivet a weapon at start (or lets `--pick-filter` keep only `weapon_`), then the gauntlet take before | after `f09b42d73` with gloria or molotov. Expect less than the lab's 19 -> 3 px on screen: `RivetWalk.path_of` withholds the armed grid while Rivet strikes, rolls or fires.
- After the merge: re-run `prologue_pilot` (foes' sticky cover default must not reach the prologue squad).

## Builder ledger
All Claude sub-agents (sonnet / opus), briefs `evidence/briefs/n32-g*.md`. IMAGES 9/60.

| call | min | verdict | what |
|---|---|---|---|
| g01 | 30 | accepted | item 1 prop art (kiosk, stall) |
| g02 | 27 | accepted | item 1 `PropBase.shapes()` pin, mutate 0 -> 76.5 % |
| g03 | 36 | accepted | item 1 prop take + play take (64 px/m pair not done) |
| g04 | 33 | accepted (partial) | item 2 yard footprints |
| g06 | 20 | accepted | seed-7 pilot stall cause + `clear_spot` |
| g07 | 34 | accepted (staged) | item 4 cop S/N column art |
| g08 | 17 | accepted (thin) | item 2 yard prop take |
| g05a0 | 4 | accepted | item 3 foes patch applied |
| g05a1 | 12 | accepted | item 3 yard rounds table |
| g10 | 6 | accepted | item 4 Rivet run hop cause (data, 0 images) |
| g05b | 22 | accepted | items 2+3 pilot re-pin, deaths table |
| g13 | 29 | accepted | pilot bot route leak fix |
| g11 | 16 | bounced | quest 1 take filmed the dialogue (wrong window) |
| g11b | 32 | accepted | quest 1 yard fight take |
| g12 | 40 | accepted (partial) | item 4 rivet_bob 26 rows (no play take) |
| g09a | 18 | accepted (parked) | cop S/N drop-in under the lock: head bar missed |
| g09b | 7 | accepted (measure) | share 0.25 + stance-point contact |
| g14 | 19 | bounced | no armed seed |
| g09c | 13 | bounced | ship blocked by 2 test reds outside its allowlist |
| g09d-cause | 4 | accepted | cause of the 2 reds (test expectations) |
| g09d | 11 | accepted | cop S/N walk shipped |
| g16 | 10 | accepted | play_take `--pick-filter` |
| g15 | 10 | accepted (thin) | wave 1 cop take (shows side/diagonal columns) |
| g17 | 8 | accepted (finding) | armed Rivet take: arms identical (bot took Speed) |
| g18-cause | 3 | accepted | cause of the identical armed take |

What I would brief differently: give the play-take window a check against the change ("the crop must show a cop on the S or N column") before filming; put every test that pins a default (here `test_cast_patrol_feet.gd`) in the first ship brief's allowlist; say how the bot gets a weapon before asking for an armed take.
