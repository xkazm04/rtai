# n37 KRUMP report (General Krump, branch `n37-krump`, both sessions, 22:00 to 08:21)

Saved by the director from the builder's final message (the harness blocks sub-agent report writes).

## How the fight plays now, compared with 22:00

1. **Grounding.** At 22:00 the suit had no shadow, its legs cycled 2.4x too fast for the ground it covered, and
   the jet dash slid the walk pose. The general also stood 0.4 m below his own position. Now both bodies step
   through `KrumpGait`, so the stride matches the travel. A dash is a jet lift with amber flame, a skid and a dust
   ring, and the shadow sits under the feet. The general's new walk sheet measures the same drawn step as the old
   one (1.25 vs 1.24 m), so his gait still fits.
2. **Agility.** The suit jets in and stops with a plant. The general fences in single steps with a plant between
   them, hops out of Rivet's first swing and lunges at the whiff. He walks round cover and no longer fights from
   corners or against his own wreck. **Still weak:** the suit's own walk is a straight line at one speed.
3. **Intelligence.** He fights in bursts and breaths, with a different rhythm in each phase. New this session is
   the held beat: in the last stand he sometimes holds a sabre cut at the top of its tell while the blade tip
   glints, then throws it at the spot it locked. He learns which held cuts worked. It is the first change that
   costs the perfect bot anything (11 -> 18 hp a fight). **Still missing:** any answer to the point-blank hugger.
4. **Interactivity.**
   - His blade parries Rivet's swings, with sparks.
   - Parrying his lunge breaks his stance.
   - The medal shield sends one round a beat back at Rivet; the rest ring off.
   - The eject is a moment: shudder, sparks, the dome bursts, and the smoking wreck stays as cover.
   - Rivet's hits flash him and knock him back.
5. **Visual design.** The general is now the general: his own generated sheets (peaked cap, walrus moustache,
   epaulettes, medals, sabre in hand), drawn en garde, in the cut, in the lunge and in the parry. Before, he was a
   green riot cop with a shotgun and a drawn line for a sabre. **The suit is still a placeholder:** the war
   machine's sheet tinted olive.

**Is it still mediocre?** The last stand now reads as a duel and the general reads as a character. The suit, which
is about two thirds of the fight, is still mediocre:
- a large placeholder body throwing jab, backhand, stomp and megaphone;
- its stomp is still the human bot's top killer;
- a hugging shooter beats Krump.

## Numbers: baseline -> final

Files: `evidence/bosses/n37-base-krump.json` -> `n37-final-krump.json`. humanduel and duel ran seeds 1-3, the others
seeds 1-2. "Taken" is Rivet's hp lost per fight. Dead time counts the gaps between his attack picks in buckets of
<0.5 / 0.5-1 / 1-2 / >=2 s.

| bot | downed | ttk s | taken | deaths | picks/min | entropy | dead time |
|---|---|---|---|---|---|---|---|
| humanduel | 3/3 -> 3/3 | 90.8 -> 54.2 | 321.9 -> 168.3 | 9 -> 3 | 36 -> 32.7 | 2.965 -> 2.813 | 90/44/38/0 -> 36/27/30/1 |
| duel | 3/3 -> 3/3 | 54.2 -> 65.3 | 10.9 -> 18.3 | 0 -> 0 | 37.7 -> 30 | 2.677 -> 2.891 | 56/32/20/0 -> 34/39/29/9 |
| orbit | 0/2 -> 0/2 | - | 220 -> 213.5 | 9 -> 7 | 24.4 -> 18.7 | 2.48 -> 2.081 | 62/29/85/1 -> 34/29/61/24 |
| hug | 0/2 -> **2/2** | - -> 156 | 294 -> 238.5 | 10 -> 5 | 28.6 -> 28.3 | 2.445 -> 2.824 | 100/46/68/1 -> 62/44/56/15 |
| kite | 0/2 -> 0/2 | - | 249 -> 210 | 11 -> 8 | 24.9 -> 18.7 | 2.476 -> 2.232 | 63/38/78/0 -> 45/28/64/11 |

- **Ten seeds of the human bot:** about 306 hp a fight and 11 deaths in 5 fights at the start of the night (a
  5-seed check run in cycle 2, before any fix landed), now 10/10 downed in 55.3 s, 133 hp a fight, 8 deaths in 10.
- **Grounding number (share of moving ticks whose pose explains the travel):**
  - The suit went from 0 % to 100 %. In the final kite and orbit fights the slide share is 0.0, where the old
    drawing method would score 1.0. It covers 3.4-3.9 m of ground per leg cycle against 5.2 m drawn; sideways steps
    are shorter by design.
  - The general's slide share is 0.00-0.09, against 0.11-0.26 for the old drawing method.

