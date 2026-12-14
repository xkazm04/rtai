# n40 impact: REPORT

Lane: hits and deaths. Branch `n40-impact` (from `int-n40` `af74b436e`). Flag `--impact-n40` (also on under
`--n40=on`; `--impact-n40=off` wins). Journal: `docs/night/2026-12-14/n40-impact/JOURNAL.md`.

## Design note, in three lines

- On main under `--n40=on` the worst thing in my area was felt, not seen: the first kills of a fight dropped
  frames (35-71 ms), because the dropped gun's outline was read back from the GPU and the first kill's strips,
  sounds and shaders were loaded or built on the kill's frame; and the game's own fights (quest 1, the prologue)
  never had the n39 kill warm at all: only the dev entries mounted it.
- The boss perfect-parry beat was four concentric circles in five ticks (two white rings over the teal chain
  and the King's own tell ring), and on Kronk the answer stacked a second star and a third ring on top.
- Chosen: an offline-baked outline table, a worker-thread warm of the first kill's files mounted for every
  shipped fight, a one-time shader draw at the attach; on the boss perfect beat the white rings cut and the
  answer handed the one star.

**How it plays now against main:** the first kill of a fight lands without a hitch (gauntlet wave 1: 6 frames
over 25 ms in two runs -> 1; the prologue's fight, the game's first kills: 5 -> 0). The King's and Kronk's
perfect parry read as one flare at the blades, one small star, Rivet's deflect sweep and the teal chain, then
the answer's one star and spray on the boss. Nothing else about hits and deaths looks different: by design,
these are timing changes plus one decluttered beat.

## What landed

- `6e34bf83d` a dropped gun lands beside a fresh body without the kill-frame stutter: `KillOutlines` +
  `KillOutlineCensus` + the windowed bake `node tools/dev/run.mjs bake_kill_outlines --windowed` ->
  `data/generated/kill_outlines.json` (166 strips, 825 cells, 1.04 MB, md5 per strip; a stale md5 fails
  `test_kill_outlines`). Verified in a windowed game: baked == the live GPU trace for every lookup.
- `e37f768e0` the King's perfect parry reads as one picture: on a boss PERFECT parry the impact row's
  double ring and BossParryFlash's ring round its star are not drawn (plain parries and the street keep theirs).
- `65e8fd92b` the first kill no longer stutters: `FirstKillWarm` asks a worker, at the fight's attach, for the
  files the first kill still loaded on the main thread (pickup picture, quest dead strip and card, Rivet's
  guard strip, the rounds' hit cells, every sfx file).
- `44147de6c`, `547731c39`, `ef3891528` the game's own fights get the kill warm: FightWarm was mounted only
  by dev entries (FightFrames); now one hook in `CollectCallView._ready` mounts it for quest 1, the prologue
  (PrologueView) and the roam lane's free-roam fight (it binds a CollectCallView; checked with their branch
  applied for one run: "kill warm mounted").
- `e3f6a7011` the warm mounts once per fight (GauntletView is a CollectCallView too; the entry's own
  FightWarm is found and kept).
- `a66b82bf8` the game's first kill builds no GPU pipeline on its frame: `ShaderWarm` draws each hit / death
  shader once (4 px, 1 % alpha, top-left, 3 frames, layer -100) at the attach.
- `b81d068e0` the first kill's own handler drops from 5.1-5.3 ms to 0.65 ms: signature_kills' extra rows
  (`KillTrackRows`, a 4.7 ms parse on first use) are parsed at the attach.
- `c291c35e3` a boss answer is the one star on screen: when the answer lands after a boss perfect parry, the
  perfect flare still burning stops (it sat on Rivet's knees under the answer's flare on Kronk).
- `ff3df6b3c` a boss answer draws no ring: its cream ring at his feet with the soul's teal strike stroke
  through it read as a dial on Kronk's chest. A street answer keeps its ring.
- (director's item, 04:15) the robot waves' arrival hitch halves: the n39 street robots' card sheets
  (`NewFoeCard`, loaded on the main thread the frame a pouncer, winch or lobber first arrives, 37-51 ms) are
  asked of a worker at the attach. What is left of the arrival frame (32-51 ms) is the rig and card build,
  not a load; a one-time sheet draw to move an upload changed nothing and was reverted.
- Journal-only commits: `f25bbd091` (roam hits read), `01f2c4c73` (Kronk answer move tried), `58b521669`.

**Tried and reverted:** `AnswerClear`, walking the answer burst off Rivet's card along Rivet -> boss on Kronk
(n39's still-weak). Filmed off | on: nothing moved, because in that take the chest point is already just
outside his card; what sits on his knees at 459-462 is the perfect flare still burning. Reverted.
**Tested and dropped:** switching the ground drop off until frame 700 (the frame-480 hitch stayed: it was the
loads, not the drop's draw).

## Flag and one command

- `--impact-n40` (row `impact_n40`, kind experiment, default off, `sim: false`, lane `n40-impact`).
- See it: the frame times, `node tools/dev/run.mjs gauntlet --windowed --quit-after=900 -- --bot=average
  --seed=1 --n40=on --hitch-log=<abs path>` (add `--impact-n40=off` for the before); the beat,
  `node tools/bosses/take.mjs --boss=king --bot=duel --ppm=48 --stills=255-262 --out=<dir> -- --n40=on`.

## Numbers (baseline -> final)

- Outline lookup at a kill: 2.2-24.6 ms (GPU read + trace) -> 37-87 us (baked).
- Gauntlet wave 1 (seed 1, bot average, windowed, frames 300-900, two runs an arm), frames over 25 ms:
  3 / 3 (115 / 124 ms; frame 480 at 51-57 ms "pipeline", 586 at 39-42 ms) -> 0 / 1 (466, 29 ms).
- Gauntlet main-thread loads after wave 1 starts (`--verbose`): 21 -> 0.
- Prologue fight (`--bot --seed=1`), frames over 25 ms after the load: 5 (177 ms) -> 0 (one run showed a 29 ms
  frame at 1166, Rivet's first dust beat, not a kill).
- Quest 1 (Dock 9 clip, `--verbose`): main-thread loads after the start 45 -> 29 (the rest: HUD art, Rivet's
  gun strips, cast portraits). Quest 1 in real time at Dock 9 (`dev/bench/quest1_frames.gd --from=13000`,
  1200 frames): frames over 20 ms 6 -> 4, a small gain; the bench fast-forwards past the quest's first kills,
  so it cannot show them.
- Roam fight (their branch applied for one run): 0 -> 0 frames over 25 ms; no gain to claim, no harm.
- First kill's own handler (`KillView._on_killed`, probed): 5.1-5.3 ms -> 0.65 ms.
- Robot wave arrival frames (90 s gauntlet, seed 1, two runs an arm): pouncer 96 / 73 -> 51 / 50 ms, winch
  70 / 58 -> 32 / 35 ms, lobber 76 / 79 -> 38 / 41 ms. `NewFoeCard.show_rig` on arrival 37-51 ms -> 0.1 ms.
- Not claimed: the King duel take (frames hover at 25 ms there; counts 198 / 189 -> 53 / 21, no cause found).

## Shared edits

- `project/data/tables/launch_flags.json`: the `impact_n40` row.
- `project/features/combat/weapons/art/ground_drop_showcase.gd`: `_outline` asks `KillOutlines.baked` first;
  the trace moved to `KillOutlines.measure` (the file is 9 lines shorter; flag off = the same read and trace).
- `project/features/bosses/stance/boss_parry_flash.gd`: its ring is skipped on a perfect parry with the flag on
  (one condition line; duel / bossart lanes' file).
- `project/boot/collect_call/view/collect_call_view.gd`: one hook line, `FirstKillWarm.mount(self, _stage)`.
- `tools/debt/accepted.jsonl`: the dev bake scene (dev_loc, lane dir), and the view's hook line (past the soft
  cap); one stale line for `prologue_game.gd` (its hook moved to the view; the file is back to main).
- New generated data: `project/data/generated/kill_outlines.json` (DO NOT EDIT, source hash, re-bake command).
- Mine (named, not shared): `features/combat/kills/` (kill_outlines, kill_outline_census, first_kill_warm,
  shader_warm, fight_warm's hook line and optional arena), `features/fx/impact/` (impact_n40; one line each in
  clash_art, impact_fx; two fields in clash_burst), `project/dev/n40_impact/`.

## Digests and status at the end

- Digests: none moved. The flag is `sim: false`; everything is view or load timing. With the flag off the
  game is main: every new path asks `ImpactN40.on()` first (the outline lookup, the warm, the rows parse,
  the shader draw, the ring and flare cuts).
- At `e51c0066e` (04:20, after the director's robot-wave item): `node tools/lint/lint.mjs`: all 23 checks
  pass. `node tools/tests/run_unit.mjs --changed=int-n40`: 768 passed, 0 failed, 1 skipped. `node tools/tests/run_scenarios.mjs
  --changed=int-n40`: 41 passed. Earlier full-suite runs during the night (the flag table reaches the
  LaunchArgs autoload): 7456 / 7467 passed, 0 failed, 3 skipped.
- One red met and fixed on the way: the view's own tests (`test_story_forms`, `test_story_voice`) bind no
  stage; the hook now reads the stage's arena only when there is one.

Stopped building at 04:00 with every gate green rather than start a change I could not film and gate
twice before the close; the last hour went to measuring (quest 1 at Dock 9) and the report.

## Takes (`gtai-masters/n40/impact/`, best first)

1. `c4_first_kill_frame_times.png`: every frame over 25 ms around the first kills, gauntlet and prologue, off | on.
2. `c2_king_perfect_beat_before_after.png` and `c2_king_perfect_beat_before_after_halfspeed.mp4`: the King's
   perfect parry, before (top / left) and after.
3. `c8_kronk_perfect_and_answer_before_after.png`: Kronk's perfect parry and answer, before (top) | after.
4. `c2_king_perfect_and_answer_final.png`: the King, ticks 256-270, the final stack.
5. `c4_first_kill_stutter_table.txt`, `c3_roam_fight_claw_kill_tiles.png`.

## Calls for the owner

1. **Turn the kill warm on in the game's own fights by default?** Today `--warm-kills` (on since the n39
   verdict) only ever ran in dev entries; quest 1, the prologue and free roam never had it. Recommendation:
   yes, flip `--impact-n40`'s warm part to default with the rest of n40; it only moves when files load.
2. **The boss perfect beat without the white rings, and the answer as the one star.** Recommendation: keep
   it; play the King and Kronk once and say if the parry now feels too quiet (the flare, sparks, focus lines
   and every held frame are untouched).
3. Not mine, seen on film, for whoever owns it: on the robot-mob take a violet eight-point star outline sits
   round the shield robot (violet is outside the colour law), and a translucent vermilion lane is painted on
   the floor ahead of an attacker (the doctrine tells attacks by the body); and in the gauntlet the soul's
   stomp leaves a black crack web several metres wide on the street for seconds. Recommendation: the squad /
   foes / souls lanes check theirs.

## Still weak (what a player would still notice) and what I would do next

- The answer's spray is still dense on Kronk's chest when he stands right in front of Rivet (the sparks
  and plates reach Rivet's legs); a play-test call, not a picture I would cut without the owner's hand.
- Frame 466 in the gauntlet (the first kill's frame, 25-29 ms in some runs): its kill handler is now 0.65 ms;
  what is left of that frame is not mine to name yet (it did not show in the last runs).
- The blood blot beside each corpse sits a little apart from the body and reads as an object at a glance; I
  looked and left it (it is blood, and moving it is a look call).
- The robot waves still arrive on a 32-51 ms frame: the first rig and card of a new kind are built that
  frame (a build, not a load). The fix is in `features/arena` / the foes lane (build the card and rig a few
  frames before the robot shows, or pool them), not a warm-up.
- The roam lane's fight shows every mark small at the city zoom: the answer is the pocket's camera zoom, not
  bigger marks.
