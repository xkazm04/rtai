# n38 lane KING: report (00:18-08:50)

The director saved this report; the harness refuses report files from sub-agents. Branch `n38-king` on base 4b54d4c75. Everything is under `--boss-brain`, judged zones off; with the flag off, the King's sim and look are the base's. The lane stopped at 08:50 because a further sim change needed a 45-minute re-measure.

## Design note
- **Gap 1.** One drawing per facing; with the zones off only the plates, a lean and the dash told a blow.
- **Gap 2.** The cause is in the code: `aim_lock_at_windup` plus the brain locking led rows on the first tick, so every blow was committed 0.5-0.95 s before it landed. He never re-aimed.
- **Gap 4.** A parry only rocked his drawing; a parrier got nothing a blocker did not.
- **Chosen:** King-only tracking until his own lock through one opt-in engine hook; a stagger after a parry or a last-moment roll; a break-out after a stream of hits; his breath earned only by defending.
- **Rejected:** a change for every boss (x-react owns that), shorter tells, invisible poise, a stun on Rivet, longer windows for every blow.

## How it plays now, zones off
**Gap 1:**
- Generated attack poses (5 facings; wind-up, strike, recovery, reel) replace his bust card through every blow.
- A coil on his springs; at the lock he sets with his lowest crouch, a tremble and a cream glint on the plate.
- Pistons come out of the pose's elbows.
- The coin toss gathers coins at his hand; the decree grows sound arcs.
- His countdown ring is gone with the zones.
- The car: the cannon recoils, the muzzle glows amber through a coin tell, the car rocks before its spin.

**Gap 2:**
- Every led tell, on foot and in the car, tracks Rivet plus his lead until the lock: 0.3 s before the blow, 0.45 / 0.4 s for the slams. From the lock it is fixed (d8).
- If Rivet leaves reach before the lock, he drops the blow with a stamp.

**Gap 4:**
- A parried blow staggers him: his recovery stops for 0.8 s, all of it the punish window, shown by the reel pose and coins over his crown.
- A last-moment roll over-commits him for 0.4 s.
- Four close hits between his blows and he breaks out with a told shove (`royal_shrug`).
- A hit or a blocked blow no longer counts toward his burst: only a parry or a dodge earns his breath.

## Numbers (seeds 1-3, base `n37-final-king.json` -> final `n38-final-king.json`, build 70adc49bf)
| bot | downed | ttk s | taken | deaths | entropy |
|---|---|---|---|---|---|
| humanduel | 3/3 -> 3/3 | 61.4 -> 71.5 | 143.2 -> 166.7 | 3 -> 4 | 3.13 -> 3.55 |
| duel | 3/3 -> 3/3 | 58.8 -> 57.2 | 25.1 -> 30 | 0 -> 0 | 3.25 -> 3.42 |
| orbit | 3/3 -> 3/3 | 144.3 -> 155 | 90 -> 142.7 | 1 -> 3 | |
| hug | 3/3 -> 3/3 | 146.8 -> 152.8 | 252.7 -> 278.7 | 5 -> 6 | |
| kite | 3/3 -> 3/3 | 140.5 -> 148.2 | 150 -> 168 | 1 -> 3 | |

- React ticks: humanduel 7.7 -> 10, duel 7 -> 9.6.
- Per fight (humanduel / duel): tracked 24 / 19, turned 5 / 7, dropped 4 / 1, staggers 4 / 8, break-outs 0.3 / 0.7.
- The parrier wins fastest and every exploit pays more, but every bot still downs him.
- Seeds 4-6 (build before the last fix): the human bot took less than at the base (118.8 -> 84.8), because every parry is a window.
- Dead stretches of 2 s or more grew for orbit (3 -> 11) and kite (3 -> 9), after dropped tells.
- Three seeds move about ±30 hp.

## Commits
- 7ab127fbb poses, coil, tracking until the lock, the drop
- 10494ed5e tracking numbers moved under `king.json aim`
- 112cdb5cf stagger, break-out
- e82ba261a break-out only between his blows; pistons
- 060d6b619 car tells
- 440b9b670 the breath is earned
- aefa4d70c coin-toss and decree tells
- 604e0f304 the car's tells track
- e40b4bf1d lock glint
- fa8bcfdea drop stamp
- 97e2f698b the decree ring obeys the zone switch
- f6a720320 reel pose
- 3ccbd0e7b coil tests
- 70adc49bf an n37 bug: blocks were scored as hits in his memory

Reverted: c4, a cut-off run ending in a jab (1 of 36 landed); c11, a dropped blow into a charge (fired once in four fights).

## Shared edits
- `boss_moves.gd`: +6 lines, `track_target()` (defaults to Rivet's position).
- `boss_fight.gd`: 1 line (the tell asks `moves.track_target`).
- The `bosses.json` King rows (`royal_shrug`).
- `steam/ai-provenance`: 4 lines.

No new flag. Digests are unchanged with the flag off. Lint 22/22; unit 6548 passed plus the 3 known failures; King and engine tests 185/185 at 08:44; scenarios 71/71 at 06:50 and the changed 19 at 08:44. Art: 9 of 15 images.

## Takes (gtai-masters/n38/king)
final/before_LEFT_after_RIGHT_final_48ppm.mp4, c2-stagger/parried_jab_reel_64ppm.mp4, final/full_fight_humanbot_seed1_kingcam_32ppm.mp4, art/pose_sheet_contact_with_reel.png and stills.

## Calls for the owner
1. The 0.8 s parry window helps the human bot too. Keep it; if the human bot should lose more, shorten his breath for a Rivet who did not parry rather than adding damage.
2. Tells lock 0.3 s before the blow (slams 0.45 s). Keep it and play it.
3. The coin toss lands about 5 of 5 on a circler. Keep it as the ranged answer to circling; play-test whether it feels fair.

## Next
- A blow that closes on a gunner holding 8-10 m.
- Dead time after a dropped tell.
- Dimmer eyes in the recovery and reel poses.
- More seeds and a human play pass.