## What landed per cycle

- `7a8c6965f` c1: he stands on the floor (stride-matched gait, jet dash, shadow, dust).
- `f29eec9ee` c2: a person can read him (bursts and breaths, a fencer's lunge, the general's own reactions, no
  landing inside a wall, the stomp can be rolled on the slam).
- `a42222de5` c3: the last stand is a fencing bout, no blow comes through a wall, no respawn spiral at the hub, the
  eject as a moment.
- `ea8113987` c4: he fights on the open floor, routes round cover, one returned round a beat.
- `24504c2bc` c5: the general's own body (generated sheets; 5 of the 12-image cap used, 5 provenance lines added).
- `c1b1ac345` c6: the held beat. Perfect bot 11 -> 18 hp a fight; human bot 131 -> 133 hp, deaths 9 -> 8.
- `65127ca79` c7: the held beat is now one data row per phase; only the last stand ships one.
- `3a4a9e12f` c8: with `--boss-brain` off he is the base fight again.
  - Problem found: earlier edits to Krump's row in `bosses.json`, plus four code changes, also acted with the brain
    off. A brain-off fight left the base's path at tick 418. No scenario fights Krump, so the digests never showed it.
  - Fix: the row values now live in `krump.json` `duel_rows` and are applied only under the brain
    (`KrumpDuelRows`), and the four behaviours are gated on the brain.
  - Checks: a brain-off fight is now identical to the base for 4671 ticks; brain-on numbers are unchanged to the
    decimal.
- `1219b153c`: close-out journal.

**Tried and dropped:**
- The first tuning of the fencing bout: it cost the human bot more, so it was retuned.
- A sidestep-and-turn ("volte") against a Rivet at his back: the hug bot actually stands in front of him, so it
  never fired. Reverted.
- Holding the suit's jab and cross: it cost the human bot +10 hp a fight against +4 for the perfect bot. Dropped.
- A second stomp quake after the slam: it landed twice in a whole hug fight, and the stomp is already the human
  bot's top killer. Reverted.

## Shared edits, flags, digests

- **`project/data/tables/bosses.json`, Krump's row only:** `stance.most` 40 -> 50. The stance is set up before the
  brain exists, so a brain-off fight with `--stance` on still differs from the base by this one value. Open.
- **`steam/ai-provenance/2026-12.jsonl`:** 5 lines.
- **`docs/decisions.md`:** dated decision lines.
- No edits to the boss engine, `brain/`, `boss_brain.json`, characters, Rivet's kit or `tools/`.
- No flags added. No scenario digests moved. The layout of Krump's state hash changed in c3; no digest includes it.

## Status at the end

- **Full unit suite:** 6286 passed, 3 failed, 2 skipped. All three failures are `test_city_cop_fire` and
  `test_city_police_run` ("Out of bounds get index 6" in the native path); the slot's DLLs are older than the last
  `native/` commit.
- **Scenarios:** 71/71 passed.
- **Lint:** 22/22.

## Takes in `C:\Users\kazda\kiro\gtai-masters\n37\krump\`, best first (see `frames.json` there)

1. `final_full_fight_humanbot_32ppm.mp4`: one whole human-bot fight of the final build, 55 s.
2. `c5_general_before_after.mp4`: the general before and after.
3. `final_last_stand_humanbot_64ppm.mp4`: the last stand close up, with held beats.
4. `c6_held_beat_64.png`: the held beat frame by frame.
5. `c1_grounding_suit_before_after.mp4`: the suit's grounding before and after.

## Calls for the owner

1. **The hugging shooter beats him** (2/2 downed in 156 s, 2.5 deaths a fight). In the last stand the bot stands
   1.6 m in front of him, shoots point blank and rolls his cuts.
   - Recommendation: let the general knock a point-blank gun aside with a blade parry.
   - That needs the brain to see the bots' shots. Today `seen.shooting` never fires for bot shots, which is a
     shared fix.
   - Until then, accept it: a person who hugs pays 2-3 deaths over a 2.5-minute fight.
2. **Fight length.** The brief's 70-110 s target was written when fights still had walks back from the hub and
   stalls behind walls. Without those, a human-bot fight runs 50-65 s with about one death. Recommendation: keep
   that rather than adding health.
3. **The suit's body.** Recommendation: a generated command-suit sheet as the next art round. The general's round
   took 5 images.

## What I would do next

- The suit's own sheet.
- An answer to the point-blank hugger.
- A fair mix-up for the suit, where a person can see the tell change, not only a longer clock.
- Move `stance.most` into the duel rows as well.
