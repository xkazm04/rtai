# n43 hunt: journal

## Design note (00:40)

**What is there.** The gauntlet and survival feed every tick's input through `InputTape`, but nobody keeps it: a crash or a stuck wave in a live run cannot be played again. The cards are taken outside the tape, so even a kept tape would rebuild another run. The one fuzzer (`scenario_moves_fuzz`) walks one seed for 6000 ticks in an empty pit, with no foes, no cards and no weapons.

**What a player notices.** (1) A fight that will not end: a foe that never comes. (2) A body inside a wall or thrown across the street. (3) A dead moment where Rivet does not answer the keys. None of these is a red test today; each was found by somebody watching.

**Prediction.** By morning a stranger can run one command, get a list of broken rules, and watch each one from a tape of a few seconds. I expect three to six real bugs on main, most of them bodies in or behind solids and state left over between waves or forms, and few or no plain crashes, because every lane already runs its own bots. How to tell: each finding has a seed, a tick, a rule and a tape under 20 s that `node tools/fuzz/fuzz.mjs play <tape>` shows breaking on the same tick, and the fixed ones stay quiet.

**Two rivals for the player.** A *monkey* (weighted random bursts of real actions, aimed roughly at foes) against a *mutant* (the existing gauntlet bot, with its style switched and its input overridden by hostile bursts). Same seeds, same rules, same tick budget; compared on distinct rules broken, waves reached and actions covered.

## Interface for `run` (00:45)

- `SimLoop.choices: ChoiceTape` (`core/replay/choice_tape.gd`), saved as `choices` in the replay log.
- `GauntletOffers` (new base of `GauntletWaves`) holds the hand, the scrap and the card decisions; `GauntletWaves` keeps the waves (183 lines, was 281, so there is room for routes).
- A new decision, for example a route:
  1. in setup: `choices.register(&"route", _take_route)` with `func _take_route(value: int) -> bool` (false = refused, nothing recorded);
  2. a menu or a bot calls `choices.take(&"route", index)` and nothing else changes the run's state;
  3. where a headless bot would answer inside the step, a tape answers first: `if choices.playing: choices.settle(&"route", func() -> bool: return _route_open()); return`.
- `GauntletWavesState.write` is the hash of the run; append a route's state there.
- `dev/fuzz/wave_case.gd` (`WaveCase`) is a run as data and goes in the tape's header (`run`); add a field there for anything that changes how a run opens.

## Cycle 1 (01:25): the machine runs, and what it found first

- `tools/fuzz/fuzz.mjs hunt | table | play | why | views`. A run is played by a bot, every tick is checked (`project/dev/fuzz/fuzz_rules.gd`, `fuzz_body_rules.gd`), each broken rule is cut to a tape, and the tape plays in the real scene. `why` prints its last ticks in words.
- A person's windowed gauntlet or survival run leaves its tape in `user://tapes` (the last eight).
- **Cutting needed a second idea.** Classic delta debugging (drop half, then quarters) stalls here: a stretch cut out of a fight gives another fight, so 32 replays brought 2392 ticks only to 2244. Playing the same street again under other hands, each time with less time than the best so far, brought `jump:shield_robot` from 906 ticks to 664 in 27 replays. Both are kept: replay first, cut second.
- **First real fault on main: a knocked man goes through a wall.** Survival seed 3, tick 1408: Rivet dashes into a cop who stands against the yard wall (x = 21.55). The tackle adds its whole 1.6 m to his position in one tick, which puts him inside the 1 m wall, and `push_out` then takes the shortest way out, which is the far side (x = 23.45): he stands outside the yard. The same rule sends knocked foes across every thin prop. `bodies.json` calls that knockback a slide.
- **Second: a man stuck inside a prop at the street's edge** (gauntlet seed 7, 0.75 m deep). The walls put him out, then `GauntletStreet.step` clamps him to the street's edge, back inside.
- Fix behind `--hunt-n43` (`features/bodies/body_settle.gd`): the way from where he stood is walked in 0.3 m steps, each taken out of the walls, so he stops at the near face; the tackle's knockback is slid over 10 ticks; the street's clamp looks for a free spot.

## Cycle 2 (01:55): monkey against mutant, and the dead that jump

Same 40 seeds, at most 3600 ticks each, main's defaults, on 225978681:

