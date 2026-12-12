# n38 KRUMP journal (lane: General Krump, branch n38-krump, slot gtai-wt/n38-krump)

Brief: `C:\Users\kazda\kiro\gtai-n38\briefs\common.md` + `krump.md`. Run ends 10:00 on 2026-12-12; start nothing new after 09:15.

## Design note (00:45, written after reading the code, before the first build; revised below once measured)

**The problem as I see it.** The last stand is a duel; the suit, two thirds of the fight, is not. Read in the code:
- Every suit blow locks its aim on the tell's FIRST tick. `aim_lock_s` equals `windup_s` for the jab (0.5/0.5), the cross
  (0.45/0.45), the backhand, the stomp (0.9/0.9) and the megaphone, and the led blows (backhand, megaphone, charge,
  airstrike) are locked at the pick anyway (`BossBrain.idle`: `f.locked = a.lead > 0`). Through the tell the body does
  not move (`BossFight._step_windup` never calls the moves). So the suit plants, freezes its aim, and throws the blow
  at the spot Rivet has left: gap 2 in its purest form. Nothing ever drops a blow; a whiff is stood through to the end
  of its recovery.
- Between blows the shared mover walks him straight at Rivet's present position at one speed (4.6 m/s) with a
  constant strafe: no weight, no cut-off, no change of pace. That is the "straight line at one speed" of the n37 report.
- With the zones off the suit's tells are a coil/lean offset (`KrumpPose`) on a placeholder sheet that has no attack
  pose at all: nothing in the body says jab vs backhand vs stomp.
- Defence: parrying a suit blow costs him 16 stance of 50, the same as anything else; there is no suit moment like the
  parried lunge.

