# n37 KRUMP journal (lane: General Krump, branch n37-krump, slot gtai-wt/n37-krump)

Brief: `C:\Users\kazda\kiro\gtai-n37\briefs\common.md` + `krump.md`. Run ends 10:00 on 2026-12-11; start nothing new after 09:15.
Clock: use PowerShell `Get-Date` or bash `date` (both agree). Godot runs here are fast (a 180 s fight ~35 s headless, a 640-tick film ~1 min).

## How I run things (resume here)

```
cd C:/Users/kazda/kiro/gtai-wt/n37-krump
export GODOT_BIN="C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe"
source C:/Users/kazda/kiro/gtai-cap/gov/env.sh
export APPDATA="C:/Users/kazda/kiro/gtai-wt/n37-krump/build/appdata"     # films only
# numbers (one bot group per call):
node tools/bosses/numbers.mjs --boss=krump --bots=humanduel,duel --seeds=1-3 --quit=10800 --out=build/bosses/<label>-a \
  --game-flag=--boss-brain=on --game-flag=--duel-kit=on --game-flag=--stance=on --feel-out=evidence/bosses/n37-<label>-krump.json --label=n37-<label>
# film (arena shot; the extra --bot=boss overrides the shot's reel bot). "UNVERIFIABLE: rivet off screen" is fine, stills exist:
F="--boss=krump --bot=boss --boss-brain=on --duel-kit=on --stance=on --boss-cam"
node tools/film/film.mjs arena --out=build/film/<name> --ticks=640 --ppm=64 --lock=off --seed=1 --stills=388-420,566-614 -- $F --bot-style=kite
#   before side: add --rev=df26dcc87 --native=donor ; last stand: add --phase=3 ; human bot: --bot-style=duel --bot-human ; max 240 stills
# strips of crops that follow the boss (the probe's own `screen` for the boss is wrong; strip.py maps pos through cam, y x 0.819):
python -I build/strip.py <out.png> <box px> before=<film dir> after=<film dir> <a-b:step>      # PPM env for non-64
```
`build/strip.py` is git-ignored scratch; rewrite it from this note if lost (crop box round `ppm*x+cam_x, ppm*0.819*y+cam_y`).

## Baseline (22:00-22:15, base df26dcc87, flags brain+duel-kit+stance, cap 180 s)

| bot | downed | ttk s | taken | deaths | picks/min | entropy | dead <0.5/0.5-1/1-2/>=2 |
|---|---|---|---|---|---|---|---|
| humanduel (s1-3) | 3/3 | 90.8 | 321.9 | 9 | 36 | 2.965 | 90/44/38/0 |
| duel (s1-3) | 3/3 | 54.2 | 10.9 | 0 | 37.7 | 2.677 | 56/32/20/0 |
| orbit (s1-2) | 0/2 | - | 220 | 9 | 24.4 | 2.48 | 62/29/85/1 |
| hug (s1-2) | 0/2 | - | 294 | 10 | 28.6 | 2.445 | 100/46/68/1 |
| kite (s1-2) | see cycle 1 | | | | | | (seed 2 ran while I edited: 20 script errors, re-run) |

humanduel hit rates (what lands on a person): sidearm 4/4, sabre_lunge 7/12, fist_jab 21/38, backhand 8/15, megaphone 6/12, airstrike 2/4,
fist_cross 8/18, sabre_back 7/16, stomp 6/20, shield_charge 1/4, sabre_cut 3/15. Perfect duel bot: jab 8/36, everything heavy 0.
Files: `evidence/bosses/n37-base-krump.json`, `build/bosses/n37-base-a|b/`.

## What I saw in the first films (22:10)

