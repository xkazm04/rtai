# RTAI n40 · duel: boss fight logic after the unified duel

Opus 5.5, 2026-12-14 00:38-04:00, worktree `gtai-wt/n40-duel`, branch `n40-duel` (from `int-n40`).
Every number below is from bots, and every look is from takes I watched as stills. Nobody has
played any of it by hand.

## The design note in three lines

- Five of the six n37 follow-ups were already in the tree from n38. Only Servo's strings 3/3/4 was
  missing. The `--boss-track` pendings and the defence-pays ownership were settled in n39 round 1
  (no `pending(` is left in any boss test).
- The real gap was Torque: the frame-perfect gun-hugger took **0 hp** off him in 150 s. Every other
  boss already punishes `hug` and `press` with his own moves (330-1013 hp taken in 150 s).
- Torque now answers point-blank fire into his raised forearms with his own told blow (the n37
  "shove from his guard"). In his vent he reels along a car or the lot's edge instead of standing
  pinned there.

**How it plays against main (`--n40=on`, my flag off -> on):**
- Torque against a hugger: the hugger shoots from arm's length, two rounds spark off his
  forearms, he rocks back half a step, tucks and drives both forearms out. Rivet is thrown 2-3 m
  with a hit star. This happens about every 7 s while the hugger stays, and the hugger loses about
  one life a fight instead of none.
- Torque's vent: on main he backs straight into a car and stands against it for about a second
  while Rivet cuts him. Now he staggers along the cab's side and round its corner, still open.
- Servo: the first phase's strings are three blows, not two. Same look, more pressure.
- The duel bots (blade) never trip the shove. Their Torque fights are unchanged within noise.

## What landed

| commit | what the player gets |
|---|---|
| ac4c66787 | `--duel-n40`; Torque's shove from his guard (`TorqueShove`); Servo's strings 3/3/4 (`strings_n40`) |
| cd66af166 | journal: Servo's strings measured and filmed |
| ad8bf1b40 | Torque reels along a car or the floor's edge in his vent (`TorqueVentWalk.slide`) |
| 563ea93e8 | journal: the shove on seeds 3-5 |
| acdc77399 | journal: the Krump edge push, tried and reverted |
| e20790f0d | `docs/bosses/next.md`: "After n40" |
| 1c574733e | the shove's tell is footwork too: he rocks 0.4 m back through the tuck (`shove.back_m`) |
| bc6837da4 | journal and decision lines |
| (last commit) | this report |

**Tried and reverted:**
- `KrumpEdge`: a push off the floor's edge for Krump's suit, circling round Rivet. Off and on gave
  bit-identical positions at the same seed. A debug log showed the suit stands 3.5 m from the edge;
  it only looks pinned because the boss camera frames his 4.5 m drawing against the edge. No file
  is left.

## Flag, and how to see it

- `--duel-n40` (row `duel_n40`, experiment, default off, sim true). It is on under `--n40=on`
  unless `--duel-n40=off` is named (`DuelN40.on()`). With both off, every boss is main.
- On the second screen (checked with `--dry-run` only):
  `node tools/dev/run.mjs res://dev/arena/arena.tscn --windowed -- --boss=torque --n40=on --rigs --boss-cam`.
  Shoot him from arm's length while his forearms are up.
- Bot takes:
  `node tools/bosses/take.mjs --boss=torque --bot=hug --seed=1 --ticks=1500 --movie --out=<dir> -- --n40=on`.

## Numbers (bots, `--n40=on`, 150 s cap; my flag off -> on)

**Torque against the gun-huggers** (seeds 1-2 unless noted; the final rows include the push-off):

| bot | dealt | hp taken a fight | deaths | shoves landed / tried |
|---|---|---|---|---|
| `hug` (frame-perfect) | 83 % -> 64.8 % | **0 -> 134** | 0 -> 2 | 42 / 43 |
| `hug`, seeds 3-5 (before the push-off) | 83.5 % -> 70.3 % | 16.7 -> 124 | | 19 a fight |
| `humanhug` | 34.5 % -> 16.3 % | 262 -> 375 | 4 -> 7 | 44 / 48 |
| `duel`, `humanduel` | unchanged | unchanged | | 0 |
| `orbit` / `turtle` / `press` (seed 1) | | orbit 132 -> 98 (noise) | | 5 / 0 / 0 |

"Dealt" is the boss hp off at the end, after a death has given his phase back.

**Torque's stands with Rivet in reach** (`idle_why` ticks, seeds 1-2):

| bot, seed | dazed (vent + intro) | idle in reach |
|---|---|---|
| duel s1 | 80 -> 53 | 6.7 -> 5.3 % |
| duel s2 | 53 -> 53 | 5.6 -> 5.5 % |
| humanduel s1 | 136 -> 53 | 9.2 -> 4.9 % |
| humanduel s2 | 56 -> 53 | 5.4 -> 7.2 % (the `gap` ticks rose 61 -> 90) |

- The 53 ticks left are his 0.9 s intro. The gauge counts it as "in reach" because Rivet starts
  14 m off, inside the band of his rivet burst. Without the intro, every fight is at 2-5 %.

**Servo, strings 2/3/4 -> 3/3/4:**
- `duel`: 2/2 won both ways; 105.6 -> 111.8 s; 134 -> 237 hp taken; 2 -> 3 deaths.
- `humanduel`: 0/2 won both ways; 366 -> 448 taken; 6 -> 7 deaths.

