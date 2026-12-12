# n38 lane SERVO: journal

## Design note

**The problem as I see it (code first, then the base runs).** Servo's close blows are almost all "led" rows
(`lead_s` > 0: swipe, backhand, thrust, slam, vault, break-off, led dash, hop). `BossBrain.idle` locks a led row on
the tell's FIRST tick (`f.locked = a.lead > 0`), so from the moment a wind-up starts his aim, his body facing and the
blow's zone are frozen on where Rivet was. Through the whole tell (0.45-0.95 s) he neither turns after Rivet nor
moves, then he swings at that spot. That is the owner's gap 2 seen in one line of code: he does not answer Rivet
inside his own wind-ups, and the zones (now hidden) were the only thing that made it fair. Between blows he steps
(n37 footwork) but turns at 130 deg/s, so a Rivet who rolls past his flank stays outside the 45 deg cone a blow can
start from until the "behind" habit builds up: he looks slow-witted there. With the zones off, the pose is the only
read; his tell poses are pad moves of 0.7-1.3 m (22-40 px at 32 px/m).

**Candidates.**
1. *Track until the lock, per row* (Servo's own `duel.track`): the led close rows unlock on the first tick so the
   engine's own tracking (`BossTurn.track`) turns his aim and body after Rivet until `aim_lock_s`; a lunging row walks
   him in during that part; a Rivet who leaves the row's band before the lock makes him drop the blow and go after
   him. Heavy rows whose area is big get a longer `aim_lock_s` so the lock still leaves time to answer (d8).
2. *A burst pivot* between blows: once Rivet is far off his facing, the outer pad fires and he whips round
   (720 deg/s for 0.25 s) and hops to his standoff, then a cooldown: he out-turns Rivet once, then commits.
3. *Faster standing turn / snap more rows*: rejected. A boss that always faces you has no flank to take; the
   pivot keeps "getting round him" a skill that works once per cooldown, and it is visible (a pad fires).
4. *Make him move in the punish windows*: rejected for now. The recovery is the opening gap 4 wants to pay; a body
   that drifts away in it steals the reward. Stillness in recovery is reported separately from the tell.

**Chosen:** 1 first (it is the root of "he stands through the tell" and costs one data block plus one small file),
then 2, then gap 1 (his own floor drawings ask `BossTellView.zones_shown()`, body tells for what the zones said),
then gap 4 (the choke and the breath as openings that pay). The approved strings 3/3/4 go in when the human bot
still wins 3 of 3. Measured by a new telemetry meter `ServoStill` (close-in ticks he stands still, by stage) next to
the feel gauge, and by films with the zones off.

Brief: `C:\Users\kazda\kiro\gtai-n38\briefs\common.md` + `servo.md`. Slot `gtai-wt/n38-servo`, branch `n38-servo`,
base `4b54d4c75` (zones hidden under `--boss-brain=on`). Run ends 10:00 on 2026-12-12; from 09:15 nothing new.
Takes: `C:\Users\kazda\kiro\gtai-masters\n38\servo\`.

## How I work (for a resumed session)

- Env (Bash): `export GODOT_BIN="C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe"; source C:/Users/kazda/kiro/gtai-cap/gov/env.sh`.
- Numbers: `node tools/bosses/numbers.mjs --boss=servo --bots=duel,humanduel --seeds=1-3 --game-flag=--boss-brain=on --game-flag=--duel-kit=on --game-flag=--stance=on --feel-out=evidence/bosses/n38-<label>-servo.json --label=n38-<label> --out=build/bosses/n38-<label>`
  (the machine is loaded: about 15-20 min for 6 runs). No `.gd` edits while a batch runs (n37 lesson).
- Zones are OFF in every run and film (the default under `--boss-brain=on`).

## Baseline (00:20-01:10) `evidence/bosses/n38-base-servo.json`

Measured on a snapshot of the cycle-1 commit with its `track` block removed (ServoTrack inert: the fight is the base,
byte for byte the n37 final: humanduel 79.9 s / 214 taken / 4 deaths, duel 64.3 s / 108 / 1, as in the n37 report).
The first try was killed by my own outer `timeout 590` (each run takes ~2.5 min on the loaded machine).
Measurements now run from a temp snapshot (`tools/lib/snapshot.mjs`) so I can keep editing while they run.

| bot (seeds 1-3) | downed | ttk s | taken | deaths | picks/min | entropy | react | dead <0.5/0.5-1/1-2/>=2 | breaks / parries |
|---|---|---|---|---|---|---|---|---|---|
| humanduel | 3/3 | 79.9 | 214 | 4 | 32.8 | 3.07 | 15.9 | 70/47/26/1 | 15 / 28 |
| duel | 3/3 | 64.3 | 108 | 1 | 34.1 | 2.81 | 14.4 | 57/45/22/0 | 18 / 41 |

Stillness close in (`ServoStill`, Rivet within 4.5 m; share of those ticks his body did not move):

| bot | idle (between blows) | tell | blow | punish (recovery) |
|---|---|---|---|---|
| humanduel | 19 % of 2290 | 42 % of 4126 | 51 % of 828 | 55 % of 2743 |
| duel | 16 % of 1663 | 36 % of 3523 | 81 % of 542 | 48 % of 2103 |

Read: between blows the n37 footwork works (16-19 % still). The tell is where he stands (36-42 %, and the moving
part is almost all the swipe's lunge AFTER a first-tick lock, sliding along a fixed line). The human bot wins 3 of 3:
"he plays easy" holds, so the approved strings 3/3/4 come in after the tracking is measured.

## Cycle 1 (00:40-01:30): his close tells follow Rivet until the lock (commit 5d58d640f)

Design idea: a tell is "aim at Rivet, then commit". Before, the commit came on the tell's first tick (the global
`aim_lock_at_windup` plus the brain locking every led row at once), so Servo's body froze for the whole wind-up.
Premise checked in code: `BossSpec` sets `a.lock = a.windup` for every row when `aim_lock_at_windup` is true, and
`BossBrain.idle` sets `f.locked = a.lead > 0`; my first build (unlock on tick 1 and let the engine lock at
`aim_lock_s`) did nothing because of the first line, which a test caught. Built (servo files only): `ServoTrack`
keeps its own lock per row (`duel.track.lock_s`), re-opens the aim each tick until then (the engine's own
`BossTurn.track` turns aim and body), walks a lunging row in at 4 m/s, and drops the tell (`daze(0)`) when Rivet
leaves the row's band. The visor flares thick at the real lock. `ServoStill` meter. Tests: `test_servo_track`.

| bot (1-3) | base | c1 |
|---|---|---|
| humanduel | 3/3, 79.9 s, taken 214, 4 deaths, react 15.9, dead 70/47/26/1 | 3/3, 93.6 s, taken 290, 6 deaths, react 14.9, dead 83/46/33/3 |
| duel | 3/3, 64.3 s, taken 108, 1 death, 41 parries | 3/3, 63.9 s, taken 70, 0 deaths, 43 parries |
| still in tell (human / duel) | 42 % / 36 % | 45 % / 41 % |

Read: what changed is who wins the read. The perfect bot (it reads the locked zone 0.3 s ahead and parries) takes
a third less; the human bot (late, partial reads) takes a third more and dies 6 times in 3 fights. That is the
gap-4 shape the owner asked for (defence pays, sloppy play loses), reached by the aim, not by damage. Stillness in
the tell did NOT fall: he turns more, but the meter counts metres, and the walk-in hardly fires (7-26 m stalked over
3 fights: the bots stand inside 3 m). Seen in stills (`build/film/{base,c1}-s1`, seed 1 human, the swipe at 143
and the slam at 374): the human bot hugs him and hardly moves in his tells, so the two takes differ by 2-3 degrees
of facing. The change shows only when Rivet moves in the wind-up: the circling and kiting bots, and a person.
Next: he must also MOVE in the tracked part (walk in to each row's distance, step across with a circler), and the
burst pivot; film the orbit bot.

## Cycle 2 (01:20-02:10): he walks through his wind-ups, the burst pivot, no floor drawings (commit ee0bc1233)

Design idea: the tracked part of a tell is footwork, not a pause: he walks in to the row's own distance (swipe and
backhand 3 m, thrust 3.5, slam 3.6, spin 2.2: the spin now tracks too) and steps across with a circling Rivet
(the n37 cut-off, now inside the tell). Between blows a Rivet 70 degrees off his facing meets the burst pivot.
Gap 1: `ServoDraw` asks `zones_shown()`; dive drones tell their own dive (`ServoGlint`). Tests: `test_servo_track`
(walk, cut-off, spin), `test_servo_pivot`.

| bot (1-3) | base | c1 | c2 |
|---|---|---|---|
| humanduel | 79.9 s, 214, 4 deaths | 93.6 s, 290, 6 | 98.8 s, 297, 7 deaths, 50 parries, 22 breaks |
| duel | 64.3 s, 108, 1 death | 63.9 s, 70, 0 | 66.5 s, 70, 0 deaths |
| still in tell (human / duel) | 42 % / 36 % | 45 % / 41 % | 31 % / 33 % |
| pivots (3 fights) | - | - | human 9, duel 5 |

Read: the stillness in his tells fell by a quarter (42 -> 31 % against the human bot), the perfect bot is unchanged
(it stays in front, so the pivot and the cut-off rarely fire), and the human bot pays more again: 7 deaths in 3
fights, 99 s. Decision: the approved strings 3/3/4 do NOT go in; the brief's condition ("if he plays easy") no
longer holds after the tracking (the human bot dies 2-3 times a fight). Next: gap 4, make his openings pay, which
should also give the human bot's parries (50 in 3 fights) something back.

Flank bots, c2 (`evidence/bosses/n38-c2flank-servo.json`, seeds 1-2) against the base (= the n37 final, whose
numbers are the n37 c4 row; the code is identical, the duel rows reproduced exactly):

| bot | base (n37 c4) | c2 |
|---|---|---|
| orbit | 0/2, taken 303, 5 deaths | **2/2 at 219.5 s**, taken 368, 6 deaths, 13 tells dropped, 13 pivots |
| hug | 2/2 at 203 s, taken 407.5, 6 deaths | **0/2**, taken 517, 8 deaths, 45 pivots |
| kite | 1/2 at 237 s, taken 263, 4 deaths | 2/2 at 218 s, taken 278, 4 deaths, 16 dropped |

Read: the hugger now loses (the pivot and the walk-in keep it in front of the pads: gap 4 wants exactly that). The
circler now downs him, slowly and at 3 lives a fight. Premise checked: the orbit bot holds 8.5 m, just past the
swipe's (8) and the vault's (7) band; a tracked tell DROPS the moment Rivet is outside the band, where before the
locked swipe lunged 4.5 m after him and caught him. My drop was too eager. Fix (c3): drop only 2 m past the band
(`track.drop_m`), inside it the lunge still reaches.

## Cycle 3 (02:00-02:15 build, commit 1c7556462): his openings pay

Design idea: Servo already HAS openings (the parry's choke, the breath after a string); they did not pay because
the picker chained a blow out of a parried one at once (the swipe's recovery is 0.3 s and its chains wait 0.35 s),
and a hit in the breath was just a hit. Premise checked: `ServoStutter.step` only pushed the parried pad's rows;
`BossPicker._chain` takes any ready follow-up inside `within_s`. Built (servo files only): a parry reels him (every
row waits 0.8 s from the parry, past recovery + any chain window; the rig throws the body back, `ServoHover.REEL_M`);
a parried pad cannot fire the burst pivot (his slow side); a hit in the breath holds it 0.4 s longer, once per
breath (a stream never holds him); the no-parry blows glow violet on the pad rims through the tell (the floor's saw
edge, now on the body). Also the c2 fix: `track.drop_m` 2. Tests: `test_servo_openings` (3), track updated.
Art: the opus sub-agent made 5 part sheets (A-E, no failures), recommends E (`gtai-masters/n38/servo/art/E`,
`compare.png`): a visor head whose front reads, an amber cargo window, octagon pads with rotor discs, legs lighter
than the floor. Trial in the fight after the c3 numbers.

Measured (`evidence/bosses/n38-c3-servo.json`, `n38-c3flank-servo.json`):

| bot | base | c2 | c3 |
|---|---|---|---|
| humanduel (1-3) | 79.9 s, 214, 4 deaths | 98.8 s, 297, 7 | 93.6 s, 307, 7 deaths, 38 parries |
| duel (1-3) | 64.3 s, 108, 1 | 66.5 s, 70, 0 | 71.2 s, 84, 1 death, 35 parries |
| orbit (1-2) | 0/2, 303, 5 deaths | 2/2 at 219 s, 368, 6 | 1/2 at 224 s, 398, 6 deaths |
| hug (1-2) | 2/2 at 203 s, 407, 6 | 0/2, 517, 8 | 0/2, 534, 9 deaths |
| kite (1-2) | 1/2 at 237 s, 263, 4 | 2/2 at 218 s, 278, 4 | 1/2 at 234 s, 284, 5 deaths |
| dead gaps >= 2 s (orbit / kite) | 2 / 3 (n37) | 0 / 2 | 16 / 12 |

Read, honestly: the drop margin gave the circler back most of its cost (2/2 -> 1/2, base 0/2). The reel did NOT
speed the duel bot up (71 s against 66): a parry now ends his string, so there are fewer blows to parry (35 against
42) and fewer stance breaks; and the bot's own footwork rule had Servo step BACK out of the hug through the reel and
the breath (near_m 2.1), carrying the opening away. The catch fired on GUNFIRE too: the shooting bots (orbit, kite)
held his breath from range and the 2 s dead gaps jumped (2-3 -> 12-16). Two fixes for c4: no back steps in an
opening (`ServoFootwork.way(read, open)`), and only a hit from within 5 m catches the vent (`ServoBreath.CATCH_M`).

## Cycle 5 (02:50-03:15): his own part art, and a front that reads

The opus art sub-agent made 5 sheets (cap 10), all cut cleanly; it recommended E. In the fight (`build/film/artE-64`
vs `artold-64`, seed 1 human, 64 px/m) E alone was mixed: cleaner pads with a rotor disc and a head whose dark visor
says "front", BUT the rig draws the head art a second time as the spine's back cap, so E showed a dark visor at his
back too: a face on both ends. Fix: the cap is its own part (`ServoParts` `cap`, `art/p55/cap.png` = the old orange
head box). Now the dark visor is only at the front and the orange box at the back: his facing reads at a glance,
which the old art never gave (the same orange box at both ends). Landed (decision line). Also found by the take: a
render SCRIPT ERROR every tick since c2 (`ServoPivot._of` read `m.duel.pivot`, the air-turn METHOD, not
`m.duel.answer.pivot`); render only, the sim numbers stand, but every numbers log since c2 carries 28802 errors.
Lesson: a short take after every render change. Note: the p55 pngs are Git LFS; `git show` gives the pointer.

Films (03:05-03:15): `gtai-masters/n38/servo/orbit_before_after_32.mp4` (seed 1, the circling bot, base left, c5
right, 25 s, zones off) and `orbit_swipe_before_after_32.png` (ticks 200-236, the first close swipe): in the base the
body and the swipe stay on the spot the bot left; in c5 he turns down after it through the tracked part, and walks
on his legs while he does. Both whiff: the bot rolls after the lock, which is the d8 answer working. The violet
no-parry rim shows on a slam at 32 px/m, small but there.

## Cycle 4 (02:40-02:47, commit 4828aecab) and its measurement (03:10-03:25): partly reverted in cycle 6

Built: (a) no back step out of a hug through his breath and a parry's reel; (b) only a hit from within 5 m holds
the breath. Measured with the c5 art (render only) as `evidence/bosses/n38-c5-servo.json` (duel bots; the flank run
was stopped to free the slot for the revert):

| bot (1-3) | c3 | c5 (= c4 sim) |
|---|---|---|
| humanduel | 93.6 s, 307, 7 deaths | 115.5 s, 365, **9 deaths** |
| duel | 71.2 s, 84, 1 death | 77.7 s, 98, 2 deaths |

Read: holding his ground kept him at point-blank for his next string; the bots hug at 0.5 m, so his next blows
caught them. It made the fight longer and harder for both, the human bot most: too hard (3 deaths a fight). The
idea was right on paper (do not carry the opening away) and wrong in play: the opening ends, he is still on top
of Rivet. Reverted (a) in cycle 6; (b) stays.

## Cycle 6 (03:20-03:30, commit 50d9c7b25): the revert, and an A/B on the reel

Design question: does the parry's reel pay? At c3 the duel bot got SLOWER (66 -> 71 s) with fewer parries, which
reads as "a reel means fewer blows to parry, so the stance economy turns slower". Measuring c6 as committed and the
same tree with `stutter.reel_s` 0 (in the snapshot only) side by side.

c6 measured (`evidence/bosses/n38-c6-servo.json`), and a CORRECTION of the cycle-4 read above:

| bot (1-3) | c3 | c5 (c4 sim) | c6 (c4 minus the hold) |
|---|---|---|---|
| humanduel | 93.6 s, 307, 7 deaths | 115.5 s, 365, 9 | **115.5 s, 365, 9** (identical to c5) |
| duel | 71.2 s, 84, 1 | 77.7 s, 98, 2 | **71.2 s, 84, 1** (identical to c3) |

The runs are deterministic, so this splits the two c4 changes cleanly: the hold-ground cost the DUEL bot (71 -> 78 s;
it hugs inside near_m) and never touched the human bot; the human bot's 7 -> 9 deaths came from the close-hit-only
breath catch. My c4 attribution was wrong; the revert is still right (it only made the parrier slower). Open
question for c7: the breath catch from range was what eased the human bot. Telemetry now exports reels, breaths
and catches (`moves.answer`) so the next run can say how often each fires.

c6 flank (`n38-c6flank-servo.json`): orbit **2/2 at 222 s** (taken 233, 4 deaths), hug 0/2 (568, 10 deaths), kite
1/2 at 211 s (326, 5). Dead gaps >= 2 s back down (orbit 16 -> 3, kite 12 -> 9): the close-hit catch did that.
The circler wins again, though slowly. Premise checked: with the first-tick lock his led rows aimed `lead_s` ahead
of Rivet's motion; my tracked tells aim at Rivet's position at the lock and drop the lead, so against a Rivet
circling at 6.75 m/s the blow lands 2 m behind him. Cycle 7: lead the aim on the lock tick by the row's own lead
(at most 30 degrees), then fixed as before.

The reel A/B (c6 tree, `stutter.reel_s` 0 in the snapshot only, `build/bosses/n38-c6noreel`):

| bot (1-3) | c6, reel 0.8 s | c6, no reel |
|---|---|---|
| duel | 71.2 s, taken 84, 1 death, 35 parries | 66.2 s, taken 129, 2 deaths, 39 parries |
| humanduel | 115.5 s, taken 365, 9 deaths | 98.5 s, taken 284, 6 deaths |

Read: the reel protected the perfect parrier (a third less damage) but slowed it, and it hurt the sloppy player
most: after the reel his next blow is a fresh pick from the whole kit (heavies, unblockable ones too) instead of
the blockable quick chain the parry cut. A window that makes the next blow worse is not a reward.

## Cycle 7 (04:00-04:10): the lock leads a circler; the reel's wait goes, its rock stays

Design idea: the first-tick lock had one virtue I threw away in c1: it aimed `lead_s` ahead of Rivet's motion. The
tracked lock now leads by the same row value on its lock tick (at most 30 degrees), so tracking AND leading. And the
parry keeps its visible rock and the n37 choke but no sim wait (decision line). Tests: `test_the_lock_leads_a_
circling_rivet`, the reel test now sets its own reel.

c7 measured (`n38-c7-servo.json`, `n38-c7flank-servo.json`):

| bot | base | c6 | c7 |
|---|---|---|---|
| humanduel (1-3) | 79.9 s, 214, 4 deaths | 115.5 s, 365, 9 | 99.6 s, 292, 7 deaths, 43 parries |
| duel (1-3) | 64.3 s, 108, 1 | 71.2 s, 84, 1 | **64.8 s, 74, 0 deaths**, 40 parries, 19 breaks |
| orbit (1-2) | 0/2, 303, 5 | 2/2 at 222 s, 233, 4 | **0/2, 527, 9 deaths** |
| hug (1-2) | 2/2 at 203 s, 407, 6 | 0/2, 568, 10 | 2/2 at 223 s, 498, 9 deaths |
| kite (1-2) | 1/2 at 237 s, 263, 4 | 1/2 at 211 s, 326, 5 | 1/2 at 219 s, 356, 6 |

Read: the lead turned the circler from a 2/2 win into the worst fight of any bot (9 deaths, no win), and the perfect
parrier now beats him as fast as on the base with a third less damage and no death: the defence pays. But the
hugger downs him again (2/2, slowly, 9 deaths): a 30-degree lead at 2.5 m throws a blow past a Rivet running round
his legs. Cycle 8: cap the lead at 10 degrees (a circler at 8 m needs about 7).

## Cycle 8 (04:30-04:40, commit 4e7277ee8): the lead capped at 10 degrees

c8 flank (`n38-c8flank-servo.json`): hug 0/2 (552 taken, 10 deaths), orbit 1/2 at 215 s (354, 5), kite 1/2 at 199 s
(359, 5). The cap fixed the hugger and gave the circler half its win back: the orbit bot is met at 4-6 m (he walks
in through the tracked part), where its lead is 12-15 degrees. Cycle 9: a cap that depends on range (10 degrees
inside 3.5 m, 30 beyond).

## Cycle 9 (04:58-05:05, commit 5f0a7ba93): the lead cap by range

c8 duel (`n38-c8-servo.json`): duel 67.1 s, taken 82, 1 death; humanduel 90.6 s, taken 297, 7 deaths.
c9 flank (`n38-c9flank-servo.json`): hug 0/2 (542, 10 deaths), orbit **2/2** at 223 s (327, 5), kite 1/2 at 238 s.
The circler across c7/c8/c9 went 0/2 -> 1/2 -> 2/2 with deaths 9 -> 5 -> 5, and c9 equals c7 beyond 3.5 m: two seeds
are too few to rank these. An A/B on new seeds (3-6, orbit only) of c9 against the c8 cap follows.

c9 duel (`n38-c9-servo.json`): duel 64.8 s, taken 74, 0 deaths (= c7); humanduel 90.6 s, taken 297, 7 deaths (= c8).

Orbit A/B on new seeds 3-6 (`build/bosses/n38-c9orbit`, `n38-c8orbit`; the c8 cap set in the snapshot only):

| cap | downed | ttk | taken | deaths |
|---|---|---|---|---|
| c9 (10 deg inside 3.5 m, 30 beyond) | 2/4 | 224.8 s | 360 | 12 |
| c8 (10 deg everywhere) | 2/4 | 197.3 s | 291 | 9 |

Read: the same win rate, but under the c9 cap the circler pays more (3 lives a fight against 2.25) and takes
longer, so c9 stays. Over seeds 1-6 the circler downs him in 4 of 6 fights, each at 215-235 s of the 240 s the
harness allows and at about 3 lives a fight; on the base it ran out the clock at 2.5 lives a fight (seeds 1-2 only).
I read that as "circling is the slow, expensive way", not an exploit win, but it is weaker than the base's 0/2 and
I say so in the report.

## Cycle 10 (05:40-05:55): the pad that strikes glints at the lock (gap 1)

Looked at a tell sheet of the final fight at 32 px/m (`gtai-masters/n38/servo/tells_zones_off_32.png`, one frame at
75 % of each blow's tell, zones off). What reads: the spin and the vault (violet rims, pads wide or tucked), the slam
(pads up), the visor flare at the lock. What does not: the swipe, the thrust and the led dash look alike at a glance
(one pad drawn out), and nothing on the body says WHEN to parry or WHICH pad comes, which the zone's thick lock
outline used to say. Built (render only): from the lock of a parryable blow the rim of its leading pad glints cream,
growing to the blow (`ServoPad.glint`; the dash: both pads). Violet = move, cream = parry this pad. Seen at 64 px/m
(`pad_tells_glint_violet_64.png`): the swipe's right pad rimmed cream while the visor flares; the spin's two violet
rims. Tests: `test_servo_pad_tells` (2).

## Cycle 11 (05:55-06:10): what he throws at a circler, and the pivot leaves his back to the snap blows

Design idea: against the circling bot his two most-picked quick blows never land (swipe 0/97, thrust 0/28 on seeds
3-6), so his variety there is wasted picks; make them rarer as the orbit habit rises and lean on the vault, which
lands. Found on the way: `--changed` ran the whole boss suite (6493 tests) and `test_boss_turn_behind` failed for
Servo (4/12 picks answer a Rivet behind, want >= 7): the c2 pivot whipped him round before his snap blows could
answer. Fix: the pivot fires at the flank only (`read.behind` -> no pivot), 10/12. The other 3 failures are the
known city tests (native DLLs).

c11 orbit, seeds 1-6 (`n38-c11orbit-servo.json`): **1/6 downed** (197.6 s), taken 366, 18 deaths (3 a fight).
c9 on the same seeds: 4/6 downed, about 2.8 deaths a fight. The circler is answered by his own moves again.

c11 hug and kite (`n38-c11flank-servo.json`, seeds 1-2): hug 1/2 at 203 s (572 taken, 10 deaths), kite **0/2** (328,
6 deaths). c11 duel bots (seeds 1-2 only: the seed-3 runs died with the batch's shell, no feel file written;
`build/bosses/n38-c11`): duel 64.6 s, taken 72, 0 deaths; humanduel 84.7 s, taken 232, 4 deaths (c9 on seeds 1-2:
86.5 s, 258, 4). Answer telemetry over those 4 fights: 27 parries rocked him, 33 breaths of which 28 were caught by
a close hit, 94 locks led Rivet's motion, 7 pivots, 1 tell dropped.

## Close-out (06:40-07:15)

- Final films (cycle 11 build): `gtai-masters/n38/servo/final_full_fight_humanduel_32.mp4` (seed 1, to his defeat,
  zones off) and `orbit_before_after_32.mp4` (base | final, seed 1 circler). `frames.json` lists every keeper.
- Scenarios: 71 of 71 pass (no digest moved; everything is under `--boss-brain` or render only).
- Full unit suite: 6543 passed, 3 failed, 2 skipped. The 3 are the known city tests (`test_city_cop_fire`
  told-rounds parity, `test_city_police_run` x2): the slot's native DLLs are older than `native/` (common.md).
- Snapshots used for measuring (`%TEMP%/gtai-n38s*`) removed at the end.
- REPORT.md: the harness refused to let me write it; the report is my final message.

## After the close-out (07:10-07:30): more seeds for the human bot

The seed-3 duel runs lost with the c11 batch, rerun alone (`build/bosses/n38-c11s3`): c11 over seeds 1-3 is duel
64.7 s, taken 74, 0 deaths; humanduel 89.4 s, 280, 7 deaths (= cycle 9). And seeds 4-6 of the human bot on the final
build and on the true base (`4b54d4c75`, a snapshot): base 81.4 s, taken 230, 5 deaths; final 80.5 s, taken 178,
3 deaths. Over six seeds the human bot dies 9 times on the base and 10 times on the final build, in 81 s against
85 s: the fight is about as hard for a sloppy player as before. The three-seed reads along the night (4 -> 7 deaths)
were mostly seed noise; the n37 report's call for 5-6 seeds was right. Also a 27 s close take
(`final_close_humanduel_64.mp4`).

More seeds for the exploits (07:30-07:46; true base `4b54d4c75` in a snapshot): base orbit seeds 3-6 2/4 downed
(8 deaths), so over six seeds the base loses to the circler 2/6 with 13 deaths, the final 1/6 with 18. Hug seeds
3-4: base 2/2 (6 deaths), final 1/2 (9 deaths); over four seeds base 4/4 with 12 deaths, final 2/4 with 19. The
exploits pay more than on the base and win less often; two-seed reads along the night were noise-prone.

## Cycle 12 (07:50-08:02): three wind-ups a player can tell apart (director's top item)

Design idea: give each a shape word a player can learn: the swipe COILS (the body twists away from the pad that
will strike and that pad swings wide; the twist snapping back is the swing), the thrust DRAWS BACK (pad straight back
at his side, body leaning back), the led dash TUCKS (both pads in tight, body leaning into the lane). Render only
(`ServoStrike.turn`, `reach`, `lean`; `ServoRig._lean` asks it). First try pulled the thrust's pad inward as before:
the film showed it vanishing under his body, so it now stays out at his side in front of the wing. Seen in the same
fight at the same ticks, base build | this one (`gtai-masters/n38/servo/windups_before_after_32.png`, seed 1, 80 % of
each tell): before, the dash and the swipe were the same two-pads-apart shape and the thrust's pad was hidden; after,
the dash is a compact block with both pads at its head, the swipe a twisted body with one pad far out, the thrust a
pad cocked back at his side. Tests: `test_servo_windups` (3).

## Cycle 13 (08:01-08:12): the hop and the drone drop tell where they land (director's second item)

Design idea: keep one vocabulary for "something will come down there": his visor's vermilion scan line, which the
swarm calls already use. A hop, the bay hop and the vault now draw it from him to the landing point, firming through
the crouch (the vault's only once its landing is placed at the lock). For the drones: the parcel falls straight
down under the drone, so the drone is the spot; what was missing is WHEN, so a carrying drone's latch light blinks
vermilion through the last 0.4 s of its hover and holds for the last 8 ticks. Seen (`hop_landing_line_32.png`, the
kite bot in rush hour, seed 1): the hop's violet rims plus the line to its landing; the latch did not land in a
sampled frame (a 24-tick window), so it is pinned by `test_servo_glint` and its radius raised 0.14 -> 0.24 m.
Rejected: a shadow growing at the landing point before he is over it (nothing casts it).

## Second close (08:14-08:37)

Changed tests 637 passed, 0 failed; scenarios 71/71; full lint 22/22 (in the c13 commit hook). Final full fight
refilmed with the c12-c13 tells (`final_full_fight_humanduel_32.mp4`), `frames.json` updated (9 takes). The sim has
not changed since cycle 11 (cycles 12-13 are render only), so the cycle 11 numbers are the final ones.

