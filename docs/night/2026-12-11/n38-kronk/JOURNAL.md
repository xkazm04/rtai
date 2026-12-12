# n38 lane KRONK: journal (night of 2026-12-11, ends 10:00 on 2026-12-12)

## Design note

**The problem as I see it.** Kronk's danger is his reach: the boom drops the magnet anywhere 3.2-12 m out, so
he never has to move to hit you. That is exactly why he reads as a turret. Each slam is about 2.25 s in which
his body is fixed: the tell, the drop and the recovery. The ring is also fixed on the tell's first tick.
`BossBrain.idle` locks every led row at once, and the slam, the sweep and the jab are all led. So a Rivet who
moves after the pick is not followed at all. He gets a full second to stroll out, and the giant hits empty
ground with Rivet 6 m away. The boss "loses" him because the code never looks again, not because the giant is
slow. With the zones off, the player also has nothing to watch except a magnet that drifts to a spot. The
moment that matters ("it stopped following, move now") does not exist.

**Candidates.**
1. *The crane hunts.* Through a slam's wind-up the ring (and the magnet and its shadow over it) follows Rivet
   at a capped speed (a heavy magnet on a cable: it keeps up with a runner but lags a change of direction). It
   locks 0.45-0.7 s before the drop, and the magnet hitches up on its cable at that tick: the body tell for
   "move now". The jab and the sweep aim until their own lock. A tell whose target ran out of reach before the
   lock is dropped, and he goes on to the lurch or the pull. He keeps walking through a tell, and turns his
   body to Rivet in a recovery. This answers gap 2 with the boom he already has, and it gives gap 1 its
   clearest body tell.
2. *Walk-and-strike.* Shrink his reach so he must walk in for most blows. The turret problem goes away, but so
   does his identity ("a giant who punishes distance"). Rejected: it turns him into a slow King.
3. *Reactions that fire while busy.* Keep his blows as they are, but let the instant layer answer what Rivet
   does in his recovery the moment he is free (a swing still running as his recovery ends gets the jab). Good
   for gap 4 (staying greedy past your window costs you), but it does not fix the turret on its own.

**Chosen:** 1 first, because it fixes the worst thing a player sees (he stands, the magnet lands on nothing)
and it makes the giant's own boom the tell. Then gap 1's body tells for the blows that still share a pose (the
jab and the backhand look the same; the pull and the storm landing still paint the floor). Then 3 as the
boss-side half of gap 4.

