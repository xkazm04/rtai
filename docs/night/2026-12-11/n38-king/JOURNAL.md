# n38 lane KING: journal

Branch `n38-king` on base `4b54d4c75`, slot `gtai-wt/n38-king`. Builder: Claude Opus 5.5. Every fight judged with
the floor zones off (`--tell-zones=auto` under `--boss-brain`, the default).

## Design note

**The problem as I see it (00:20-00:40, after reading the code and the n37 takes, before the first build).**
With the zones off the King on foot has three things that tell: his thrown plates (KingPlates), the lean of his
figure on its spring (KingMotion), and the dash. His card is one drawing per facing, so his body itself never
coils, strikes or sags. That is gap 1, and the art job (attack poses, started at 00:25 in the background) is the
big lever; the motion layer is the bridge until it lands.

Gap 2 has a cause I verified in the code, not the one the brief guesses ("re-aims late"): bosses.json's
`aim_lock_at_windup` (the owner's d8 call: "the ring freezes as the windup begins") sets EVERY row's lock to its
whole windup, and under the boss brain `BossBrain.idle` also locks every led row on the tell's first tick. Every
blow he throws is committed 0.5-0.95 s before it lands (I found the first cause only after my first tests failed:
the rows' `aim_lock_s` is dead data under that switch). He does not re-aim late: he never re-aims. A Rivet who steps aside after the tell starts is simply lost,
and the King stands out the rest of the tell and his recovery facing empty street. That is exactly "he does not
answer Rivet".

Gap 4 (defence pays) on the King's side: a parried plate is knocked aside and he reels, but the reel is a render
only; the sim gives a parrier no window beyond the row's normal punish (1.0-1.5x for 0.3-0.9 s).

**Candidates for gap 2.**
1. A shared change (every led row tracks until its lock). Rejected: it changes every boss's duel, and the x-react
   lane owns a shared tracking layer tonight.
2. King-only: his led tells unlock on their first step and track Rivet plus the row's lead (and round a circler,
   the rest of the tell, KingLead's idea) at his turn rate until `aim_lock_s`, then fixed (d8). A Rivet who leaves
   the blow's reach before the lock makes him drop it and go back to his feet. Needs one opt-in hook in the engine
   (`BossMoves.track_target`, default = Rivet as always).
3. Keep the lock at the first tick but shorten the tells. Rejected: doctrine (slowness lives in the movement, not
   in the tell length) and it does not make him answer anything.

Chosen: 2. The slams lock at 0.45 s (was 0.3) so the hop onto the locked ring is the last, physical tell: he
tracks with both plates up, then crouches and leaps.

**Candidates for gap 4 (boss side), to build after gap 2.** (a) A parried heavy blow staggers him: a real
window where his recovery is longer and every hit counts as punished. (b) A stream of hits makes him break out
(a told shove after N hits in M seconds), so a hug-and-mash does not lock him. (c) A perfectly timed dodge of
his slam leaves his plates stuck in the street a beat longer. Order: (a) then (b), measured on `duel` (should get
faster) and `hug` (should lose more).

## Cycles

### Cycle 1 (00:25-01:25): poses on his body, tells that track
- Design idea: the body is the tell (poses + coil), and the tell follows Rivet until a fixed lock point, so a step
  aside before the lock is answered and a step after it is the dodge.
- Built: `KingTrack` (tracking until his own lock, dropping a blow Rivet left, a dead-stand gauge), one opt-in hook in
  the engine (`BossMoves.track_target`), `KingCoil` (coil, set, strike, sag on his springs), `KingPoseCard` + the
  generated pose sheet (art sub-agent, 7 images of 15).
- Found on the way: bosses.json `aim_lock_at_windup` makes every row's `aim_lock_s` dead data (lock = windup). My
  first tests went red because of it; the King's lock now lives in `king.json` `track`.
- Baseline: the sim of the base equals n37's final build (the base commit after it is render only); I re-ran the
  human bot's seeds 1-2 at 00:20 (ttk 58.8 / 63.1, taken 162.4 / 142.4, consistent with n37-final's means); seed 3
  of that run is void (I edited files while it loaded: never again, numbers runs now block edits). The baseline
  table is `evidence/bosses/n37-final-king.json`.
- Human bot, seeds 1-3 (`build/bosses/n38-c1-humanduel`): ttk 61.4 -> 60.9, taken 143.2 -> 154.4, deaths 3 -> 3,
  entropy 3.13 -> 3.25, dead time 66/13/30/4 -> 65/13/32/4. 55 tells tracked, 10 turned more than 20 degrees before
  the lock, 6 dropped. He stood still with Rivet in reach 21 ticks a fight (0.35 s): standing in reach is not this
  King's problem against the human bot.
- Film (seed 1, court on foot, 48 px/m, zones off): `gtai-masters/n38/king/c1-poses/c1_before_LEFT_after_RIGHT.mp4`.
  Left he is one upright drawing through every blow; right he squats with his elbows cocked, lunges with the cape
  streaming, sags with steam off his shoulders, and the sweep spins the pose. First take showed two crowns in the
  recovery (the bust card's print ignores alpha); fixed by hiding the card by scale.
- Next: orbit and kite numbers for the tracking, then gap 4 (a parried blow staggers him; a stream of hits is broken).