- The suit: no shadow at all, legs cycling at 0.55 m a frame under a sheet whose stride at 8 m a cell is 1.3 m a frame (measured from the
  sheet's contact frames), so the legs ran 2.4x too fast for the ground; the jet dash (17 m/s) slid the walk pose with frames flipping every
  2 ticks; the medal shield was a 1.36 m disc at leg height that hid his feet whenever he faced the camera.
- The general: the sergeant sheet's soles sit at 0.975 of the cell, the view anchored it at 0.86, so he stood 0.4 m "below" his own position;
  he is a green cop with a shotgun and a drawn line for a sabre (the worst visual thing in the fight; art is cycle >= 02:00).
- Against the kite bot the suit almost never walks: dash, stand and blow, dash.

## Cycle 1 (22:00-22:40) grounding, both bodies: commit "bosses(krump): he stands on the floor"

- Built `KrumpGait` (meter in `KrumpMoves`, view reads it), `KrumpFloor` (shadow, dust, marks, jets), rewired `KrumpBodyView` (body is a
  child node under the gait's transform: bob, lift, lean, plant squash). krump.json `gait` + schema. Tests: `test_krump_gait.gd` (9).
- Grounding number (kite, seeds 1-2, same fights judged both ways): share of moving ticks whose pose explains the travel 0 % -> 100 %
  (was: every tick a walk at 0.55 m a frame under a 1.3 m stride, dashes walked at 31 frames/s); metres of ground per leg cycle 1.98 -> 4.2-4.3
  against 5.2 drawn (the rest is the shorter sideways step, side_k 0.6). 34-43 air phases a fight (jet dashes and charges).
  The number is true by construction once the stride is matched; the frames are the proof.
- Frames (64 px/m, kite seed 1): the dash now shows two amber jets, an amber wash on the floor, the shadow under him and a dust ring with
  skid streaks where he lands; before it was the standing sprite translated. Feet visible because the shield moved to his arm.
  General: soles now on his shadow (was 0.4 m under his position).
- Not judged yet at normal speed by eye beyond strips; mp4 pair saved: `gtai-masters/n37/krump/c1_grounding_suit_before_after.mp4`.
- Sim untouched: scenarios --changed 5/5 ok, unit --changed 37 ok, kite baseline re-run after the edit matches the afterd3 row (0/2, 249, 11).
- Lint: gdformat/gdlint clean, debt ok (gait at exactly 200 lines).
- Next: cycle 2 = why the human bot dies (per-blow hp and deaths per phase in KrumpHook telemetry), then tempo (pressure and breath).

## Cycle 2 (22:40-23:35) why a person dies, and the answers: commit "bosses(krump): a person can read him"

Tools made: `KrumpHook` telemetry `boss_krump.hp_by` ("phase:blow" -> hp), `deaths_by`, `death_chains` (the blows of the last 6 s before each
death). `node build/probe.js <numbers out dir> <bot> <a-b>` prints them (scratch; rewrite from the telemetry keys if lost).
Seeds are noisy (one change reshuffles every fight: 126..461 hp taken per fight on 5 seeds), so decisions were taken on 10 seeds.

Found (premises checked in code, not in the brief):
1. The lunge's "parry timing" is not the lunge, it is the duel BOT: `BossBotDuel.guards` raises the guard on the first ACTIVE tick of a
   charge, the parry window is 8 ticks, the lunge travelled up to 24. Not fixed in the bot (shared yardstick, four lanes measure with it);
   the lunge became a fencer's lunge instead (2.5-5 m, 30 m/s, <= 8 ticks of travel: "parry the launch"). 58 % -> 36-42 % on the human bot.
2. On foot he threw the SUIT's reactions (fist_jab, megaphone, shield charge): `BossReactions` is built once from the boss row. Swapped at the eject.
3. One fight in five on the new RNG course never ended: he ejects 3.4 m behind the suit whatever is there, and landed behind the parade wall.
   `KrumpLanding` (also possible on the base).
4. The backhand's second beat hit a Rivet the first had hit (25 hp from one quick tell). Skipped now.
5. The stomp (0.2 s window) could not be rolled. 0.05 s now: roll on the slam.
6. The human bot's floor: it does not read 30 % of tells at all, so intake ~ 0.3 x everything thrown. Only rhythm moves that: `KrumpTempo`
   (burst, breath, gloat after a heavy hit or a kill, a heavy blow is the last beat of its burst, per-phase rows = an arc).

humanduel, 10 seeds: baseline-equivalent probe (5 seeds) 306 hp / fight, 11 deaths in 5 -> tempo+landing+lunge+stomp 228 hp, 16 deaths in 10
-> + arc and heavy-ends-burst: 158 hp, 9 deaths in 10, ttk 66.9 s, 10/10 downed. Picks/min 36 -> 30.6; calm stretches >= 2 s: 0 -> 30 of 369.
Per blow landed/tried (10 seeds): jab 33/85, cross 11/38, backhand 21/45, stomp 11/49, megaphone 6/12, charge 3/9, airstrike 0/9,
lunge 9/25, sabre_back 12/29, sabre_cut 10/22, sidearm 12/13 (mostly blocked chips).
Not done / open: the perfect duel bot still takes ~11 hp (it parries or blocks everything it is told; a readable mix-up cannot cost a perfect
reader, only chip can). Body language (`KrumpPose`) is in but only judged on stills.
Cycle-2 set (`evidence/bosses/n37-c2-krump.json`): humanduel s1-3 3/3, 77.1 s, taken 217, deaths 4 (base 9); duel 3/3, 59.8 s, taken 11, 0;
orbit 0/2 taken 128 deaths 8 (9); hug 0/2 226, 7 (10); kite 0/2 157, 8 (11). The shooters die of their own rounds off the medal (3 hp each,
chains of 6-9 `krump_medal`), not of his blows; against them the tempo made him passive (13 picks/min, idle 63 %): next = no breath for a far Rivet.
Unit --changed: all green except `test_city_cop_fire` / `test_city_police_run` (3 cases, "Out of bounds get index 6 on PackedInt32Array" in the
native-vs-reference path): the slot's DLLs are older than the last native/ commit, not mine (noted once, as the brief says). Scenarios --changed 6/6.
Feel telemetry note: `instant n 0` in this set is an artifact (the reactions object is replaced at the eject and its counters start again).

## Cycle 3 (23:45-...) the last stand as a fencing bout, the eject as a moment, blows you can see

State when this was written: cycle 2 committed (f29eec9ee). Uncommitted and APPLIED in the tree: `KrumpFence` (dodge moved into it, parry,
footwork; krump.json `fence`), tempo `far_m` + shots end a breath, lunge cooldown 5 s, last_stand hp_below 0.27, test_krump_fence.gd.
Prepared but NOT applied (scratch patch scripts in build/, re-create from this note if lost):
- `build/patch_eject.py`: eject moment (growing shudder, amber joint sparks, dome burst, trail lines, landing dust, sagging smoking wreck) + `build/test_krump_eject.gd`.
- `build/patch_blow.py`: the suit's arm sweep through a cone blow (`KrumpDraw.swing`), cream flash on him for 3 frames after a hit.
Art: brief for the Opus sub-agent is at scratchpad `krump_art_brief.md` (walk sheet + fence sheet for the general, pipeline of
`gtai-art/foes-n26/mulroney`); spawn at 02:00, cap 12 images, results to `gtai-masters/n37/krump/art/`.
First fence measurement (10 seeds, before the retune): parries 0-2 a fight, steps 2-17: the last stand lasted 10-15 s (20 % of 320 hp), and it
cost the human bot MORE (last-stand hp 402 -> 521 over 10 fights, deaths there 3 -> 5): a parried swing is a whiff and the lunge punishes whiffs.
Retune under test: lunge cooldown 3 -> 5 s, last stand from 27 % hp.

00:30 update (cycle 3 still open, nothing committed since f29eec9ee; ALL patches above are now applied in the tree):
- BUG found twice on film (`build/film/c3-eject`, perfect duel bot, 15 s with the general at 72 hp): he stands in the strip BEHIND the parade wall
  (y ~6.4) and Rivet cannot reach him. Cause: `ArenaStage._collide_hostiles` pushes a body out the NEAREST side of a box, so a dash, charge, hop
  or lunge (0.28-0.5 m a tick) goes through the 1.x m wall; and a suit standing in the wall band ejected him behind it. Fix (mine, no shared edit):
  `KrumpLanding.stopped` (KrumpHook: a step over 0.2 m that crosses a box is undone) and `KrumpLanding.pick` now wants sight of Rivet or the
  floor's middle. This also explains the two 150 s+ fights in each 10-seed run.
- `seen.shooting` (RivetRead, `arena.gun.shots_fired`) never fires for the bots' shots (cut_short 0 against kite and orbit): the breath is ended by
  rounds off the medal instead (`shield.reflected` rising), in KrumpMoves.
- Tuning now under test (c3d): hurt_end 4/4/3 (a breath is a real turn: 3-4 hits), last stand = counter-fencer (burst 1-2, breath 1.5-2.2 s,
  lunge weight 0.6 so it comes as a punish of a whiff / reload / roll end, cooldown 5 s), general gap 0.45, last stand from 27 % hp,
  a 50-tick "draw" beat after the eject before his first blow.
- c3c numbers before these fixes (10 seeds humanduel): 9/10, 173 hp, 11 deaths (8 in the last stand; 2 fights were wall stalls).
- Film tool note: movie frame != tick (hit-stop adds frames); `build/strip.py` maps through probe.json `frame` and pulls frames from arena.mp4.

00:55 THE SPIRAL, found by trace (seed 10, humanduel): Rivet respawns at the HUB, which is a strip behind the parade wall (y ~6.1, the wall face
at y ~7.75). The duel bot slides along the wall and never finds a gap while the boss follows it on the other side; Krump's zones ignore cover,
so he cuts, jabs and (before `stopped`) lunges through the wall for 60-70 s until the next death. The "general behind the wall" stall was the
same strip from the other side. This is `krump.md`'s open item "a respawn that feeds the spiral", and probably not Krump-only (every boss zone
ignores cover; noted for the director, not touched in shared code).
Mine: `KrumpSight` (no blow starts while `seen.los_blocked` except airstrike and megaphone; after 60 ticks out of sight he falls back toward the
floor's middle, `sight.home` = BossHook.origin, facing Rivet), `KrumpLanding.stopped` (fast steps do not cross boxes; a body that starts
inside a box is left to the stage's push-out, or he froze in the wreck's corner), `KrumpLanding.pick` last resort = 2.5 m past Rivet.
Run c3e (before KrumpSight): 9/10, 149 hp, 9 deaths, 76 s. c3f (with it) is running.

01:27 c3k (the cycle-3 build, 10 seeds humanduel): 9/10 downed, ttk 64.8 s, 121 hp a fight, 9 deaths in 10 (6 of them in the last stand: he
arrives there hurt, no repair in a boss fight), picks 23.8/min, calm >= 2 s: 53 of 323. Seed 8 ends at the cap with him at 4 % (1 death): not looked at.
What it took after the 00:55 note: `KrumpSight.route` + `KrumpMoves.threat_away` (the bots are shown the way out of the hub; first version
picked the nearest blocking box and flipped between two; second sent Rivet at a crate through the wall; third = an end that sees the middle and
that no OTHER box hides), hook order bug (`_moves` nil in `_find`, 10 script errors, one whole 10-seed run lost: run ONE seed after any hook edit).
Fence telemetry per fight: parries 2-5, steps 4-9 (the footwork is rarely on: he is in a blow, a breath or beyond 4.5 m most of the time).

01:37 cycle-3 set (`evidence/bosses/n37-c3-krump.json`): humanduel s1-3 3/3, 71.4 s, 160 hp, 4 deaths; duel 3/3, 54.6 s, 10 hp, 0;
kite 0/2, 162 hp from his blows, 12 deaths; orbit 0/2, 175, 12; hug 2/2 in 156 s, 192, 5. The shooters now come out of the hub and die MORE:
818 of the kite bot's hp in 2 fights are its own rounds off the medal (3 hp each, 2.5 a second), 215 his blows. Next: a cap on returned rounds.
unit --changed 337 passed 0 failed; scenarios --changed 6/6.

## Cycle 4 (01:40-...) he fights on the floor, not in its corners: rounds off the medal, routes round cover

Committed before this: a42222de5 (cycle 3). In the tree now, uncommitted, all applied:
- `KrumpShield`: one returned round per `return_every_s` 0.8, the rest ring off and are gone (`swallowed`); both end a breath.
- `KrumpSight`: `route` goes by box CORNERS (strict: he can walk to it in a line and the goal is in sight from it; only if none, a corner whose
  own box hides the goal); `home_way` = his own way to the middle round cover (he sat against his own wreck for the rest of a perfect-bot fight);
  `_off_the_edge` + `inner` (he keeps 4 m inside the floor: BossBot will not stand within 3 m of the edge, so a boss on it could not be hit,
  and a duel wants room on every side).
- `KrumpLanding.hidden`: he does not land up the screen inside the wreck's picture.
- stance `most` 40 -> 50, breath `hurt_end` 3 in the suit (c4 first run: humanduel 10/10 in 54.9 s, 128 hp, 7 deaths: short, he was broken 4 times a fight).
Art: the Opus sub-agent was started at 02:00 (general walk sheet + fence sheet, round folder `gtai-art/n37-krump`, results to
`gtai-masters/n37/krump/art/`); I am notified when it ends. Integration plan: `MAN_SHEET` -> the new sheet under
`project/features/bosses/krump/art/`, no olive tint on it, fence sheet rows by state (en garde idle, cut in a cut's tell/active, lunge in the
lunge's active, parry while `fence.covered()`), film at 64 px/m before deciding (a sheet lands only if it looks better in the filmed fight).
Lesson kept: after ANY edit of krump_hook.gd or a class it calls every tick, run ONE seed and grep SCRIPT ERROR before a 10-seed chain;
trace stalls with a temporary `Log.info("bosses", "TRACE ...")` in the hook (copy the hook to build/krump_hook.keep first, restore after).

02:30 cycle-4 set (`evidence/bosses/n37-c4-krump.json`), 10 seeds humanduel: 10/10 downed, 55.2 s, 131 hp a fight, 9 deaths in 10 (6 in the
barrage, stomp 17/46 is the top killer; 3 in the last stand), picks 31.7/min. Seeds 1-3: humanduel 3/3, 53.0 s, 169 hp, 3 deaths; duel 3/3,
64.9 s, 11 hp, 0; kite 0/2, 210 hp, 8 deaths; orbit 0/2, 214, 7; hug 2/2 in 154 s, 219, 4. No stall in any of the 19 fights.
unit --changed 341 passed 0 failed, scenarios --changed 6/6.
Target revised (mine to revise): 70-110 s was written for a fight with walks back from the hub and through-the-wall stalls in it; with those
gone a human-bot fight is 50-65 s of continuous duel with about one death. Not answered with more health.
The art agent finished (25 min, 5 of 12 images): `gtai-masters/n37/krump/art/krump_general_walk.png` (770x768, good) and
`krump_general_fence_wide308.png` (1540x768: en garde / cut / lunge / parry, cells 308 wide so the lunge is not shrunk; the 154-wide
`krump_general_fence.png` shrinks the lunge to 60 % and is NOT to be used). Integration is prepared, not applied: `build/krump_general.gd`,
`build/patch_general.py`, `build/test_krump_general.gd` (class KrumpGeneral: `row()` picks the fence pose from the fight, `draw()`).

## Session 2 (06:30-, resumed after the first session died on a rate limit at ~02:40)

## Cycle 5 (02:00-06:50, across both sessions) the general is the general: commit "bosses(krump): the general fences in his own body"

- Found applied in the tree: `KrumpGeneral` (walk sheet + 308-wide fence sheet, `row()` picks en garde / cut / lunge / parry from the
  fight, the lunge held 14 ticks into its recovery = the punish window), `KrumpBodyView` wired to it (white tint on foot, his own sheets
  carry the colour), `KrumpDraw.sabre` reduced to the marks round the drawn blade (cut sweep, parry sparks, pistol lane). The shipped fence
  sheet is byte-identical to `gtai-masters/n37/krump/art/krump_general_fence_wide308.png` (md5 checked), not the 154-wide one.
- Done now: 5 provenance lines in `steam/ai-provenance/2026-12.jsonl` (2 shipped sheets, 3 unshipped takes; 5 of the 12-image cap),
  `_draw_body` split (`_draw_general`, gd-size 44 > 40), body view back to 200 lines (debt ratchet), krump.md Body section, DECISION line.
- Film before (ea8113987) | after, last stand, human bot, seed 2, 64 px/m, 1500 ticks (`build/film/c5-gen-before|after`): before he is a
  green riot cop with a shotgun on his back and a white line drawn over him for a sabre; after he is a stout general with cap, walrus
  moustache, gold epaulettes and medals, the blade in his hand, en garde with it pointed at Rivet between blows, and the cut and lunge
  read as poses. Size: about Rivet's height (same 3.6 m cell as the sergeant), so the duel stays at Rivet's scale. Sim unchanged (same kill
  tick 1056 both sides). It is better: landed. Takes: `gtai-masters/n37/krump/c5_general_before_after.mp4`, `c5_general_*_64.png`.
- Not perfect: the back-facing en garde pose holds the blade out sideways at shoulder height, which reads a little stiff; the walk sheet's
  passing frames are near copies in the back band. Owner's eye.
- unit --changed 346 passed 0 failed; lint 22/22 after the two fixes above.

## Cycle 6 (06:50-07:10) the held beat: commit "bosses(krump): the general holds a cut and makes you wait"

- Premise checked in code: `BossBotDuel.guards` raises the guard at `eta <= PARRY_EARLY` (5 ticks) off `f.tell_left()`, and the parry
  window is 8 ticks (stance.json). So a perfect reader parries every sabre blow by the clock; a tell that stands still at 5 ticks left
  for longer than 8 ticks turns its parry into a block (chip), while a player who holds the guard blocks and one who waits parries.
- Built `KrumpBeat` (new file; fence owns it: `fence.beat`, ticked in `KrumpFence.step`, hashed only when on), krump.json `fence.beat`
  + schema, the glint in `KrumpDraw.sabre`, `test_krump_beat.gd` (5: exact +15 ticks for hold_s 0.25, never at p 0, never for a blow
  outside ids, off without a row, learning up/down/clamped). One-line hook in `KrumpMoves.phase_entered` (`fence.setup(..., _rngs)`).
- humanduel 10 seeds (`build/bosses/c6-h10`): 10/10, 55.3 s, 133 hp a fight, 8 deaths (c4b: 55.2 s, 131, 9). Last-stand hp over 10
  fights 232 -> 262, deaths there 3 -> 2. 26 held cuts, 16 cost the bot hp.
- duel (perfect) 5 seeds (`build/bosses/c6-d5`): 5/5, 66.6 s, 18 hp a fight (seeds 1-3: 18; c4b 11). 18 held, 18 cost it chip.
- Film (`build/film/c6-beat`, seed 2, last stand, human bot, 64 px/m; holds at fight ticks 82, 172, 467, 772 found with a temporary
  TRACE line, removed): t84-96 he stands en garde, blade levelled at Rivet, the cream glint on the tip, the tell zone held, then the cut
  falls at t100 and the block star bursts. It reads as a held breath before a cut. Still: `gtai-masters/n37/krump/c6_held_beat_64.png`.

## Cycle 7 (07:05-07:35) two ideas tried and dropped: commit "bosses(krump): the held beat by phase"

- Hug, current build (`build/bosses/c7-hug0`, seeds 1-2): 2/2 downed in 156 s, 239 hp a fight, 5 deaths. The brief wants hug not to win.
  Premise I had (the hug bot sits at the general's back in the last stand) was WRONG: a trace (temporary TRACE line, removed) shows it
  at 1.6 m in FRONT of him (`behind` false in 59 of 60 samples): it shoots point blank and rolls his cuts (8 of 11 rolled). I built a
  volte anyway first (`KrumpFence.volte`: glued to his back 0.4 s -> the dodge hop, turning to face) with 3 tests: 0 voltes in both hug
  fights, numbers identical. REVERTED file by file (test kept in `build/test_krump_volte.gd.reverted`). Hug still wins at 156 s: open.
- Full human-bot fight filmed at 32 px/m (`build/film/c7-full`, seed 1, 55 s, kill at tick 3309), contact sheets every 0.75 s: the suit
  fights 10 s pinned at the parade wall (top edge) early on, the general's bout ends near the floor's bottom edge; the tell zones are
  vermilion, the stomp and airstrike rings purple (framework colour, not mine).
- The held beat for the suit's jab and cross (krump.json `beat` now one row per phase id, set in `KrumpMoves._tempo_for`; the suit's
  fist glints through `KrumpDraw.glint`): perfect bot 18 -> 22 hp a fight (5 seeds), but the human bot 133 -> 143, deaths 8 -> 9,
  parade jab hp 182 -> 206 over 10 fights. It cost the person more than the clock-reader: the human bot's parry is also timed off the
  tell, just late. Suit rows DROPPED; the per-phase table and the suit's glint stay (data-only, off). With only the last-stand row the
  fights are identical to cycle 6 (humanduel s1-3 taken 212/126/167 both).
- New test: every beat row names only parryable, blockable quick blows thrown in that phase.
- 07:35 tried and reverted (not committed): the stomp's aftershock (`KrumpQuake`, a second kick 0.27 s into the recovery within 3.2 m,
  10 hp, on a Rivet the slam missed who is not rolling, a wider dust ring in the view). Hug seed 1: it landed 2 times in the whole fight
  (most of the hug bot's rolls go out of the ring), the hug bot still downed him (155 s). It does not answer the hug; and the stomp is
  already the human bot's top killer, so I did not keep a change that can only add to it. File kept at `build/krump_quake.gd.reverted`.
- Measured: the general's new walk sheet against the old one, same method (side-view foot band at contact minus passing): 1.25 m vs
  1.24 m, so `gait.general.stride_m` 0.68 still matches the drawn stride (1 %); no gait change needed for the new body.
- 07:40 close-out begins (early: the hug win needs a new answer I could not find in a safe 40 minutes; see REPORT).

## Cycle 8 (07:40-08:05) with the brain off he is the base fight again: commit "bosses(krump): the duel's changes stay in the duel"

- Found while writing the report: the night's edits to Krump's bosses.json row (lunge active/cooldown/max/speed/range/weight, stomp
  active 0.2 -> 0.05, last stand from 0.2 -> 0.27 hp) and four code changes (echo skipped after a landed first beat, one returned
  round a beat, `KrumpLanding.stopped`/`pick`, the route shown to the bot) acted with `--boss-brain` OFF too. No scenario fights Krump,
  so the digests never showed it. Proof: a brain-off fight (duel bot, seed 1, `--no-movie` film probe) at HEAD 65127ca79 left the base's
  path at tick 418.
- Fix: bosses.json row back to the base values; the n37 values live in krump.json `duel_rows` and are laid over his fight's spec at each
  phase entry under the brain (`KrumpDuelRows`, re-parsed through `BossAttack.from_row`, idempotent); echo, shield, landing and route
  gated on `f.brain`. Brain-off fight now identical to the base for all 4671 compared ticks (`build/cmp_probe.py`); brain-on fights
  identical to the final gauge (humanduel and duel seeds 1-3 same numbers to the decimal). Left: `stance.most` 40 -> 50 still in
  bosses.json (read only with `--stance`, at enrol before the brain exists): a brain-off + stance-on Krump differs. Noted, not fixed.
- Tests: `test_krump_duel_rows.gd` (3), brain-off cases added to `test_krump_echo` and `test_krump_shield`. unit --changed 357/0.

## Close-out (08:05-08:30)

- Final feel gauge (`evidence/bosses/n37-final-krump.json`, label n37-final, commit 3a4a9e12f behaviour): humanduel 3/3, 54.2 s, 168.3 hp,
  3 deaths; duel 3/3, 65.3 s, 18.3 hp, 0; orbit 0/2, 213.5, 7; hug 2/2 in 156 s, 238.5, 5; kite 0/2, 210, 8. No script errors.
- Full unit suite: 6286 passed, 3 failed, 2 skipped. The 3 are `test_city_cop_fire` (1) and `test_city_police_run` (2), "Out of bounds
  get index 6 on PackedInt32Array" in the native path: the slot's DLLs are older than the last native/ commit (noted in cycle 2, not mine).
- Scenarios: 71/71 passed. Lint: 22/22 over 3132 files.
- Takes: `gtai-masters/n37/krump/` with `frames.json` (best first: the final full human-bot fight, the general before | after, the last
  stand at 64 px/m with held beats, the held-beat strip, the suit's grounding before | after).
- The report is the lane's final message (the session's tool harness refused to write a report file; the director saves it as REPORT.md).
