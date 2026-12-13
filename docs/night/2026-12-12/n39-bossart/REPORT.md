# n39 bossart: the boss's body tells the attack (rounds 1 and 2)

Branch `n39-bossart`. Flag `--boss-poses=on` (experiment, default off, sim false; also on under
`--n39=on` unless `--boss-poses=off`). Render only: every take filmed with the flag on ran tick
for tick like the same take with it off. Journal: `docs/night/2026-12-12/n39-bossart/JOURNAL.md`.
Nobody has played any of this by hand: every read below is from filmed bot duels and stills I
looked at, and from the outline meter.

## Design note, in three lines

- Round 1: I filmed the five duels with the floor zones off and built an outline measure for
  every boss (the body view alone, 8 facings: pixels in only one of two wind-up outlines over
  their union). King measured worst by a factor of two, so generated pose rows went to the
  bodies that are painted cards (King, Krump, the general, Kronk's trunk) and code poses to the
  rig (Servo).
- Round 2: under `--n39=on` the lanes meet at the parry. The impact lane's flare, ring and held
  frame sat round a boss who stood in the cell of a tick before. So the answer went INTO the
  body: one read of one length on all five (parried, perfect, the counter-strike), drawn by each
  boss's own view, full on the very tick the frame is held.
- Then my own round-1 ranking, top down: the throne car, Servo's calls, King's hands, Kronk's
  trunk, Torque's kicks; and the meter at three ticks of the wind-up instead of one.

## How it looks now against the base (`--n39=off` | `--n39=on`)

- **A perfect parry, all five.** Base: the boss stands in his blow's cell under a 1.9 m star.
  Now he is thrown back off Rivet's guard on that tick: the drawn body slides back and an
  upright card shears over its planted feet; the counter-strike slides him further, folds him,
  squashes and shudders. On top of that motion each has a pose of his own:
  King's crown jumps off his head with both arms up in a V, then he folds double with the crown
  spinning in the air (on foot and on the throne); Krump's suit is thrown open on its heels,
  both arms flung wide, then drops on one knee over its belly; the general reels with his cap
  in the air, folds over his dropped sabre, and after a broken stance kneels on it; Torque's
  gun arms fly up in an X, then he folds with the pack as his highest point; Kronk's trunk is
  flung back with both shoulder plates flown up and his lamps blown white, then caved in
  and folded with the lamps out (a plain parry or a broken stance: the listing broken trunk of
  round 1); Servo's racks fold back into a dart and his pads fly wide, and the counter spins
  the whole rig.
  A plain timed parry gets 45 % of the perfect one's throw. All three reads last the same on
  every boss (0.6 s, 0.6 s, 0.7 s).
- **His own defence shows too.** When unify's brace is up and a hit glances off it, the boss
  covers up for 14 ticks, between blows and through a recovery (braced, that recovery is no
  opening), never through a tell or a live blow: Krump behind crossed forearms, the general
  under his flat sabre, King a closed mound behind crossed arms, Kronk hunched, Torque's tuck,
  Servo's racks swung forward. Filmed against the pressing bot on Kronk, King and Torque;
  **Krump's guard cell and the general's cover were never seen in a take** (his brace did not
  come up in 40 s of pressing), only in tests and on the contact sheet.
- **King on the throne** (round 1's worst). The car now leans a different way for each blow
  (through the spring the n37 car already had, 22-36 px of roof travel on the 48 px/m canvas):
  the ram squats back, trembles and smokes at the tail pipes; the shunt pitches nose down and
  hops; the spin rolls side to side; the cannon kicks the body back off its aim (a single shot
  half as far as the volley); the gang's swat or leap heels it over at Rivet. The four riders
  pose with it: they duck under the volley, throw their hands up on the shunt, the two on the
  boards hang out and the two pushers step back off the tail before the spin, and the swat has
  a weapon: the two on the boards whirl their gold chains over their heads through the tell (a
  loop growing to three metres across) and lash them out round the car on the blow. King's own gesture: both arms straight up for the volley,
  a javelin thrower's diagonal for a shot. A parried swat throws him in his seat and rocks the
  whole car.
- **King on foot.** Round 1's rows (slam, sweep, charge, crush, decree) plus: the two jabs wind
  up with a boxer's cocked elbow on the side that throws (they were one shape), the coin
  toss is a javelin throw with the cape a flag (the round-1 arm-up row is replaced) and
  releases with the diagonal tipped the other way, the crush claps both arms together ahead of
  him after its T, and the charge is a comet, the crown leading and the cape a long tail (those
  three strikes showed the one n38 lunge before).
- **Krump.** Round 1's cells (brace, hammer, spent, point, stomp down, charge, the general's
  backhand and reel) plus the reels sheet above. Still the clearest of the five.
- **Servo.** Round 1's snapped tells and wing sweeps, plus each drone call its own look: the
  swarm a shallow V with the pads wide, the carpet run banked like a bomber, the dive a pincer
  (both racks forward, pads together), the spit a barrel (racks folded back, pads out ahead).
- **Kronk.** A trunk per blow family (four generated rows): he coils low for the jab and
  lunges, rears into a tall goblet for a slam and drops squat as it lands, winds round for the
  sweep and the backhand, throws the magnet out and hauls back hunched. It is the biggest
  change to how he moves since his legs.
- **Torque.** His kicks have a leg: the spin's live frames are one long straight shin whirling
  through the facings, the wall-kick comes down with both arms over his head and a hoof pointed
  at the floor, and the spin winds up in a crane stance on one loaded leg (the n38 art brief's
  three rows, all three). Generated by editing his own attack cells, so the robot is the sheet's. And he
  flinches as that robot: his hit sheet was a paler, thinner machine that flashed in on every
  hit between blows; it is redrawn from the same cells and worn under the flag.

## What landed

Round 1 (merged as `2ee0542b9`): f3811f629 King's per-blow rows, the pose meter, the flag;
358637eb5 Krump's tells, Servo's snapped tells and wings, `BossHurt`; abce4c066 Krump's acts,
the general's backhand and reel; 9e417ac75 Kronk's broken trunk; b569cbfd3 Servo's calls (one
look); c13e2742e King rises into his gesture on the throne; 74a58c509 the general's wide cell.