**Candidates for gap 2 (the suit's body answering Rivet).**
1. Shorter tells. Rejected: the doctrine puts slowness in the movement before the blow, not in tell length.
2. A shared tracking layer. Rejected for this lane: the x-react lane owns that tonight; I keep to Krump's folder.
3. (chosen) A suit body of its own under the brain (`KrumpSuit`): a WEIGHTED walk (velocity eases in and out, so a
   turn is a curve and a stop a plant), a CUT-OFF (it walks at where Rivet will be, capped look-ahead), GEARS (stalk
   close, stride, surge on a Rivet getting away); and through a fist tell, before a later lock, it TRACKS and STEPS IN,
   and DROPS the blow when Rivet has got clear, instead of whiffing and standing. The lock moves later only on the
   quick fists (jab 0.25 s, cross 0.22 s before they land), so the d8 rule holds and a person still has a fixed beat.
   The stomp keeps its long fixed tell for now: it is already the human bot's top killer.

**Gap 1 next (body tells):** a generated suit sheet with walk and attack poses (art sub-agent started 00:40, cap 10),
and every Krump-drawn floor mark asks `BossTellView.zones_shown()`.
**Gap 4 next:** a suit moment for perfect defence, modelled on the parried lunge (candidates: a parried cross knocks
the arm wide and staggers him; a roll timed through the stomp's slam overbalances him).
**Gun-hugger:** the general knocks a point-blank gun aside, triggered by Rivet's rounds as the arena sees them.

## How I run things (resume here)

```
cd C:/Users/kazda/kiro/gtai-wt/n38-krump
export GODOT_BIN="C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe"
source C:/Users/kazda/kiro/gtai-cap/gov/env.sh
# base numbers/films come from a clean detached checkout of 4b54d4c75 at build/base (caches copied in):
#   never edit the slot while a run of the SLOT is going (a run that starts later reads the edited files).
node tools/bosses/numbers.mjs --boss=krump --bots=humanduel,duel --seeds=1-3 --quit=10800 --out=build/bosses/<label>-a \
  --game-flag=--boss-brain=on --game-flag=--duel-kit=on --game-flag=--stance=on --feel-out=evidence/bosses/n38-<label>-krump.json --label=n38-<label>
```

## Cycle 1 (00:20-) the suit answers Rivet: weighted walk, cut-off, gears, tracked fist tells

- 00:20 first baseline started in the slot, stopped at seed 3: I had edited the slot while it ran (seed 2 runs may have read
  half-edited files). Re-run from the clean base checkout `build/base`.
- 01:20 baseline (`evidence/bosses/n38-base-krump.json`, base checkout 4b54d4c75, flags brain+duel-kit+stance, cap 180 s):
  humanduel s1-3 3/3, 53.2 s, 168.3 hp, 3 deaths, 32.7 picks/min, entropy 2.813, react 7 t, dead 36/27/30/1;
  duel s1-3 3/3, 65.3 s, 18.3 hp, 0 deaths, 30/min, 2.891, 8.2 t, dead 34/39/29/9. Identical to the n37 final gauge to the
  decimal, so the n37 final rows for orbit/hug/kite (213.5/238.5/210 taken, hug 2/2 downed in 156 s) are the base for those.
  Human bot per blow over 3 fights: stomp 143 hp (7/13 landed; in all 3 deaths), jab 130 (13/23), backhand 48, cross 36,
  last stand 69. Every death is in the barrage and ends on a stomp. Perfect bot: stomp 0/12, jab 3/25.
- Built (uncommitted yet): `KrumpSuit`, `KrumpStride`, `KrumpWindup`, krump.json `stride` (+ schema), duel_rows jab/cross
  `aim_lock_s`, `test_krump_suit.gd`.
- Premise found WRONG in my own design note: `bosses.json` has a top-level `aim_lock_at_windup: true` (owner d8 on the King):
  every boss's aim freezes at the tell's start and `aim_lock_s` is unused. So "tracks until the lock" needs a per-row opt-out:
  KrumpDuelRows now keeps a row's own `aim_lock_s` when krump.json's duel row names it (only the jab and the cross do).
- 00:45 the art sub-agent came back after 29 min with ALL THREE sheets on the first take each (3 of 10 images): walk
  (5x4, 288 px), moves (stomp, punch, sweep, bellow; 576x288 cells), hurt (stagger, coil, wreck with the dome open and
  empty). They are the target sheet's suit: olive plates, fringed epaulettes, rocket pods, the general in the dome, the
  megaphone on its bracket. Integrated at once as `KrumpSuitSheet` (pose by fight state: stomp tell = raised foot, fist
  tells = cocked fist, megaphone = bellow, blow = punch / sweep held 10 ticks into the recovery, stance break = stagger,
  wreck = the empty suit); the code-drawn cockpit and the olive tint are gone. Also built `KrumpTells` (zones off: no
  megaphone rings in the tell, no echo outline, shells as falling shells over a darkening ink shadow) and `KrumpDeflect`
  (the general bats a point-blank gun aside) and `KrumpReel` (data off for now).
- unit (all 18 krump test files): 127 passed, 0 failed.
- c1 numbers (`evidence/bosses/n38-c1-krump.json`): humanduel 3/3, 57.7 s, 164 hp, 4 deaths (s1: 2), 31.5/min, entropy 2.922,
  react 10.5 t; duel 3/3, 56.6 s, 19.4 hp, 0. No script errors. Within noise of the base, as expected for movement.
  BUT the new walk barely ran: stride telemetry says 0.9-2.0 s of stalk per fight, 0 stride, 0 surge. Premise check: the
  suit's IDLE time is mostly KrumpTempo's BREATH (`step_back`: back off and circle in a straight line at one speed), not
  the mover. So the breath now goes through the suit's weight too (`KrumpTempo.back_vel` + `KrumpStride.drive`).
- c1b (breath through the suit's weight; `build/c1b-krump.json`, not committed as evidence): humanduel 3/3, 53.4 s, 157 hp,
  3 deaths, entropy 2.796, react 8 t; duel 3/3, 58.2 s, 20.9 hp, 0. Suit telemetry per fight: breath 4-7 s, stalk 1-2 s.
  Conclusion on the premise: the suit spends most of its 35-40 s IN blows (about 22 blows of 1-2.5 s each); its walk is
  a few seconds. The "straight line" the owner saw is the dash and the breath; both now carry weight (the dash lands
  moving and brakes, the breath eases out and drifts).
- Film (`build/film/c1-before|c1-after48`, human bot seed 1, 48 px/m, zones off on both; masters
  `c1_suit_before_after_humanbot_s1.mp4` + stills): BEFORE the war-machine placeholder with a drawn bubble, the
  megaphone's vermilion rings marching across the floor during its tell (a zone the zones-off contract missed), no pose
  for any blow. AFTER the general's own suit; the megaphone tell is the general bellowing into the horn at the dome, the
  jab tell the cocked fist, then the punch thrown; the backhand is the sweep with the arm out; the stomp is the arms-wide,
  one-leg balance (from the back the raised foot is hidden, the arms read), then the slam with its dust ring. Each blow
  now has a silhouette you can tell apart at normal speed. Seen and not fixed: Rivet is drawn over the suit when he
  stands just north of it (draw order), and the fight still starts against the parade wall.
- unit: 127/127 krump tests; lint: gdformat/gdlint/json fixed (draw() had 6 args; krump.json floats); commit below.

## Cycle 2 (01:35-) perfect defence knocks the suit off balance; the gun-hugger meets the blade

Design idea: the parried lunge is the model (one committed blow, read and answered perfectly, opens a real window). The
suit's committed blows are the cross and the backhand (parryable) and the stomp (not parryable: the answer is a roll on
the slam). So: a parried cross / backhand or a slipped stomp makes the suit REEL (the stance break's DOWN state for
1.4 s, hits worth 1.5x, once per 6 s; `KrumpReel`, krump.json `stride.reel`). Rejected: more stance per parry (it only
shortens the time to the same break; it is not an event a player feels the moment he parries).

- c2a (reel on, any roll): humanduel 3/3, 51.8 s, 134 hp (base 168), 2 deaths (3), reels 2-3 a fight; duel 3/3, 48.8 s
  (base 65.3), 14.9 hp, reels 2-4. The perfect defender now wins FASTEST (48.8 vs the human bot's 51.8; at the base it
  was the slowest, 65.3 vs 53.2): gap 4's target, on bots.
  BUT hug s1-2: reels 5 and 11 a fight, ALL by roll: the hug bot spams rolls and its rolls cover the slam by chance;
  hug 2/2 downed in 147 s, 169.5 hp, 1.5 deaths (base 156 s, 238.5, 2.5). It rewarded roll spam. Fix: the roll that
  slips the stomp must begin `calm_s` 0.8 s or more after the roll before it (a read, not spam).
- Deflect: 0 in both hug fights. Premise check (stage order): `StageDriveBy.fire` makes the round, then `arena.step`
  flies it and lands it, THEN the hooks run; a point-blank round is out of the muzzle and into him inside that one tick,
  so the hook never sees it in flight. Changed: the trigger is the stage's shot count rising this tick with Rivet within
  3 m of his front (player and bots alike; it does not wait for the core lane's `seen.shooting` fix); the first
  point-blank round lands, then the blade bats the gun aside (jam 0.7 s, riposte). The in-flight check stays for rounds
  that are still out.
- c2b (calm roll + shot-count deflect): humanduel/duel identical to c2a (no roll was ever "spam" by 0.8 s there).
  hug s1-2: deflects 11 and 10 a fight now (was 0), the riposte cut lands 4/23 (the hug bot rolls it), but the roll reels
  are unchanged (5 and 11): the hug bot's rolls are spaced over 0.8 s and timed on the slam: by the numbers they are
  perfect reads. Where it stands: `hug` keeps "inside 2.5 m BEHIND the boss". Decision: the slipped stomp reels the suit
  only when Rivet is in FRONT of it (he rolled through the slam aimed at him); at his back the backhand is the answer.
- c2c (front rule): hug numbers identical again (5 / 11 roll reels): the hug bot is in FRONT of him when it rolls the slam
  (n37 found the same in the last stand). So by every rule I can write, the hug bot's stomp rolls ARE perfect reads.
  Kept the front rule (it is right for a person rolling about at his back) and accepted the hug result: 2/2 downed in
  147-152 s (base 156), 177.5 hp taken (238.5), 1.5 deaths (2.5). Owner call written for the report: a perfect-reading
  gun-hugger now beats the suit slightly faster than before; the alternative (no reel for a gun-holder) would make the
  reel a melee-only reward.
- Films (zones off; masters `c2_stomp_slipped_reel_*`, `c2_general_bats_gun_aside_*`): the stomp's tell is the huge
  raised sole aimed at Rivet; he rolls on the slam (the dust ring), and the suit lurches over in the stagger pose, slumped,
  for 1.4 s. On foot, a hugging shooter at 1.6 m gets the general's blade across his muzzle (the parry pose, sparks),
  then the cut. Both read at normal speed.
- Draw order: the suit now draws over a Rivet who is north of it (z +RigDepthSort.STEP; render only).
- Shooters (c2, kite / orbit s1-2, regression check): kite 0/2, 265 hp, 9 deaths (n37 final 210, 8); orbit 0/2, 225.5,
  8 (213.5, 7). They still lose, a little harder (the dash lands moving; the shield rounds are the same). Scenarios
  --changed: 37 ran, all ok; corpse_horde's step budget "not judged" (machine never went quiet; not mine).

## Cycle 3 (02:25-) the suit keeps room off the wall; the backhand has its own tell

Design idea, from the c2 contact sheet (one frame every 2 s of a human-bot fight): the fight keeps ending up pressed
against the parade wall at the top of the floor (KrumpSight keeps him 4 m inside the floor's bounds, but those bounds
include the hub strip behind the wall, so the wall face is inside). And the jab, the cross and the backhand all showed
the same cocked-fist tell: the backhand (170 degrees, the answer to a Rivet at his side or back) could not be told from
the jab (80 degrees in front). Built: `KrumpStride.room_from` (cover within 2.5 m of the suit's skin pushes his walk and
breath off it, up to 0.8 of his pace; KrumpHook feeds it the arena's boxes), and the backhand's tell is the sweep pose
(the shield arm flung out wide). Rejected: shrinking `inner` by the wall (arena-specific, and it would not move him off
the crates in the middle either).
- unit 132/132 krump.
- c3 numbers (`evidence/bosses/n38-c3-krump.json`): humanduel 3/3, 46.1 s, 129.9 hp, 2 deaths, entropy 2.769, react 6.9 t,
  dead 35/29/16/2; duel 3/3, 46.8 s, 13.3 hp, 0. Reels 2-4 a fight on both.
- Film (`build/film/c3-room`, human bot seed 2, contact sheet every 2 s): the opening still happens under the parade wall
  (he spawns there and is in a blow most of the time, so the room push rarely acts), but the middle and end of the fight
  are now on open floor (in c2 at the same seed the last 8 s were pinned to the wall). Small, kept. The backhand's tell is
  now the arm flung out, a different shape from the jab's cocked fist.
- NEW worst thing (numbers): the human-bot fight is down to 46 s (brief: keep 50-65 s, add no health). The reel's 1.5x on
  top of its free window shortens every fight. Next cycle: the reel stays an event, its damage factor goes.

## Cycle 4 (02:45-) the reel is a window, not a damage bonus; the charge is told by a brace

Design idea: gap 5 says don't tune damage, and the brief wants 50-65 s fights with about one death. The reel's 1.5x on
hits is a damage number; the event itself (the suit lurching over, a free 1.4 s for the follow-up) is the reward a player
feels. So `stride.reel.down_k` 1.5 -> 1.0. Also: the shield charge's tell was the walk frame; it is now the coil pose
(braced, weight back) like the fists, which distance tells apart (the charge starts at 6-22 m, the fists inside 4.6 m).
- c4a (s1-3, down_k 1.0): humanduel 3/3, 49.1 s, 150 hp, 3 deaths (1 a fight); duel 3/3, 50.5 s, 15.6 hp, 0. Three
  seeds cannot separate duel from humanduel by 1-3 s (c2: 48.8 vs 51.8, c3: 46.8 vs 46.1, c4a: 50.5 vs 49.1); seeds 4-6
  run next.
- c4b (s4-6, same build): humanduel 3/3, 46.1 s, 64 hp, 1 death; duel 3/3, 51.7 s, 13.3 hp, 0. Six seeds together:
  humanduel 47.6 s, 107 hp, 4 deaths in 6; duel 51.1 s, 14.5 hp, 0. So with the bonus gone the perfect defender is the
  SAFE way (no deaths, a tenth of the damage) but not the fast one; the human bot, which trades, finishes 3.5 s sooner.
  With 1.5x the two were level (c3: 46.8 / 46.1). I keep 1.0 (no damage numbers, gap 5) and report the gap-4 target
  "the perfect bot wins fastest" as NOT met on bots; the fights are at the low edge of 50-65 s (47.6 s).
- unit 14/14 (sheet + reel); `evidence/bosses/n38-c4-krump.json` = c4a (s1-3).

## Cycle 5 (03:10-) the medal turns a blade at his front: constant offence is not how the suit falls

Design idea (gap 4, "constant offence wins; defence has no value"): the c4 numbers say the human bot, which trades blows,
finishes sooner than the perfect parrier. Read in the code: a hit on the suit always lands (hits never cancel an attack,
the shield only turns rounds), so mashing into his tell is as good as waiting for the opening. Candidates: (a) a damage
factor on the reel (a number; dropped in c4), (b) hyper-armour on heavy tells (an hp refund behind BossFight.hurt's back;
fragile with phase lines), (c) the medal shield turns BLADES too while it is up and Rivet is at its front. Chosen (c): it
is the suit's own prop doing what it already does to rounds, it reads (a clang and the medal's flash), and it makes the
loop "defend the tell, punish the recovery" the only way in from the front: the recovery (the medal drops), a parried
blow, a reel, a stance break, or his back. `KrumpMedal`, krump.json `stride.medal` (reach 2.5 m of his skin, 140 degree
arc), the hook clears `exposed` for the next tick like the general's parry does.
- 03:05 base seeds 4-6 started in the base checkout (for a 6-seed baseline).
- Base seeds 4-6 (`build/base-b-krump.json`): humanduel 53.2 s, 90.5 hp, 1 death; duel 65.0 s, 19.2 hp. Six-seed base:
  humanduel 53.2 s, 129 hp, 4 deaths in 6; duel 65.2 s, 18.8 hp, 0.
- unit 32/32 (medal, suit, moves, shield).
- c5a seed 1 (stopped after it): humanduel 94.0 s (!), 216 hp, 2 deaths, 82 clangs, breath 26 s; duel 65.6 s, 21 hp,
  29 clangs, 5 reels. The perfect bot is now far faster than the trader (gap 4 on bots), but the human fight doubled.
  Cause in the code: the breath ends after 3 HITS TAKEN, and with the medal up through the breath no hit landed, so the
  breaths ran to full length with the suit untouchable: the breath is supposed to be Rivet's turn (the suit vents,
  "his guard is down"). Fixed: the medal is down in a breath. Re-running.
- c5b (medal up whenever the shield is, but not in a breath): humanduel 3/3, 71.3 s, 199 hp, 5 deaths in 3 (2 in the
  parade: stomp 156 hp, jab 123); duel 3/3, 60.1 s, 17 hp, 0, 4-5 reels a fight. The perfect defender now wins clearly
  faster than the trader (60 vs 71 s), the gap-4 target on bots, but the human bot pays 1.7 deaths a fight and 71 s:
  too hard for the person the brief wants at 50-65 s with about one death. It stands at his front mashing into the
  medal while the next blow comes.
- c5c: the medal covers only through his BLOWS (tell + active), not between them: trading into a tell clangs; the gaps
  between blows, the recoveries, the breath, a reel, a break and his back are open.
- c5c (`evidence/bosses/n38-c5-krump.json`): humanduel 3/3, 59.4 s, 163 hp, 4 deaths in 3 (barrage 3: stomp, cross);
  duel 3/3, 60.8 s, 16.5 hp, 0; clangs 18-22 a human fight, 13-19 a perfect one; reels 2-4. Fights back inside 50-65 s.
  The trader now dies 1.3 times a fight (base 1.0 on s1-3, 0.67 on s1-6) and takes 10x the perfect bot's damage; the
  perfect bot is level on time, not faster. Kept c5c: the target band and "about one death" outrank a faster perfect bot,
  and on the way the gap-4 rule became visible in the fight (a blade into a tell clangs).
- hug c5 (s1-2): 2/2 downed only at 175.6 / 176.2 s (cap 180), 232 hp, 3 deaths each (c2: 147-152 s, 1.5 deaths; base
  156 s, 2.5). Its point-blank rounds during his blows now meet the medal too, and its roll reels remain (10-13). The
  gun-hugger is close to losing, as the brief wants; it still downs him.
- Film (`build/film/c5-medal`, 64 px/m, human bot seed 2; masters `c5_jab_tell_clang_64ppm.*`): the jab's cocked fist,
  Rivet's claw into the tell flashes on the suit (the clang), then the punch lands on his raised guard (the block star).
  Seen: at 64 px/m the suit drew over a Rivet standing level with its shoulder (the c2 draw-order rule: any Rivet north
  of its feet). Now only a Rivet more than the suit's radius north is drawn behind it.

## Cycle 6 (03:55-) the backhand and the megaphone turn with Rivet until they lock

Design idea (gap 2, "re-aims late"): the led blows were locked by the brain at the pick (`f.locked = a.lead > 0`) on top
of `aim_lock_at_windup`, so the megaphone's 1 s bellow and the backhand's 0.5 s sweep stayed aimed where Rivet was going
to be at the tell's first tick: a circler walked out of them with no answer from the suit. Now `stride.windup.led` unlocks
them on their first tell tick, and their duel rows name their own locks (backhand 0.25 s, megaphone 0.4 s before the
blow): the horn and the arm turn with Rivet at the suit's turn rate, then freeze (d8 at the lock). No step-in for them.
Rejected: the same for the stomp (its ring is centred on him; a step-in or a late lock only adds to the human bot's top
killer) and for the charge and airstrike (their lead IS the read: he aims where you are going).
- unit 21/21 (suit, duel rows, echo).
- c6 (s1-3): humanduel 3/3, 58.8 s, 168 hp, 4 deaths in 3; duel 3/3, 54.9 s, 14.6 hp, 0 (the perfect bot is ahead again).
  21-23 led tells unlocked per orbit fight, 5-7 per human fight.
- orbit (s1-2): 0/2, 433 hp (c2: 225), 12 deaths (8): the megaphone landed 29 of 37 (574 hp). A circler at 8 m cannot
  walk out of a 64 degree cone that turned with him until 0.4 s before the shout. Too much: "every blow answerable".
  The megaphone now locks 0.6 s before (turns for its first 0.4 s only). Re-running orbit.
- orbit with the 0.6 s lock (s1-2): 0/2, 226 hp, 8 deaths (c2 225.5 / 8): the megaphone lands 13 of 37 (35 %), the horn
  still swings onto a circler for the first 0.4 s of the bellow and then holds. Kept. The c6 humanduel/duel set above ran
  with the 0.4 s lock (megaphone picked once in 3 human fights: no effect there). `evidence/bosses/n38-c6-krump.json`.

## Cycle 7 (04:15-) the general's wind-ups get their own bodies

Premise found while writing krump.md's tell table: on foot, `KrumpGeneral.row` drew EN GARDE through every wind-up, so
with the zones off the cut, the back-cut, the lunge and the pistol shot all looked the same until they landed (the n37
fencing bout was judged with the zones on). Gap 1 for the last stand. Built: `KrumpGeneral` reads a third sheet
(`krump_general_tells.png`: the sabre raised for a cut, the point aimed for a lunge, the pistol aimed) for the wind-up,
falling back to en garde while the sheet is missing. The same art sub-agent was resumed with `gtai-art/krump-n38/
BRIEF2.md` (cap: 10 for the round, 3 used). Meanwhile: kite regression run.
- Six-seed set before the tells (`evidence/bosses/n38-c7-krump.json`, c6 build): humanduel 6/6, 57.8 s, 141 hp, 6 deaths
  in 6 (1 a fight); duel 5/6 downed, 18 hp, 0 deaths; reels 3.2 / 4.2 a fight, clangs 18.7 / 16. Duel seed 5 NEVER
  ended: 122 s with nobody moving. Trace (temporary TRACE log, removed): the duel bot wedged behind the wreck and a crate
  (its walk pinned into a box), out of his sight; the general had fallen back to the middle and waited, as n37 built it
  for the hub. Showing the bot the way round (sight.way) did not free it (the corner route pointed into the wreck). Fix:
  a Rivet out of his sight 3 s while ON the floor is hunted: `sight.home` becomes Rivet's spot and he walks round the
  cover to him (KrumpHook HUNT_TICKS). Seed 5 re-run: downed at 81.6 s, 12 hp. Likely possible on the base too (it needs
  the wreck to land next to a crate); not proven there.
- The tells sheet came back after 2 images (5 of 10 used for the round): cut wind-up (sabre raised over the shoulder),
  lunge wind-up (crouched, point aimed), pistol aimed. Shipped `krump_general_tells.png`; the agent also repacked the
  suit sheets one pixel lower (soles' bottom edge on row 259, matching FEET_K) and they are updated.
- Film (`build/film/c7-tells`, last stand, human bot seed 2, 64 px/m; masters `c7_general_windups_*`): the cut is
  told by the raised sabre (held with the glint on a held beat), the lunge by the crouch and the levelled point, then
  the cut and the lunge land as before. Before tonight every one of them was told en garde.
- unit 10/10 (general, suit sheet).

## Gauge of the c7 build (04:45-05:00, `evidence/bosses/n38-final-krump.json`; the machine went quiet, fights ran fast)

| bot | downed | ttk s | taken | deaths | picks/min | entropy | react t | dead <0.5/0.5-1/1-2/>=2 |
|---|---|---|---|---|---|---|---|---|
| humanduel s1-3 | 3/3 | 60.2 | 167.9 | 4 | 31.2 | 2.799 | 9.1 | 33/36/31/2 |
| duel s1-3 | 3/3 | 56.8 | 15.3 | 0 | 34.2 | 2.902 | 6.6 | 47/28/26/2 |
| hug s1-2 | 2/2 | 177 | 259 | 6 | 28.1 | 2.837 | 74.2 | 100/65/33/11 |
| kite s1-2 | 0/2 | - | 329 | 10 | 18.8 | 2.258 | 92.7 | 43/29/67/10 |
| orbit s1-2 | 0/2 | - | 226 | 8 | 18.6 | 1.966 | 94.2 | 26/31/59/24 |
No script errors. Base (n38-base / n37-final rows): humanduel 54.2 s / 168.3 / 3; duel 65.3 / 18.3 / 0; hug 156 / 238.5 / 5;
kite - / 210 / 8; orbit - / 213.5 / 7.
- Brain-off parity (duel bot, seed 1, 4000 ticks, no flags): slot and base identical (tries, landed, rolled, dealt, hp,
  deaths, shots, ticks). Everything tonight is under `--boss-brain` (sim) or render-only.
- Final film: `gtai-masters/n38/krump/final_full_fight_humanbot_s3_40ppm.mp4` (58.6 s, downed) + frames.json.

## Cycle 8 (05:05-) the airstrike's own shell is told with the zones off

Found while reviewing every blow against the zones-off rule: the airstrike's own ring (its attack zone, placed where
Rivet heads) was drawn only by BossTellView; KrumpTells drew the extra barrage shells but not the first one. With the
zones off the airstrike's main blow (26 hp) had no tell at all. Now its shell is seen falling onto its ring's spot over a
darkening shadow through the 1.15 s tell, and bursts on landing (render only).
- Ten seeds (05:00-05:40; final build = c7 + render-only airstrike tell): humanduel 10/10, 58.0 s, 135.8 hp, 10 deaths
  in 10 (barrage 6, last stand 4); duel 10/10, 58.3 s, 24 hp, 0. Base, same seeds (`build/bosses/n38-base-a|b|c`):
  humanduel 55.3 s, 133 hp, 8 deaths; duel 63.7 s, 18.7 hp, 0. So: the person-like bot's fight is 2.7 s longer with the
  same damage and 0.2 more deaths; the perfect defender's is 5.4 s shorter and level with the trader (it was 8.4 s
  slower). 50-65 s with about one death: met.
- Film (`build/film/c8-air`, kite seed 1, 32 px/m; masters `c8_airstrike_shell_told_kite_frames.png`): the shell is seen
  high above its spot, its shadow darkens under it as it falls, the kite bot steps off, the cream burst. Also the suit's
  airstrike tell is now the bellow pose (he shouts the strike in): every suit blow has a body tell now.
- unit (suit sheet) green; `evidence/bosses/n38-final10-krump.json` = the ten-seed set.
- Turtle (s1-2), final vs base: 0/2 both, Krump's hp taken 21.3 % vs 18.9 %, Rivet's taken 777 vs 742. Unchanged: the
  turtle still loses.
- Honest note on the tell drop (KrumpWindup): 0 cancels in every bot fight tonight. The window is the 0.25 s before a
  fist's lock and needs Rivet beyond 5.6 m going away; the duel bots stand close, the kiter is never jabbed. It is there
  for a person backing out of a jab; no bot exercises it.

## Close-out started early (06:00): the full unit suite, the scenarios and lint, then the report
- Full unit suite: 6557 passed, 3 failed, 2 skipped; the 3 are the known native-DLL cases (`test_city_cop_fire`,
  `test_city_police_run` x2, "Out of bounds get index 6"), not mine. Scenarios: 71/71 passed. Lint: 22/22 over 3240 files.
- The report is the lane's final message (the harness refuses a sub-agent's report file); the director saves it.
- The clean base checkout `build/base` (a detached git worktree with copied caches) is removed at the end.
- Hug seeds 3-4 (final build): downed at 170.6 / 171.2 s, 3 deaths each: the hugger takes 170-179 s and 3 deaths a fight
  over four seeds (base: 156 s, 2.5).
