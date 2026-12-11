# n37 TORQUE journal (branch n37-torque, base df26dcc87)

Resume notes: briefs are `C:\Users\kazda\kiro\gtai-n37\briefs\{common,torque}.md`. Run until 09:15 (2026-12-11),
close by 10:00. Env for every run: `export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`
and `source C:/Users/kazda/kiro/gtai-cap/gov/env.sh &&`. One heavy job at a time, foreground, with a timeout.

Tools I built (use them):
- `node tools/bosses/take.mjs --boss=torque --out=build/take/<name> --bot=humanduel|duel|orbit|hug|kite --seed=1 --ticks=1500 [--ppm=64 --follow=boss] [--movie] [--stills=a,b-c]`
  films the arena (windowed on the second screen), writes probe.json (a row per tick), stills, take.mp4, ground.json. ~30 s per 1500 ticks.
- `node tools/bosses/ground.mjs <take dir>`: grounding numbers. `node build/sum.mjs <label> <bots...>` (scratch) prints per-run rows.
- Numbers: `node tools/bosses/numbers.mjs --boss=torque --bots=<one> --seeds=1-3 --quit=9600 --game-flag=--boss-brain=on --game-flag=--duel-kit=on --game-flag=--stance=on --feel-out=evidence/bosses/n37-<label>-torque.json --label=n37-<label> --out=build/bosses/n37-<label>-<bot>` (~35 s a run; 160 s cap as the older tables).
- Strips from a movie: `ffmpeg -i take.mp4 -vf "select='between(n,A,B)',crop=280:280:500:260,tile=12x2" -frames:v 1 strip.png`.
- `tools/godot/check.mjs` reports cyclic compile errors that are not mine; trust `run_unit --select=` instead.

## Baseline (22:00-22:10), label n37-base, seeds 1-3, cap 160 s

| bot | downed | ttk s | taken | deaths | picks/min | entropy | dead <0.5/0.5-1/1-2/>=2 |
|---|---|---|---|---|---|---|---|
| humanduel | 3/3 | 104.5 | 288 | 8 | 47.1 | 2.08 | 193/19/33/1 |
| duel | 3/3 | 77.2 | 56.5 | 0 | 48.5 | 2.02 | 163/19/16/1 |
| orbit | 0/3 (82 % dealt) | - | 105 | 2 | 36.9 | 2.30 | 224/72/22/16 |
| hug | 3/3 | 154.8 | 50 | 0 | 38.0 | 1.98 | 247/28/31/2 |
| kite | 0/3 | - | 121 | 1 | - | - | see evidence/bosses/n37-base-torque.json |

What the first filmed take showed (humanduel seed 1, `build/take/base-h1`):
- He almost never walks: of 1353 ticks 51 are IDLE walking. The fight is jab -> spin -> jab -> punch -> jab -> cross ...
  with 1-tick gaps (a machine; that is the mediocre feel). Most of his travel happens INSIDE attacks: the spin's dart
  (windup), the lunge (active), the dash, and the shove of Rivet's hits.
- Grounding, baseline: 89-90 % of his moving ticks drew no stepping pose (a frozen attack or hit cell sliding);
  the dash drew the walk cycle at 20 m/s (2.8-2.95 m per 8-drawing cycle against a drawn stride of ~1.1 m).
- The hit sheet (0.2 s) replaced the tell's pose whenever Rivet hit him mid-tell: the tell on his body vanished.
- The brief's claim "no close row reaches a Rivet at his skin" is wrong: BossZone measures from his centre, a hugger
  IS inside the jab's cone and the spin's ring. The hug bot wins because it reads every tell perfectly at 18 ticks and
  rolls (3.2 m, i-frames 2-14) out of every quick blow while shooting; it is a perfect dodger at point-blank range.
  spin_kick "landed" 61/62 on the human bot (it blocks it: chip + 36 guard drain; 20 spins a fight).

## Cycle 1 (22:10-22:35) grounding: he bounds instead of sliding  [render only, no sim change]
- `TorqueGait` (new): beyond a prowl he BOUNDS (dash = low bounds of 2.4 m, hop = one arc, spin dart = skips,
  wall-kick = one high leap, lunge = low charge, a blow = SHOVE with skid scuffs). Lift, lean into travel,
  landing squash, contact shadow shrinks in the air. `TorqueDust` (new): push-off kick, footfall puff, landing ring, scuffs.
