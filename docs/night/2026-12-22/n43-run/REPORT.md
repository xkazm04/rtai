# n43 run: a gauntlet run with a shape

## How it plays now against main

1. On main the next block is whatever comes. With `--run-n43` you choose it after every wave (except before a boss)
   from two or three cards on a map: who stands there, the goal, the pay, the risk, and where that way can lead.
2. A wave is no longer always "kill everyone". Five goals: clear the street, clear it in 22 s, drop the caller who
   keeps bringing groups, hold out 25 s, take the guns. When the goal is met, the rest run off the street unpaid.
3. Five waves are an act with its boss in sight at the end. Quiet roads pay less, loud roads pay more, and the
   run-end card names the road you took. Flag off: the gauntlet is as on main.

See it (PLAY by hand; opens on the second screen):
`node tools/dev/run.mjs gauntlet --windowed --run-n43=on --pick-view --seed=3`

## The prediction, and whether it held

| Predicted | Result |
|---|---|
| Safest and loudest road on one seed differ in at least 6 of 10 blocks | Held in an early batch: 56 of 58 blocks where there was a choice. Not repeated on the final table. |
| ... and in the hand they end with | Weak: about 5 of 10 upgrade cards were the same. |
| Waves with a goal end at least 20 % sooner than a clear of the same roster | **Not measured as worded.** I only have the time from goal met to street empty: median 3.2 to 4.2 s for caller, guns and hold. |
| The bot finishes every goal on 8 seeds | Every goal gets finished, but not every time: hold 100 %, caller and clear 97 %, guns 90 %, quick 81 % (batch b7). |

## What landed