**Idle in reach on all five bosses at the start** (seed 1, `duel` / `humanduel`):

| boss | `duel` | `humanduel` |
|---|---|---|
| King | 3 % | 3 % |
| Servo | 3 % | 2 % |
| Torque | 7 % | 9 % |
| Kronk | 2 % | 10 % (42 ticks) |
| Krump | 3 % | 4 % |

- Kronk against a kiter reads 31 %. That is the crouch of his lurch (`held`, 209-230 ticks), a
  told move the gauge counts as standing. I left it.

**The exploit bots against the other four** (`hug` / `press`, hp taken in 150 s):
King 759 / 1013, Servo 446 / 965, Kronk 464 / 988, Krump 330 / 907. Nothing to do there.

## Shared edits (outside my row)

- `project/data/tables/launch_flags.json`: the row `duel_n40`.
- `project/features/bosses/torque/torque_pose.gd` and `torque_rig_pose.gd` (pose scripts, the
  bossart lane's): four lines in all. They map my new attack id `guard_shove` onto existing poses:
  the jab's tuck for the wind-up, the rivet punch's straight arms and drive for the strike. Only
  that id reads them, so nothing changes for any other blow. The merge-clash check found no clash
  with bossart at any of my commits.
- `docs/decisions.md`: five n40 duel lines (flag, Servo strings, shove, vent slide, push-off).
- Everything else is in my row: `features/bosses/` (incl. `brain/`), `torque.json`, `servo.json`
  and their schemas, `docs/bosses/`, and the tests.

## Checks at the end, stated exactly

- **Lint:** full `node tools/lint/lint.mjs` at bc6837da4: all 23 checks pass over 3642 GDScript
  files.
- **Unit:** `node tools/tests/run_unit.mjs --changed=int-n40` at bc6837da4: **301 passed, 0
  failed, 0 skipped**.
- **Scenarios:** `node tools/tests/run_scenarios.mjs --changed=int-n40`, flags off: **37 passed**.
  No digest moved.
- During the night, at each code commit:
  - `run_unit --changed` selected the full suite twice: 7454 and 7458 passed, 0 failed, 3 skipped;
  - `run_scenarios --changed` ran all 71, twice: 71 passed.
- Script errors in every take: 0.

## Takes worth two minutes (`C:\Users\kazda\kiro\gtai-masters\n40\duel\`, best first)

1. `torque_hug_shove_off_vs_on.mp4`: Torque against the gun-hugger, main | n40, same seed, 25 s.
   - Left: Rivet rolls every tell and shoots him freely; he ends at 100 hp.
   - Right: Rivet is shoved off three times and ends at 82 hp.
2. `torque_vent_edge_off_vs_on.mp4`: his vent against a taxi, 6 s. Left he stands pinned; right he
   reels along the cab and round it.
3. `torque_shove_strip.png`: one shove in six frames over 0.5 s: point-blank, tuck and rock back,
   drive, Rivet flung with the hit star.
4. `servo_strings_234_vs_334.mp4`: Servo's rhythm, 25 s. The arms match until about 13 s, then
   the right side runs a third blow where the left breathes. This one is hard to see; skip it if
   short on time.

## Calls for the owner

1. **Should Torque's shove punish a gun-hugger harder?** Today it costs the frame-perfect hugger
   about one life a fight, and Torque still loses 65-70 % of his hp in 150 s. Every other boss
   kills that bot 3-8 times. Recommendation: keep it mild, as the n37 call said ("keep guns weak
   and the hugger result"). Play him once, standing at arm's length firing; if the shove is
   readable and still feels too cheap, shorten its cooldown (3 s), not its damage.
2. **Is the shove's tell readable by hand?** The tell is 0.25 s from the guard: sparks off his
   forearms, a half-step rock back, the tuck. That is short on purpose: a longer tell lets the
   bot's 18-tick read roll it, and the exploit stays free. Recommendation: play it. If you cannot
   learn it, give it its own pose (bossart) before you lengthen it.
3. **Servo under `--n40=on` beats the person-like bot in both string arms** (0/2 won in 150 s, 6-7
   deaths). Recommendation: keep 3/3/4 (your n37 call) and judge Servo by hand. If he is too hard,
   answer it through his breath or the sustained spin, not hp.

## Still weak

- The shove has no pose of its own; it borrows the jab's tuck and the punch's straight arms. At
  point-blank, Rivet's sprite still covers most of Torque's chest. Next: a pose request to
  bossart (both forearms tucked, then driven; three cells, the facings the view uses).
- The frame-perfect hugger still takes most of Torque's hp; it just pays a life for it. A person
  will stop hugging; a bot does not learn.
- Torque's `gap` stands (about a second a fight, the picker's gap with Rivet inside his keep
  distance) are untouched. His idle gauge reads 5-7 % only because the intro is counted.
- Krump looks pinned to the parade ground's top edge in the boss camera, his head under the boss
  bar, although his feet are 3.5 m off the edge. That is the camera framing (`drawn_h_m`, the boss
  bar), not his walk.
- Servo is the hardest duel for a late reader under `--n40=on` (no `humanduel` win in 150 s).
- Still nobody has played any boss by hand under the umbrella.

**What I would do next:**
1. The shove's pose with bossart.
2. A hand-play pass on Torque under `--n40=on`, hugging and duelling.
3. Fix the idle gauge so a boss's opening beat with Rivet at range does not count as standing.
4. Servo by hand, then his breath if he is too much.
