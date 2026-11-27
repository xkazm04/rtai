# REPORT - n32 lane ghost (branch `n32-ghost`, worktree `n25-yard`)

Run n32, 2026-11-26/27 night. Base `main` `71ef7a745`. Director: Opus; builders: Claude sub-agents.
DRAFT (session 3, 02:40): numbers below are from the lane's own measures; films and the gate are
filled in as they land.

## What works

### 1. Ghost kills play their own deaths in the gauntlet
- Finding first: the gauntlet street already installed `BrutalityHook` on `main` (melee n31 03p3),
  and Ohm / Kerf / Tonnage's crush already had rows. What fell the generic bullet death were
  Tonnage's dump-ring kills (`stomp_wave`, 136 of Tonnage's 142 kills on 10 seeds) and every Dent
  kill (`deploy_dent`, no row).
- Change `f408609ed`: rows `tonnage_wave` and `dent_shove` (style blowback, no gib, no soul colour).
- Number (10 gauntlet seeds, waves <= 6, `evidence/n32/ghost/01-kill-styles-main.md` |
  `01-kill-styles-head.md`): human ghost kills drawn as the generic fall 140 -> 0. Remaining generic
  ghost kills are machines (their own machine death, by design). Rivet's own kills per row identical;
  same kill ticks on all 10 seeds.
- Player feels: TODO one sentence after the close-ups (call 08).
- Films: `k1-dent-main-vs-head-32ppm.mp4`, `k1-tonnage-main-vs-head-32ppm.mp4` (32 px/m, the
  difference is hard to read at that zoom); 64 px/m close-ups: TODO (call 08).
- Frame cost (bar <= 1 ms p99, wave 6): NOT MEASURED yet (brief 09).

### 2. Kerf shows when its lock jumps
- Change `0d698368a` (view only): `KerfLockJump` brackets travel 7 ticks (ease-out) to the foe the
  cut will take, with a flash; the sight line stays at least 0.6 m long at short range. Which target
  is picked is unchanged. Survivors pinned `768a36868`.
- Number: relocks in play are rare: seeds 1-40 hold 208 Kerf drops, 18 broken locks, 7 relocks
  (`evidence/n32/ghost/06-relock-take.md`); the old target dies 4-13 ticks before the cut, which is
  the window the brackets travel in.
- Film: TODO (call 06b).

### 3. Dent opens a path
- Change `bf64624f5`: `ghost_attacks.json` deploy.dent `shove_dir side`, `shove_m 2.6` (was 0.4 along
  the lane), `stagger_ticks 60`; damage unchanged (1). The old shove is one value: `shove_dir lane`.
- Number (lab `project/dev/ghost_n32/dent_path.tscn`, 10 seeds, 4 robot thugs that survive the jab,
  `evidence/n32/ghost/03-dent-path-{main,head}.md`): lane clear for 1.5 s 0/10 -> 9/10, foes out of
  the lane 0.0 -> 3.7 of 4, Rivet walks through untouched 0/10 -> 10/10, damage per deploy 4.0 hp
  both. Cops, riot and SWAT spawn at 1 hp in the street, so the jab kills them before any shove: in
  the gauntlet the shove only shows on survivors (machines, heavies).
- Mutate `dent_lane.gd` 5/8 before pins, two survivors pinned `64d69373c`.
- Play take: TODO.

### 4. Tonnage at 7 m, checked
- TODO (brief 05).

## What does not

## What blocked or slowed you

## Calls for the owner

## Merge notes
- Digests: item 1 rows do not move the sim (the brutality stream does not feed back; same kill
  ticks main vs head). Item 3's shove moves Dent foes' positions: any gauntlet / scenario digest with
  a Dent deploy may move (TODO: check in the gate).

## Next steps

## Builder ledger