| Commit | What the player gets |
|---|---|
| `6b10a6029` | the choice after a wave: map, two or three blocks, goals, pay |
| `53320841f` | a rout is over in seconds, quiet roads pay a re-roll, bots go for the caller |
| `d95f43ae2` | a caller brings group after group until he falls; the goal slip calls out, then keeps small |
| `7a2ae6a4a`, `ee9a7f8f6` | a broken wave runs one way, off the street, and does not turn back through the fight |
| `08232cd89` | the run's result records when each goal was met |
| `471c06ca8` | the caller is heard when he calls; the map shows where a way can lead next |
| `713fb089d` | bigger words on the cards; the run-end card names the road |
| `0be84fe1e` | a pointer over the caller; the risk on a card is measured (about 10 hp of a bot's health per point) |
| `abec35abc` | a caller with radio pack, antenna and pennant, nearer and calling less; plainer cards |
| `176b3e26b` | the caller stops 12 m off and calls, instead of walking through the fight to a spot |
| `f34fc16b8` | tooling: stills of the choice wait for the last card |
| `c9bf1a44e` | tooling: conductor's beat gauge loads again beside hunt's hook (see Shared edits) |

**The rival that lost:** walk through a sign to choose (throwaway commit `3d83fbb48`). No pause and no extra key, but
three signs pass in about a second, nothing shows what a way leads to, and dodging the last man already chooses.
**Taken back:** my first, guessed risk numbers (the caller was rated risky and is not); the caller's fixed spot
behind cover (it ended up behind Rivet).

## Measurements

Bots, headless, reach is capped at wave 10. **No depth batch exists on the final code.** The last caller change
(`176b3e26b`) came after all of them; only 5 caller waves were run on it.

| Batch | Road | Reached wave 10 | Mean wave | Scrap |
|---|---|---|---|---|
| all n43 flags, seeds 1 to 4, average and expert bot, old risk table | flag off | 3 of 8 | 7.4 | not compared |
| | safest | 7 of 8 | 9.5 | 75 |
| | loudest | 3 of 8 | 7.9 | 108 |
| b7, near-final table, seeds 1 to 8, stopped early | safest | 10 of 16 | 8.1 | 71 |
| | loudest | 6 of 13 | 8.4 | 60 |

The batches are small and use different tables, so do not read the two as a before and after.
In b7 the loud road no longer earned more scrap than the safe one.

| Caller waves | b6, n 79 | b7, first 38 | final code, n 5 |
|---|---|---|---|
| he falls after, median | 10.0 s | 10.9 s | 12.1 s |
| longest | 45.9 s | 26.8 s | 15.3 s |
| groups he brings | 1.9 | 1.2 | not taken |
| bodies in the wave | 16.7 | 13.2 | not taken |

- Health lost per block in b7, for risk 0 to 4: 13, 17, 24, 37, 49 hp. Risk 5 came up 3 times (13 hp): unknown.
- Long run, seeds 21 and 22, all n43 flags, random road, health held up: 4 of 4 runs reached wave 22, no script
  error, no freeze.
- Hunt's machine found nothing for this lane to fix; its runs with a road replay bit for bit.

## Shared edits

- With hunt: `project/core/replay/choice_tape.gd`, `project/features/gauntlet/gauntlet_offers.gd`.
- Gauntlet: `gauntlet_waves.gd`, `gauntlet_run.gd`, `gauntlet_composer.gd`, `gauntlet_draw.gd`, `gauntlet_street.gd`,
  `gauntlet_pilot.gd` and the bot's `bot_view.gd`, `bot_arena_foe.gd`, `bot_brain.gd`, all in
  `project/features/gauntlet/`.
- Dev scene: `project/dev/gauntlet/gauntlet.gd`, `project/dev/gauntlet/gauntlet_hud.gd` (scrap sits on the health row).
- Others: `project/features/combat/squad/squad_shout_cue.gd` (the caller's sound),
  `project/features/characters/riot_attack_card.gd` (a held pose), `project/features/progression/run_summary.gd`
  (road lines), `project/data/loc/en.po`, `project/data/schemas/gauntlet_run.schema.json`, `docs/data-contracts.md`,
  `docs/decisions.md`, `tools/debt/accepted.jsonl`.
- `project/features/combat/combat_arena.gd`: merge only, hunters' and hunt's hooks both kept.
- `project/dev/squad_beat/beat_gauge.gd` is conductor's. Hunt gave `gauntlet.gd` an `_arrange(args)`, the gauge had an
  `_arrange()` of its own, and the two together do not parse. I renamed the gauge's to `_set_crowd()`.
  **Any merge of hunt and conductor without this commit fails the unit gate.**

## Gates

On `c9bf1a44e`, or on `176b3e26b` where noted (the only code between them is the rename in the gauge).

- **Lint:** all 23 checks pass over 4532 GDScript files.
- **Unit (`--changed`, whole suite):** 8449 passed, 0 failed, 3 skipped, run on `176b3e26b`. The run itself ended
  **red**: its compile guard found the gauge that did not parse. After the rename I ran the guard again alone:
  277 dev scripts loaded, 0 failed. I did not repeat the 8449 tests.
- **Scenarios (`--changed=int-n43`):** 67 of 67 passed, in three runs. The first (`176b3e26b`) was cut off after 32
  while `prologue_pilot` had been going for over 4 minutes; alone it passed in 85 s, as before (89 s). The other 34 then passed.
  I put the stall down to the full machine; I did not prove it.
- **Digests moved:** none; no file under `project/tests/golden` changed.
- Merges without conflict with conductor, hunters and hunt as of 07:40.

## Calls for the owner

1. **Should the loud road pay clearly more?** In the last batch it did not. Recommendation: yes, raise the pay of
   risk 3 and up after one full batch on the final code; leave the fights alone.
2. **Two stops after a wave (upgrade card, then road) or one?** Recommendation: keep two; they are different
   questions, and the road is one key.
3. **Make the road the default gauntlet?** Recommendation: play one run by hand first, then yes. Bots cannot say
   whether the choice is interesting.

## Still weak

- **The caller without his pointer:** in a still I can find him by pennant, antenna and pale pack, and because he stands
  with no gun raised. The radio at his mouth does **not** read: in profile his own pack hides the fist. I knew where to
  look, so this is not a fresh pair of eyes.
- Safe against loud is not yet a real trade (see call 1).
- "Clear in 22 s" is the goal bots miss most; "take the guns" is the one that kills them most.
- On cards with a wide figure (the rocketeer at the bus stop) the whole crowd is drawn small.
- Not played by a human tonight; every number here is a bot's.
- About two hours were lost to two hung tool calls (05:15 and 07:21), which is why the final code has no batch.
