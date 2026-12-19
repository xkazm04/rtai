# n41 Relay · Ohm leaves a conductor

## How it plays now

With both cards in the gauntlet, Ohm leaves a teal ring where he discharged. Its arrow points toward Rivet's position at that instant. Walk sideways and aim Kerf through the ring. A white arc and a bent line show the predicted file before pressing. Aim short and Kerf takes the straight file. A refused press leaves the contact intact.

The first legal Kerf press is 66 ticks after Ohm's press. The ring lasts 228 ticks after the discharge at tick 18. That gives three seconds of legal presses if Kerf is ready. Crossing the contact on the last legal tick reserves it through the 12-tick wind-up. The first accepted Kerf cast spends it. Normal cooldowns remain 480 and 600 ticks.

## What landed

- `project/features/souls/ohm_relay.gd` holds one contact. Its 0.9 m aiming radius comes from the existing circuit. A clipped cursor segment must cross it before any target snap can steer the chain. The first locked body must lead into it.
- `project/features/souls/kerf_route.gd` supplies the forecast, wind-up and live queue. Both legs share 5 m after the first cut and at most two further targets. The corner costs distance. It deals no damage. The chain checks walls, skips dead and unexposed bodies and excludes bosses from the turn.
- `project/features/souls/kerf_chain_view.gd` draws the shrinking contact, arrow, forecast and angled streak. The preview reads the existing cursor sample. The live contact, reservation, queue and pending turn enter the deterministic state. No campaign or boss rules changed.

## Run it

From this checkout, play with both cards using the following command. The experiment is off by default and requires the n39 soul rules included by n40. In the integration build use --n41=on.

```sh
node tools/dev/run.mjs gauntlet --windowed --seed=3 --n40=on --relay-n41=on --start-loadout=ghost_ohm,ghost_kerf
```

On default bindings deploy Ohm with 4. Move sideways, aim through a foe toward the ring, then deploy Kerf with 3. For the controlled run use these commands.

```sh
node tools/dev/run.mjs project/dev/soul_relay/relay_take.tscn --n40=on --relay-n41=on --case=sweep
node tools/film/take.mjs project/dev/soul_relay/relay_take.tscn --out=build/turn.mp4 --unit=tick --from=2 --frames=265 -- --n40=on --relay-n41=on --seed=3 --case=aim
```

Use --case=short for the deliberate miss or --relay-n41=off for the matched control. The film fixture in `project/dev/soul_relay/relay_take.gd` also drives an integration test. Its 157 lines are temporary dev debt through the owner review.

## Evidence

I inspected the 1280 × 720, 60 fps captures. Seed 3 stages four stationary sentries and Rivet's starting position. Real commands deploy Ohm at tick 30, walk to a flank and deploy Kerf at 187. The first cut at 199 turns to two more at 206 and 213. The short cursor and the flag-off control both cut straight.

Seeds 1–10 use the same positions and movement on different street layouts. The random comparison rotates the second aim by a seeded angle within ±30°. These are controlled input trials. No human played.

| Inputs | Turns | Total cuts | Mean enemy HP left |
| --- | ---: | ---: | ---: |
| Aim through, on | 9/10 | 26 | 19.9 |
| Random angle, on | 3/10 | 22 | 19.7 |
| Aim through, off | 0/10 | 19 | 17.9 |
| Random angle, off | 0/10 | 19 | 19.1 |

All twenty enabled cases repeated with identical world hashes at tick 217. No case exceeded three cuts. More targets did not yield more total damage against these directional plates. Seed 5 produced one cut in all four cases.

The focused GUT run passed 59 tests across eleven scripts, including `project/tests/unit/test_ohm_relay.gd` and `project/tests/integration/test_soul_relay.gd`. The latter compares five hashes, tests the idle preview for side effects and checks short and disabled controls.

```sh
node tools/tests/run_unit.mjs --select=test_ohm_relay,test_soul_relay,test_kerf_chain,test_kerf_chain_plan,test_souls_n39_replay,test_kerf_drop*,test_ohm_drop,test_souls_round2,test_souls_n39
```

A normal seed 3 average bot run with both cards completed one wave at tick 1397, exit 0 with no script errors. It logged shutdown resource warnings. That run does not establish an unstaged turn.

## Still weak

Ohm can wipe out the very file you want to cut. A turn is easiest to stage against surviving machines. The pre-cast preview can change if bodies move during the wind-up. The tactical value still needs a hand trial against moving foes. The random comparison varies aim only.

## Calls for the owner

- Keep the bend available for hand play? I recommend keeping it experimental. The turn reads on film and does not guarantee extra damage. Check whether there is time to sidestep in a moving pack before considering a default change.
