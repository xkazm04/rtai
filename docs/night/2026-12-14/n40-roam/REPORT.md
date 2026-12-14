# n40 roam: report (Claude Opus 5.5, branch `n40-roam`)

## Design note, in three lines

- On main, fighting on foot in free roam is just the tackle. Rivet is the city's camera focus, steered at 25 m/s, so every touch knocks someone down (24 knockdowns in 12 s at the pin). Nobody has hp, the cops' rounds hurt nothing, and the World has no live input, so nobody can walk it by hand.
- Under `--roam-fight` (or `--n40=on`) Rivet on foot is the gauntlet's player fighter: claw, guard, timed parry, roll, the stance book. The cast rigs draw him on the World's own city view, and live hands are wired.
- At wanted 1+, police on foot who see him within 14 m leave the city sim and join a fight pocket. Each becomes a squad member of his look (patrol cop, riot cop, SWAT). When the pocket ends, the ones still standing go back to the street.

**How it plays against main.** Getting out of a pinned car now leads to a fight. In `pin_before_after.mp4` (same pin, same seed):
- On main the four officers are knocked flat and nobody is hurt.
- Under the flag the officers shoot and swing back. Rivet claws them down one at a time and turns rounds on his guard. The hp he loses comes back only once he has won and is out of their sight.

A wanted-2 foot chase turns into a street fight. It grows to wanted 3, with cruisers pulling in carrying riot shields and SWAT. While he stands his ground it does not end: he wins wave after wave and has to run to get out. He can lose: he goes down, comes to at his start with the heat off, and a notice line says so.

Nobody has played this by hand. Every fight here is the gauntlet's test player on BotHand profiles.

## What landed

| commit | what the player gets |
|---|---|
| `d1643d80a` | Rivet on foot is the arena's player fighter. The pocket takes the police in and gives them back. Street rounds that reach him hurt and can be turned. Live input is wired. The flag rows and the dev probe. |
| `5584322f9` | A fight he can lose. No repair while a pocket is open. A pocket opens when a cop sees him within 14 m. The heat holds while he fights. The camera frames him on foot at quest 1's 32 px/m. |
| `95c55ffde` | Quest 1's HUD overlays (enemy bars, damage numbers, the hurt edge), view pitch ease and fight sound. |
| `1020803d3` | The probe names what hurts him (hp by weapon) and counts perfect turns and timed parries. Seed and bot-hand sweep. |
| `a338ab063` | The street's cars are solid on foot: a cruiser parked on him no longer hides him under it. |
| `2807810e7` | A lost fight is announced on the notice line (`ROAM__WOKE`). |
| `4be7f133b` | The police's hits stay until he breaks their sight: no repair while a street cop sees him either. |
| `21250f823` | Dead lying more than 90 m away leave the fight's list, so a long session does not keep growing it. |
| `100894c51` | Journal. |
| `b3ad35993` | The probe's scripted hand times the guard against the batons (`--roam-parry=on`, dev), so the take shows a timed parry. |
| `aaa9cc1a8` | The probe counts the pocket's route-map rebuilds (2 a minute in the chase). |

**Tried and changed.**
- The first pocket opened only when a cop walked within 8 m. Cops stood off at 15 to 25 m and shot him, 57 rounds in 30 s, without it opening. It now opens on sight within 14 m.
- Repair held only while a pocket was open. At wanted 3 he still healed in the gaps between waves, so nobody lost. It now also holds while a cop sees him.
- With every soul free, the bot's first press cleared the pocket in one tick (Dent's car bomb, then the Hauler stomp). Free roam now uses the story's ghost locks, as quest 1 does.

## Flags and how to see it

- `--roam-fight` (row `roam_fight`; default off; `sim: true`; lane `n40-roam`). It is on under `--n40=on`, and an explicit `--roam-fight=off` wins.
- Dev family `--roam-` (`roam_probe`): `--roam-take=pin|chase`, `--roam-seconds`, `--roam-bot=<bot profile>`, `--roam-souls=on`, `--roam-parry=on` (a scripted guard over the bot).

```
node tools/dev/run.mjs project/dev/n40_roam/roam_probe.tscn --windowed -- --n40=on --roam-take=pin
node tools/dev/run.mjs project/dev/n40_roam/roam_probe.tscn --windowed -- --n40=on --roam-take=chase
```

By hand: the game's free roam (`main.tscn`, or the test menu's City drive) with `--n40=on --drive-start=toner_room`.
- Move: WASD. Sprint: Space. Roll: Ctrl. Claw: F. Guard and parry: right mouse. Get in a car: 1.
- A cop has to see you at wanted 1+ (hit a pedestrian with the car, or let a chase pin you).

## Numbers (baseline -> final)