- `TorqueCard`: the sheet now walks in its own full-size space and is scaled about the world origin (stride and
  planted sole fit card_k 0.8); a tell or live blow keeps its pose through a hit; the spin whirls 1.5 turns over
  its live window; held stride pose in a bound, tuck in a hop.
- Numbers (humanduel s1, 64 px/m, 700 ticks): moving ticks with no pose of their own 90.2 % -> 0.4 %.
  HONEST: that number counts "a pose of his own" by the gait's kind, so it is close to a tautology; the eye test is the
  strip `gtai-masters/n37/torque/c1_dash_{before,after}.png` and the side-by-side mp4. The lift is small at 32 px/m.
- NOT yet proven: the walk's sole slide. He walks so little (and at 7.5 m/s, 2 ticks per drawing) that the number
  (0.89 of the ground covered in the orbit take) is not readable. Re-measure when he prowls (cycle 2).
- Tests: test_torque_gait (8). Lint: gdformat, banned-api fixed; debt rise accepted (dev folder).

## Plan from here
C2 rhythm + prowl: phrases (2-3 blows) then a breath where he circles/hops/baits; slow prowl that fits the walk cycle.
C3 the hug/point-blank shooter; C4 intelligence (adapt to parry/block/roll); C5 interactivity (stagger, overheat cash-in);
C6 his own sheet (after 02:00, one Opus sub-agent, gtai-art/gen.mjs).

## Cycle 2 (22:40-23:25) rhythm: phrases and breaths  [sim, --boss-brain only]  commit follows a6b1c6d3d
- `TorquePhrase` + `TorqueFootwork` (new), hooked in `TorqueMoves.brain_step`; shared: `BossMoves.holds_pick` (default
  false) and one line in `BossBrain.idle`. Data: torque.json `phrase`. Docs: docs/bosses/torque.md "Rhythm".
- Tried and dropped on the way (all measured on humanduel):
  - c2a: a parry ENDS the phrase -> every phrase was one poke (jab. pause. spin. pause). Deaths 3 in 3 but no bursts.
  - c2b: real strings, breath 1.0-1.5 -> deaths back to 8 in 3, ttk 109. The human bot's deaths track picks/min.
  - c2e: breaths 0.9-1.3 s -> 41 picks/min, 10 deaths in 4. Too hot.
  - c2c: breaths 1.2-1.7 s but he backpedalled + hopped through every breath -> ttk 122 s, 66 lulls >= 2 s. Slow.
  - kept (c2g): cold phrases of 2, breath 1.2-1.7; a phrase Rivet PARRIED leaves him rebuffed (holds ground, no hop,
    no whiff punish); the vent counts as the breath; breath clock runs through hops.
- Bug found by film: after a Rivet death he stood against a car for 30 s (BossBrainMoves has no detour; the bot stood
  behind the pit wall). `TorqueFootwork.unstick` walks round cover. Not seen again in 9 runs (detours 0: unproven in a
  fight, proven in a unit test).
- n37-c2g (seeds 1-3; orbit/kite/hug 1-2), base -> now:
  humanduel 3/3 104.5 s taken 288 deaths 8 picks 47/min dead 193/19/33/1 -> 3/3 95.3 s taken 222 deaths 5 picks 36.7 dead 114/14/48/12
  duel 3/3 77 s taken 57 -> 3/3 86 s taken 51 (42.5 -> 40.3 picks/min)
  orbit 0/3 -> 0/2 (90 % dealt, taken 98); kite 0/3 -> 0/2 (92 %, taken 91)
  hug 3/3 155 s taken 50 -> 1/2 156 s taken 20: STILL FREE. The hug bot is a perfect dodger; next cycle.
- Film `build/take/c2g-h3`: the timeline now reads jab | breath | jab-spin | breath | jab-punch | breath.
  What I saw in the strip: the rhythm is there, but TORQUE IS HARD TO SEE: the thug card at 0.8 with the rust tint is a
  small tan figure half hidden behind Rivet. Visual presence is now the worst thing (size, contrast) -> cycle 3/6.
- Shared edits so far: boss_moves.gd (+holds_pick), brain/boss_brain.gd (1 line), tools/bosses/{take,ground}.mjs (new).