Round 2:
- 73ba696f9 a parried boss is thrown back in his own body and the counter folds him
  (`BossHurt`, `BossHurtMark`, `BossRecoilPose`, King's hurt and jab rows, Krump's reels sheet,
  `ServoRecoil`, Kronk's carriage, Torque's card); the throne car leans per blow and the gang
  poses (`KingCarLean`, `KingRiderTells`).
- 30bc116f6 Kronk's trunk rows; Torque's acts sheet; Servo's four calls; King's volley, javelin
  toss and guard row; the general's struck, kneel and cover; `BossHurt.guarding`; the meter at
  three ticks and `tools/bossart/floor.mjs`.
- 81b9b6759 the car's lean half again as far (the constants are px at 48 px/m, not 32); the
  gang's leap shows King's gesture (round 1 gave it a row the pose card never showed).
- 4738b2aeb a braced boss stays covered through his recovery (the guard had never fired in
  film: traced, the rule widened); Torque's redrawn flinch sheet, worn under the flag only.
- 3e2511edb Kronk's recoil and struck trunks. a3b84d7db Torque's spin wind-up row; the floors.
- 9a341c777 the gang whirl and lash their gold chains for the swat.
- King's strike rows for the crush, the charge and the coin toss.
- the last commits: the report, the journal, the meter's reports.

Tried and replaced, round 2:
- Shear 0.24 + 0.32 added together smeared the 8 m suit into a parallelogram: now 0.16 / 0.22,
  the stronger wins, with a gain per boss.
- The car's lean at 14-16 px, then 20-24: lost under King's bust at game zoom. Now 22-36.
- The rider tells alone: at 32 px/m four small rigs with their hands up do not carry a read.
  They stay, but the car carries it; and the swat, which only the riders throw, got a weapon
  drawn over them (first pass 90 m up the screen: `lift_px` takes metres; second a 4 px gold
  line on a gold car; third 7 px pale gold with an ink rim).