| player | runs | ticks | waves | rules broken | rule:kind pairs |
|---|---|---|---|---|---|
| monkey (random hands) | 40 | 115435 | 43 | 4 | 23 |
| mutant (sabotaged bot) | 40 | 109547 | 75 | 6 | 27 |

**The mutant stays, the monkey loses its place as the explorer.** It dies in the second wave, so the war machine, the late cards and the ghosts never meet it; the two rules it missed (`in_wall`, `rivet_deaf`) both need a longer fight. It keeps one job: the other hands when a tape is cut (every second replay), where dying early is what one wants.

Rules that were wrong and are fixed: a turret that waits 25 m away is not idle; Kerf's blink is not a jump; a bot that dithers with the stick is not a deaf Rivet (now the stick must hold one direction for 1.5 s).

**Third fault on main, the most common of all: the dead jump.** 24 of 40 mutant runs (counted with `build/rules.py` over `hunt.jsonl`): `GauntletRest.place` moves a foe killed near a wall to where the whole drawn body has room, up to 4.5 m, in the tick he falls. With `--hunt-n43` he goes there at 9 m/s, inside his fall. The living had the same fault: a dozen places add a blow's whole length to a position in one tick (2.6 m the furthest seen, a shield robot). `BodySettle` now slides every one of them over some ticks, the same length and the same way.

## Cycle 3 (02:15): before and after on the same 40 seeds

Runs (of 40, mutant, 3600 ticks) in which the rule broke; main's defaults against `--hunt-n43=on` at 5ae72c2c9:

| rule | off | on |
|---|---|---|
| a body crosses a wall | 3 | 0 |
| a body stuck inside a prop | 2 | 0 |
| a living body jumps over 1.6 m in a tick | 18 | 0 |
| a dead body jumps over 0.8 m in a tick | 24 | 6 |
| rule:kind pairs in all | 27 | 6 |

The six left were men killed by the same blow that throws them; they are now thrown like the living. The hunt also showed that **Rivet himself is moved 0.8 to 2 m in one tick by every street melee blow** (`FoeAttacks.strike_hit`), camera and all, while a boss's blow has always slid him over ten ticks. With the flag a street blow slides him the same way and just as far. New rule for it: `snap`, a blow may not move anyone over 0.75 m in a tick.

`fuzz.mjs check <tape>...` answers "is it fixed?": the tape under the rules with this launch's flags, then the same street under eight other hands, because a fix changes the fight and one quiet tape proves little.

## Cycle 4 (02:45): 73 quiet minutes, and a boss that presses Rivet out of the street

- With the flag on, 80 fresh runs (seeds 100 to 179, 262 000 ticks = 73 min of play, 164 waves) broke two rules, and both were the rule's fault: a turret counted as idle while Rivet was 25 m away most of the time, and Rivet's own dash (0.85 m a tick) counted as a throw. Fixed.
- **Bosses on the street** (`--gauntlet-boss=on`, wave 5, 34 runs of 38 min): in 7 of 34 runs **Rivet goes through the street's wall** and in 5 he stays out there, where nobody can reach him and he can reach nobody: the run is dead. Seed 208, tick 450: he rolls into Torque beside the wall; when the roll ends the bodies are parted by moving Rivet 2.2 m in one tick, into the wall, and the walls put him out on the far side. The same contact code runs in the arena. With `--hunt-n43` he is carried out of the boss over some ticks and stops at the wall.
- New rules: `no_tell` (a melee blow that hurts comes from a foe who wound up for at least 10 ticks) and `far_blow` (and who stands near enough to touch him).
- `views`: five of those tapes in the real scenes with every view open: all came out identical, no script error.

## Cycle 5 (03:20): the boss wave after the fix, and room for `run`

`--gauntlet-boss=on --hunt-n43=on`, the same 34 seeds (200 to 233) before and after f4fd1093a: Rivet through the wall 7 runs to 0, Rivet left outside 5 to 0, dead fights 5 to 0, rule:kind pairs 15 to 2. Left: Torque stands up to 0.45 m inside a prop at the street's edge (his own mover clamps him to the street and not to the props: 6 of 34 runs, only seen with the flag for street bosses, left to the owner's list), and a rocket trooper who waits where he is while Rivet is 43 m behind him (the rule was too strict: two screens away is not idle).

