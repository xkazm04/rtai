# REPORT lane foes, run n32 (2026-11-26 night)

Branch `n32-foes`, worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, cut from `main` `71ef7a745`.
Films: `C:\Users\kazda\kiro\gtai-masters\n32\foes\` (`frames.json`, best first).
Gate: `node tools/gate/run.mjs --rev=HEAD` at `6930aa90e` (06:19-06:42): `gate: PASS` (lint 19/19 over 2435 files, unit 4613 passed 0 failed 2 skipped, scenarios 68 passed, parity bit for bit + planted mutation caught at step 629, selftest, export-audit release-compile 1031 loaded 0 failed); `build/gate/6930aa90e486/gate.json` (git-ignored). The first gate at `815aeb3f2` was red on `scenario_enemy_pit` (see blocked).

## What a player now meets (one paragraph)

In the gauntlet street the cops stop drifting from one cover spot to the next: a cop without a firing token stays at the spot it took until Rivet takes the cover away, closes in, breaks its morale or leaves its range, and a cop that peeked and fired no longer walks back to a hide more than 3 m away. More of them shoot at once (up to 90 % of the ranged squad instead of 75 %), and each pistol or rifle round does 1.2 instead of 1.5, so the street fires about 40 % more often than on main while a player takes about the same damage (average bot, waves 1-4: 70.8 on main, 66.0 now, inside the noise). A riot cop's baton jab can now be walked out of: a walk-speed step that starts 0.35 s into the 0.55 s tell is safe (on main it had to start within 0.2 s). A thug's claw swing barely changes, because its drawn sweep is wide. Wave 1 is short, so the difference shows best from wave 3 on. In the play take of wave 3 (seed 3, 32 px/m, `shooters_w3_side.mp4`, main | HEAD) the HEAD cops stand by the barriers and fire tracers at Rivet from two sides where main's pile onto him at arm's length, and the wave lasts longer (main has cleared it at 14 s, HEAD is still fighting); this one take counts about the same shots per second (0.8 main, 0.7 HEAD), so the "about 40 % more fire" rests on the 20-seed table, not on this clip.

## What works

| item | change | evidence | number (main -> HEAD) |
|---|---|---|---|
| 1 baseline | 20 seeds x average/novice, waves 1-7, TRAVEL by cause | `evidence/n32/foes/base-main/baseline.md` | average idle 43.1 %, react p50/p90 0.68/2.8 s, firing 1.04/s, damage w1-4 70.8 sd 39.6, deaths 13/20, cover-walk share of TRAVEL 37.7 % |
| 2 cover stickiness | `squad.cover_hold` "sticky" default (`SquadCoverHold`): a token-less cop keeps its spot until lost / panic / near / far / token; a peeking holder walks back only to a hide within 3 m (RETURN_M), else ends its blind at once (REST_TICKS 12). Fixed-cap stages (prologue, ArenaStage incl. quest 1 arenas) keep legacy | `evidence/n32/foes/sticky-b5-avg/pool.md`, `evidence/n32/foes/sticky-b5-nov/pool.md`, `evidence/n32/foes/walks/`, take `cover_w1_side.mp4` | cover-walk share of TRAVEL 37.7 -> 18.5 % (bar 18.9), idle 43.1 -> 39.6 % (bar < 40), react p90 2.8 -> 2.47 s (bar 2.5), firing 1.04 -> 1.21 /s, damage w1-4 70.8 -> 65.5 (inside noise), deaths 13 -> 13 of 20 |
| 3 more shooters | setting B `max_shooters_share` 0.75 -> 0.9 and own pistol/rifle rounds 1.5 -> 1.2 (the brief's lever when more guns break the rail) | `evidence/n32/foes/shooters.md`, `evidence/n32/foes/b4-0p9-g1p2-average/pool.md`, `evidence/n32/foes/b4-0p9-average/pool.md`, `evidence/n32/foes/b4-1p0-average/pool.md` | against sticky 0.75: idle 39.6 -> 33.3 % (bar < 35), firing 1.21 -> 1.43 /s, cover-walk share 18.5 -> 4.3 %, react p90 2.47 -> 2.55 s, damage w1-4 65.5 -> 66.0 sd 26.5 (rail 81.4 held), deaths 13 -> 11 of 20. Against main: idle 43.1 -> 33.3 %, firing 1.04 -> 1.43 /s |
| 4 enemy melee sidestep | `EnemyWeapon.strikes`: Rivet's body circle against the drawn weapon's capsule along the locked aim (baton half-width 0.1 m, claw 0.57 m; rows without the field keep the old +-60 deg) | `evidence/n32/foes/melee/capsule_after.md`, `evidence/n32/foes/melee/before.md`, `evidence/n32/foes/melee/thug_claw_p70.png`, `evidence/n32/foes/melee/riot_baton_strike.png` | first hit tick of a 3 m/s sidestep after the tell start: baton 15 -> 24 of 33, claw 27 -> 30 of 48; sidestep hits in the lab grid riot 14 -> 9 of 36, thug 17 -> 16 of 51; straight-on and standing 100 % kept; unfair hits 0 |

Mutate: `squad_fire_flags.gd` 10/11 = 90.9 %, `squad_cover_hold.gd` 10/11 = 90.9 % (earlier lines 7/7) (`evidence/n32/foes/mutate.md`).

## What does not

- The claw: its drawn sweep is wide (half 0.57 m at p70), so the honest drawn volume leaves a claw sidestep about as dangerous as before (16 of 51 lab sidesteps still hit). A narrower claw needs a narrower drawing (melee's file).
- The 64 px/m cover clip (`cover_hold64_side.mp4`, seed 3 wave 1, the killing bot, 20 s) does NOT show a cop holding a spot and peeking: the bot walks into the group, so at 10 s HEAD's cops stand round Rivet at arm's length with guns drawn (the `near` reason ends the hold, as designed). A scripted-input clip of one cop holding cover is still owed.
- No 64 px/m take of the sidestep in play: the probe exists (`project/dev/foes_n32/foe_sidestep.gd`), the film was not made (the lane Godot was held by the sweeps).
- The masters hold 3 takes (`frames.json` has 3 rows, not the 8-15 asked): `shooters_w3`, `cover_w1`, `cover_hold64`, each main | HEAD side by side at the same seed and ticks; no lab stills or tables were filmed.
- Quest 1's arena squads and the prologue keep legacy cover and the 0.75 share tonight: every stage that writes its own shooter cap through `EnemyRoster.max_shooters` (ArenaStage, PrologueSquad) resets `cover_sticky`.
- At share 0.9 the cap is gone for any ranged group under 10: `shooter_slots` = max(3, ceil(0.9 x N)) = N for N <= 9, so every gun of such a group holds a token and nobody hides without one (the pit scenario's "SWAT use cover" check with 4 SWAT now pins 0.75, as does its planted cap fault). The 20-seed numbers above already include this; token-less cover hiding now happens only in the big waves.
- At share 0.9 a small group fires from where it stands more often: in `test_arena_squad`'s 4-cop line the firing bearing spread is 31 deg instead of > 60 (the test now pins 0.75 to keep testing the spread rule). The bearing spread in the gauntlet at 0.9 is unmeasured.
- Novice bot not measured at the final step (0.9 + 1.2); at sticky 0.75 the novice took 78.4 vs 70.0 on main (inside noise).
- Mutate survivors not pinned: `squad_fire_flags.gd` l.22, `squad_cover_hold.gd` l.27; `enemy_weapon.gd` strikes not mutated.

## What blocked or slowed you (minutes each)

- takes-worktree ~50: `play_takes.mjs` builds a fresh temp worktree per side per clip (LFS smudge + 4 min `--import` each); one 30 s clip held the lane Godot from 03:30 to 04:24.
- lock-mutate ~15: a mutate run holds the lane Godot lock for its whole run, so a 20-seed sweep queued behind it (05:00-05:14).
- probe-at-rev ~20: the live probe does not compile at older revs; the b3-only 20-seed arm was lost.
- clock bounce 8: b12 ran out of time with the flip on disk; b13 committed it.
- red gate ~30: the share flip silently removed the cap for groups under 10, which two pit-scenario checks (planted cap fault, SWAT use cover) caught only in the gate (06:07); b14 pinned them, the gate ran again.

## Calls for the owner

- Shooter share 0.9 (was 0.75) with each pistol and rifle round 1.2 (you set 1.5): the street fires 1.43 instead of 1.21 times a second, idle 33 %, damage taken the same (66.0 vs 65.5). Tried and rejected for the damage rail: 0.9 at 1.5 (damage 84.6, +29 %) and 1.0 at 1.5 (96.7, +48 %). One data value each in `enemies.json` squad. Know that 0.9 means "every gun may fire" for groups under 10 ranged; if you want a group of 4-8 to keep one or two cops hidden, the lever is a lower share with weaker rounds kept (0.75 at 1.2 not measured).
- Enemy melee hit shape: baton capsule half-width 0.1 m to 1.6 m, claw 0.57 m to 2.0 m (before: anything within +-60 deg of the aim). If the claw should be dodgeable too, the claw sweep needs a narrower drawing or a smaller half-width than it draws.
- Quest 1's arena fights keep the old cover and share tonight: switch them too (one seam in `enemy_roster.gd`'s setter)?

## Merge notes

- `squad.cover_hold` sticky default touches `enemy_roster.gd` (the max_shooters setter resets `cover_sticky`): the prologue keeps legacy without a ground file change. Ground re-runs `prologue_pilot` after the merge (their 03:44 note).
- `enemies.json` squad block and `hot` preset: share 0.9, pistol/rifle 1.2; melee's distinct rounds do not change these numbers.
- `KNOWN_FLAGS` gained `--foe-cover`, `--foe-shooters`, `--foe-gun-damage`; the debt baseline accepted two lane rises (dev LOC, `project/dev/foes_n32`).
- Root `JOURNAL.md` and `REPORT.md`: keep each lane's own.

## Next steps

1. The sidestep take in play at 64 px/m (riot cop baton, thug claw), main | HEAD.
2. Measure the novice at 0.9 + 1.2 and the gauntlet's firing bearing spread at 0.9.
3. Pin the two mutate survivors; mutate `enemy_weapon.gd`.
4. Decide quest 1 arenas' cover and share (call above).
5. Warden's walk hat tan (item 6) not started.

## Builder ledger

| call | model | min | verdict | what |
|---|---|---|---|---|
| b1 | sonnet | 62 | accepted | baseline pool tool + base-main 20 seeds |
| b2 | opus | 57 | accepted | SquadCoverHold + `--foe-cover`, shipped legacy |
| b3 | opus | 37 | accepted | walks by reason; RETURN_M 3 m lever; mutate 7/7 |
| b5 | sonnet | 16 | accepted | REST_TICKS: blind ends at once |
| b6 | opus | 48 | accepted as measure | drawn arcs, sidestep lab; sector rule did not move the number |
| b8 | opus | 42 | accepted (partial) | sticky default flip + seam; mutate and takes not done |
| b4 | sonnet | 36 | accepted | `--foe-shooters`, `--foe-gun-damage` |
| b9 | opus | 45 | accepted | capsule strike; probe landed |
| b10 | sonnet | 20 | accepted | mutate two files, shooters.md |
| b11 | sonnet | 25 | accepted | test_squad_budget legacy pin |
| b12 | sonnet | 8 | bounced (clock) | flip edits left on disk |
| b13 | sonnet | 15 | accepted | committed the flip + test_arena_squad pin |
| b14 | sonnet | 10 | accepted | scenario_enemy_pit cap fault + SWAT cover check pin share 0.75 (red gate fix) |

Brief differently: give a builder the cause first (b6's sector rule was built before the late-step finding; b9 then fixed it), keep mutate out of the hours when the lane's 20-seed sweeps run, and give takes their own slot before the gate instead of queuing them behind the sweeps.
