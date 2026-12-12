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
