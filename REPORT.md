# REPORT lane foes, run n32 (2026-11-26 night) - DRAFT (session 4, 04:58; finalised by 07:40)

Branch `n32-foes`, worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, cut from `main` `71ef7a745`.
Films: `C:\Users\kazda\kiro\gtai-masters\n32\foes\` (`frames.json`, best first).
Gate: TODO (`node tools/gate/run.mjs --rev=HEAD`, foes slot).

## What a player now meets (one paragraph)

TODO after the item 3 decision and the takes.

## What works

| item | change | evidence | number (main -> HEAD) |
|---|---|---|---|
| 1 baseline | 20 seeds x average/novice, waves 1-7, TRAVEL by cause | `evidence/n32/foes/base-main/baseline.md` | average idle 43.1 %, react p50/p90 0.68/2.8 s, firing 1.04/s, damage w1-4 70.8 sd 39.6, deaths 13/20, cover-walk share of TRAVEL 37.7 % |
| 2 cover stickiness | `squad.cover_hold` "sticky" default (`SquadCoverHold`): a token-less cop keeps its spot until lost / panic / near / far / token; a peeking holder walks back only to a hide within 3 m (RETURN_M), else ends its blind at once (REST_TICKS 12). Fixed-cap stages (prologue, ArenaStage incl. quest 1 arenas) keep legacy | `evidence/n32/foes/sticky-b5-avg/pool.md`, `evidence/n32/foes/sticky-b5-nov/pool.md`, `evidence/n32/foes/walks/` | cover-walk share of TRAVEL 37.7 -> 18.5 %, idle 43.1 -> 39.6 %, react p90 2.8 -> 2.47 s, firing 1.04 -> 1.21 /s, damage w1-4 70.8 -> 65.5 (inside noise), deaths 13 -> 13 of 20 |
| 3 more shooters | TODO | TODO | sweep: 0.9 idle 32.2 % damage 84.6 (rail 81.4 broken); 1.0 idle 28.6 % damage 96.7 (broken); 0.9 + rounds 1.2: TODO |
| 4 enemy melee sidestep | `EnemyWeapon.strikes`: body circle vs the drawn weapon's capsule (baton half-width 0.1 m, claw 0.57 m) | `evidence/n32/foes/melee/capsule_after.md` | 3 m/s sidestep safe up to 0.35 s into the baton's 0.55 s tell (was 0.2 s); claw unchanged in practice (drawn sweep is wide); straight-on 100 % kept |

## What does not

TODO

## What blocked or slowed you (minutes each)

- takes-worktree ~50: `play_takes.mjs` builds a fresh temp worktree per side per clip (LFS smudge + 4 min `--import` each); one 30 s clip held the lane Godot from 03:30 to 04:24.
- mutate run_unit ENOENT (session 1): TODO minutes.
- probe-at-rev: the live probe does not compile at older revs; the b3-only 20-seed arm was lost.

## Calls for the owner

- TODO shooter share / round damage with numbers.
- Enemy melee hit shape per weapon: baton capsule half-width 0.1 m, claw 0.57 m (before: +-60 deg of the aim).
- Quest 1's arena squads keep legacy cover tonight (ArenaStage writes its own shooter cap).

## Merge notes

- `squad.cover_hold` sticky default touches `enemy_roster.gd` (the max_shooters setter resets `cover_sticky`): the prologue keeps legacy without a ground file change. Ground re-runs `prologue_pilot` after the merge (their 03:44 note).
- TODO

## Next steps

TODO

## Builder ledger

TODO (b1-b10 from JOURNAL `BUILDER` lines).
