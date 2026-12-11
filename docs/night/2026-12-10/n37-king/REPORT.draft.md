# n37 lane KING: report

Branch `n37-king` on base `df26dcc87`, slot `gtai-wt/n37-king`. Everything below is under `--boss-brain` (the duel);
with the flag off the King's sim and his look are the base's (the scenario suite passes with the shared changes in;
the render layer is gated on the duel being armed).

## How the fight plays now, against 22:00

**Grounding.** At 22:00 his card (one drawing per facing) stood bolt upright and translated: through the 16 m/s
dash, the 15 m/s charge and the slam's 6 m leap, with the walk cycle running under him while Rivet's blade shoved
him, and the throne-car slid straight at Rivet whatever way its nose pointed and snapped its nose round at every
tell. Now on foot he has mass (he gets up to speed, brakes, slows as he arrives, plants into a tell, stumbles out of
the charge), his figure leans into his travel on a spring that rocks back when he stops, the dash and the charge are
a bounding run with dust at each footfall, the slam is a hop with a landing, a shove is a braced skid, and Rivet's
blade moves him a third as far as it did (the car not at all). The car has a heading and a speed of its own: it
goes where its nose points, steers, slows for a corner, reverses off a Rivet under its bumper, slides when it turns
hard at the burst's speed, squats, dives and rolls over its painted wheels and leaves tyre dust and marks (the spin
draws a circle on the street). Still weak: the wheels cannot turn (painted walls), the step-down from the throne is
a slow 1.3 s arc, and his pose itself never changes.

**Agility.** At 22:00: walk in, strafe, a straight dash. Now also: a sidestep across a swing Rivet winds up in his
face (once per 5 s), a cut-off run at where a circling or backing Rivet will be, a hop round a guard held up in
his face, and a retreat in each breath from which the charge comes back in.

**Intelligence.** At 22:00 the human bot met `press_jab`, `press_jab_b`, `duel_slam` in 79 of 89 picks on foot, one
string on repeat. Now he fights in bursts of three (four at the end) and breathes between them; the string has two
endings (the slam: leave the ring; the crush: parry or step out, it breaks the guard); he remembers how each blow
was met and re-weights it; each phase owns its reactions (the car answers with the car's rows; on foot a reload in
his face gets the slam, a whiff the crush, a sprint in the charge); the car shunts whoever stands on its bumper.

**Interactivity.** At 22:00 a hit on him showed as a small rig shove and a boss blow only took Rivet's health. Now
every hit rocks him and knocks coins off his chains, a stance break spills a purse, sags him and circles coins over
his crown (on the car it stalls it under smoke), a parried plate is knocked off its line and he reels, the worn car
sheds its running-board riders, his landed blows throw Rivet (0.6 m a jab to 4 m the ram), and the fight has an arc:
the hunt on the car, the court's bursts, and a last stand with its own second slam, a roar and steam. His defeat is
a beat (he reels, sinks, topples) instead of a one-frame pop to a heap.

**Visual design.** At 22:00 his blows were zones on the street; his body showed none of them. Now his press plates
are thrown on pistons (the jab punches out, the crush draws both back and drives them through, the slam raises both
over his crown and brings them down, the charge holds one out in front) and in the sweep HE turns: his card runs
round its eight facings with the plates whipping round him. No new art was generated.

## Numbers

Duel flags on (`--boss-brain --duel-kit --stance`), seeds 1-3, baseline `n37-base` (22:05) -> the final build
(`evidence/bosses/n37-base-king.json`, `n37-final-king.json`).

@TABLE@

Grounding number (`ground.mjs` over a `king_film` probe, seed 1, 17 s from the step-down): the share of moving ticks
whose drawn figure does not show the kind of travel the sim makes; pops = ticks whose speed changes by more than
4 m/s.

@GROUND@

## What landed (oldest first)

@COMMITS@

Tried and reverted or dropped:
- A hit flash on his card through the rig's own tint: filmed at 64 px/m, nothing visible on the court's raw card;
  removed.
- Pressing (no breath) after a broken guard: both string endings break the guard, so he breathed 0-3 times a fight;
  removed, only Rivet under 35 % health makes him press.
- A burst counted by chained blows only (cycle 3): most chains break, so the rhythm did not show; replaced by a count
  of every blow between two breaths (cycle 12).