- 06:25 nothing of mine is running; `build/base` removed; masters at `gtai-masters/n38/krump/` (frames.json, 237 MB).

## Resumed at 06:30 on the director's word: back to the loop until 09:15

Priorities given: (1) the perfect defender should win fastest, without a damage factor; (2) answer the hug bot's perfect
rolls with the suit's own moves without breaking the human bot; (3) regenerate the facing-away stomp cell; (4) the next
worst thing with the zones off.

## Cycle 9 (06:30-) defence buys time; the held slam

Design ideas:
- (1) A parry is the trader's and the defender's alike, but the defender parries more and reels him more. Make each of
  those buy TIME, not damage: any parried suit blow leaves his arm batted wide for 0.6 s (no blow of his starts: a free
  beat), and a reel is followed by 0.6 s more before his next blow (a deeper opening). The medal is down between blows,
  so those beats are free hits. `KrumpReel.hold`, krump.json `stride.reel.parry_beat_s` / `after_s`.
- (2) Read in the bot code: BossBot rolls when `tell_left() <= 8`, so its roll's i-frames (roll ticks 2-14) are timed off
  the tell's CLOCK. The hug bot rolls every slam from in front that way. The suit's own answer, told by its body: when
  0.07 s of a stomp's tell is left and Rivet is ALREADY rolling in front inside the ring, the raised foot stays up 0.3 s
  more (KrumpSlam, `stride.slam`): the clock-roller's i-frames are spent when it falls. A Rivet who waits for the foot
  to come down and rolls on the slam passes as before; one who walks out of the ring is untouched. Rejected: a random
  held stomp like the general's held cut (it would also catch the walker and the human bot's late reads), an aftershock
  (tried in n37: 2 hits a fight).