- King's sheet at 13 rows was 5460 px tall (AST-05): round 2's rows are a second sheet.
- King's guard row packed at 0.42 drew him a third small: 0.54.
- Torque's acts in 256 px cells clipped the dive and the recoil at the top: 352 px cells, the
  feet on the attack sheet's foot point.
- King's round-1 coin toss row (one arm up, 0.24 from the decree): replaced by the javelin.
- The guard "between blows only": against a hit stream it never showed on any of the five
  (a trace line said so). The brace lives through the boss's own blows; the rule now includes
  his recovery.
- Torque's redrawn flinch at the attack cells' scale: a tenth bigger than he walks. 0.9.
- REVERTED: a shared "catch" of the body on the tick the aim plants (`BossFight.locked`, to
  show the "move now"). Filmed on Krump: not one pixel moved. Traced: under the stack every
  boss owns his tell, Krump and Kronk lock on its first tick, and the three with a lock inside
  the tell already show it their own way (King's coil sets, Servo's visor flares, Torque's
  pose catches). There is no uniform moment to draw.

Images: 36 of 40 (round 1: 14, 13 kept; round 2: 22, all kept at first try: King 9, Krump 1,
the general 1, Kronk 6, Torque 5; one round-1 King row replaced; the coins the generator
painted beside the coin release were keyed out, the game throws its own). Provenance: one line per kept image in
`steam/ai-provenance/2026-12.jsonl`.

## See it in one command

```
node tools/dev/run.mjs arena --windowed --boss=krump --boss-brain=on --duel-kit=on --stance=on --n39=on
```
(`--boss=king | servo | kronk | torque`; `--phase=2` starts King on foot, `--phase=3` Krump's
general; `--boss-poses=off` beside `--n39=on` is the before.) Parry a blow late and it is a
plain parry; inside the perfect window he is thrown open.
Measure: `node tools/bossart/poses.mjs --boss=<id> --out=<dir> -- --boss-poses=on`, then
`node tools/bossart/floor.mjs <dir>` (or `floor.mjs --run --out=<dir>` for all five).

## Numbers: the outline difference between wind-ups (0 = one outline)

Every row of each boss's duel pools, pairs inside one phase, 8 facings
(`docs/night/2026-12-12/n39-bossart/poses/` round 1, `poses/r2/` round 2).

At tick 9 of the wind-up, base -> round 1 -> final:

| boss | pairs mean | closest facing of any pair | wind-up vs idle | pairs under 0.25 |
|---|---|---|---|---|
| King | 0.192 -> 0.303 -> 0.340 | 0 -> 0 -> 0 (the same cannon shot twice) | 0.335 -> 0.327 -> 0.341 | 39 -> 13 -> 9 of 56 |
| Servo | 0.280 -> 0.406 -> 0.411 | 0.056 -> 0.174 -> 0.261 | 0.243 -> 0.383 -> 0.386 | 13 -> 1 -> 0 of 35 |
| Krump | 0.329 -> 0.379 -> 0.379 | 0 -> 0.165 -> 0.165 | 0.432 -> 0.428 -> 0.428 | 3 -> 0 -> 0 of 21 |
| Kronk | 0.464 -> 0.463 -> 0.523 | 0.082 -> 0.082 -> 0.214 | 0.479 -> 0.478 -> 0.531 | 0 -> 0 -> 0 of 21 |
| Torque | 0.592 -> 0.592 -> 0.618 | 0.387 -> 0.390 -> 0.395 | 0.662 -> 0.662 -> 0.673 | 0 -> 0 -> 0 of 18 |

By each pair's best of three wind-up ticks (9, 18, the last), base -> final. This is the
honest line: one tick hid tells that move, in the base as well.

