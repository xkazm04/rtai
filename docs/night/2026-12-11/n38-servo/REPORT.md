# n38 lane SERVO: report (as of 07:46; a delta may follow)

Branch `n38-servo`, 14 commits 5d58d640f..68dfda9b1. The journal is in `docs/night/2026-12-11/n38-servo/JOURNAL.md`.

## Design note
The problem: nearly every close blow is a led row. `bosses.json aim_lock_at_windup` (d8) and `BossBrain.idle` (`f.locked = a.lead > 0`) froze each tell on its first tick, so his aim, facing and area sat on where Rivet had been for the whole 0.45-0.95 s wind-up. He neither turned nor moved after Rivet. Between blows he turned at 130 deg/s, so a flank Rivet stayed outside the cone his blows start from. With the zones off, only the pads' pose was left to read.

Candidates: (1) tracking until the lock, (2) a burst pivot, (3) a faster standing turn (rejected: no flank left to take), (4) moving him during the punish windows (rejected: that window is what gap 4 wants to pay). Chosen: 1, 2, then gap 1, then gap 4. Meter: `ServoStill`, the share of close-in ticks his body is still, by stage.

## How it plays now, zones off

**Gap 2: he answers Rivet.**
- His swipe, backhand, thrust, slam, vault and spin track Rivet until their own lock: 0.3 s before the blow for the quick ones, 0.45 s for the vault, 0.55 s for the slam.
- While a blow tracks, he walks to its distance and steps sideways with a circler.
- The lock leads Rivet's motion: at most 30°, or 10° inside 3.5 m. After the lock nothing moves (d8).
- If Rivet gets more than 2 m past a blow's range before the lock, he drops the blow and goes after him.
- Burst pivot at the flank (70° or more off his facing): the trailing pad fires, he turns 720 deg/s for 0.25 s, then waits 2.5 s. Right behind him, the snap blows answer instead.
- Close-in stillness during tells: 42 % -> 33 % against the human bot.

**Gap 1: the body tells.**
- His own floor drawings ask `zones_shown()`.
- Dive drones show a spark, then a sight beam off the nose once their strike locks.
- Blows that cannot be parried light both pad rims violet; a parryable blow's leading pad glints cream from its lock.
- The visor line thickens at the real lock.
- New generated part art (candidate E): the dark visor is his front, the orange box his back.
- Still weak: at 32 px/m the swipe, thrust and led dash look alike apart from the glint.

**Gap 4: defence pays.**
- The perfect duel bot wins as fast as on the base: 64.7 s, 74 hp taken, 0 deaths (base 64.3 s, 108, 1).
- A parry rocks him, and the parried pad cannot fire the pivot.
- A close hit during his breath holds it 0.4 s longer, once per breath.

## Numbers, base (n37 final) -> final
| bot | base | final |
|---|---|---|
| duel s1-3 | 3/3, 64.3 s, 108 taken, 1 death, react 14.4, still-in-tell 36 % | 3/3, 64.7 s, 74, 0, react 8.8, 31 % |
| humanduel s1-3 | 3/3, 79.9 s, 214 taken, 4 deaths, entropy 3.07, still-in-tell 42 % | 3/3, 89.4 s, 280, 7, entropy 3.05, 33 % |
| humanduel s4-6 | 81.4 s, 5 deaths | 80.5 s, 3 deaths |
| orbit s1-6 | 2/6 downed, 13 deaths | 1/6, 18 |
| hug s1-4 | 4/4 downed, 12 deaths | 2/4, 19 |
| kite s1-2 | 1/2 downed, 4 deaths | 0/2, 6 |

Over six seeds the human bot died 9 times on the base and 10 on the final build, which is noise.

## Commits
- 5d58d640f tracking until the lock, plus the stillness meter
- ee0bc1233 walks during wind-ups, cuts off a circler, burst pivot, floor drawings follow the zones flag, drone glint
- 1c7556462 parry reel, breath catch, violet rims, the 2 m drop margin
- 4828aecab hold ground in openings
- a6072316d art candidate E, plus a fix for a render error the pivot had thrown every tick
- 50d9c7b25 reverts the hold-ground change
- 77fff4582 the lock leads Rivet; a parry no longer stalls his rows
- 4e7277ee8 lead cap 10°
- 5f0a7ba93 the cap depends on range
- adc6c4678 cream glint
- 3509b72da fewer front blows at a circler; pivot at the flank only
- c6b4d3a89, 209f712f4, 68dfda9b1 docs and extra seeds

Reverted:
- Hold ground through openings (duel 71 -> 78 s).
- The 0.8 s parry reel: the human bot died 9 times against 6 without it.
- A lead of 30° or 10° everywhere: 30° let the hugger win, 10° the circler. The range-based cap won.

## Shared edits
- No shared `.gd` file.
- `bosses.json`: Servo's row only.
- `tools/debt/accepted.jsonl`: one line (`servo_draw.gd` 215 -> 218 lines).
- `steam/ai-provenance/2026-12.jsonl`: one line.
- `docs/decisions.md`.
- Two n37 Servo tests now switch the new tracking or reel off.

No new flags; no digest moved. Scenarios 71/71; unit 6543 passed, 3 known city DLL failures; lint 22/22. Art: 5 of 10 images.

## Takes (gtai-masters/n38/servo)
final_full_fight_humanduel_32.mp4, final_close_humanduel_64.mp4, orbit_before_after_32.mp4, pad_tells_glint_violet_64.png, tells_zones_off_32.png, art_before_after_64.png.

## Calls for the owner
1. Cream glint means "parry this pad now", violet rims mean "move". Recommended keep; judge in a play pass.
2. A parry rocks him but does not stall his next blow (the sim reel made the next blow nastier). Recommended keep; the next lever is the stance cost.
3. The circler and the hugger still down him after about 3.5 minutes and 4-5 lives. Recommended accept as the slow, expensive way.

## Next
- A human play pass.
- Make the swipe, thrust and dash poses distinct.
- 6 seeds by default.
- A hop and swarm landing tell without a ring.

## Delta (cycles 12-13, branch clean at 1f6dba08f)
- c12 1a9417bc1: swipe, thrust and dash wind-ups differ at 32 px/m.
  - Swipe and backhand coil: the body twists 0.45 rad and the pad swings 1.5 m wide.
  - The thrust draws its pad 1.2 m back at his side with a 0.7 m lean back.
  - The dash tucks both pads in and leans 0.35 m into the lane.
  - Test `test_servo_windups`; still `windups_before_after_32.png`.
- c13 f64af7b76: the hop, bay hop and vault show a thin vermilion visor-to-landing line (the vault's only after its lock). A drone's latch light blinks for the last 0.4 s of its hover and stays lit for the last 8 ticks. Still `hop_landing_line_32.png`.
- Fight numbers are unchanged since c11. Reached tests 637/0; scenarios 71/71; lint 22/22. `servo_draw.gd` +2 lines accepted in debt.
- The final fight was re-filmed. The latch light is the weakest cue at 32 px/m.