## Cycle 3 (23:25-23:45) presence + the ward against guns  [sim under brain: body.damage_k; render]
- Card at full size (card_k 1.0), no rust tint: he reads as a dark hazard-striped robot now (stills build/take/c3b-k1).
  Pack redrawn as a box on the card's shoulder line with two stacks (was a flat green sticker at his hip).
- `TorqueWard`: ready + facing + Rivet not swinging -> damage_k 0.35, guard pose 10 ticks, steel spark. Tests: test_torque_ward (4).
- n37-c3b (hug/kite/orbit seeds 1-2): hug 1/2 156 s taken 20 -> 0/2 (89 % dealt) taken 55, 70-80 rounds turned a fight;
  kite 92 % -> 84 % dealt; orbit 90 % -> 83 %. humanduel and duel identical to c2g (they use the blade): 95 s / 5 deaths, 90 s.
  HONEST: hug is only just inside "does not win in 160 s"; the ward is up only between blows and the hug bot fires mostly
  during his tells. A perfect dodger cannot be hit by a fair tell; I stop chasing that bot here.
- Next: cycle 4 intelligence. Drafted in build/next/ (torque_read.gd, torque_duel.gd, apply_c4.py): TorqueRead levels
  (parry/block/roll) + per-row hit record -> the phrase's opener; new row `hook` (0.6 s delayed beat) in phases 2-3.