| boss | pairs mean | floor (the least pair) | pairs under 0.25 | strike vs wind-up |
|---|---|---|---|---|
| King | 0.330 -> 0.416 | 0 -> 0 (shot / shot_b); 0.20 without it | 17 -> 5 of 56 | 0.344 -> 0.367 |
| Servo | 0.398 -> 0.473 | 0.247 -> 0.344 | 1 -> 0 of 35 | 0.388 -> 0.462 |
| Krump | 0.410 -> 0.454 | 0.029 -> 0.278 | 3 -> 0 of 21 | 0.505 -> 0.523 |
| Kronk | 0.486 -> 0.550 | 0.273 -> 0.369 | 0 -> 0 of 21 | 0.474 -> 0.543 |
| Torque | 0.612 -> 0.638 | 0.488 -> 0.488 | 0 -> 0 of 18 | 0.542 -> 0.542 |

Pairs that were the problem (tick 9; round 1 -> final unless marked):

| boss | pair | before | after |
|---|---|---|---|
| King (car) | shunt / ram | 0.169 | 0.259 (0.31 at the lock) |
| King (car) | spin / a cannon shot | 0.142 | 0.259 |
| King (car) | spin / volley | 0.142 | 0.316 |
| King (car) | shot / volley | 0 | 0.229 |
| King (car) | cannon shot / gang leap | 0.072 | 0.183 (0.20 at tick 18) |
| King | jab left / jab right | one shape | 0.227 (0.274 at the lock) |
| King | coin toss / decree | 0.238 | 0.278 |
| Servo | carpet call / rack spit | 0.235 | over 0.34 |
| Kronk | claw jab / magnet pull | 0.313 (0.082 on one facing) | 0.454 |
| Kronk | magnet pull / scrap hurl | 0.273 | 0.369 |

What the measure is and is not: outlines only, the body alone, three ticks. It cannot see
colour, glints or sparks. For King's swat, shots and leap the meter's car stands parked (the
drive is off when the meter mounts him), where in a duel it is driving; his throne numbers are
a floor, not the duel. King's five pairs still under 0.25: the same shot twice, a shot
against the leap (0.20, two rows), a shot against the volley (0.23, two rows). The swat
against the idle car is 0.18: the weakest tell of the five bosses. The floor check
(`tools/bossart/floors.json`, measured on the last tree): King 0.17 with 4 pairs allowed under
0.25, Krump 0.25, Servo 0.31, Kronk 0.33, Torque 0.45, none allowed; all five hold.

## Honest ranking: who still cannot be read without zones

1. **King on the throne.** Better (the spin and the volley are now unmistakable in film, the
   swat has its whirling chains) and still the weakest by the meter: the car is most of the
   outline. The swat against idle was 0.18 before the chains (not re-measured after them); a
   single cannon shot against the gang's leap is 0.20.
2. **Torque at the parry**, not for his art: he is Rivet's size, and the base's 1.9 m parry
   star covers all of him for 16 ticks. His recoil shows over it only as the X of his arms.
   The director gave the star to the impact lane (0.45 under `--impact`); until that is in,
   his recoil is half hidden.
3. **Krump's general.** Rivet's size again: his reel, struck and kneel cells are right and
   small, under the contact effects.
4. **King on foot**, **Servo**, **Kronk**: nothing under 0.25 by the best tick; Kronk's head
   is still under the HUD bar when the camera sits on his feet (a camera matter).
5. **Krump's suit**, **Torque's blows** (best).

## Seams met, and notes for the other lanes

- "Perfect" is asked in ONE function, `BossHurt.perfect_age`, which returns unify's
  `BossDuelState.perfect_age`. When the rivet lane's single definition lands it reaches every
  boss body through that line; this lane defines no window of its own.
- **Missing state, for unify:** under the stack a boss that answers a perfect parry himself
  never fires `StanceTally.finished`, so the duel has no word for "the counter-strike landed".
  `BossHurtMark` watches for it from the view (the first hit on an open boss: a broken stance,
  or up to 1.5 s after a perfect answer until his next tell). A `counter_tick` on
  `BossDuelState` would replace that watcher.
