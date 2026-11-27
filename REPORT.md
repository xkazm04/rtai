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
- Player feels: a Dent kill now flings the cop out along the ram with a smear of blood instead of
  a round spray where he stood (readable at 64 px/m, small at 32). A Tonnage dump that ENDS a wave
  shows nothing new: the pick cards freeze and dim the world about 4 frames after the dump, so the
  throw plays behind the cards (see What does not).
- Films (masters `n32/ghost/`): `k1-dent-64ppm-main-vs-head.mp4` (14.0 s, seed 3 tick 1249, half
  speed), `k1-tonnage-64ppm-main-vs-head.mp4` (13.3 s, tick 1227), `k1-tonnage-64ppm-1708-main-vs-head.mp4`,
  32 px/m `k1-dent-main-vs-head-32ppm.mp4` (26.7 s), `k1-tonnage-main-vs-head-32ppm.mp4` (16.3 s);
  notes `evidence/n32/ghost/08-closeups.md`.
- Frame cost (bar <= 1 ms p99, wave 6): NOT MEASURED yet (brief 09).

### 2. Kerf shows when its lock jumps
- Change `0d698368a` (view only): `KerfLockJump` brackets travel 7 ticks (ease-out) to the foe the
  cut will take, with a flash; the sight line stays at least 0.6 m long at short range. Which target
  is picked is unchanged. Survivors pinned `768a36868`.
- Number: relocks in play are rare: seeds 1-40 hold 208 Kerf drops, 18 broken locks, 7 relocks
  (`evidence/n32/ghost/06-relock-take.md`); the old target dies 4-13 ticks before the cut, which is
  the window the brackets travel in.
- 60 seeds hold 14 relocks; all 14 filmed in gauntlet play (wheel controls, 32 px/m), reel
  `k2-kerf-relock-reel-head-32ppm.mp4` (32.5 s), one crop sheet each in `evidence/n32/ghost/06-sheets/`.
- Readable from the frames: 7 of 14 with the 02 view (far targets and wall breaks read; every
  claw-range relock does not: the white bracket arcs look like the claw's white swing arcs on the
  same cop, and the sight line vanishes at the death frame instead of swinging). The bar (10/10) is
  NOT met by 02; second pass 10 (redirect streak held past the cut, corner brackets, swinging line):
  TODO result.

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
- The wave-ending kill is never seen in the gauntlet: the pick cards open and freeze the world
  about 4 frames after the last death (seed 3, both Tonnage dumps that end waves 2 and 3,
  `k1-tonnage-64ppm-sheet.png`). Every death style of the last kill of a wave is hidden that way,
  not only the ghosts'. The gauntlet's pick flow is not this lane's: NEED for the Director (hold the
  cards about 0.75 s after the wave's last death).

## What blocked or slowed you

## Calls for the owner
- Should the gauntlet hold the pick cards for a moment after a wave's last kill, so the last
  deaths (a Tonnage dump clears whole waves) play before the world freezes? Clip:
  `k1-tonnage-64ppm-main-vs-head.mp4` (the cards drop over the throw).

## Merge notes
- Digests: item 1 rows do not move the sim (the brutality stream does not feed back; same kill
  ticks main vs head). Item 3's shove moves Dent foes' positions: any gauntlet / scenario digest with
  a Dent deploy may move (TODO: check in the gate).

## Next steps

## Builder ledger
