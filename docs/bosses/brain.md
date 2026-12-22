# The reactive-boss engine (`--boss-brain`)

Experiment, default off. With it off `BossFight` runs the old distance-only picker and walk, byte for byte.
Code: `project/features/bosses/brain/`. Numbers: `project/data/tables/boss_brain.json`. A boss lane writes
data in `bosses.json` and, when it needs its own movement, overrides one method of its `BossMoves` script.

## What runs each tick

1. `BossHook.step` calls `BossBrain.tick(stage, hook)`: the meter (always), then (n38) `BossRespawn` (a
   death since the last tick puts Rivet back 22 m from the boss on open ground, facing him, not at the
   arena's hub ~98 m away; the gauntlet's embedded fight keeps its own respawn) and `BossBody.apply` (the
   body's share of every push, `data/tables/boss_body.json`), then `brain.read(stage, fight)`
   fills `brain.seen` (`BossRead`) and steps `brain.habits` (`BossHabits`), then the finisher.
2. `BossFight.step`, state IDLE, calls `brain.idle(fight, target)`:
   `fight.moves.brain_step(fight, brain)` moves the body, then `BossPicker.pick(...)` may start an attack
   through `fight.begin(attack, target)`.
3. `BossHook` passes the hit through `BossStance.meet` (parry) and then `BossGuard.meet` (block, guard break).

## What a boss can read (`brain.seen`)

`dist`, `rel` (Rivet - boss), `vel`, `closing` (m/s, + = coming in), `orbit_dps` (signed), `behind`,
`guarding`, `rolling`, `rolled`, `sprinting`, `los_blocked`, `shooting`, `swinging`, `hp_frac` (Rivet's),
`opening` (`&""`, `&"whiff"`, `&"roll_end"`, `&"reload"`, `&"guard_broken"`; readable for `opening_s`).
`shooting` is true on the tick a shot leaves Rivet's hand by the stage's own count (n38: the arena's Gloria
fires without a `GunHand`, so the measuring bots' shots were never seen before).

Habits (`brain.habits.level(id)` 0..1, `top()`): `kite` (beyond 12 m), `orbit` (circling at 4-13 m),
`turtle` (guard up), `hide` (no line of sight), `roll_spam`, `hug` (inside 3.4 m), `rush` (closing fast).
A level rises over `rise_s` while its condition holds and halves every `half_life_s` after; it counts from
`floor` (0.35).

## Attack row keys (all optional; absent = today)

| Key | Meaning |
|---|---|
| `answers: {habit: k}` | pick weight = `weight` x (1 + sum of k x level). A negative k makes the row rarer. |
| `follows: [{id, within_s}]` | on THIS row: rows that may start within `within_s` of its recovery ending, no gap (a combo). The band and the cooldown of the follower still apply, and it must be in the phase's `attacks`. |
| `punishes: [opening]` | the gap is waived for this row while Rivet shows that opening. |
| `lead_s` | the tell locks on its first tick at Rivet's position + velocity x `lead_s` (the ring is fixed: a step out dodges). |
| `tier` | `quick` (tell 0.45-0.6 s, at most 15 % of Rivet's hp, blockable or parryable) or `heavy` (tell 0.9 s or more). A heavy row that is not `blockable` breaks a raised guard. |
| `blockable` | the raised guard, facing the boss, takes it: chip `damage x guard.chip_k`, drain `guard_drain`. |
| `snap` | the tell aims at Rivet whatever the boss faces (BossTurn): the answer to a Rivet behind. Each boss has one quick row with `snap` and `answers.behind`. |
| `guard_drain` | guard meter (0-100) a block costs; absent = `damage x guard.drain_per_hp`. |
| `knock_m` | n37: a blow of this row that costs Rivet health throws him this many metres over 10 ticks (`BossKnock`): out of a ring, along the aim otherwise; by the share of the damage that got through a block (0.3 at least); a wall stops it. Absent = no knock (every boss but King tonight). |

Pick order: a chain, else an opening, else (once the gap is over) every row of the phase in its band and off
cooldown. `fight.brain.why` says which (`chain`, `opening`, a habit id, `none`).

## Boss row keys

- `brain: {gap_s, move_mps, keep_m, strafe_k, dash: {mps, m, cd_s, when_m}}`. `gap_s` replaces every phase's
  `gap_s`. With the block, `BossBrainMoves` moves the boss: it turns toward Rivet at `turn_dps` (below; absent = snaps, as today), dashes `dash.m` metres at
  `dash.mps` when he is beyond `dash.when_m` or his `kite` level counts (once per `cd_s`), walks in to
  `keep_m` at `move_mps`, and inside `when_m` strafes (`strafe_k` of the walk), cutting off the side he
  circles to. Without the block the boss walks as today and only the picker reacts.
- `brain.turn_dps`, `brain.face_deg` (BossTurn): the boss turns toward Rivet between attacks and while a tell tracks, at `turn_dps` degrees/s; no blow starts while Rivet is outside `face_deg` (half-angle) of his facing unless the `behind` habit counts, so a Rivet circling faster than the boss turns is never faced square. A tell never moves after its lock (d8). `snap` rows aim straight at Rivet. `behind` (Rivet in the rear 120 degrees; rises in 0.2 s, half-life 1.5 s) lifts the `snap` rows by `answers.behind` (20) and ends the hold. Without `--boss-brain`, or without `turn_dps`, nothing turns (BossTurn.dps is 0): the fight is as before. King's throne-car keeps its own `car.turn_dps`; on foot he takes the table's. Values: king 240, kronk 150, krump 200, servo 130, torque 330.
- `stance: {..., finish_hp}`: every boss may carry a stance (King and Servo do). With `--stance=on`, a melee
  swing within reach of a DOWN boss, facing him, is a finisher (`BossFinish`): Rivet cannot be hurt for
  `finish.safe_s`, the blow takes `finish_hp`, the boss rises `finish.tail_s` later. Beat `Duel.FINISH`.

## Overriding the movement

Override `brain_step` in the boss's `BossMoves` script. `brain.mover` is the default; call it, or parts of it.

```gdscript
func brain_step(f: BossFight, brain: BossBrain) -> void:
	if brain.seen.behind and brain.habits.level(BossHabits.HUG) > 0.5:
		f.body.pos -= f.body.facing * BACKSTEP_MPS * SimClock.TICK_DT  # hop away from a hugger
		return
	super.brain_step(f, brain)  # dash in, strafe, face
```

New state a boss script keeps goes into its `write_state` (call `super` first). Random numbers: the stream
`bind()` gives it. `KingMoves.brain_step` is the shipped example: on the throne-car he moves as before, on
foot the default dash and strafe run.

## Worked example: King's on-foot phase

```json
"brain": {"gap_s": 0.5, "move_mps": 4.5, "keep_m": 3.5, "strafe_k": 0.6,
          "dash": {"mps": 16, "m": 8, "cd_s": 3.5, "when_m": 9}},
"press_slam": {..., "answers": {"hug": 2, "turtle": 2, "rush": 1}, "punishes": ["whiff", "roll_end"],
               "follows": [{"id": "charge", "within_s": 0.4}], "tier": "heavy"},
"charge":     {..., "answers": {"kite": 3, "roll_spam": 1}, "lead_s": 0.25, "tier": "heavy"}
```

Rivet backs off past 9 m: King dashes 8 m at 16 m/s instead of walking at 2.2. Rivet keeps kiting: `kite`
rises to 1 and the charge's weight goes from 2 to 2 x (1 + 3) = 8, aimed 0.25 s ahead of where he runs.
Rivet hugs or turtles: the slam's weight triples. Rivet whiffs a swing or comes out of a roll inside 10 m:
the slam starts at once, no gap. After a slam recovers, the charge may follow within 0.4 s.

## Instant reactions (`brain.reactions`)

Habits answer what Rivet has been doing for seconds. `BossReactions` answers what his hands do this
tick, on the same read (`RivetRead`, `brain.hands`): a boss row's `brain.reactions` is a list of
`{on, move, range_m, cooldown_s, react_s, hp_below, closing_mps}`.

| `on` | the trigger |
|---|---|
| `windup` | Rivet's melee hit is in its wind-up (not yet active) with the boss inside `range_m` |
| `whiff` | his swing ended without a hit (the opening, so it overlaps the rows' `punishes`) |
| `reload` | his gun is reloading |
| `sprint` | he sprints in: `sprinting` and closing faster than `closing_mps` (default 3) |
| `shoot` | a shot just left his gun |
| `low_hp` | his health fraction is at or under `hp_below` |

`move` is an attack row of the boss's CURRENT phase (not a row only a script throws) that fits the
distance and is off its own cooldown. A trigger is seen at most once per `cooldown_s` (it cannot be
farmed) and waits at most `react_s` (default 0.6 s) for the boss to be free to start a tell: busy, or
still turning to Rivet (`BossTurn`, a blow starts only inside `face_deg`). The pick skips the gap and
the chain pool (`BossPicker.REACTION`, `why` = reaction); the tell then locks as always, so a tell's
target is fixed once it locks. Habits stay the slow layer: they keep weighing every other pick.
`--boss-reactions=off` keeps the brain without this layer (the before of the feel gauge).

Telemetry (feel block, `tools/bosses/feel.mjs`): `instant_n`, `instant_mean_ticks` / `instant_p50_ticks`
(ticks from the trigger seen to the tell begun), `instant_missed` (triggers that expired unanswered),
`instant_by` (per trigger).

Not moved onto this layer: Krump's swing dodge (`krump_moves.gd`, `brain_step`) and Torque's hop out of a
swinging Rivet (`torque_moves.gd`, `_wants_hop`). They answer with a MOVEMENT in the boss's idle step (a
dodge step, a hop), not with a pick, and live in per-boss scripts outside this lot's write set; the shared
layer answers by choosing the next blow. Different answers, both stay.

## The boss's model of the player (`brain.mind`, `--bossmind-n43`)

One record of the player for all five bosses, in `features/bosses/brain/mind/`; null without the flag. It needs
the brain, so with `--boss-brain=off` there is none.

- `BossExchange` follows one blow from its tell and judges it once the strike is over: answer (parry, block, roll,
  step, took), the side he left by (his own left or right, facing the boss) and, on a held beat, whether he pressed
  on the count of the tell or waited for the release. Nothing is read while the blow can still be changed.
- `BossMemory` keeps those as faded counts in whole thousandths; `BossInsight` says what they mean. A half is no read.
- `BossBet` plays a read on one blow: HOLD stops the tell about when the aim locks, CUT steps across and aims where the
  roll will end, before the lock. From the lock nothing moves. The blow after a bet is always an honest one.
- A bet lost to a changed habit costs him: his recovery is held open, he goes on past Rivet, and half of the read is gone.
- After a death or a retry he says so when he has clearly seen a habit (`BossRecall`, one line on the `BossTaunt` strip
  under his bar), and his first blow that can answer it does. Not sure: no line, nothing forced. Changed by then: released.
- `RunMemory` (core/replay) keeps the record by boss id for the launch: it fades by `retry_keep` at a death and at a
  retry, and a win drops it. A tape's header carries what its run began with (`carried`), so it replays exactly.
- The learners of King, Kronk and Torque ask this record for their row factors when it is there; Krump's held punch
  takes its chance from `on_count()`.

Values: `boss_brain.json` `mind`. To measure it (habit bots with a switch in mid-fight, off against on):

```
node tools/bosses/mind.mjs --boss=torque --plans="count>release@60;left>right@60;mixed" --seeds=1-3 --soft
```

## Measuring

`--bot=boss --bot-style=kite|orbit|turtle|hug|duel` (`BossBotStyle`) plays one way of exploiting a fight.

```
node tools/bosses/numbers.mjs --boss=king --seeds=1-10 --styles=kite,orbit,turtle,hug,duel --game-flag=--boss-brain=on
```

prints per style: dealt, taken, fight length, share of time beyond 12 m, idle share and the longest idle gap
(ticks with no tell, no active attack and no late hazard), picks by habit, chains, dashes. Run it again
without the game flag for the before; the meter (`BossMeter`) runs either way and is never hashed.
Telemetry: `boss_fight.brain` (`habit_peaks`, `picks_by_habit`, `chains`, `dashes`, `openings_punished`,
`blocked`, `guard_breaks`, `finishers`, `far_share`, `idle_longest`, `idle_share`, `ticks`, `on`).