The easing of the dead moved from `GauntletStreet` into `GauntletRest.place`, because `run` adds a line at the same spot and the two did not merge.

## Cycle 6 (03:58): the first hunt over all ten lanes

All ten heads merge without a conflict (a throwaway worktree, `../n43-hunt-int`). 35 runs with `--n43=on` (seeds 400 to 434, 37 min of play): no script error, no dead fight, every run replays bit for bit with the road choices in the tape. 7 runs broke a rule, all of them one fault, and half of it mine: a prop on the kerb puts a body out on its far side, off the street. On main the street's clamp then pins the man inside the prop (the `in_wall` of cycle 1); with my fix he hopped 2.8 m across it. Now nobody is put there: he joins the fight at the nearest free spot of the street, and a man pushed into the prop stays on his side of it. Findings go to `gtai-n43/reports/hunt.md` from now on (the director asked for them early).

A mistake of mine worth keeping: two new rules listened to signals inside a tick, where the clock is still one behind, so their tapes were cut one tick short and "did not fail again". It looked like a sim that does not replay; `--verify=on` on the same seeds showed that it does.

## Cycle 7 (04:50): three faults of my own, and one from the street lane

Round 2 on the ten merged heads: 15 mixed runs without a fault, then ten boss waves of which not one replayed. Three things, all mine:

- The hunter let one run's boss memory leak into the next (bossmind's `RunMemory` lives in the process). With `--n43=off`, and with only `--bossmind-n43=off`, the same seeds replay. Each trial now starts with an empty memory, or with the one its tape carries; a person's tape takes the memory from the start of the run, not from its end. `run_memory.gd` and its three hook lines are bossmind's, copied byte for byte so the branches merge.
- The recorder went on stepping after a run was over. That made a script error the game cannot have.
- Cycle 6's kerb fix froze people. It asked for a square corner and counted touching as inside, so a man on a prop's corner or leaning on the kerb was put back every tick (seed 500: a patrol cop runs on the spot at 3.2 m/s for 45 s). `foe_idle` found it an hour after I wrote it. Now the test is round, the kerb slides him, and a man wedged between prop and kerb works himself inward.

From the street lane: in the city a car carries a standing Rivet 80 m, unhurt. From the code: `RoamCars` pushes him out of a 3.2 m half-length box, the sim's hull is 2.3 m, so a moving car shoves him along and never touches him. Run on plain `int-n43` with no lane on (seed 1): he stands at (1000, 1038) and is 79 m further on 4.5 s later, the same end hash as the street lane's run. So it is on main.

My first fix left only a car at knock-down speed to the sim; a car at 4 m/s would still have carried him. The one kept: the drawn box stops Rivet's own steps and never moves him, so a car that reaches him brakes or knocks him down, as the sim has it. One that comes to rest over him: he steps out by its side at 1.2 m/s. Officers have no body in the sim and step aside. Measured on the real sim, car at 12 m/s: carried 37 m before, 0.3 m and one knock-down after; car at 3 m/s: 0.4 m, no knock-down. He still cannot walk into a car, and leaning on one does not move him.

## Cycle 8 (05:28): the car in the street lane's own scene, and Torque in the hoarding

Street's scene (seed 1) with `--n43=on` in my tree: the car knocks Rivet down, he slides from (1000.3, 1037.8) to (1008.2, 1037.8) and stays there; before, he ended at (1078.9, 1037.8). Seen on the way: the knock costs no health, because nothing in the game listens to `rivet_knocked`, though `bodies.json` gives it a price. That is balance, so it goes to the owner.

Round 3 on heads of 05:07: 13 mixed runs without a fault; 9 boss waves, all of which replay, with one fault: Torque stands 0.45 m inside a prop on the kerb (seed 600). It is what the foes had in cycle 6: the prop pushes him over the kerb and his floor's edge puts him back into it. He now walks out at 4.5 m/s, never during a blow.

## Cycle 9 (05:35): a rule with nothing to look at said "fine"

The director passed on a warning from street: a view that is never built has no faults. I looked for the same in my rules and found it. The tell rule reads the foe's squad mind; a boss has none, so a boss's blow was never judged, and my first report's "no blow without a tell" held for foes only. Every rule now counts what it had to look at, the table prints NOT COVERED for a count of nothing, and bosses have a tell rule of their own. `views` counts the canvas items that ran their `_draw` and fails when none did.