The pin (n39's `pin_probe --chase-pin=out`, i.e. main) against `roam_probe --roam-take=pin`, same reel, `--n40=on`:

| | main | roam fight |
|---|---|---|
| what happens when he gets out | 24 knockdowns in 12 s, officers get up | a fight: 4 officers taken in, each clawed down |
| hp Rivet loses | 0, ever | pin average seed 2: 100 -> 48.4 in 60 s |
| rounds that can hurt him on foot | 0 (they stop on his body) | the pocket's own, plus street rounds that reach him (5 to 39 a run) |

Sweep after the last change (60 s, `--n40=on`, no souls). "Rounds turned" is the guard's deflects; "perfect" is fresh-raise turns.

| take, hand, seed | kills | rounds turned | perfect | timed melee parries | hp at end (= lowest) |
|---|---|---|---|---|---|
| chase average 1 | 21 | 22 | 5 | 0 | 65.2 |
| chase novice 2 | 21 | 17 | 3 | 0 | 68.8 |
| pin average 2 | 23 | 17 | 2 | 0 | 48.4 |
| chase average 3 | 28 | 18 | 2 | 0 | 30.4 |
| chase average 1, scripted parry | 27 | 13 | 3 | 5 | 98.8 (lowest 91.9) |

- **What hurts him** (chase average 1): riot batons 21.6 hp, pistols 14.4.
- **A loss:** pin, novice hand, seed 2 goes down at 70 s (tick 4203): pocket lost, 5 officers back on the street, heat 0, he wakes at his start.
- **Route map cost:** the squad's route map round the pocket takes 4 to 6 ms to rebuild each time he moves 16 m from its centre (15.6 ms once, under load). The chase rebuilt it twice in 60 s.

## Shared edits

- `project/boot/world.gd` (+10 lines): `RoamWorld.mount` after the heat. The view is added through `RoamWorld.add_view`, which does the same as before when the flag is off. `RoamWorld.bind_characters`. `_input` forwards events to the live input. The heat system is now held in a local `heat` (same object).
- `project/boot/city_vehicle_world.gd` (+3): `rivet_on_stage`. When true, getting out of a car does not hand the focus back to the input axes or to the city's Rivet rig.
- `project/boot/roam_world.gd`: a new boot file, the composition glue. Features may not name boot classes (LAY-05).
- `project/data/tables/launch_flags.json`: rows `roam_fight` and `roam_probe` (family `--roam-`).
- `project/data/loc/en.po`: `ROAM__WOKE`.
- `docs/decisions.md`: 7 DECISION lines.
- `tools/debt/accepted.jsonl`: lines for the boot hooks (world.gd 201 -> 210, city_vehicle_world.gd 211 -> 214) and `dev/n40_roam`.

## Digests and checks

At `21250f823`. After it, only the dev probe, a flag note, docs, and in `aaa9cc1a8` two probe-only counters in `RoamPocket` (not hashed) changed. That commit passed lint and the roam tests (16/16):
- `node tools/lint/lint.mjs`: all 23 checks pass (also at `b3ad35993`, the pre-commit run).
- `node tools/tests/run_unit.mjs --changed=int-n40`: 1392 passed, 0 failed, 0 skipped (39 allowlisted leaking
  scripts). New: `test_roam_pocket` (11), `test_roam_rounds` (5).
- `node tools/tests/run_scenarios.mjs --changed=int-n40`: 57 passed (the diff reaches `boot/world.gd`, so all
  ran). No digest moved with the flags off.
- `main.tscn --n40=on` boots clean (no drive-start, 45 s, 0 script errors).
- Nothing of mine is left running.

## Takes (`C:\Users\kazda\kiro\gtai-masters\n40\roam\`, `frames.json` best first)

1. `pin_before_after.mp4` (16 s): getting out of a pinned car. Left is main's scrum, right is the fight.
2. `parry_the_batons.mp4` (8 s): riot cops close in by the cruisers, and timed parries land with the stance book's flare. The guard is scripted (the bot does not parry). Batons did 0 hp that run, against 21.6 without.
3. `chase_fight.mp4` (28 s): a wanted-2 foot chase turns into a wanted-3 street fight round the cruisers.
4. `goes_down.mp4` (14 s): the lost fight. Worn down by the cruisers, the death beat, then the notice line.
5. `cars_solid_before_after.mp4` (11 s): left, Rivet hidden under parked cruisers before the car fix; right, him in the open.
6. Stills and sheets: `parry_sheet.png`, `pin_before_sheet.png`, `pin_after_sheet.png`, `chase_sheet.png`, `goes_down_sheet.png`, `cars_solid_pair.png`.

## Calls for the owner

1. **Souls in free roam.** Free roam uses quest 1's ghost locks, so only the forms the story has given are available. With every form free, one Dent bomb or Hauler stomp clears a pocket.
   - Recommendation: keep the story's locks.
   - The souls lane can check theirs with `--roam-souls=on` on the probe.
2. **Should a wanted-3 street fight have an end?** Today the police keep coming (16 to 31 officers a minute) until he runs 40 m from all of them for 3 s, or the heat drains out of their sight.
   - Recommendation: keep it and play one. Fight-or-flee is the point of wanted 3.
3. **Repair while hunted.** He repairs only when no pocket is open and no street cop sees him.
   - Recommendation: keep it. It is the gauntlet's wave rule extended to the street, and no value changed.

## Still weak

- **The bot does not parry.** The gauntlet's test player never times a parry against a baton (0 in every run). The parry take uses the probe's scripted guard (`--roam-parry=on`): 5 timed parries a minute, batons 0 hp. A person reading the riot cop's raised arm would parry; nobody has yet.
- **Nobody has played it by hand.** Mouse aim, the pad, the "1" key shared with ghost deploy slot 1 (locked in free roam), and the Esc menu in City drive are untested by a person.
- **Route map hitch.** The rebuild costs 4 to 6 ms, sometimes 15, every 16 m he moves during a fight (twice a minute in the chase). Rare, but a frame on a busy machine.
- **The squad's tactics.** The police use the squad brain as the gauntlet configures it. The squad lane's cover, flank and fallback reach the pocket through `ArenaSquad`, but nothing here was tuned for the street.
- **Losses are rare** for an average hand in 60 s (lowest end hp 30.4). The novice can go down. Whether this is hard enough is a "play first" question.
- **Not a pop.** The hand-over from the sim cop to the fighter shows no visible jump in the frames I checked: same blue rig, same spot.

**Next:** play it by hand. Then:
- Teach the gauntlet's bot to read a wind-up and parry. That is its owner's code, so it is a hand-off.
- Make the route map recentre without a rebuild, or rebuild it less often.
- Hand the pocket to the squad lane for street tactics: cover behind the cruisers, a ring around Rivet.
