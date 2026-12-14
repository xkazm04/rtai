# n40 duel: journal (Opus 5.5, worktree `gtai-wt/n40-duel`, branch `n40-duel`)

Flag: `--duel-n40` (row `duel_n40`, experiment, default off, sim true). On under `--n40=on`;
an explicit `--duel-n40=off` wins over the umbrella (`DuelN40.on()`).

## Design note

(00:40-00:55) What I checked and saw under `--n40=on` before building:

- **The n37 follow-ups, against the code.** Five of the six are already in the tree since n38:
  the respawn at 22 m (`BossRespawn`, 20/22/25 m band), the push share as one data line per boss
  (`boss_body.json` `shove_k`, read by `BossBody`), the drawn height per boss for the camera
  (`drawn_h_m`), the brain seeing bots' shots (`BossBrain._shot` on the stage's shot count),
  Krump's blade batting a point-blank gun aside (`KrumpDeflect`) and Servo's burst pivot
  (`ServoPivot`). Only **Servo's strings 3/3/4** is not done: the table still says 2/3/4.
- **The `--boss-track` pendings and the defence-pays ownership** were settled by n39 unify round 1
  (5a13e90a3): the two Kronk ring tests run in `test_duel_stack.gd` with the crane as the one owner,
  and `boss_duel.json` names one owner per concern (the `perfect` row owns what a perfect parry
  does, so `--defence-pays`' shared knock-down never stacks on a boss's own stagger). No `pending(`
  is left in any boss test. Nothing to do but say so.
- **Torque and the gun-hugger** (`hug` bot, seed 1, 150 s, `--n40=on`): he takes 81.5 % of his hp,
  deals **0**. Every told blow is rolled or misses (jab 18 tries / 15 rolled, cross 27 / 0 landed).
  The hugger stands at arm's length in front of his raised forearms (the ward takes 0.35 of each
  round) and fires through his tells and recoveries. Nothing in his kit answers point-blank fire
  from the guard: his `shoot` reaction is a told cross, which the bot rolls.

Worst things a player would notice:
1. Torque can be shot down from arm's length without risk by anyone who rolls on his tells: his
   guard is a damage cut, not a threat.
2. Servo's first phase strings of two read as stop-start (n37 call: 3/3/4).
3. (to measure) bosses standing with Rivet in reach (Torque 12-16 % in n39 r4).

Approaches weighed for Torque:
- (a) a new picker row "shove" in `bosses.json`: rejected, it would change the fight with the flag
  off (the picker and every table walk see it).
- (b) Krump's deflect copied (bat the rounds away, jam the gun): it only denies damage; it does not
  make the hugger *pay*, and the brief says "the approved point-blank shove from his guard".