- (3) sent to the art helper (one cell, the away stomp).
- unit 25/25 (slam, reel, suit).
- c9a (s1-6 humanduel/duel, s1-4 hug): hug 3/4 downed (169-180 s; one not), 3.5 deaths, 279 hp: closer to losing. But
  humanduel 55.6 s, 129 hp; duel 58.5 s, **52 hp**, 1 death in 6: the held slam caught the PERFECT bot (1.2 slams worked a
  fight): it rolls on the clock exactly like the hug bot (BossBot rolls at tell_left <= 8, the duel style too). And the
  free beats (10.7 a duel fight, 7.5 a human one) did not make the perfect bot faster.
  Premise check in BossBotDuel: both duel bots swing at every chance (SWING_EVERY 4 ticks in reach); the human one
  misreads, so it keeps swinging through blows it should have dodged and trades hits; the perfect one stops swinging to
  dodge. Free beats help both. What a failed read costs the trader is only hp, and hp costs no time.
- c9b: (a) the held slam is only for a gunner at his feet (no blade swung for 2 s: the hug bot, not a duellist);
  (b) a landed suit blow THROWS Rivet out of reach (`knock_m` in duel_rows, the shared BossKnock: jab 1.2 m, cross and
  backhand 2 m, megaphone 3 m, stomp 3.5 m; a parried or rolled blow throws nothing, a blocked one 30 % at least).
  A failed read now costs time and spacing, not more damage.