The car fix stands: the stage, the city and its cars are systems of the sim, not of the view. The same headless scene moves Rivet 79 m without the fix and 8 m (knocked down) with it, and the test's own control carries him 37 m. Not covered headless: how the knock-down looks, and an officer stepping aside in the real city (only a unit test).

## Cycle 10 (05:58): round 4 is clean, and what the films say

- Round 4 on the ten heads of 05:34: 12 mixed runs and 8 boss waves, no fault, every run replays, the bosses' tells judged for the first time.
- `views` on two of its tapes: one clean with 1205 of 3214 canvas items drawn; one with script errors from a rocket trooper. Mine: the tape scene played 2.5 s on after Rivet's death, over the point where the game stops. It stops there now.
- Films, same tape or seed, fix off and on. Torque: off, Rivet stands on a roof; on, he stands at the wall. City: it is a police cruiser that carries him; with the fix it hits him and stops. The film shows what the numbers did not: he slides on his feet. The lying pose belongs to the city's own Rivet figure, which this mode does not use. Not fixed.

## Cycle 11 (06:47): the same 40 seeds with the final rules and the final code

The table of cycle 3 was measured before most of the fixes and before some rules were corrected, so both sides ran again (mutant, seeds 1 to 40, at most 3600 ticks, no other lane on):

| runs in which it broke | off | on |
|---|---|---|
| a dead body jumps over 0.8 m in a tick | 24 | 0 |
| a living body jumps over 1.6 m in a tick | 18 | 0 |
| a blow moves someone over 0.75 m in a tick | 11 | 0 |
| a body crosses a wall | 3 | 0 |
| a body stuck inside a prop | 2 | 0 |
| any rule at all | 34 | 0 |

Off: 109547 ticks, 75 waves. On: 102540 ticks, 72 waves. The bot's own chance rolls are the same, the fights are not, so these are two samples of the same street and not one fight twice. Not covered in either: bosses' tells and the scrap purse.

Round 5 on the ten heads of 06:25: 11 mixed runs and 10 boss waves, no fault. All rounds together: 123 runs, 126 minutes of play with every lane on.

Gates at 008632093 with `--changed=int-n43`: unit 5423 passed, 0 failed; scenarios 66 passed.

## Cycle 12 (07:14): the boss seeds again, and two faults the clean rounds had missed

Before the report I ran the 34 boss seeds (200 to 233, no other lane on) on the final code. Rounds 4 and 5 were clean, this was not: Torque stood in a prop in 5 runs (as deep as 1.37 m), and in seed 220 Rivet went through the street's wall again.

- Torque: my way out was 4.5 m/s, and he walked back in at his own pace while Rivet stood beyond the prop. The step out is now longer than his own step in.
- Rivet: he dashed into the corner of a prop and the wall, was put out of the prop into the wall, and out of the wall on its far side. A walked step that would end behind a wall is now not taken, and Rivet's own steps are walked too (`BodySettle.step_of`). A question about a far spot (cover, a vault's landing) is answered as before.

After it: seeds 217 to 233, 17 runs without a fault, 220 among them; seeds 200 to 216, no body in a prop or through a wall, one step out of a prop that was too long after a hit (0.79 m).

Capping that step at 0.23 m was too tight: Torque stood 0.22 m in a prop again in 3 of 17 runs. At 0.38 m nobody does (seeds 200 to 216, 07:19). Left in those 17: seed 207, where Torque's kick dart (`torque_moves.gd`, 2.04 m a tick) takes him through a prop of 4 m. That is his own attack, not a push, and it is not fixed.

What I take from it: twenty clean runs on fresh seeds say little about a fault that comes in one run of thirty. The seeds that once failed have to be run again at the end.

## Close (07:50)

On the final code (c0ebfcb6e): seeds 1 to 40, 40 runs, 103256 ticks, no fault (34 of 40 runs broke a rule with the flag off). Boss seeds 200 to 233, 34 runs, 125638 ticks: one run with a fault, Torque's own wall kick through a prop. Unit 5424 passed, scenarios 66 passed. The throwaway worktrees are gone.