Brief: `C:\Users\kazda\kiro\gtai-n38\briefs\common.md` + `kronk.md`. Slot `gtai-wt/n38-kronk`, branch `n38-kronk`,
base `4b54d4c75`. Takes go to `C:\Users\kazda\kiro\gtai-masters\n38\kronk\`. Close-out starts 09:15.
Every fight below is judged with the floor zones OFF (`--tell-zones=auto` under `--boss-brain=on`).

How to run (every command: `export GODOT_BIN=...gtai-spike\tools\godot\Godot_v4.7.2-stable_win64_console.exe` and
`source C:/Users/kazda/kiro/gtai-cap/gov/env.sh &&` first):
- numbers: `node tools/bosses/numbers.mjs --boss=kronk --bots=duel,humanduel --seeds=1-3 --game-flag=--boss-brain=on --game-flag=--duel-kit=on --game-flag=--stance=on --feel-out=evidence/bosses/n38-<label>-kronk.json --label=n38-<label> --out=build/bosses/n38-<label>`
- film: `node tools/film/film.mjs arena --lock=off --ppm=32 --view=tilt --out=build/film/<name> --ticks=<n> --movie -- --bot=boss --boss=kronk --boss-brain=on --duel-kit=on --stance=on --bot-human --bot-style=duel`

## 00:20 start

Read common.md, kronk.md (lane), docs/bosses/next.md, kronk.md (doc), the n37 report and journal, AGENTS.md, the
Kronk code (hook, moves, stride, poses, draw, carriage, sway, beats) and the shared brain (BossFight, BossBrain,
BossPicker, BossReactions, BossTurn, BossBrainMoves, BossFeel). Spawned the one art sub-agent (opus) for his own
legs: round `C:\Users\kazda\kiro\gtai-art\kronk-n38\`, cap 8 images.

Premise checks in the code (before measuring):
- **Every reach blow is locked on its first tick.** `BossBrain.idle` sets `f.locked = a.lead > 0` right after
  `begin()`, and `KronkMoves.tick` drops the slam's ring at `reach_spot` on the tell's first tick and locks it. The
  sweep (lead 0.5) and the pull and hurl (lead 0.7) are locked from tick 1 too. So he never tracks Rivet in a
  wind-up: a Rivet who moves after the pick is "lost" for 1.0-1.7 s, the brief's "re-aims late / loses a runner".
- **The body never moves in WINDUP, ACTIVE or RECOVER.** `BossFight.step` only calls `brain.idle` (KronkStride)
  in IDLE; the slam's 1.15 s tell + 0.2 s drop + 0.9 s recovery = 2.25 s planted, and the slam reaches 3.2-12 m,
  so a Rivet anywhere inside 12 m is answered without a step. That is the turret.
- **His own floor drawings:** `KronkDraw.quake` (the storm lurch's vermilion landing ring) and `KronkDraw.pull` (cream
  rings running down the whole 30 m fan) paint the blow's shape on the floor and do not ask
  `BossTellView.zones_shown()`. The stuck magnet's cream "hit me" ring is an affordance on the magnet itself.

## 00:30 baseline (n38-base, `evidence/bosses/n38-base-kronk.json`)

Identical to n37-final (the sim is deterministic): duel 3/3, ttk 69.8, taken 28.7, 0 deaths; humanduel 3/3, ttk 74.5,
taken 168.7, 3 deaths, dead 41/78/0/3, instant 22 answered / 58 missed. Slams against the human bot: 26 tries, 5
landed. Film `build/film/base-human` (human bot, 32 px/m, zones off, 1800 ticks): Rivet works at his feet and
Kronk does not take a step for long stretches. The magnet goes out on the boom to a spot and comes down there.

## 00:40-01:25 cycle 1: the crane hunts (commit "the crane hunts you through the wind-up...")

Design idea: the giant's slowness goes into the aim (a heavy magnet that follows at a capped speed and lags a
turn), not into the tell. The tell gets the beat it lacked: "it stopped following, move now".
- `KronkPress` (new, sim) + `KronkPressTuning` (kronk.json `press`, schema). Under the brain:
  - A slam's ring follows Rivet at 9 m/s, led by his motion for the time left to the drop, until `lock_s` before
    the drop: slam 0.7 s, slow 0.85 s, twin 0.55 s. Then it is fixed.
  - The jab and the sweep aim until 0.3 / 0.35 s before their blow (bosses.json's `aim_lock_at_windup` froze them on
    the first tick).
  - A tell whose target is 1.5 m past its reach before the lock is dropped.
  - He walks on at half his pace through a tell while Rivet is beyond keep_m.
  - In a recovery he turns to Rivet at half his rate, and walks on once the magnet is out of the ground.
  - The meter (`still_share`, `drop_miss_m`, `cancels`) runs whenever the brain is on, also with `on: false`.
- View: the magnet hangs low over the hunting ring with its shadow exactly under it (`KronkSway` pins it over the
  floor), and at the lock it hitches up 3.2 m on its cable and shudders until the drop (`KronkPoses._hunt`).
- First lock times 0.55/0.7/0.45 (n38-c1): the human bot ate 14 of 26 slams (5 at the base) and died 7 times in 3
  fights (3). That is too hard: 0.55 s is not enough time to run 3.3 m out of a ring that sits on you. Moved to
  0.7/0.85/0.55 (n38-c1b).
- Numbers, humanduel seeds 1-3:
  - `on: false` (n38-c1off) gives exactly the base fight, and the meter reads `still_share` 0.66-0.68.
  - c1b: still_share 0.33-0.36, so he now stands still half as much.
  - c1b: taken 161.5 (168.7), deaths 4 (3), ttk 73.0 (74.5), slams 7 of 28 landed (5 of 26), dead 46/72/1/2.
  - Cancels 0: the slam fits out to 14 m and nobody got 15.5 m away before a lock.
- Tests: `test_kronk_press.gd` (9). `test_kronk_adapt` "got out of it" now stands Rivet 7.6 m away (the old 30 m
  drops the jab, the new behaviour), and `_play` puts him back on his spot. `test_kronk_stride`'s hash size counts
  the press's 20 bytes. Lint: gdformat and gdlint fixed; the other 20 checks are ok.

Film `build/film/c1-human` (same seed as base): the fight now drifts along the street with him. He turns between
blows, and the magnet hangs over Rivet's side of him and rises before it drops. At 32 px/m the hitch is visible
as the disc jumping up above the jib's head. In stills it is subtle; in motion it is a clear up-then-down.

## 01:30 cycle 2: gap 1 on his body, his own legs (commit d49b53ba4)

Design idea: with the zones off, two of his blows shared one pose (the jab and the backhand both drew the claw
back) and two of his drawings were still zones on the floor. Each blow should have its own silhouette, and
nothing should paint a shape on the floor.
- His own legs (`art/kronk_legs.png`). The art sub-agent (opus) used 5 of the 8 allowed images, one per view
  column, repainted over the war machine's poses and fitted frame by frame. The planted foot sits within 0.5 px
  of the old one, so `KronkGait`'s measured stride still holds. They are drawn in their own colours (no rust
  tint). `KronkTrunk.load_art()` now loads the trunk and the legs; it only uses the legs when his own trunk is
  there. Provenance: 5 lines in `steam/ai-provenance/2026-12.jsonl`. Seen in `build/film/c2-human` against
  `base-human` at the same second: heavy riveted pillars with striped stamp feet under the chained trunk. It
  reads as one machine; before, it was thin grey pipe legs tinted brown. Kept.
- The backhand (`claw_back`) winds the claw across his body to the far side (2.1 rad off the aim, 2.6 m out) and
  swings back across the fan. The jab draws it straight back (`KronkPoses.claw_at`).
- `KronkDraw` asks `BossTellView.zones_shown()` once. With the zones off, the storm lurch's landing ring is not
  drawn (the crouch and the bound tell it), and the pull's inward rings run round the magnet disc where it hangs
  (3.2 m) instead of down the whole 30 m fan.
- `press.fresh` (`reload`, `windup`): a reaction trigger seen while he is mid-blow is let go, with no miss and no
  cooldown. Whatever Rivet's hands are doing when Kronk is free is what he answers, so a swing still running as
  his recovery ends gets the jab. This is the boss side of gap 4: staying greedy past your window is told and
  punished, and the jab is parryable.
- Tests: `test_kronk_tells.gd` (3); `test_kronk_press.gd` +1 (the let-go trigger). 61 Kronk tests pass.
- Numbers n38-c2 (duel, humanduel, seeds 1-3; base in brackets):
  - Reactions: duel answered 32 (27), missed 39 (64). Humanduel answered 30 (22), missed 43 (58), at a mean
    latency of 1.1 ticks (17.7). He answers on the tick he is free.
  - The human bot pays for it: taken 199.7 (base 168.7, c1b 161.5), 5 deaths in 3 fights (3). The jab landed 15
    of 32 (6 of 20 at the base).
  - The duel bot, which parries the jab, is untouched: taken 29.5 (28.7), 0 deaths.
  - This is the gap 4 split I want: defence is what separates the two bots now.
  - still_share 0.31-0.36. `unseen` counts the ticks a trigger was let go, not sightings.

## 01:50 cycle 3: a stream wears his stance down slowly (commit 8136a005c)

Design idea (gap 4, boss side): a parry was worth 14 stance and a free blade hit about 13 (8 hp x 1.6), so
hitting him without stopping broke him as fast as defending did. Offence paid twice. The duel overrides this:
- Kronk's own stance numbers under the brain (`kronk.json duel.stance`, laid over his bosses.json row in place,
  so `BossStance` reads them live): melee_k 0.6, gun_k 0.3, parry 22, punish_k 2.5.
- A free hit is now worth about 4.8, a hit in the punish window 12, a parry 22: two parries break him.
- n38-c3 against c2:
  - duel: breaks 12 -> 16, ttk 72.7 -> 76.2, taken 28.0.
  - humanduel: breaks 12 -> 13, ttk 76.4 -> 73.6, taken 202.3, 5 deaths.
  - Honest read: more breaks for the defender, but no faster kill. The duel bot is still not the fastest
    winner. A parry only bought him the same punish window a dodged blow gives.
- Flank bots on c3 (`n38-c3f`, seeds 1-2), base in brackets (n37-finalf):
  - hug: 2/2, ttk 210.7, taken 502.5 (425), deaths 9 (7). Hugging stays expensive, more so.
  - kite: 1/2, ttk 220.9, taken 408 (245), deaths 7 (3). Kiting is still the slow way, but it costs much more.
    The pull caught 35 of 48 and the sweep that follows it landed 28 of 31. I did not bisect which change did
    this. Suspects: he walks on through a tell (he closes), and the sweep aims until 0.35 s before its blow.

## 02:20 cycle 4: the parry staggers him; the storm bound is told by his body (commit after 8136a005c)

Design ideas:
- Gap 4: a perfect parry must open more than any dodge. `press.reel_s` 0.8: a parried blow sets his recovery
  back 0.8 s, and all of it is the punish window (`BossFight.hurt` counts `t <= punish`, negative included). He
  rocks back off the blow, shaking (`KronkCarriage`), does not turn or walk while reeling, and the claw stays
  thrown out. KronkHook sees the parry by `BossStance.parry_tick`.
- Gap 1 (storm): with the ring gone, a 0.2 s crouch was the only warning of a quake. The storm crouch is now
  0.35 s, and the trunk leans 34 px toward the landing spot through it. This is movement before the blow: the
  push and the landing are unchanged.
- Refactor so no file passes 200 lines: `KronkQuake` (the storm helpers) out of `KronkStride`, and `KronkStill`
  (the turret meter) out of `KronkPress`.
- Numbers n38-c4 (duel, humanduel, seeds 1-3), c3 in brackets:
  - duel: ttk **66.6** (76.2; base 69.8), taken 27.3, 0 deaths, 49 parries -> 49 reels, 14 breaks.
  - humanduel: ttk 80.1 (73.6; base 74.5), taken 193.1, 4 deaths, 33 reels, 12 breaks.
  - Reaction misses: duel 32 (37), humanduel 22 (54).
  - **The perfect defender now wins fastest, by 13.5 s.** Before this cycle the two bots were within 3 s of each
    other in every build, base included. Gap 4's target shape is met on Kronk.
  - The cost shows in the dead-time meter: 1-2 s calm stretches 0 -> 35 (duel) and 3 -> 24 (human). Those are
    the reels: a parried blow's recovery is now 1.25-1.7 s. The meter counts them as calm, but they are Rivet's
    turn by design.

## 02:40 films of cycle 4, the next worst thing

- `build/film/c4-storm-kite` (`--phase=2`, kite bot): the kiter runs to the bottom of the street and Kronk ends
  up at the top of the frame with his body cut off under the boss bar. That is the boss camera's framing of a
  9 m giant, which the core lane is fixing (a per-boss drawn height). Not mine; noted for the report.
- `build/film/c4-duel` and `c4-hug`: the worst thing on screen is that **the giant is a ghost for much of the
  fight**. His drawn body is 8 m tall, so a Rivet anywhere up the floor behind him (the duel bot works his back
  a lot) faded the whole giant 55 %. Half the duel showed a see-through Kronk.

## 02:45 cycle 5: Rivet behind him is a silhouette, the giant stays solid (commit 3279c5c3d)

Design idea: use the arena's own occlusion language instead of erasing the boss. `KronkXray` (new, view) draws
Rivet over the giant as `PropOcclusion`'s ink silhouette with its cream rim, as strong as he is hidden. The body
now fades only 25 % (`KronkCarriage.SEE_THROUGH` 0.55 -> 0.25). Rejected: cutting a hole in the body around
Rivet. It reads as a bug, and it would need a mask the two-quad drawing does not have.

Film `build/film/c5-duel` against `c4-duel` at the same seed (`gtai-masters/n38/kronk/b1_...png`): at t444 the
giant was a pale ghost. Now he is solid, and Rivet is drawn over him. Kept. The first c5 film failed on a parse
error in `KronkXray` (two discarded return values): the unit tests never load the body view. Fixed in the next
commit. From here on, every view change gets a film before its numbers.

## 03:00 flank bots on the current build, and what costs a kiter (n38-c5f, n38-c5foff, seeds 1-2)

| bot | base (n37-finalf) | c5f (press on) | c5foff (press off) |
|---|---|---|---|
| kite | 1/2, 245 taken, 3 deaths | 1/2, 395, 6 | 1/2, 318.5, 5 |
| orbit | 2/2, 187.5, 1 | **0/2**, 460, 7 | - |

The press's share is the sweep: against the kiter it landed 28 of 31 with the press on and 13 of 31 with it off.
Tracking a 200-degree, 9.5 m fan until 0.35 s before the blow makes it nearly certain against anyone in range,
and the orbit bot (whose habit raises the sweep's weight) stopped winning. That breaks "kiting is the slow way",
and orbiting became a death trap instead of a weak strategy. The rest of the kite cost (245 -> 318.5 with the
press off) is the stance and seed noise. I did not chase it further.

## 03:10 cycle 6: his reads show; the sweep keeps its led aim (commit d1630a818)

- `crane_sweep` is out of `press.lock_s`: it keeps its n37 led aim, fixed at the pick. The jab still tracks.
- Design idea for gap 2's "reads show on screen": when a tell is picked as an instant reaction
  (`BossBrain.why == REACTION`), his trunk snaps 26 px at Rivet over 0.2 s and then draws back into the blow
  (`KronkCarriage._notice`). It is a flinch of attention you can learn to read: "he saw that".
- Numbers n38-c6, c4 in brackets:
  - duel: ttk 67.5 (66.6), taken 32.2.
  - humanduel: ttk 70.4 (80.1), taken 174.5 (193.1), 4 deaths.
  - Part of c4's 13.5 s gap between the defender and the human bot was the tracked sweep punishing the human
    bot. Now the defender is faster by 3 s, which is within seed noise on 3 seeds. Honest result: defence pays in
    stance and in damage taken (32 against 175), but not clearly in time.
  - Flank bots n38-c6f, base in brackets:
    - kite: 1/2, taken 255 (245), 3 deaths (3). Back to the slow way.
    - orbit: 2/2, ttk 223 (197.6), taken 269 (187.5), 3 deaths (1). Harder, but it wins again.
- Film `build/film/c6-human` passes (the reaction snap parses and draws).

## 03:40 cycle 7: the hitch is heard, he tugs at the stuck magnet (commit 9d57f412b)

- `kronk_hitch` cue (audio_cues.json, impact_metal pitched up, -6 dB), played once by `KronkBeats` on the tick the
  hunting ring stops following. The "move now" is heard as well as seen.
- While the magnet is stuck after a slam he leans after it and strains on the cable (`KronkCarriage`, 22 px
  pulsing). Before, he stood over it.
- Checks: `run_unit --changed=4b54d4c75` 182 passed; `run_scenarios --changed` 5 of 5 (the smoke set; no Kronk
  scenario is mapped).

## 03:50 cycle 8: walking his tells with the zones off (take.mjs probes give each attack's ticks)

`tools/bosses/take.mjs --boss=kronk --follow=boss` with the hug and kite bots, and stills at each tell's start,
middle, lock and blow:
- **The stomp was told wrong.** `KronkPoses` treated it as a slam whose ring sits on him. Through the tell the
  magnet swung in over his own trunk, and at the blow it lay on the floor at his feet, so it read as the magnet
  dropped on himself. The trunk's rise (26 px) did not read at 32 px/m. Fix (commit a8defbd25): the magnet is
  hoisted 2.4 m up at his side and stays up, and the trunk rears 50 px and comes down 44 px. Before | after:
  `gtai-masters/n38/kronk/b3_...`. The legs now visibly stretch as he rears and squat as he lands.
- The slam against the kiter (`b4_...`): the magnet hangs over the running kiter, stops and hitches up at the
  lock, then drops on the ring. The kiter turned back after the hitch and the ring came down behind him: the
  intended read.
- The pull (`b5_...`): the disc glows live with its field rings round it, and the drag's field lines tie Rivet
  to it. It reads without the 30 m fan.
- The sweep (`b6_...`): the magnet swings low out to one side before it crosses. It reads.

## 04:00 tried and reverted: a longer reel (reel_s 1.2, n38-c9)

Idea: if the parry's reel is longer, the parrier should kill faster. Measured on duel and humanduel, seeds 1-3,
c6 (reel 0.8) in brackets:
- duel: ttk 70.4 (67.5), taken 27.1 (32.2).
- humanduel: ttk 71.1 (70.4), taken 163.8 (174.5).
- Dead stretches of 2 s or more appeared: 5 for duel and 6 for humanduel.

The duel bot does not use the extra 0.4 s. Its own swing cadence caps its damage, so a longer reel only adds
calm. Reverted to 0.8. Defence pays on Kronk in damage taken (about 30 against 165-175) and in stance breaks;
it does not pay in time-to-kill by more than seed noise. Gap 5 says not to chase ttk, so I leave it there.

## 04:10 full human-bot fight (`build/film/c8-full`, 80 s of film)

He is down at tick 4003 (66.7 s): 4 stance breaks and finishers, 1 Rivet death (the respawn walk back is the
core lane's), the storm at about 45 s, and one magnet jam. Keeper: `gtai-masters/n38/kronk/c1_...`. In the
sheet he is never a ghost now, he moves along the street with the fight, and the magnet is up, over Rivet or in
the ground at every sample. There is no frame of him standing with his arms at rest while Rivet is in reach.

## 04:15 cycle 9: he comes on through his far blows (commit after this entry)

Design idea (gap 2, against a runner): through the pull's and the hurl's tells he stood still at range, and
against the kiter that was the meter's 0.45. `press.advance` (`magnet_pull`, `scrap_hurl`): he walks on at half
pace through those whole tells. The zone stays where the tell began (the blow is fixed from its first tick, as
before).
- n38-c10f, kite seeds 1-2: still_share 0.45 -> 0.34-0.37; taken 244 (c6f 255, base 245); 4 deaths (3); 1 of 2
  downed (1 of 2). Kiting stays the slow way.
- n38-c10, humanduel seeds 1-3: ttk 72.8, taken 186.9, 3 deaths, still_share 0.35-0.36 (noise against c6).

## 04:30 cycle 10: a parried giant stumbles (commit after 2db9b9ffc)

Seen in a duel take (`build/take/duel2`, a jab parried at t466, Kronk seen from behind): the reel barely
showed. A 30 px lean away from Rivet is hard to see on a body facing away. Design idea: a stagger is a step, not
a lean. `press.stumble_m` 0.8: over the first quarter second of the reel he stumbles 0.8 m back off Rivet in the
sim, so the legs take a heavy step. The trunk now rocks 40 px, sinks 24 px and shakes 9 px. The parrier has to
step in after him to punish, which is the follow-up the brief asks for.
- n38-c11 (duel, humanduel seeds 1-3), c6 in brackets: duel ttk 68.4 (67.5), taken 37.1 (32.2), 0 deaths;
  humanduel ttk 71.2 (70.4), taken 193.2 (174.5), 4 deaths (4). Within noise.

Considered and not built: a roll straight through a melee blow (`was_met` and not landed) earning the same reel
as a parry. It would answer gap 4's "perfect dodge opens a window". But the bots roll frame-exact (the orbit bot
rolled 143 of 161 sweeps at n37), so roll spam would become the strongest style. Lane x-defence is building the
shared perfect-dodge reward behind `--defence-pays`, and a Kronk copy would double it at the merge. Left for the
owner (calls).

## 04:45 final numbers of the frozen build (n38-final: duel, humanduel seeds 1-5; n38-finalf: hug, kite, orbit 1-2)

Committed as evidence. Seeds 1-3 of n38-final are identical to n38-c11: the sim is deterministic.

## 05:05 tried and reverted: armour on his plates (n38-c12, c12f)

Design idea (gap 4 names "armour or poise that a stream wears down only slowly"): a hit while he is free (idle,
telling, striking) takes 0.6 of its hp. His openings (a recovery, the reel, a stance break) and the stuck
magnet take all of it. It was `KronkArmour`, refunded on the arena's damaged signal. Against c11, seeds 1-3:
- duel: ttk 68.4 -> 81.5, taken 37.1 -> 47.1.
- humanduel: ttk 71.2 -> 83.9, taken 185.2.
- hug (1-2): **0/2 downed** (final: 2/2 at 199.5 s), taken 496.5, 8 deaths.

It does what gap 4 says about the streamer: hugging and mashing now loses. But the duel bot also hits him mostly
while he is free, so both duel bots slow down by the same 13 s and the defender is still not the fast winner.
It is +18 % time-to-kill for everyone, which gap 5 rules out. Reverted (`git restore`, the file deleted); the
numbers are kept in `evidence/bosses/n38-c12*-kronk.json`. Put to the owner as a call: armour that makes the
hug bot lose costs every fight time.

## 05:25 cycle 11: the counter after a parry (commit after this entry)

Design idea (gap 4: "a counter that deals more"): armour slowed everyone, so the reward goes where only the
defender gets it. A hit that lands while he reels from a parry bites 1.6 times as deep (`press.counter_k`), and
then the punish window's own factor applies on top (`KronkHook._counter`, on the arena's damaged signal before
BossHook routes the loss).
- n38-c13, seeds 1-3, c11 in brackets:
  - duel: ttk **62.1** (68.4), taken 29.4 (37.1), counters worth 22-30 hp a fight.
  - humanduel: ttk 69.0 (71.2), taken 161 (193.2), 3 deaths (4).
  - The defender is now the fastest winner by 7 s.
- hug (c13f): identical to finalf, because the hug bot never parries.

## 06:10 final numbers and films of the build with the counter

- n38-final2 (duel, humanduel seeds 1-5), n38-finalf (hug), n38-final2f (kite, orbit seeds 1-2). These are the
  final numbers. The flank bots never parry, so they are identical with and without the counter.
- Keepers in `gtai-masters/n38/kronk/` with `frames.json`, best first:
  - `a0_final_full_fight_humanbot_32ppm_zones_off.mp4`: down at about 70 s, 1 death, 4 breaks, 3 finishers.
  - `a1_before_after_humanbot_32ppm_same_seed.mp4`: base and final side by side, same seed.
  - `b0`-`b6`: stills of the parry reel, the ghost fix, the stomp, the legs, the hunting slam, the pull and the
    sweep.
- The full checks (unit, scenarios, lint) were started at 06:22 on `ea60c8cd4`.

## 06:45 full checks on ea60c8cd4

- Unit: 6543 passed, 4 failed, 2 skipped. Three are the known native-DLL city tests (`test_city_cop_fire`,
  `test_city_police_run` x2). The fourth was mine: the shared `test_boss_turn.gd` "aim stays put after the
  lock" begins Kronk's jab on a target 10 m away, past the jab's reach, and the press now drops such a tell
  before its lock. The test now stands the target at 5 m, inside the reach; what it asserts (the aim is fixed
  after the lock) is unchanged. A shared test file edit, listed in the report. 10 of 10 pass.
- Scenarios: 71 of 71 pass, no digest moved.
- Lint: all 22 checks pass.

## 06:50 view: a cultist's swipe is told by its hook (commit 3a17b29e1)

With the zones off, the painted cultist showed nothing through its 0.9 s tell: the drawn hook existed only
without the art. `KronkCultistView` (moved out of `KronkDraw`, which was past 200 lines) draws the hook over the
art too. It is carried short at rest, drawn back over the shoulder in the tell, and thrown 1.4 m out in the
blow, and the figure lunges with it. A take (`build/take/cult`) shows no script error. At 32 px/m the cultists
are small, so this is a minor gain.

## 06:55 tried and reverted: a fallback reaction row (n38-c14)

All of his answered reactions are the jab on a swing (`instant_by`: windup 49 for duel, 50 + 2 sprint for
humanduel), and the misses still outnumber the answers. I added a `windup -> claw_back` row after the jab in
his bosses.json reactions, so a swing seen while the jab is on cooldown still gets an answer. Seeds 1-5 came out
identical to final2 except +3 misses (the extra row is counted). The misses are not the jab's cooldown.
Reverted. Reading them needs per-trigger miss telemetry in the shared `BossReactions` (left as a next step).

## 07:10 where orbiting's cost comes from (n38-orbitoff: orbit seeds 1-2, `press.on: false`)

| orbit | downed | ttk | taken | deaths |
|---|---|---|---|---|
| base (n37-finalf) | 2/2 | 197.6 | 187.5 | 1 |
| press off (everything else of tonight on) | 2/2 | 205.2 | 165.5 | 1 |
| c6f (press on, before `advance`) | 2/2 | 223 | 269 | 3 |
| final (press with `advance`, stumble, counter) | 1/2 | 227.9 | 361 | 6 |

The press is the whole of it. The hunting slam and the tracked jab cost the orbiter about 100 hp a fight, and
walking on through the pull and the hurl another 90. Orbiting is an exploit, and it is now answered by his own
moves, so I keep it and put it to the owner.

## 07:15 cycle 12: which reactions miss, and a sprint seen mid-blow is let go (commit after this entry)

- Shared telemetry, 4 lines in `BossReactions`: `instant_missed_by`, the misses counted by trigger. Telemetry
  only; behaviour is unchanged.
- n38-c15 (seeds 1-3) shows where the misses are:
  - duel: fired windup 28; missed sprint 45, windup 2.
  - humanduel: fired windup 30, sprint 2; missed sprint 18, low_hp 11, windup 1.
  - The jab answer to a swing almost never misses now. The misses are sprints (a sprint seen while he is
    mid-blow expires) and low hp (the pull does not fit a Rivet inside 7 m).
- `press.fresh` gets `sprint`: a sprint seen mid-blow is let go like the swing and the reload. n38-c16: duel
  misses 47 -> 29 with an identical fight. The behaviour matches the rule: he answers what he sees once free.
- Tried and reverted: a `low_hp -> magnet_slam` fallback row in his bosses.json reactions. It fired once in 3
  fights, and low_hp still missed 14.

## 07:35 final numbers on 21b0b1c18 (n38-final3 seeds 1-5, n38-final3f seeds 1-2)

- duel and humanduel: the same fights as final2 (the sprint let-go changes only the miss count). Misses: duel
  85 -> 53, humanduel 72 -> 61.
- The flank bots sprint, so they changed. Fewer of their sprints are answered with a slam the moment he is free.

| bot | final2/finalf | final3f | base |
|---|---|---|---|
| hug | 2/2, 199.5 s, 372, 6 deaths | 2/2, 210.4 s, 455, 8 | 2/2, 199.5, 425, 7 |
| kite | 1/2, 222.3, 244, 4 | 2/2, 229.0, 244, 3 | 1/2, 233.8, 245, 3 |
| orbit | 1/2, 227.9, 361, 6 | 2/2, 212.4, 228.5, 2 | 2/2, 197.6, 187.5, 1 |

Orbiting is back near the base: the sprint answers were most of its extra cost. Kiting is the slow way (229 s).
Hugging stays expensive. These are the report's final numbers. The full checks run next.

## 08:35 close-out checks on 87ab… (the final build, 21b0b1c18 + docs)

- Unit, full suite: 6545 passed, 3 failed, 2 skipped. The 3 are the known native-DLL city tests
  (`test_city_cop_fire`, `test_city_police_run` x2).
- Scenarios: 71 of 71 pass, no digest moved.
- Lint: all 22 checks pass; no debt accepted.
- Keepers and `frames.json` are in `gtai-masters/n38/kronk/`. The harness refused a REPORT.md file, so the report
  is the lane's final message.