- The away stomp cell came back (1 image, 6 of 10): the raised boot swung out beside the body, sole showing. Shipped;
  masters `c9_away_stomp_cell_before_after.png`.
- c9b numbers (`evidence/bosses/n38-c9-krump.json`, s1-6): humanduel 6/6, 61.8 s, 129 hp, 5 deaths in 6; duel 6/6,
  **55.7 s**, 18 hp, 0. The perfect defender now wins FASTEST, by 6 s (c7 ten seeds: 58.3 vs 58.0; base 63.7 vs 55.3),
  with no damage number: the trader loses time being thrown out of reach and walking back in. Hug s1-4: **0/4 downed**
  (93.8 % of his hp dealt), 4.75 deaths, 372 hp; slams held 9-15 a fight, 2-5 of them land; no roll reels for the hug
  bot any more. The duel bot is not caught by the slam any more (it swings a blade).
- Film (`build/film/c9-knock`, human bot seed 1, 40 px/m; masters `c9_stomp_lands_and_throws_*`): the foot up, the slam,
  Rivet thrown ~3 m clear of the suit and walking back in. It reads as the weight of the suit.
- c9 build, ten seeds (c9b s1-6 + s7-10): humanduel 10/10, 62.3 s, 140 hp, 9 deaths; duel 10/10, **57.8 s**, 25 hp, 0.
  Kite 0/2, 292.5 hp, 9 deaths; orbit 0/2, 202.5, 7. `evidence/bosses/n38-final-krump.json` is now the c9 build (humanduel
  and duel s1-6, hug s1-4, kite and orbit s1-2); the c7 gauge kept as `n38-c7gauge-krump.json`.