- **For the impact lane:** `ClashWatch._fresh_earn` reads `BossDefence.earned`, which the
  stack's own-answer bosses never move; I did not see its PERFECT row fire on King's or
  Kronk's own reels in my takes, only on the shared opening. Not measured further (its file).
- King's and Torque's 0.6 s: I did not wait for unify's reel state. All five draw the parried
  look from `BossStance.parry_tick` for 36 ticks, whatever their own reel lasts; if unify
  aligns the states the look does not change.

## Shared edits

- `project/data/tables/launch_flags.json`: the `boss_poses` row (round 1).
- `docs/decisions.md`: round 1 four lines, round 2 eight. `steam/ai-provenance/2026-12.jsonl`:
  35 lines.
- `tools/debt/accepted.jsonl`: round 1 two lines (the meter scene); round 2 two: the meter
  scene's two more lines, and **`arena_squad.gd` 203 -> 211, which is the squad lane's open
  line on the round-2 base, not mine**: the commit hook fails every lane on it, so I accepted
  it with a reason that says so. The squad lane should trim or re-accept it.
- New outside the boss folders: `tools/bossart/` (poses, strip, floor and their tests,
  `floors.json`), `project/dev/boss_poses/`, `project/features/bosses/poses/` (`BossPoseFlag`,
  `BossHurt`, `BossHurtMark`, `BossRecoilPose`).
- No file of `features/bosses/*.gd`, `brain/`, `stance/`, `defence/`, any `*_moves.gd`, the
  cast (`features/characters/`) or the impact layer was edited. `king_footing.gd`,
  `king_rigs.gd`, `king_body_view.gd`, `servo_rig.gd`, `torque_card.gd`, `kronk_carriage.gd`
  are boss view files (mine) and got hook lines.

## Digests, lint, unit, scenarios

STATUS_BLOCK

## Takes worth two minutes (`C:\Users\kazda\kiro\gtai-masters\n39\bossart\`, best first)

See `frames.json` (round 2 items first). The first five:
1. `r2_same_tick_perfect_parry_krump_TOP_king_throne_BOTTOM_before_LEFT_after_RIGHT.png`: one
   still, the same tick of the same fight with the poses off and on.
2. `r2_krump_perfect_parry_and_counter_before_LEFT_after_RIGHT_third_speed.mp4` (9 s).
3. `r2_king_throne_volley_swat_spin_shunt_before_LEFT_after_RIGHT_half_speed.mp4` (10 s).
4. `r2_kronk_a_trunk_per_blow_before_LEFT_after_RIGHT_half_speed.mp4` (10 s).
5. `r2_torque_spin_kick_and_recoil_before_LEFT_after_RIGHT_third_speed.mp4` (11 s).

## Calls for the owner

1. **A perfect parry knocks King's crown off his head.** It is the loudest thing in the duel
   and a joke at his expense every time. Recommend: keep; it is the frame the hit-stop holds.
2. **How far should a parried boss be thrown?** Half a metre at least, a third of his radius,
   and the card leans up to 12 degrees. On Krump it is a stagger across a parking bay.
   Recommend: keep the throw, and cut it by a third if it reads as slapstick in the hand.
3. **The boss covers up when your hits glance off.** It tells you why the hit did not count;
   it also makes the brace look like a block you should wait out. Recommend: keep.
4. **The throne car hops like a lowrider before the shunt.** It is the clearest of the car's
   tells and a change of tone. Recommend: keep.
5. Round 1's calls stand: the slam's stretch (keep), Servo's racks swinging like arms (keep,
   drop the own-sheet follow-up), one 0.6 s for all five (kept).

## What I would do next

- Play the five duels by hand with zones off, late and early parries: nobody has.
- The gang as a generated card (a bust, like King's): they are part rigs with a head card, so
  their own poses stay small at 32 px/m; the chains and the car carry their tells today.
- Torque's WALK sheet redrawn as the attack sheet's robot: he still changes build between a step and a blow (the flinch no
  longer does).
- Put `floor.mjs --run` in the evidence runner once the tooling lane agrees to a windowed step.
- A `counter_tick` from unify, then delete `BossHurtMark`'s watcher.