## Cycle 4 (23:45-00:05) intelligence: the read and the delayed hook  [sim under brain]  (committed with cycle 3)
- `TorqueRead` (window of the last 8 answers; a habit = half of it after 4), `TorqueDuel` (static: the breath/step code
  moved out of TorqueMoves to stay at 200 lines, plus `opens`: he begins the phrase's first tell himself), row `hook`.
- Reverted on the way: c4a decaying levels (bump 0.34, half-life 8 s): every duellist read as parrier AND blocker at
  ~1.0, the punch opened 12 phrases, humanduel 129 s / 8 deaths / taken 326. c4b hook as a follower of the jab:
  chains 75 -> 121, 40 picks/min, humanduel 122 s / 7 deaths. Kept c4c: hook opens phrases only.
- n37-c4c humanduel seeds 1-6: 6/6, ttk 104 s (58-150), taken 228, deaths 10 (1.7 a fight), 38.8 picks/min, entropy
  2.16, dead 276/39/91/27. Reads opened 1-4 phrases a fight. 3-seed runs cannot tell 95 s from 122 s: USE 6 SEEDS for humanduel.
- duel (c4b, 3 seeds): 85 s, taken 37.
- Next: cycle 5 (build/next/apply_c5.py is drafted): vent cash-in x1.5, a parry adds heat, poses for DOWN / VENT / TRANSITION.

## Cycle 5 (00:05-00:25) interactivity: the overheat is the player's, the breath has a rule, the shuffle  [sim under brain + render]
- heat.per_parry 0.12 (a parry heats him), heat.vent_k 1.5 (hits x1.5 through the vent), phrase.takes 2 (in a breath he
  takes two blade hits then answers; rebuffed he takes them all; rounds do not count, they are the ward's business).
- Render: DOWN and VENT = doubled over (tuck, sag 0.86), TRANSITION = rears up + two steam rings; SHUFFLE gait: sideways /
  backwards at a prowl he skips in his guard pose (the thug walk sheet slid on every diagonal facing: probe showed the sole
  moving with the body except on the side-view column).
- n37-c5b humanduel seeds 1-6: 6/6, ttk 90.5 s (70-125) [c4c 104], taken 231, deaths 10 (1.7), 39.3 picks/min, dead 245/40/76/19.
  duel 3/3 65 s taken 32. hug 0/2 (93.5 % dealt, taken 15; measured BEFORE rounds stopped cutting the breath). kite 0/2 85 %, orbit 0/2 83 %.
- Seen in strips (build/take/c5a-h3): the breath now looks like two robots trading at arm's length; the transition reads.
  Still weak: when Torque is wedged against a car he is hidden behind it (DOWN next to the sedan showed only his claws).
- Next: launch the sheet sub-agent at 02:00 (brief to write); meanwhile look at blows landing on Rivet (impact), the 32 px/m
  default view, and the kite/orbit fights (agility).

## Cycle 6 (00:30-00:55) his blows have a body: strike FX, the run  [render; one data line]
- Film sheet of every attack's key frames (build/take/c5a-h3/attacks.png) showed NONE of his blows had an effect of its
  own: the burst fired no rivets, the spin had no kick. `TorqueStrikeFx`: thrust + muzzle spark (cones), rivets down the
  lane (punch 1, burst 5), sweep arc with the whirl (spin), speed lines (lunge), shock ring + cracks (wall-kick). After:
  build/take/c6b-h3/attacks.png.
- `TorqueGait.RUN`: forwards over 4.5 m/s low bounds of 1.7 m (he approached at 7.5 m/s on walk cells: 73 ticks in a
  take); shuffle skips never shorter than 0.15 s.
- Data: rivet_punch answers kite -0.8, orbit -0.5 (the kite film showed him throwing the 0.9 s punch at a Rivet 8 m away,
  8 times in 40 s, because the kiter's rolls raised its roll_spam weight). Not yet re-measured.
- Kite film (build/take/c6a-k1, 32 px/m): against a runner he loops lunge -> spin -> dash -> lunge. One hit in 40 s on the
  perfect dodger. At 32 px/m with the boss cam both fighters are small in a wide frame; nothing to judge impact by.

## Cycle 7 (00:35-00:50) readability: heavy tells charge, depth order, idle breath  [render only]
- n37-c6 numbers after the punch / rounds fixes: hug 0/3 (90 % dealt, taken 40, 61-76 rounds turned); kite 0/3 (82 %);
  humanduel seeds 1-6 identical to c5b (90.5 s, 10 deaths) as no duel-side sim changed.
- `TorqueStrikeFx.charging`: amber glow + tightening ring through a heavy tell. `TorqueCard.breath`: idle swell.
  `TorqueBodyView`: z +40 when he stands nearer the camera than Rivet (Rivet's rig was always drawn over him, even
  when Torque was in front: stills build/take/c7a-h3/sheet.png t440/t468 now show him over Rivet).
- Still weak, seen in the stills: at duel range the two bodies overlap by half (centres 1.6 m apart, sprites 1.5 m
  wide). Not changed: the spacing is the duel bot's and Rivet's reach.
- The sheet brief is written: C:\Users\kazda\kiro\gtai-art\torque-n37\BRIEF.txt (refs copied). Launch ONE Opus sub-agent
  at 02:00 with it (restyle the thug sheets cell for cell; same file names so the thug foot anchors apply; deliver to
  gtai-masters/n37/torque/art/sheets). Integration plan: copy to project/features/bosses/torque/art/p70/, make
  TorqueCard use its own CastCards.Sheets pointing there, film, keep only if it looks better.

NOTE ON CLOCK: the cycle times written above were my estimates and ran ahead of the wall clock. Real times by `date`:
cycle 1 committed ~22:35, cycle 2 ~23:25, cycles 3-4 ~23:55, cycle 5 ~00:15, cycle 6 ~00:23, cycle 7 ~00:35. Cycles are
taking 15-30 minutes, not 60-90; there is far more night left than the labels suggest. Check `date` every cycle.

## Cycle 8 (00:36-00:55 by the clock) variety and the delayed beat  [sim under brain: data + TorquePhrase.hold]
- Picks over 6 human fights were jab 40 %, spin 26 %: the hug habit (always 1 in melee) more than doubled the spin.
  Weights changed (see decisions). c8a kept spin.answers.hug at 0.4 and broke test_every_exploit_has_an_answer -> spin
  weight 0.6 with hug 1.2 instead. c8b a cross-before-jab windup reaction broke the shared test_boss_reactions -> reverted.
- `TorquePhrase.hold`: from phase 2 a string's next beat hangs 0.3-0.45 s (25 % / 35 %), guard pose, then the tell.
- n37-c9a humanduel seeds 1-6: 6/6, ttk 78.3 s (55-115), taken 173, deaths 6 (1.0 a fight), 37.6 picks/min, entropy 2.30,
  dead 192/53/70/16; picks jab 116, spin 68, cross 45, punch 30, lunge 13, wall_kick 9, feint 7, hook 5. duel 3/3 63 s taken 36.
  This is inside the brief's target shape (1-2 deaths, 60-100 s).
- TODO list for later cycles: (a) the gauntlet boss wave mounts Torque with the brain on, so the ward and the phrases
  apply there too: measure or at least say so in the report; (b) film phase 2 (`-- --phase=2`) to look at the wall-kick
  leap; (c) refresh the masters folder with a full final fight; (d) full unit suite + scenarios before the close.

## Cycle 9 (00:55-01:15 by the clock) the slip hop, the rebuffed state shows, gauntlet check, phase-2 film
- `TorqueHop` (the hop moved out of TorqueMoves; its three hashed fields keep their order, the turn is hashed with the
  phrase so a brain-off fight's state bytes are unchanged). 40 % of hops slip 65 degrees to Rivet's flank.
- Rebuffed now reads: guard down (the walk sheet's stand drawing), a sway, three stars round his head (`TorqueFx._stars`).
- n37-c10 humanduel seeds 1-6: 6/6, ttk 71.1 s (57-91), taken 171, deaths 7 (1.2), 38.5 picks/min, entropy 2.23,
  dead 180/57/57/15. duel 3/3 66.7 s taken 33.
- Gauntlet boss wave (he is its candidate; brain is forced on there): 6 seeds, average bot, `--gauntlet-boss=on`:
  2 of 6 down him (33 s, 46 s) and 4 die, against 1 of 6 (43 s) and 5 deaths on 2026-12-09. Not harder with the ward.
  evidence/bosses/n37-gauntlet-torque.json. Command: `node tools/dev/run.mjs gauntlet --seed=N --bot=average --waves=5 --gauntlet-boss=on --result=<abs file>` (13 s a run).
- Phase 2 film (`-- --phase=2`, orbit bot): the wall-kick reads now: dart to the sedan with the charge glow, kick-off
  spark, a 1.2 m leap over his shadow, landing ring and cracks (gtai-masters/n37/torque/c9_wall_kick_stills.png).
- Masters folder refreshed (frames.json): full fight c9_full_fight_humanduel_s4_48ppm.mp4.
- WORRY to check next: bosses.json weight changes also change a brain-OFF Torque fight (the old picker reads the same
  rows). Run the full scenario suite and see whether a digest moved; say so in the report.
- 01:20 full scenario suite: 71 passed, no digest moved. 01:24 full unit suite: 6251 passed, 3 failed, none mine:
  test_city_cop_fire (native vs reference rounds) and test_city_police_run x2 (the brief: the slot's DLLs are older than
  the last native commit; city / police code is untouched by this lane). Note once, go on.
- The c9 "full fight" film stops 1 s short of the kill (5100 frames, hit-stop frames eat ticks): re-film with --ticks=6600.

## Cycle 10 (01:27-01:40) the kill has an ending  [render only]
- The full-fight film's last second showed the kill as a body lying down, still fever amber, nothing else.
  `TorqueFx._blowout` (rivets, three steam rings, a plume, 150 ticks) and the card cools to cold steel over 110 ticks.
  Strip build/take/c11-end/strip_end.png (phase 3, duel bot): rings and the cooled wreck read; the plume was too faint in
  that strip (alpha raised after it, not re-filmed yet).
- Masters: c10_full_fight_humanduel_s5_48ppm.mp4 (58 s, to the kill, before the blow-out landed: re-film at close).
- 01:37 human-read shooters (`--game-flag=--bot-human` on the hug and kite styles, seeds 1-3, build/bosses/n37-human-*):
  hug 0/3, 66 % dealt, taken 412, 3-4 deaths a fight; kite 0/3, 50 % dealt, taken 381, 2-4 deaths. So for a player who
  reads like a person the exploit styles pay heavily (the melee duellist wins in 71 s with 1.2 deaths); only the perfect
  dodger still hugs for free. Owner call for the report: is a gun meant to be this weak on Torque?

## Cycle 11 (01:38-01:48) one colour between a step and a blow  [render only]
- A strip of the rebuffed state showed him BRONZE on the walk sheet and CHARCOAL on the attack and hit sheets: he changed
  colour every time he stopped hitting. `WALK_MATCH` (0.7, 0.73, 0.82) on the walk sheet only; stills build/take/c11-tint.
- Blow-out z fixed (the per-frame z in follow() overwrote it).

## 02:00 the sheet sub-agent is running (ONE Opus agent, background)
- Brief: C:\Users\kazda\kiro\gtai-art\torque-n37\BRIEF.txt. It restyles the thug's three p70 sheets cell for cell, cap 12
  images, deadline 05:00, delivers to C:\Users\kazda\kiro\gtai-masters\n37\torque\art\sheets\ (same file names).
  Its state file: gtai-art\torque-n37\STATE.md. If my context is lost: check that folder and the masters art folder.
- The game side is ready (commit d06c0ede7): `TorqueWardrobe` swaps in any file found at
  project/features/bosses/torque/art/p70/<thug sheet file name>. To land a sheet: copy it there, run a headless import
  (`"$GODOT_BIN" --headless --path project --import`), commit the png AND its .import (PNGs are Git LFS), add one line per
  generated image to steam/ai-provenance/2026-12.jsonl, film before | after, keep only if it looks better.
- n37-c12 (the build at d06c0ede7, seeds 1-3; humanduel 1-6): orbit 0/3 83 % dealt taken 61; kite 0/3 88 % taken 102;
  hug 0/3 88 % taken 49; duel 3/3 66.7 s taken 33; humanduel identical to c10 (6/6, 71 s, 7 deaths).

## Cycle 12 (02:00-02:10) the fight opens on a beat; the flank answer keeps its strength  [sim under brain]
- phrase.intro_s 0.9: at his first brain step he is dazed for 54 ticks in the rear-up pose with a steam ring (the fight used
  to start with a dash on tick 2). `TorqueMoves.squaring_up`.
- The shared test_boss_turn_behind fell to 6/12 (needs 7): my spin weight 1 -> 0.6 had weakened the answer to a Rivet behind
  him. spin.answers.behind 20 -> 30 (the schema cap) with weight 0.68 (0.68 x 30 = the old 1 x 20). A real regression caught by another lot's test.
- n37-c14 (final weights) humanduel seeds 1-6: 6/6, 86 s (60-114), taken 181, 8 deaths (1.3), 37.4 picks/min, entropy 2.29,
  dead 188/75/75/16. hug 0/2 91 % dealt taken 35 (measured at behind 34). (c10 was 71 s / 7 deaths: the two builds differ by seed-level chaos,
  both inside the target.)

## Cycle 13 (02:17-02:30) the arc shows on his body  [render only]
- Time budget of a human fight (build/budget.mjs on a take; the probe row now carries breath/hold/vent/reel/intro):
  tell 32 %, recover 22 %, active 11 %, rebuffed 7.7 %, vent 6.5 %, hold 3.7 %, breath 3.5 %, hop 2.7 %, step/dash 2.1 %,
  press-idle 0.8 % (no unexplained standing about). Non-rebuffed breaths are short in practice: the bot's two hits end them.
- PHASE_GLOW [0, 0.18, 0.42]: he warms phase by phase; stacks smoke from phase 2.
- `TorqueStateFx` (new): the steam ring, stars, ward spark and blow-out moved out of TorqueFx (it had hit 200 lines).
- Stills gtai-masters/n37/torque/c13_intro_reel_phase_kill_stills.png.

## (gap) 02:30-06:30: the first session died on a rate limit
- The art sub-agent finished at 02:25 (10 of 12 images; walk_c0 rejected, 9 shipped into three packed sheets; its log is
  gtai-art/torque-n37/STATE.md, alignment per cell in gtai-masters/n37/torque/art/align.txt). The session had copied
  the sheets into project/features/bosses/torque/art/p70/, imported them and started the wiring (OWN_K, p70 fallback
  under the 55-degree boss camera, drawn pack), then died before filming or committing. No provenance lines had been
  written. The stray masters file c16_dash_in_fixed_camera_strip.png is from that session; it is not in the journal.

## Session 2, cycle R1 (06:30-07:00) his own body  [render only]
- Finished the wiring as found, added 10 provenance lines (one per generated image; the rejected one says ships_in none),
  a wardrobe test for the p55 -> p70 stand-in, the Body section of docs/bosses/torque.md, a decision line.
- Filmed before (art folder moved aside, so he wears the thug's p55 card) | after at the same seed: humanduel s3 48 px/m
  and kite s1 64 px/m follow. Same sim both ways (628/1329 and 411/900 moving ticks).
- What I saw (gtai-masters/n37/torque/r1_*): BEFORE a charcoal blob with claws that vanishes behind Rivet; AFTER a lean
  brass riveter with reverse-knee legs, two striped rivet guns and the olive pack, readable at 48 px/m, about Rivet's height
  (a little over him at 64 px/m with the guns spread). Feet sit on the shadow. Clearly better: landed.
- Grounding number on the slow walk (kite s1): sole slide 1.07 -> 1.45 of the ground covered, but over only ~20 walking ticks
  (2.3 m; 43 of 411 moving ticks are a plain walk, the rest are his own gait poses). Not readable either way. The p70 marks
  are measured under a p55 camera, so the probe's sole may be off for his sheet. Not chased further.
- Known faults kept: no 55-degree set (the 70-degree drawing stands in); palette drift between facings (col 0/4 a little
  yellower); his fall is still the thug's.

## Session 2, cycle R2 (07:00-07:25) he dies in his own body  [render only]
- Looked at the kill with the new sheets (phase 3, duel bot s3, 64 px/m): at the climax he switched to the thug's fall sheet,
  a bigger charcoal robot with claws lying across Rivet. The worst visible thing left after R1.
- `TorqueTopple` (new): beaten in his own sheets he rears (attack row 0) and topples onto his side about his ground point,
  accelerating over 16 ticks, a 0.12 rad rebound over 8, lying at 0.8 of his height, one landing ring of dust. TorqueCard
  hooks (proxy kept "alive" so his own drawing is used; no breath while dead). TorqueStateFx: the blow-out's rivets and
  plume now leave from the pack (his shoulder line, which turns with the card), the rings still from his feet.
- First film ran on a script that did not compile (a parameter `side` shadowed the function `side()`; warnings are
  errors): the card fell back silently. Lesson: run the unit test BEFORE filming and grep the take log for SCRIPT ERROR.
- Before | after at the same seed: gtai-masters/n37/torque/r2_kill_before_after_64ppm.{png,mp4}. Better: landed.
- Weak spot kept: his contact shadow stays a round blob at his feet while he lies along the ground.
- Tests: test_torque_topple (4).

## Session 2, cycle R3 (07:00-07:15) the fever keeps his drawing  [render only]
- Full human fight on the current build filmed (humanduel s6, 48 px/m, to the kill and the blow-out, 0 Rivet deaths):
  gtai-masters/n37/torque/r3_full_fight_humanduel_s6_48ppm.mp4.
- Worst visible thing in its flow: hot (overheat or phase 3) the thug card's HOT tint (x1.6 red, x0.55 blue) burnt his brass
  sheet into a flat saturated orange, no plates, no guns. HOT_OWN (1.22, 1.0, 0.8) on his own sheets. Before | after same
  seed: r3_fever_tint_before_after_48ppm.png. Better: landed.
- Looked at and left: the long white stretches in the strips are the shared hit flash (4 ticks a hit) under a human-bot
  string that lands every 9-12 ticks; my 40-tick sampling happened to land on hit ticks. The shared rule, not mine.

## Session 2, cycle R4 (07:15-07:35) the shove is only the shove  [render only]
- ground.mjs on the full human fight: he never walks (1 tick); 878 of 1543 moving ticks are SHOVE. Probe after each hit:
  Rivet's knockback is real but spent in ~6-8 ticks (5.7 m/s on the hit tick, 2 m/s six later; PlayerMelee eases it over 8).
  TorqueCard held the SHOVE gait 14 ticks, so under a string landing every ~10 ticks his own circling in a breath was drawn
  as a skidding flinch (lean back, skid scuffs, no skip).
- SHOVE_TICKS 14 -> 8. New number (scratch slide.mjs): moving ticks drawn as SHOVE more than 8 ticks after the last hit =
  his own feet drawn as a skid. humanduel s6 48 px/m 6.4 % -> 0 %; humanduel s2 64 px/m 6.3 % (3.1 m) -> 0; his shuffle
  skip 94 -> 223 ticks on s6.
- HONEST: by eye (64 px/m follow, every 2nd frame) the difference is small: a little less backward lean and fewer scuffs
  between hits. Kept as a correctness fix that is not worse; it is not a change a player will notice.

## Session 2, cycle R5 (07:15-07:45) the duellist stops getting the hugger's answer; he drops what you beat  [sim, --boss-brain only]
- The flow of the full human fight read "spin jab | spin jab | ... spin" (spin in 11 of 15 phrases, 9 of 10 blocked).
- First idea, read.fade (TorqueRead.fade via a new shared hook BossMoves.pick_k in BossPicker._roll): r5 (min 0.35, 4 tries)
  spin 77 -> 70, r5b (min 0.15, 3 tries) 75. NOTHING. Probe + tables: the spins were the instant `hug` reaction (range 4 m,
  cooldown 3 s), which skips the picker. The shared hug habit counts Rivet within 2.5 m of his centre; the duellist fights at
  1.6-1.7 m (2202 of 4174 ticks at 1.5-2 m), so the sword player was always a "hugger".
- r5c: the hug reaction's range_m 4 -> 1.3 (a skin hug) + the fade kept (feints keep no record). Seeds 1-6 humanduel:
  c14 -> r5c: ttk 87.3 -> 79.8 s (62-89), taken 181 -> 177, deaths 8 -> 7, 37.4 picks/min both, entropy 2.29 -> 2.37,
  instant reactions 89 -> 46, spin 77 -> 51, cross 48 -> 63, hook 12 -> 7, rivet punch 35 -> 37.
  duel (1-3): 66.8 s taken 33 -> 61.6 s taken 27. hug (1-3): 0/3 both, dealt 88 -> 90 %, taken 49 -> 23 (it no longer draws the
  instant spin: it stands outside 1.3 m too). Distance cannot tell the hugger from the duellist; the hug bot pays less but
  still never wins. Owner call in the report.
- Film (humanduel s6, same seed as r3): the first 6 phrases are identical, then "cross jab | spin jab cross | feint cross hook |
  hook cross rpunch": he opens on other blows and the hook appears. Modest, visible in the strings. Kept.
- Shared edits: boss_moves.gd (+pick_k, default 1), brain/boss_picker.gd (_roll takes the moves, 3 lines),
  tests/unit/test_boss_reactions.gd (the hug read at 1.2 m, inside the new range). Scenarios --changed 6/6; unit --changed 350.
- Masters: r5_full_fight_humanduel_s6_48ppm.mp4 replaces the r3 full fight (same seed, this build).

## Session 2, R6 (07:45-07:55) tried and reverted: a close-range shoot answer for the hugger
- Idea: the hugger shoots at point blank, the duellist never does, so a second `shoot` reaction (spin within 2.6 m, cd 3 s)
  would win back what R5 cost against hug without touching the sword fight. n37-r6 hug seeds 1-3: identical to r5c to the
  digit (0 reactions; the existing cross-on-shoot never fires either): the hug bot fires during his tells, and a reaction
  seen while he is busy expires. Reverted (bosses.json restored). The hug bot still never wins; noted for the owner.
- Also looked: the new body at the game's own 32 px/m (humanduel s3): a distinct brass robot of Rivet's size, readable.

## Session 2, R7 (07:50-07:58) tried and reverted: the lying shadow
- TorqueTopple.shadow: when he lies, the contact shadow slides to the middle of his body and stretches x2.6. Filmed (phase 3,
  duel s3, 64 px/m): the stretched ellipse lay as a long dark band to his RIGHT while he lay diagonally down-left (the card's
  shoulder point is not where the drawn body lies, and an x stretch does not follow a diagonal body). Worse than the dot:
  reverted file by file (torque_card.gd, torque_topple.gd, test_torque_topple.gd). Doing it right needs the drawn body's axis.
- Final numbers for orbit and kite on this build (n37-r5c, seeds 1-3): orbit 0/3, 85 % dealt, taken 75, 0 deaths;
  kite 0/3, 77 % dealt, taken 67, 1 death.

## Session 2, R9 (07:58-08:05) the lying shadow, second try: reverted
- Shadow placed on the drawn cell's centre (transform * get_rect().get_center()) and turned along feet -> body, x2 stretch.
  Filmed (phase 3, duel s3, 64 px/m, frames 1040/1140): it now lies under his body (R7's band beside him is gone), but at
  normal size the gain over the dot at his feet is barely visible, and it would push update_boss past 40 lines. Not a change a
  player sees: reverted file by file.
- Gauntlet boss wave on the final build (6 seeds, average bot): 2 of 6 down him (30 s, 43 s), 4 die; the same shape as at
  00cae7a0b (2 of 6, 33 s / 46 s). evidence/bosses/n37-gauntlet-final-torque.json.

## Close (08:00-08:15)
- Full lint: 22 of 22 pass. Full unit suite: 6264 passed, 3 failed, 2 skipped; the 3 are the same native/city tests as at
  01:24 (test_city_cop_fire bit-exact rounds, test_city_police_run x2: the slot's DLLs predate the last native commit;
  this lane never touched city or police code). Full scenarios: 71 passed, no digest moved.
- REPORT.md: the harness refused a sub-agent writing a report file, so the report is the session's final message for the
  director to save beside this journal.
