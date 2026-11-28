# b42b owner films: the final gauntlet default beside the base

Right side `rev:fcc29e720` (six signatures, rocket k=0.65), left `rev:e4927ff3c` (base). The probe scene runs in a temp
worktree at each rev; `tools/gauntlet/rev_tree.mjs` now copies `swing_log.gd` and `dodge_pilot.gd` (+ `.uid`) in, because
`play_take.gd` names them (commit 3f520316f; both only use classes that exist at the base: PlayerGuard, GauntletTestPlayer,
TickInput, CombatArena, Fighter, ArenaSquad, SquadMind, EnemyAgent).

## Shield take: `final_shield_wave9_side.mp4`

- Seed 3, wave 9, average bot, 30 s, 32 px/m (a 32 px/m still, not 64). Wave 9 starts at tick 8679 (base) and 8708 (fcc29e720).
  Seed 3's wave 9 holds (from `flip/on6/runs/average-3.result.json`, same table both sides): contractor 2, riot_cop 2,
  robot_gunner 2, robot_thug 1, rocket_trooper 2, sentry_turret 2, shield_robot 1.
- ffprobe: `final_shield_wave9_side.mp4` 1920x1080 60/1 30.000000 s 1800 frames (left and right the same).
- Mean foes alive / fired per second (30 s, `evidence/n31/foes/takes/final_shield_wave9.json`): base 3.63 / 0.23, fcc29e720 4.57 / 0.70.
- Frames read: 8 across the side video, one per 3.75 s (`take_frames_shield.jpg`).
  - Base: a cluster of cops and a large robot on the plaza at the start, then Rivet in a danger ring with a few cops, then
    a long stretch with Rivet in the road and a handful of cops, contractors in yellow helmets and downed robots on the
    ground near the right edge; few foes stand at once.
  - fcc29e720: more bodies on screen early (cops, a bazooka robot, a large robot at the left edge), a crack-ring blast
    and a big smoke burst in the road, Rivet's cyan ghost robot over the blast, a danger ring around a foe late. A foe
    with a gun and yellow helmets stands at the right edge of several frames.
  - I could NOT pick out the shield robot or tell a shield standing between Rivet and a shooter in any of the 8 frames at
    this size; I do not claim it. The shield wave is in the table, the frames do not show it clearly.
- A player feels: more foes up and more shooting at the same moment (0.70 vs 0.23 fired per second, 4.6 vs 3.6 alive), but
  I did not see the shield screen itself in this film.

## Rocket take

- Seed 3, wave 4, average bot, 30 s, 32 px/m. Wave 4 starts at tick 2891 (base) and 2654 (fcc29e720); the 237 ticks differ
  because the two builds play waves 1-3 differently. Wave 4 (same table): contractor 1, patrol_cop 2, riot_cop 3,
  rocket_trooper 5, swat 1.
- ffprobe: `final_rocket_wave4_side.mp4` 1920x1080 60/1 30.000000 s 1800 frames.
- Mean foes alive / fired per second (`evidence/n31/foes/takes/final_rocket_wave4.json`): base 4.20 / 0.67, fcc29e720 4.27 / 0.70.
- Frames read: 8 across the side video, one per 3.75 s (`take_frames_rocket.jpg`).
  - Base: the foes (riot cops with shields, rocket troopers with tubes, SWAT) crowd in from the right of the road; one
    rocket lands as a smoke burst near the kerb and a rocket flies past Rivet at the third frame; Rivet kills most of
    them, the wave is cleared, the upgrade picker shows, then wave 5 begins with a lone cop and a rocket that bursts
    into a large explosion beside a foe at the end.
  - fcc29e720: the same crowd, the rocket troopers standing in a line on the right and one rocket in flight toward
    Rivet at the second frame; many bodies on the road after the fight, the upgrade picker appears later than at base,
    and a danger ring marks a rocket trooper on the last frame. I did not see a rocket land on Rivet in either side.
- A player feels: nearly the same wave (4.27 vs 4.20 foes alive, 0.70 vs 0.67 fired per second); the k=0.65 rocket change
  is a damage number, not something these frames show.

## Not done

- No 64 px/m shield still (the 32 px/m `take_frames_shield.jpg` is what exists). The shield robot was not visible in the
  wave 9 frames I read, so the shield-in-front-of-a-shooter question is open.
