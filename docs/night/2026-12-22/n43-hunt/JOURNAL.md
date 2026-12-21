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