- Gang turn-taking (the bodyguards holding back during his bursts): not built. It needs a hook in `BossHook`, which
  sits at 299 of 300 lines, and the bodyguards have 6 hp each and are gone in seconds.

## Shared edits (rule c)

| File | Why | Opt-in |
|---|---|---|
| `project/features/bosses/brain/boss_brain_moves.gd` | `hold`: a boss script holds the pick this tick (he brakes before a tell; no blow mid-step). The same three lines lane n37-kronk added, byte for byte | default false |
| `project/features/bosses/brain/boss_knock.gd` (new), `boss_brain.gd` (3 lines), `boss_brain_row.gd` (1 line), `project/features/bosses/boss_attack.gd` (`knock_m`), `project/data/schemas/bosses.schema.json` (`knock_m`) | a landed blow throws Rivet | a row without `knock_m` throws nobody and hashes as before; only King's rows carry it |
| `project/features/combat/fighter.gd` (`shove_k`), `project/features/player/player_melee.gd` (one multiply) | a heavy body takes a share of a blade's shove | default 1.0; only the armed King sets it |
| `tools/debt/accepted.jsonl` | the dev film entry `project/dev/n37_king` (2 ledger lines) | - |
| `docs/bosses/brain.md`, `docs/decisions.md` | the `knock_m` row key; ten DECISION lines | - |

King's own rows in `bosses.json`: new `press_crush`, `bumper_shunt`, `frenzy_slam`; `follows` and `knock_m` on his
duel rows. `king.json` + schema: `stride`, the `car` drive keys, `rhythm`, `memory`, `steps`, per-phase `reactions`.

## Flags, digests, tests

No new launch flag. Flag-off digests: unchanged. Flag-on sim state grew (his stride, the car's drive, rhythm,
memory, steps, the knock once it has thrown him).

@STATUS@

Known and not mine: `test_city_cop_fire` (1 test) and `test_city_police_run` (2 tests) fail on a `PackedInt32Array`
index in the city sim's native path: the slot's DLLs are older than the last `native/` commit.
`tools/godot/check.mjs` fails on any single King file on the base too (a class-cycle load order), so `quick.mjs` was
run with `--no-godot`. One commit, `edb3c50fe`, does not compile on its own: its two shared lines are in the next
one, `ac5f95cfa`. One commit (03895869f) went in with a red test of mine (the pose test did not name its view);
fixed in the next (2f4cf9d8f).

## Takes worth two minutes (`gtai-masters/n37/king/`, best first; `frames.json` has one line each)

@TAKES@

## What did not work, plainly

- Not heard: every sound I added (footfalls, landings, tyres, the plate's clang) was checked only as a difference in
  a film's audio track. Not confirmed on film: the plate shock on his landings, the steam of the last phase, the
  second slam (it fired in one filmed fight, off my camera).
- The step-down from the throne is still a slow arc; the car's wheels are painted and do not turn; his card never
  changes pose (the weight is all in how the one drawing moves, and in the plates).
- Rivet has no pose for being thrown: he slides.
- After a death the bot respawns at the boulevard's west edge and the rest of that fight is fought in the corner,
  half the screen off the floor. Not touched (arena and bot, not the King).
- The flank (round a held guard) is not on film: the turtle bot holds 8 m and the human bot never holds its guard.
- My cycles were 5 to 30 minutes, not 60 to 90: one change each, filmed, tested, committed. The journal's first
  time stamps were guesses and ran ahead of the clock; corrected.
- If the fight is still mediocre, it is here: he is one drawing. The plates and the lean carry every blow; a
  player who looks at his face and arms sees them never move.

## Calls for the owner

@CALLS@

## What I would do next

1. Attack poses for his card (generated, directed as the standing rule says): a slam cell with the arms up, a jab
   lunge, a stagger. The motion layer is ready to switch cells by blow style.
2. A thrown pose for Rivet (the car-knock strip exists) on a boss blow with `knock_m` over about 2 m.
3. The bodyguards take turns with his bursts (needs a small hook in `BossHook`, which is at its size cap).
4. `knock_m` and `shove_k` for the other four bosses, if the owner likes them on King.
5. The step-down as a 0.5 s jump (its horizontal half is shared with the flag-off fight).
