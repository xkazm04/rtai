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
- Orbit bot, seeds 1-3, tracking build (`build/bosses/n38-c1-orbit`): taken 90.0 -> 144.7, deaths 1 -> 2, ttk 144.3
  -> 147.7; 101 tells tracked, 32 turned, 3 dropped. Seed 1: the coin toss lands 5 of 5 (n37: 9 of 14 over three
  seeds); his melee still misses a gunner circling at 7-10 m (slam 1 of 11, jab 0 of 9). The kite run was stopped
  (I chose to measure kite on the next build: its stagger and shrug cannot touch a kiter).

### Cycle 2 (01:35-): defending him pays, a stream of hits does not hold him (gap 4, boss side)
- Design idea: the window must come from HIS body, not from a global reward: a parried blow leaves him reeling
  (recovery clock stopped on its 2nd tick for 0.8 s: all of it the row's punish window, stars over his crown, the
  recovery pose); a roll through the blow at the last moment leaves him over-committed 0.4 s. Against the masher:
  4 close hits in 1.5 s while he is free and he shrugs them off with `royal_shrug` (a quick 0.5 s told ring of
  2.8 m round him, 6 hp, throws 2.8 m; the guard takes it, a parry turns it and staggers HIM). Hits inside an
  earned window (his stagger, a broken stance) never count, so defending well is never punished.
- Candidates rejected: (1) poise that halves damage after N hits: invisible to the player, and it pays the masher
  in time, not in a read; (2) a stun on Rivet after a stream: a lock-down the doctrine forbids; (3) a longer
  punish window for every blow: pays the masher as much as the parrier.
- Numbers, seeds 1-3, base (n37-final) -> this build (`build/bosses/n38-c2-*`):
  - duel (the perfect parrier): ttk 58.8 -> 51.6, taken 25.1 -> 20.1, 27 staggers, 11 break-outs. It now wins
    fastest of all bots, as gap 4 asks.
  - humanduel: ttk 61.4 -> 67.4, taken 143.2 -> 176.1, deaths 3 -> 4, entropy 3.13 -> 3.31; 26 staggers, 17
    break-outs. Still wins 3 of 3.
  - hug: ttk 146.8 -> 160.2, taken 252.7 -> 302.0, deaths 5 -> 8; 16 break-outs. Still wins 3 of 3 (8 deaths).
  - dead time grew in the 1-2 s bucket for duel (29 -> 43): the staggers are windows where he stands reeling.
- Film (`gtai-masters/n38/king/c2-stagger/`): the duel bot parries a jab at second 4.5; he reels 0.8 s with the
  recovery pose and the plate knocked wide. Three tries to make the stance coins visible: at n37's 2.5 m they sat on
  his gold chain, at 5.6 / 6.8 m inside his crown; at 9 m they circle his head. Seen on film: the duel bot does not
  use the window in that take (it rolls off after the parry); its faster win comes from the windows it does use.

