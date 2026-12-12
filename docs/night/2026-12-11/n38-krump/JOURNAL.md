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