- Final film of the c9 build replaces the masters' `final_full_fight_humanbot_s3_40ppm.mp4` (68.6 s, downed; contact
  sheet updated).
- Suites on the c9 build: unit 6563 passed, 3 failed (the known native-DLL cases), 2 skipped; scenarios 71/71; lint
  22/22. Masters frames.json updated (19 entries).
- c9 human-bot death chains (s1-6): fist strings (jab, cross, backhand), no longer the stomp; the stomp lands 6 of 29.

## Cycle 10 (08:00-) a parried sabre buys its beat too

Design idea (priority 4, the next worst thing): defence bought time only in the suit; on foot a parried sabre cut gave
the general's usual recovery and nothing more (only the lunge's parry breaks his stance). The human bot's last-stand
deaths are a third of its deaths. Now any parried blow on foot also leaves no blow of his for 0.6 s (KrumpReel's beat,
stepped in both parts; its reel rows still name suit blows only). One-line hook change.
- c10 (`evidence/bosses/n38-c10-krump.json`, s1-6): humanduel 6/6, 63.4 s, 133 hp, 5 deaths; duel 6/6, **55.1 s**, 17.5 hp,
  0. The perfect defender's lead grows from 6.1 to 8.3 s (c9b: 61.8 / 55.7). Seed 1 of the human bot runs 78.6 s
  (c9b: 67.1), the rest 52-66 s. Kept. unit 144/144 krump tests; scenarios --changed 37/37.

## Close-out (08:40)
- `evidence/bosses/n38-final-krump.json`: humanduel and duel from c10 (s1-6), hug / kite / orbit from c9 (c10 only touches
  parried blows on foot, which those bots never make).
- Full unit suite on c9: 6563 passed, 3 known native failures, 2 skipped; krump tests on c10 144/144; scenarios 71/71
  (c9) and --changed 37/37 (c10); full lint on c10 22/22. Nothing of mine is running.