- (c) chosen: `TorqueShove`, a told blow from his guard that is only started by his own state:
  after the ward has turned 2 rounds in a row at arm's length, both forearms drive out (0.25 s tell,
  a quick cone, 6 hp, knock 3 m). It is a real `BossAttack` (built from `torque.json` `shove`, never in
  the picker's rows), so the guard, the timed parry, the roll, the knock and the telemetry all
  treat it like any of his quick blows. A person learns it from the sparks off his forearms.

## Baseline (00:44-01:00), `--n40=on`, seed 1, quit 150 s

| boss | `duel` dealt / taken / length | `humanduel` dealt / taken / length | idle in reach (duel / human) |
|---|---|---|---|
| King | 100 % / 8 / 100 s | 100 % / 226 / 107 s | 3 % / 3 % |
| Servo | 100 % / 174 / 96 s | 50 % / 397 / 133 s (not won) | 3 % / 2 % |
| Torque | 92 % / 34 / 132 s | 3 % / 216 / 136 s (phase given back) | 7 % / 9 % |
| Kronk | 100 % / 8 / 119 s | 72 % / 292 / 133 s | 2 % / 10 % |
| Krump | 100 % / 0 / 69 s | 100 % / 171 / 95 s | 3 % / 4 % |

Note: the Servo and Torque rows ran on a tree that already held my first edits (I edited while the
batch ran). The shove did not fire on either duel bot (blade only: 0 shoves), so Torque's row is
main's. Servo's row may already be 3/3/4: its before is re-measured with `--duel-n40=off` below.
The fights are much longer than n39's tables (50-60 s): the bots read on `BotHand` (n39 r4) and a
death gives the phase back, so the person-like bot loses whole phases.

Idle in reach in ticks (`idle_why`): Kronk human 42 ticks (gap 28, held 14), Torque 140-226 ticks
(mostly `dazed`: the vent and the 0.9 s intro). Everything else is under 1 s a fight.

## Cycle 1 (00:55-01:25): Torque's shove from his guard

Built `TorqueShove` (`features/bosses/torque/torque_shove.gd`), started from `TorqueDuel.breathes`
before the breath; `torque.json` `shove`; `DuelN40`; flag row `duel_n40`; Servo `strings_n40`.
The rig and card poses: the shove pulls both forearms in (the jab's tuck) and drives both out
(the rivet punch's straight arms and drive). Tests: `test_torque_shove.gd` (5), one in
`test_servo_breath.gd`.

Torque vs the hug bots, `--n40=on`, seeds 1-2, `--duel-n40=off -> on`:

| bot | dealt | taken | deaths | shoves (landed / tries) |
|---|---|---|---|---|
| `hug` (frame-perfect) | 83 % -> 73.5 % | **0 -> 152** | 0 -> 2 | 42 / 43 |
| `humanhug` | 34.5 % -> 4.3 % | 262 -> 382 | 4 -> 7 | 44 / 48 |
| `duel`, `humanduel` | unchanged | unchanged | | 0 (a blade never trips it) |

Film (`take-hug-on` / `take-hug-off`, seed 1, 25 s): four shoves in 25 s. The tuck is short and
Rivet's sprite covers Torque's chest at point-blank, so the tell reads mostly from the sparks before
it and the snap after; the throw itself (Rivet flung back 2-3 m with a hit spark) reads clearly at
normal speed. The hugger walks straight back in every time: a bot does not learn.
Honest: the frame-perfect hugger still takes 73.5 % of his hp in 150 s; it now dies once a fight.

Commit ac4c66787 (cycle 1). Gates: `run_unit --changed` selected the full suite (LaunchArgs is
an autoload): 7454 passed, 0 failed, 3 skipped. `run_scenarios --changed`: 71 passed, no digest
moved. The pre-commit lint: all 23 checks (after one canonical-JSON and one gdformat fix).
`torque_moves.gd` stays at 200 lines: the shove's count reads from the brain's `picks.shove`.

## Cycle 2 (01:45-02:15): Servo's strings 3/3/4, measured

Servo, `--n40=on`, seeds 1-2, `--duel-n40=off -> on` (strings 2/3/4 -> 3/3/4):

| bot | won | ttk | taken | deaths | dealt (lost fights) |
|---|---|---|---|---|---|
| `duel` | 2/2 -> 2/2 | 105.6 -> 111.8 s | 134 -> 237 | 2 -> 3 | |
| `humanduel` | 0/2 -> 0/2 | | 366 -> 448 | 6 -> 7 | 64 % -> 66 % |

The first phase's strings of three are more pressure: the perfect defender still wins, 6 s slower,
and takes more. The person-like bot loses to Servo in 150 s in both arms (a death gives him his
phase back, and on `BotHand` it dies about every 20 s). Kept: it is the owner's n37 call and it
changes no hp or damage; the bigger finding is that Servo under `--n40=on` is already the hardest
duel for a late reader. That is a call for the owner's own play, not a number for me to turn.

## Cycle 3 (02:05-): the exploit bots against the other four, and what Torque stands for

`hug` (frame-perfect gun-hugger) and `press` (always attack) against each boss, `--n40=on`, seed 1,
150 s: every boss but Torque answers both with his own moves already.

| boss | `hug` taken (deaths at 100 hp) | `press` taken |
|---|---|---|
| King | 759 | 1013 |
| Servo | 446 | 965 |
| Kronk | 464 | 988 |
| Krump | 330 | 907 |
| Torque (main -> shove) | 0 -> 152 (seeds 1-2) | (not run) |

So the hugger gap was Torque's alone, and his answer is milder than the others' by design (n37:
"keep guns weak and the hugger result; a shove if a gun-hugger should pay more").

The `duel` bot's 11 "locks over 2 s" on Torque (hits with no tell started) are his rebuffed
breath: after a parried phrase he holds his ground and takes every hit for `parry_breath_s` (the
window a parry earned, `TorquePhrase.struck`). Earned, so not a stun-lock; left alone.

### Torque's last stands in reach: pinned in his vent

A 80 s probe take (`duel` bot, seed 1, `take-torque-duel`) says what his idle ticks in reach are:
61 of 86 are his vent, and the long ones (32, 13 and 16 ticks) all sit at one y: the n39 vent walk
backs him straight away from Rivet into the floor's edge, where he stood pinned in his steam. The
rest: 14 ticks in a breath, 11 plain.

Built: `TorqueVentWalk.slide` (flag only). When the step straight back has no room on the floor
(`BossTrackRoute.has_room`, the tracking layer's last observed floor and walls), he staggers back
and round at 45 degrees, then along the edge at 90, to the side of the floor's middle first; in a
corner he stands (Rivet pinned him there and earned it). Same pace, still in his steam, still open.
Tests: `test_torque_vent_slide.gd` (4).

Torque, `--n40=on`, seeds 1-2, `--duel-n40=off -> on`, `idle_why` ticks:

| bot, seed | dazed (vent + intro) | gap | idle in reach |
|---|---|---|---|
| duel s1 | 80 -> 53 | 51 -> 49 | 6.7 -> 5.3 % |
| duel s2 | 53 -> 53 | 53 -> 53 | 5.6 -> 5.5 % |
| humanduel s1 | 136 -> 53 | 72 -> 65 | 9.2 -> 4.9 % |
| humanduel s2 | 56 -> 53 | 61 -> 90 | 5.4 -> 7.2 % |

The 53 left is the 0.9 s intro (he squares up while Rivet stands 14 m off, inside his rivet
burst's band, so the gauge counts it as "in reach"). Without it every fight is at 2-5 %. The vent
stand is gone. The `gap` stands are about a second a fight, spread thin (the picker's gap with
Rivet inside his keep distance): not worth a new move.

Film (`take-vent-off` / `take-vent-on`, duel bot, seed 1, his first vent at 34.6 s): main backs
him straight into the taxi and he stands pinned against it for about a second while Rivet cuts
him; with the flag he staggers along the cab's side and round its corner, Rivet following. At
normal speed it reads as a man reeling along a car, not a stuck sprite. Kept.
Gates: `run_unit --changed` 7458 passed, 0 failed, 3 skipped.

## Cycle 4 (03:05-): the shove on three more seeds

`hug`, Torque, `--n40=on`, seeds 3-5, `--duel-n40=off -> on` (means per fight): dealt 83.5 % ->
70.3 %, taken 16.7 -> 124, shoves 19 a fight. Same picture as seeds 1-2 (0 -> 152): the hugger
now pays about one life a fight and still takes most of his hp, the mild answer the n37 call asked
for ("keep guns weak and the hugger result").

## Cycle 5 (03:10-03:30): Krump "pinned at the top edge" - tried and reverted

Filmed Kronk and Krump against `humanduel` (seed 1, 30 s each, `survey-*`). Kronk read well:
he turns with Rivet, the crane swings, nobody stands. Krump looked pinned to the parade ground's
top edge for the whole first phase, his drawing half under the boss bar.

Built `KrumpEdge` (the suit's ROOM push off the floor's edge as well as off cover, circling round
a Rivet on the open side). Filmed off | on at the same seed: **bit-identical positions**. A debug
log showed why: the suit stands 3.5 m from the floor's edge (y 9.5 against an edge at 6), so the
push was 0.07-0.28 and the existing push off the crates (0.5-0.8) dominated. He is not pinned: the
camera puts a 4.5 m drawing near the top of the frame and the edge's dark band behind his head.
Reverted (no file left). What reads as "pinned" is framing (the boss camera, `drawn_h_m`), not
his feet; noted for the owner rather than changed tonight.

## Cycle 6 (03:30-03:45): the shove's tell as footwork

The cycle-1 strip showed the problem: at point-blank Rivet's sprite covers Torque's chest, so the
tuck (his forearms pulled in) barely shows. Added `shove.back_m` 0.4: through the unlocked part of
the tell he rocks back off Rivet (a boxer's push-off), then plants and drives. Test added
(`test_torque_shove.gd`, 6 now). Refilmed (`take-hug-on2`, same seed): the bodies part a hand's
width during the tuck and the drive reads as a push, Rivet flung back with the hit star. The new
strip replaces the old one in the masters folder.

Re-measured (`hug`, `humanhug`, seeds 1-2, flag on): hug dealt 73.5 -> 64.8 %, taken 152 -> 134;
humanhug taken 382 -> 375; shoves 43 / 49 as before. Same answer, slightly clearer tell.

## Cycle 7 (03:45-03:55): the n37 follow-ups seen working under `--n40=on`

From the `hug` runs' telemetry (seed 1): every boss respawns Rivet near (King 7, the others 4
respawns near a fight), every brain counts the bot's shots (297-327 a fight), and King deflects
(14). Krump's deflect is 0 because it is the general's on foot and the hugger never ejected him
(the suit took 330 hp off it first): as designed, not a fault.

## Close (03:45-04:00)

Full lint: 23 of 23. `run_unit --changed=int-n40`: 301 passed, 0 failed. `run_scenarios
--changed=int-n40`: 37 passed. Report written (`REPORT.md`).

## After the close: the shove against the other styles (seed 1, flag on)

`orbit` 5 shoves (it circles at 7-10 m and is caught when Torque closes and it keeps firing into
his guard; hp taken 132 off -> 98 on, one seed, noise), `turtle` 0, `press` 0. The shove only
answers fire into his forearms at arm's length, as meant.
