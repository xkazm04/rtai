# n39 impact: report

**Flag:** `--impact=on` (experiment, default off, sim false), also on under `--n39=on`; `--impact=off` wins over
the umbrella. Everything is view only: the sim is the same tick for tick with the flag off and on.

**See it in one command** (the duel, with the perfect answers in play):
`node tools/dev/run.mjs arena --windowed --rigs --boss=torque --boss-brain=on --duel-kit=on --stance=on --defence-pays=on --impact=on`
(`run.mjs --windowed` does not place the window: move it to the second screen by hand). The street: add
`--impact=on` to the gauntlet. The films: `C:\Users\kazda\kiro\gtai-masters\n39\impact\`.

## Design note, in three lines

1. Filmed on the base: a perfect parry gives the player a 10 px spark at the blades and an icon above the boss's
   head; the counter-strike it opens looks like any claw hit and its hit-stop is refused outright (it lands inside
   the camera's stop cooldown); a hit on a robot that does not kill is one small cream X and a body that does not
   move. Kills and explosions were already strong.
2. Chosen: answer every such contact where it happens, from one data table (`fx_impact.json`) and one layer
   (`features/fx/impact`) fed by signals the fight already sends: a held frame on a clash flare, a directional
   spark spray, a ground ring, focus lines outside the bodies, plating that lands and stays, a camera kick,
   existing cues layered. No boss code, no poses, no new art, no new audio.
3. Rejected: a bigger icon (still an icon); a boss recoil pose (the bossart lane's); turning `--robot-jolt` on
   (area 05's frozen weights); tuning any hp / damage figure.

**How it plays now against the base** (from film at speed and frame by frame; no human hand on a pad tonight):
the duel has two beats it did not have. The perfect parry stops the frame on a flare between the two bodies and
the eye stays on the blades; the opened boss then visibly shorts out until you hit him or he gets up; the counter
is a second, heavier stop with sparks out the far side and plating on the ground. In the street every claw hit on
a robot now throws a flare and a fan off its chest and the body bends away; the killing hit is the biggest one.
What is still mediocre is said at the end.

## The ranked contact list: the first six frames, before -> after

Ranked weakest first on the base. "Stop" is the hit-stop in ticks, "kick" the camera kick in screen px.

| # | contact | base, frames 0-6 | with `--impact=on` |
|---|---|---|---|
| 1 | **Perfect parry** (boss duel, `--defence-pays`) | stop 4 (the same as any heavy hit); a 10 px spark at the guard and a small star at Rivet's feet; no debris; the boss folds next tick, thin lines round him, a split-shield icon above his head; kick 4, hit shake; the parry ring; no mark | stop 9, held on a 1.7 m clash flare between the bodies; 30 sparks sprayed toward the attacker; a 3 m ring off the feet; 12 focus lines outside the bodies for 5 ticks; 5 plates that land and stay 15 s; kick 7 along the repel; two cues layered on the ring; then the boss drips sparks every 7 ticks while his opening lasts |
| 2 | **The counter-strike it opens** | stop 0 (asked for, refused by the 16-tick stop cooldown: it lands 15 ticks after the parry); a cream flash on the body and the same thin lines; no debris; kick 4; the finisher crash; no mark | stop 10, held on a 1.5 m flare on the struck body; 26 sparks out the far side, amber heads; a ring; 10 focus lines; 11 plates that stay 25 s; kick 8 and the crash shake; two cues layered |
| 3 | **A hit on a robot that does not kill** (claw / pistol / katana) | the weapon's own stop (claw 4, pistol 0, katana 4); one small cream X on the plate; 3-4 chips at the feet by frame 6; the plate warps 0.13 of its cell (reads as no move); the weapon's own kick; the metal knock | the same stop and kick, plus: a flare on the plate at frame 0 (0.85 / 0.5 / 1.15 m), a fan of 10 / 6 / 15 sparks (a blade's follow the cut, a round's glance back toward the muzzle), the katana sheds 3 plates that are in the air at frame 6 and on the ground by 12; the plate snaps 1.7x further off the blow; a blocked hit on a shield only glances, an effective one bites a tier harder |
| 4 | **The hit that kills a robot** (not fire, not a blast) | kill stop 6; a bullet hole or the blade's streak; the death's own pieces | the same stop, plus on the kill frame the biggest flare of the exchange for a round (1.25 m) and a small one for a blade (0.75 m, so its own slash streak stays whole), 20 sparks, a ring off the feet, 4 plates by the wreck |
| 5 | **A boss's stance break** (plain `--stance`, no `--defence-pays`: there this is what defence earns) | no stop; the bar empties and he sags; the break cue | stop 7-8, held on a flare on his chest; 26 sparks all round; ring, 12 focus lines, 7 plates; then the drip while he is down |
| 6 | **Rivet takes a hard hit** (15 % of his hp or more) | nothing on his body; the hud's hurt kick 2.5-7 and shake | a 1.2 m flare on his chest, 18 sparks along the blow, a ring off his feet, 4 of his own plates on the ground |
| 7 | **A timed parry that is not perfect** | from frame 1 a 1.9 m star and ring at the guard (it covers the boss for 16 ticks); no stop, no kick | plus stop 3, kick 3.5, the hit shake, 12 sparks (mostly lost under the base's own star) |
| 8 | Rivet takes a light hit | nothing on his body | a small flare and 8 sparks along the blow |
| 9 | A round on a human | flinch pose and a blood spurt from frame 0 | unchanged (good as it is; humans never spark) |
| 10 | Melee kill on a human, an explosion, a robot's death by type | splits, gibs, blood trails, the rocket's ink burst, six death routes | unchanged |
| - | A stance finisher or a stance break on a street enemy | not filmed | built and unit-tested only: sparks and plating off a robot, a flare and a ring off a human, no topped-up hold (finishers chain) |

## What landed

| commit | what the player gets |
|---|---|
| `ac53cf270` | the layer: a perfect parry, a perfect roll, the counter-strike and a hit on a robot are answered at the contact; the flag, the table, the layered cues |
| `162be73a3` | the hit that kills a robot is the biggest of the exchange; a timed parry kicks the camera; the layer's draw cut to 0.34 ms |
| `11323885d` | the opened boss shorts out until the counter lands; hits scale by what they did; rows grown to read at 32 px/m; the crowded street take (dev) |
| `3b18ef05c` | a tap made inside a held frame still reaches the sim |
| `69fcca409` | a hard hit on Rivet shows on his body; street finishers get their own, shorter answers |
| `ed90f46b0` | a boss's stance break holds the frame and he sparks until he is up |
| `ea14aa48c` | the struck robot's body bends away from the blow |
| `dceca2afe` | a blade kill keeps its own slash streak under a smaller flare |
| `1accb97c7` | the plating cap trims only bursts that hold plating (found in the closing review) |
| `018f83cfa` | a boss's rows lift with his size: Krump's counter-strike flare sat at his shins, now on his body |

## Tried and reverted (each is a result)

- Focus lines that faded out and a ring that faded: on the asphalt a faded cream over ink is a grey smear. Both
  now stay opaque and retract / thin.
- `LiveInput` on `SceneTree.process_frame`: a LiveInput is never freed (its own lambdas hold it), so every one a
  test made kept polling for the rest of the run (13 flaky tests). The layer now calls it through a weak ref.
- `Input.is_action_just_pressed` for the latch: missed a press on a first run; own edge detection instead.
- A real wave-6 gauntlet take for the crowded fight: 18 minutes of Movie Maker a side; stopped, replaced by a
  staged take (`dev/n39_impact/street_take`).
- `FeelCam.earned_stop` and a hook in `collect_call_view.gd`: both files are past the soft cap (debt ratchet);
  the hold lives in the layer and the hooks moved to lane-owned files.

## Numbers

| what | base -> final |
|---|---|
| perfect parry held frame | 4 -> 9 ticks |
| counter-strike held frame | 0 (refused) -> 10 ticks |
| sim with the flag off vs on | Torque duel 471 ticks and Krump duel 380 ticks compared row by row (positions, hp, state, attack, facing): 0 differing ticks |
| layer draw cost, CPU side (`tools/dev/run.mjs impact_cost`, headless, machine at 86-93 % load) | 0 -> 0.34 ms mean a frame with 12 bursts live at once (a gatling on a robot crowd); the first version was 4.9 ms in the 28-slot worst case |
| crowded street take, 1500 frames, 11 robots, Movie Maker's counters | CPU render 0.57 ms a frame off; 0.57 / 0.57 / 0.56 on. GPU 2.28 ms off; 2.27 / 3.65 / 2.70 on over three runs: the GPU figure moves more between two identical runs than between the arms (nine other lanes film on the same card), so it resolves nothing |
| `tools/perf/fight_gate.mjs` | not run: it needs an export and a quiet machine (it voids itself above 2 busy cores; the machine sat at 86-99 %) |

## Shared edits

| file | lines | why |
|---|---|---|
| `project/features/audio/stage_audio.gd` | 1 | `ImpactSound.offer(...)`: the stage's cue player is offered to the layer (does nothing with the flag off) |
| `project/features/player/live_input.gd` (the rivet lane's) | about 35 | `latch_presses` / `latch_latest`: a button that went down during a held frame rides the next sampled tick once. Without it my 9- and 10-tick holds would swallow the tap that asks for the counter-strike. Registered only with the flag on |
| `tools/debt/accepted.jsonl` | 3 ledger lines | `project/dev/n39_impact` (133 lines: the cost probe and the street take), through `debt.mjs --accept-regression` |
| `project/data/tables/launch_flags.json`, `docs/decisions.md` | 1 row, 5 lines | the flag and its decisions |

Lane-owned files that carry a hook: `project/features/combat/hit_feel/type_sparks.gd` (mounts the layer from the
fx view's own draw), `project/features/combat/react/melee_feel.gd` (offers the view's FeelCam),
`project/features/combat/react/robot_hit_answer.gd` (the plate snap), `project/data/tables/hit_feel.json`
(3 classes), `project/data/tables/audio_cues.json` (4 cues).

## Status at the end, stated exactly

- `node tools/lint/lint.mjs` (full, 00:56, at `1accb97c7`): all 22 checks pass over 3346 GDScript files.
- `node tools/tests/run_unit.mjs --changed=main` (00:38, at `dceca2afe`): 1222 passed, 0 failed, 0 skipped (62
  leak-allowlisted scripts, none mine). After the one later code change (the plating cap) the six impact test
  files: 36 passed, 0 failed; after the last one (a boss's rows lift with his size, 01:08): 37 passed, 0
  failed, and the Torque and Krump duels refilmed with 0 script errors. Lint's hook passed on that commit; the
  full lint and the scenario run were not repeated for it (view-only, flag-gated lines). The full unit suite was not run (no 20 quiet minutes: the governor queued every
  launch behind a machine at 86-99 % CPU).
- `node tools/tests/run_scenarios.mjs --changed=main` (00:50, at `1accb97c7`): 49 passed (headless). Digests moved: none.
- Final tree under `--n39=on` alone, windowed, stage audio attached: Torque duel (4 perfect answers), Krump duel
  (4), the gauntlet's plain play path and the crowded street take: 0 script errors each.
- Known-not-mine failures named in the common brief (`test_city_cop_fire`, two `test_city_police_run`) were not
  reached by `--changed`.

## Takes worth two minutes, best first (`gtai-masters/n39/impact/`, listed in `frames.json`)

1. `parry_counter_before_after.mp4`: the perfect parry and the counter, at speed and then at quarter speed.
2. `roll_counter_before_after.mp4`: the perfect roll, the opened boss shorting out, the counter.
3. `street_crowd_before_after.mp4`: 20 s, 11 robots on Rivet, the same fight frame for frame, 32 px/m.
4. `robot_hits_before_after.png`, `robot_kills_before_after.png`: claw / pistol / katana on a robot, frames 0-24.
5. `parry_counter_stills.png`, `stance_break_before_after.png`, `rivet_hard_hit_before_after.png`,
   `krump_parry_counter_after.png` (the same two beats on a much bigger boss).

## Calls for the owner

1. **Is the held frame on a perfect parry the right length?** 9 ticks (150 ms), and 10 on the counter. On film it
   reads as a clear beat; in the hand it may feel sticky when you chain three parries. Recommendation: keep 9 / 10
   for the first play; if it drags, drop both by 3 in `fx_impact.json` (`stop_ticks`), one number each.
2. **Focus lines: keep or cut?** They are the most "manga" thing in the layer and the least Inked Grime. They sit
   outside the bodies for 5 ticks only. Recommendation: keep on the perfect parry and the counter (they are what
   makes the frame read as held), cut on the roll if it feels busy (`slip.lines` 0).
3. **Should a perfect parry on a street enemy exist at all?** Today only bosses have `BossDefence`; on the street
   every timed parry is "plain" and gets the small answer. Recommendation: yes, the same four-tick window on squad
   enemies, with this answer: it is the cheapest way to make defence pay outside duels. That is a mechanics call
   (squad / rivet lanes), not mine.
4. **The base's own parry star** (1.9 m, 16 ticks, in plain `--stance`) covers the boss's body right after the
   parry and buries my sparks. Recommendation: shrink it to the 0.45 it already uses under `--defence-pays`, in
   every mode. It is `project/features/bosses/stance/boss_parry_flash.gd` (the unify lane's), so I left it.

## Where it is still mediocre, and why

- **Nobody pressed a button.** Every judgement here is from film. Hold lengths, the input latch and the feel of
  the counter are untested in the hand.
- **The sound is unjudged.** Four cues layer existing sounds on the two big beats; they are asked for without
  error, I could not listen to the mix.
- **At 32 px/m the plain robot spray is still small** (a 27 px flare, 75 px of sparks) and in the tilted view it
  often sits on top of Rivet, because the struck robot's chest overlaps him on screen. It reads at speed; it is
  not a statement.
- **The boss does not recoil.** The answer is around him, not in him: a body that snaps back from a perfect parry
  needs poses (bossart) and would beat anything I drew.
- **Street finishers and street stance breaks are unfilmed** (no bot of mine lands them).
- **The crowded take is staged** (robots dropped on wave 1), not a real wave 6.
- Found on the way, not mine: `node tools/film/film.mjs quest1` fails on the base (`project/dev/frames/
  quest1_clip.gd` line 47 names the LaunchArgs autoload in a `-s` script). For the tooling lane.

## What I would do next

1. Play it, then retune `stop_ticks` and the row sizes by hand feel (an hour with a pad beats another night of film).
2. A recoil pose per boss for the perfect parry and the counter, with the bossart lane.
3. A perfect window on street parries (call 3), so the big answer exists outside boss duels.
4. A film bot that parries and finishes street enemies, to put rows `finisher_*` and `break_*` on film.
5. Rivet's own guard: a glint on his blade on the frame the perfect window opens, so the timing is taught by the
   body (with the rivet lane).