### Cycle 3 (02:30-02:50): the shrug was his most common move; pistons out of his hem
- Watched a 40 s human-bot take (seed 2, on foot): `royal_shrug` was 6 of his 17 tells. A break-out that is a third
  of his moveset is a tic, not an answer, and it took the human bot's punish of his recovery as "a stream".
  Changed: only hits between his blows count (his recovery is the player's punish window), once per 5 s (was 4).
  Same seed after: 1 shrug in 18 tells; jabs 6, crush 3, second jab 3, slam 2.
- The plates' pistons started at his hem (1.05 m), so a jab looked pushed out of his skirt. Under a card they now
  start at his elbow sockets (5 m of drawn height, 0.9 m out: the pose cells' arm stubs) and slant down to the
  plate: arms. Still: `gtai-masters/n38/king/c3-pistons/`.
- Numbers, all five bots, seeds 1-3, base (n37-final) -> c3 (`evidence/bosses/n38-c3-king.json`):
  | bot | ttk s | taken | deaths |
  |---|---|---|---|
  | humanduel | 61.4 -> 61.3 | 143.2 -> 137.7 | 3 -> 3 |
  | duel | 58.8 -> 55.4 | 25.1 -> 10.3 | 0 -> 0 |
  | orbit | 144.3 -> 146.6 | 90.0 -> 110.0 | 1 -> 1 |
  | kite | 140.5 -> 147.9 | 150.0 -> 190.0 | 1 -> 5 |
  | hug | 146.8 -> 155.9 | 252.7 -> 304.7 | 5 -> 8 |
  Honest reading: c2's harder human bot (176 taken, 4 deaths) came from the shrug firing on its punish of his
  recoveries (17 break-outs); with the shrug restricted to hits between his blows (c3), the human bot is back at the
  base (138). The perfect parrier is the fastest win now and takes a tenth of what the hugger takes. Orbit read 145
  on the c1 build and 110 on c3, with no change that can touch a gunner at 8 m (0 staggers, 0 break-outs): the same
  seeds diverge as soon as anything moves the RNG's use, so three seeds are a coarse instrument (+-30 hp).

### Cycle 4 (03:20-03:50): a cut-off that ends in a blow (tried, reverted)
- Design idea (gap 2, "a circling Rivet must be reached"): his cut-off run (14 a fight against the orbit bot) ended
  beside Rivet and then nothing; make its end the start of the plate jab (`cut.strike`), led and tracked like any
  tell.
- Orbit bot, seeds 1-3, c3 -> c4: 36 cut-off jabs, 1 landed; the bot keeps 8.5 m and is out of the jab's 3.8 m cone
  before the blow, or rolls it. Taken 110.0 -> 98.7 (noise, but not better). Humanduel and kite unchanged (the cut
  needs the orbit or kite habit). Reverted; the numbers stay in `build/bosses/n38-c4` (not committed).
- What it says: against a gunner who holds 8-10 m, his melee cannot be the answer without a gap-closer that is
  itself the blow (a leap, a charge). His answers there are the coin toss (it lands now) and the charge.

### Cycle 5 (03:50-04:15): the car phase tells with the car
- Looked at the hunt (phase 1) with the zones off: the coin shots and the 76 degree volley were told by nothing
  (the cannon swivels onto Rivet between blows as well), the spin by nothing; only the ram rocked back.
- Built (render only): the cannon recoils and its muzzle glows amber through a coin tell, then flashes; the car rocks
  before the spin; on the throne the King takes the wind-up and strike poses through the car's tells. The first
  glow (3-13 px, no rim) did not show on the gold barrel at 32 px/m; with an ink rim and 4-20 px it does.
- Film: `gtai-masters/n38/king/c5-car/` (seed 1, kite bot, 32 px/m, zones off).

### Cycle 6 (04:00-04:25): a hit buys him the next blow
- Design idea (gap 4's other half: without defence Rivet should often lose): his breath is a reward Rivet earns by
  defending. A blow that lands no longer counts toward his burst, so a Rivet who takes it meets the next blow
  instead of the breath.
- Seeds 1-3, c3 -> c6 (`build/bosses/n38-c6`): humanduel taken 137.7 -> 158.5, ttk 61.3 -> 62.3, deaths 3 -> 3;
  duel 10.3 -> 10.5 (never hit, so untouched: seed 1 is the same fight); hug 304.7 -> 284.0 (noise band: the
  hugger is hit by the car and the gang as much as by his blows on foot). Kept.

### Cycle 7 (04:30-04:45): the blows his plates do not throw
- With the pose cards in, the coin toss (a 70 degree fan to 19 m, the blow that lands most on a circler) and the
  decree blast wore the same wind-up pose as the plate jab: with the zones off a jab at arm's length and a fan that
  reaches the far kerb looked alike until they landed.
- Built (render only): coins gather and swirl in at his throwing hand through the coin toss's tell, fanned and still
  once his aim is set; vermilion sound arcs grow off his megaphone through the decree's tell. Filmed the toss (kite
  bot, seed 1): visible at 40 px/m, small. The decree did not come up in that take: not seen on film.

### Cycle 8 (04:30-05:05): the car tracks too
- The hunt's tells (the ram, the coin shots and the volley) still locked on their first tick: gap 2 on the throne.
  `aim.track.car` lets KingTrack run there too: the ram's nose and the cannon follow Rivet until the lock.
- Seeds 1-3 (`build/bosses/n38-c8`), against c3/c6: orbit taken 110 -> 143, deaths 1 -> 3; kite 190 -> 168,
  deaths 5 -> 3; humanduel 159 -> 153, ttk 62 -> 68 (fewer parries: 23 -> 14 staggers). Mixed; kept for the rule.
- The stand gauge had started counting the car's keep-distance standing (orbit 330 ticks "standing away"); it is the
  duel on foot's gauge again (c8 commit), so the c8 stand numbers are not comparable.
- Close-up still of a parried jab and the stagger at 64 px/m: `gtai-masters/n38/king/c2-stagger/`.

### Cycle 9 (05:05-05:30): the lock is seen
- Full unit suite at 05:10: 6544 passed, the 3 known native-path failures only.
- With tracking, the lock is the beat that decides a dodge, and its only tells were the set crouch and a 2.2 degree
  tremble. A weapon glint is a body tell: a cream four-pointed glint flashes on the thrown plate(s) for 10 ticks
  from his lock. Filmed at 64 px/m (jab, seed 1): `gtai-masters/n38/king/c9-glint/`.
- Kept the first whole human-bot fight of the night (seed 1, 70 s, king cam): `gtai-masters/n38/king/c9-full/`.

### Cycle 10 (05:15-05:40): a reel pose in the works; the last floor tell on him goes
- Resumed the same art sub-agent for one more row, "reel" (dazed, thrown sideways) for his stagger and a broken
  stance, cap 4 images. KingPoseCard has the slot; until the sheet lands the recovery stands in.
- He drops a blow Rivet left with a stamp (squash and a dust ring), so the drop reads as his choice, not a glitch.
- Filmed the decree (seed 2): the megaphone's arcs show; under them his old countdown ring still ran round his
  feet: a floor zone by another name. It now asks `zones_shown()` like the engine's zones. Still:
  `gtai-masters/n38/king/c7-hands/`.
- 05:40: the reel row landed (art sub-agent: 2 images, 9 of 15 in all; reel B kept, A clipped its cell). Filmed a
  parried jab at 64 px/m: he is thrown sideways with the crown sliding and coins popping, and Rivet's hits land in
  it; the ordinary recovery keeps the slump. Scenarios (`--changed`) at 05:30: 19 passed.

### Final numbers (05:28-06:10, the build of `f6a720320`; every later change is render only)
`evidence/bosses/n38-final-king.json`, seeds 1-3, against n37-final (the base's sim):

| bot | downed | ttk s | taken | deaths | picks/min | entropy bits | dead time (<0.5 / 0.5-1 / 1-2 / >=2 s) |
|---|---|---|---|---|---|---|---|
| humanduel | 3/3 -> 3/3 | 61.4 -> 68 | 143.2 -> 152.5 | 3 -> 3 | 28.8 -> 28.7 | 3.134 -> 3.629 | 66/13/30/4 -> 50/22/46/4 |
| duel | 3/3 -> 3/3 | 58.8 -> 55.7 | 25.1 -> 21.9 | 0 -> 0 | 31.6 -> 28.7 | 3.245 -> 3.281 | 65/19/29/2 -> 37/16/41/2 |
| orbit | 3/3 -> 3/3 | 144.3 -> 155 | 90 -> 142.7 | 1 -> 3 | 22.9 -> 23.6 | 3.532 -> 3.579 | 73/46/85/3 -> 89/50/82/11 |
| hug | 3/3 -> 3/3 | 146.8 -> 152.8 | 252.7 -> 278.7 | 5 -> 6 | 27.6 -> 27.7 | 3.504 -> 3.622 | 103/35/82/10 -> 86/81/70/15 |
| kite | 3/3 -> 3/3 | 140.5 -> 148.2 | 150 -> 168 | 1 -> 3 | 20.7 -> 22.3 | 3.409 -> 3.511 | 83/33/76/3 -> 89/43/79/9 |

- The perfect parrier wins fastest (55.7 s, against the human bot's 68.0) and takes a seventh of what the human bot
  takes; every exploit style takes more and dies more. Every bot still downs him 3 of 3.
- Worse: dead stretches of 2 s or more grew for the circling and kiting styles (orbit 3 -> 11, kite 3 -> 9). The car
  tracking (c8) drops tells a kiter leaves, and a dropped tell is a gap before the next pick. Not chased: a sim change
  now would void these numbers before the close.

### Cycle 11 (06:15-06:35): a dropped blow turns into the charge (tried, reverted)
- Design idea: the final numbers showed more dead stretches of 2 s or more for the circler and the kiter; a blow he
  drops because Rivet left would turn at once into the blow that answers leaving (`royal_charge` on foot,
  `hunt_ram` on the car), when ready and in its band.
- Seed 1 of every bot: it fired once in four fights (the car's drops are mostly the ram itself, on its own cooldown,
  and on foot the charge was cooling or out of band), yet it moved the human bot's fight by RNG divergence alone
  (taken 136 -> 224). Too rare to show, impossible to measure at this size: stopped the run, reverted.
- Also filmed the final build's whole human-bot fight (seed 1, 80 s, king cam): `gtai-masters/n38/king/final/`. After
  Rivet's death at about 0:30 the King walks out to meet him and the fight runs on the plaza's edge for ~25 s (the
  core lane's respawn distance is the cure).

### Seeds 4-6, base against final (06:57-07:45)
To check the main claims past three seeds, the final build and the base (the base's versions of my modified files
put back for the run, then restored and re-tested) on seeds 4-6:

| bot | base ttk / taken / deaths | final ttk / taken / deaths |
|---|---|---|
| humanduel | 55.4 / 118.8 / 1 | 56.0 / 84.8 / 1 |
| duel | 62.0 / 29.5 / 0 | 50.2 / 26.4 / 0 |
| hug | 149.4 / 282.7 / 6 | 154.9 / 294.0 / 7 |

Over six seeds: the perfect parrier wins 12 % faster (60.4 -> 53.0 s), the hugger takes 7 % more (267.7 -> 286.3);
the human bot takes LESS (131.0 -> 118.7), because it parries about a third of the parryable blows and every parry is
now a window. The press on a landed blow (c6) does not outweigh that. Gap 4's "without a good parry or dodge Rivet
should often lose" is not met for the human bot; "defending pays" is.

### A bug found, not fixed (07:50)
- Tried, as an information-only A/B, letting a blocked blow press too (07:48, stopped and reverted at once): the
  human bot's memory tally shows `blocked: 0` in every fight while the brain counts 4-5 blocks a fight. Cause (n37,
  `KingWits.watch`): `_blocked` is refreshed every tick, and the block is counted during the active window, so by
  the recovery's first tick `brain.blocked > _blocked` is false. A blocked blow is scored as LANDED: his memory
  rewards it (+0.5, not -0.15), and the c6 press treats it as a hit (so in effect only a parry or a dodge earns his
  breath, which is the design I would choose anyway). Not fixed tonight: it changes the sim and would void the final
  numbers 75 minutes before the close. Fix: take the brain's block count at the tell's first tick and compare at the
  recovery's.

### The blocked-outcome fix, and the final numbers again (07:55-08:42)
- Fixed after all (07:55, `70adc49bf`): the block count is taken at the tell's first tick, so a blow blocked in its
  active window is BLOCKED in his memory (-0.15, he turns to what the guard cannot take). A blocked blow still presses
  on like a hit (only a parry or a dodge earns his breath). Test: `test_king_defence`.
- Re-measured all five bots, seeds 1-3, on this build (`evidence/bosses/n38-final-king.json` now; the pre-fix
  file is kept as `build/bosses/n38-final-prefix-king.json`, not committed):

| bot | downed | ttk s | taken | deaths | picks/min | entropy bits | dead time (<0.5 / 0.5-1 / 1-2 / >=2 s) |
|---|---|---|---|---|---|---|---|
| humanduel | 3/3 -> 3/3 | 61.4 -> 71.5 | 143.2 -> 166.7 | 3 -> 4 | 28.8 -> 27.7 | 3.134 -> 3.551 | 66/13/30/4 -> 55/24/43/6 |
| duel | 3/3 -> 3/3 | 58.8 -> 57.2 | 25.1 -> 30 | 0 -> 0 | 31.6 -> 28 | 3.245 -> 3.416 | 65/19/29/2 -> 39/18/40/2 |
| orbit | 3/3 -> 3/3 | 144.3 -> 155 | 90 -> 142.7 | 1 -> 3 | 22.9 -> 23.6 | 3.532 -> 3.579 | 73/46/85/3 -> 89/50/82/11 |
| hug | 3/3 -> 3/3 | 146.8 -> 152.8 | 252.7 -> 278.7 | 5 -> 6 | 27.6 -> 27.7 | 3.504 -> 3.622 | 103/35/82/10 -> 86/81/70/15 |
| kite | 3/3 -> 3/3 | 140.5 -> 148.2 | 150 -> 168 | 1 -> 3 | 20.7 -> 22.3 | 3.409 -> 3.511 | 83/33/76/3 -> 89/43/79/9 |

- The fix moved only the fights with blocks (the human bot and the parrier); the circler, the kiter and the hugger
  never block and their seeds replay identically. The human bot now takes 167 with 4 deaths (152.5 / 3 before the
  fix); the perfect parrier still wins fastest (57.2 s against 71.4 s) but takes 30 (21.9 before the fix, 25.1 at
  the base): his memory now steers away from the jabs it blocks. The seeds 4-6 table above is the pre-fix build.
- Close (08:45): scenarios `--changed` 19 passed; King and boss-engine unit tests 185 passed; full lint at 07:47
  passed (22 checks); the full unit suite at 06:55: 6548 passed, the 3 known native-path failures only; the full
  scenario suite at 06:50: 71 passed. Everything after those runs was the blocked-outcome fix (its own tests, the
  scoped lint of its commit, the changed scenarios) and docs.
- REPORT.md: the harness refused to let this builder write a report file; the report is the session's final message
  (the director saves it). Ended at 08:50: any further sim change needed a 45-minute re-measure past 09:15.
