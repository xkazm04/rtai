# n32 lane `ground`: props as big as they block, the prologue's two moves, walks that plant

Branch `n32-ground` (worktree `gtai-wt/n23-controls`), cut from `main` `71ef7a745`. Run n32, 2026-11-26 23:59 to 2026-11-27 08:00.
Director: Opus (this session); builders: Claude sub-agents (sonnet / opus), briefs `evidence/briefs/n32-g*.md`. IMAGES 9/60.
Films and stills: `C:\Users\kazda\kiro\gtai-masters\n32\ground\` (`frames.json`, per-item folders `item1` to `item4`).
Gate: DRAFT, filled in at the gate (session 5).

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
- **Play take:** PENDING (g14).
- **What a player feels:** PENDING.

## What does not
- **Cops' S/N walk:** PENDING (g09b). g09a (`evidence/n32-ground/g09_walk.md`): the redrawn S/N columns plant the boot (slide 22.1 -> 0.0 px a stance) but under the foot lock the head travels 4.7 / 4.3 px (glide 1.7 / 0.9) and the planted boot sits 21-25 px from its contact disc. Causes: the drawn S steps are uneven (23 / 20 / 10 cell px), the landing ease, the new registration.
- Item 1's new props are plainer than main's at 32 px/m (no goods on the counter, no stools); they read as low cover the size they block.
- Item 2's prop take walks the centre line only; the 1.22 m -> 0.16 m cab-side gain is measured on the rects, not walked.

## What blocked or slowed you
- Lane Godot shared by two builders: about 15 min of lock wait in session 1 (g03), and the g11b 64 px/m take timed out waiting.
- g11 filmed the opening dialogue instead of the fight (`--limit` is the end tick): one bounced call, 16 min.
- The prologue handover leak (bot route budget) took one extra call (29 min).

## Calls for the owner
- **Prologue difficulty after items 2+3:** scripted pilot deaths main 2/5 -> HEAD 0/5; yard rounds 303 -> 139 on 5 seeds; quest 1 seed 1 first wave cleared 35 s sooner. You keep the difficulty and judge it in play: `item3/` film. A harder yard is one value away (`--foe-moves=legacy` restores the old fire).

## Merge notes
- Ground touched `project/dev/bots/prologue_bot.gd` (`62ac7589b`, the bot's own route map): no other lane branch touches `dev/bots` since main.
- Foes `d3ffd7ea9` keeps the prologue on legacy cover through the `max_shooters` seam; after the merge re-run `prologue_pilot`: if its pins move, the prologue squad went sticky.
- `JOURNAL.md` / `REPORT.md`: add/add conflicts, keep each lane's own.

## Next steps
- PENDING.

## Builder ledger
- PENDING.
