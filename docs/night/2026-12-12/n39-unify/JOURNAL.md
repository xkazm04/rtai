# n39 unify: JOURNAL

## Design note (22:10, after the first measurements, before the first build was measured)

What I saw on the base (main e363c5b36 + the umbrella row), five bosses, zones off, bots `duel` and
`humanduel`, seeds 1-2, `tools/bosses/numbers.mjs --quit=9000`:

- **Lane-best** (`--boss-brain=on --duel-kit=on --stance=on`): every boss falls to `duel` in 57-65 s and
  to `humanduel` in 55-62 s. The perfect defender is not faster than the sloppy one (gap 4 is open), and
  each boss answers a parry in his own way (King's 0.8 s stagger, Kronk's stumble and counter, Krump's
  batted arm, the stance bar breaking 6-13 times in two fights).
- **Everything on** (+ `--boss-track=on --defence-pays=on`): every boss falls to `duel` in 28-32 s with
  0-41 hp taken. It is the same fight five times: 10-15 perfect parries, each one a shared 1 s knock-down
  and a finisher; the stance bar never breaks (0 breaks on every boss), King never staggers, Kronk never
  reels. `humanduel` takes more from Servo (90 -> 141), Kronk (145 -> 169) and Torque (180 -> 188).

The worst three things, verified in code before building:
1. A perfect parry has two owners. `BossDefence.rebuffed` ends the recovery on its first tick, so the
   boss's own answer (KingStagger, KronkPress.reel, KrumpReel) never plays, and the boss lies down after
   every blow he throws: a stun-lock by defence.
2. Rivet's hits have two owners. `BossStance._on_damaged` returns early when the defence layer exists, so
   each boss's own stance block (`melee_k`, `gun_k`, `punish_k`: Kronk's poise) is replaced by one flat
   `wear`, and King's shrug and the shared brace both answer a stream.
3. A tell has two owners. With `--boss-track` `BossFight._step_windup` never calls the boss script's
   `track_windup`, `BossFight.locked` reads `track.planted` and every blow plants 18 ticks before the
   strike: King's, Servo's, Torque's, Krump's per-blow locks and Kronk's hunting crane are overridden
   (the two pending Kronk tests).

Approaches weighed: (a) pick a winner per boss by flag combination (no code: but then a boss either
loses the walk between blows or keeps the flattening); (b) rewrite the shared layers to read each boss's
tables (too wide for one night, and it would change `--boss-track` / `--defence-pays` alone); (c) one
switch plus one small table that names the owner of each concern per boss, with the shared layers
stepping aside where the boss owns it. Chosen: (c). `--duel-stack=on` (and `--n39=on`) implies the five
flags; `boss_duel.json` has one row per boss: `windup`, `check`, `between`, `perfect`, `stream`. A
perfect parry on a boss that answers it himself costs his stance `perfect_k` times the parry cost of his
own stance block and holds his own reel `perfect_hold_s` longer: one poise economy, the boss's.

Process decisions:
- The measuring matrix is about 150 fights; in the foreground it would take the night. It runs as ONE
  sequential queue in the background (one Godot at a time, a timeout per call, a PAUSE file I set before
  films, scenario runs and my own foreground fights), reduced to seeds 1-2 for `duel`/`humanduel` and
  seed 1 for `press`/`hug`/`kite`, fights capped at 150 s (`--quit=9000`: "not down by 150 s" counts as
  not won). Short `run_unit --select` calls overlap with it; the governor gates every launch.
- One cell (Servo lane, seed 2) ran while I added a class and logged 7930 script errors: thrown away
  and re-queued. Since then every new class is imported before the queue goes on.

## Cycle 1 (22:00-22:30): the switch and the owners

Built: `DuelStack` + flag row `duel_stack`; `boss_duel.json` + `BossDuelRow`; `BossTrack` steps aside
for a boss that owns his tell (`BossFight.locked` is the boss's own lock again, `BossTurn.track` and
`moves.track_windup` run as in the lane; the shared layer keeps the walk between blows and the dropped
swing where the row gives them to it); `BossDefenceOwn` (a perfect parry on a boss that answers it
himself: stance cost x `perfect_k`, his reel `perfect_hold_s` longer; King's stagger and Kronk's reel
are lengthened in place, the others get the recovery clock held); the boss's own stance block answers
Rivet's hits where `stream` = own. The two pending Kronk tests run under the stack with the crane as
the one owner of the ring.

First try, King, seeds 1-2 (lane -> everything on -> first unified build):
- `duel`: 56.8 s / 0 deaths / 22 taken -> 28.5 / 0 / 41 -> **51.8 / 2 / 165**. Worse than both.
- Cause, read in the code: with the defence layer present the bots play for the shared opening. They
  roll INTO a blow in its last 5 ticks (`BossBotRiposte.roll`) and never block. The n38 opening cut the
  blow; without it a blow that outlasts the i-frames lands when they end (`BossFight.step`, `open`).
  Rolling into a blow is not a read in any boss lane (King's `rolled_s` and Krump's slipped stomp ask
  for a blow that then MISSES).
- Fix: on a boss that answers a perfect parry himself the bots dodge as in the lanes
  (`BossDefenceOwn.answers` / `opens`), and a perfect roll earns the hold only when the blow then missed.
- King after the fix: `duel` **45.0 s / 0 deaths / 26 taken**, `humanduel` 58.1 s / 2 / 115 (lane 55.2 /
  2 / 123). The defender is now the fastest and takes what he took in the lane; 10 stance breaks in two
  fights (lane 9), 20 perfect parries, the stagger plays every time.

## Cycle 2 (22:30-22:55): who answers a stream

Baseline, `press` (always attacks), seed 1, lane-best -> everything on:
King 52.6 s won / 3 deaths -> not down in 150 s (85 % hp left) / 9 deaths; Servo 61.6 / 3 -> 74 % / 8;
Torque 64.6 / 4 -> 87 % / 8; Kronk 56.0 / 4 -> 75 % / 9; Krump 85.6 / 5 -> 63 % / 6.
So in every lane the presser still downs the boss (faster than the defender on King), and only the shared
brace stops him. No boss's own answer (King's shrug, Kronk's poise) is enough alone: `stream` = brace on
all five rows.

But the brace as merged has two edges that fight the lanes, both verified in the code:
- It counts hits in the punish window of a blow Rivet parried or slipped, and with it up every hit
  glances. King's stagger, Kronk's reel and Krump's batted arm are exactly the windows the lanes built to
  be hit in. Rule added (`BossDefenceOwn.his_stance`): in a window Rivet earned (the blow was parried or
  hit nothing; its punish window and his reel) the brace is down, hits never raise it, and each hit wears
  his stance by his OWN stance block (`melee_k`, `punish_k`), as in his lane.
- `BossFight.daze` returns false while braced, and every boss drops a lost swing through `daze(0)`
  (Servo, Torque, Kronk, Krump; the King through his own track). A braced boss therefore finished swings
  at empty ground. Under the stack a braced boss still drops his own tell; a real stun is still shrugged.
  With that every boss has his own drop: `check` = own on all five rows (the shared check stays in the
  code for a boss without one).

Servo, first unified numbers (brace at 3 contacts): `duel` 56.6 s / 0 deaths / 53 taken (lane 60.1 / 1 /
92), but `humanduel` 78.3 s / 4 deaths / 217 taken, with 37 braces in two fights: a three-swing chain
between his blows trips the brace on its third hit. `brace_hits` moved into the boss's own row
(`boss_duel.json`): 4 on King (his shrug's own count), Servo, Kronk and Krump (a three-swing chain lands
in full), 3 on Torque (the duellist's guard).

`BossDuelState` landed (e91cea800): the duel's state in one word (tracking, planted, striking,
recovering, staggered, checked, guard_broken) plus `braced`, `window_left` and `perfect_age`, read only,
for the bossart lane's views. Nothing draws from it yet tonight: that is theirs.

## Cycle 3 (22:55-23:20): the brace as poise through his own blows

Measured with the brace counting every contact (as merged in n38), seeds as noted:
- Servo `humanduel`, brace at 3 -> 4 -> 6 contacts: 78.3 s -> 78.2 s -> 71.9 s (lane 59.7 s), 37 -> 32 -> 13
  braces a fight pair. Torque `duel` 77.0 s (lane 60.5), `humanduel` 108.7 s / 4 deaths (lane 62.5 / 2), 66-69
  braces. Raising the count barely helps: the lane-tuned bots hit him all the time between his blows, the
  n38 opening and finisher that paid for the brace is gone on a boss that answers a parry himself, so the
  fight just loses its chip middle.
- Cause in one sentence: the brace cannot tell a defender who hits between blows from a presser who hits
  through them.

Rule built (`BossDefenceOwn.counts`, under the stack only): a hit counts toward the brace only while he
tells or strikes (Rivet trading through the tell). A hit between his blows is fair: no count, and it
wears his stance by his own stance block as in his lane. Hits between blows keep the stream alive
(`_last`), so a presser's in-tell hits add up over two or three quick blows. Once up, the brace still
glances everything until Rivet defends, slips a blow, or pauses, exactly as n38 built it.

Torque, seed 1, lane -> tell-only brace at 3 -> at 5:
- `duel` 58.1 s / 0 / 20 -> 57.4 / 0 / 19 (10 braces) -> not re-run at 5.
- `humanduel` 66.1 s / 1 death / 188 taken -> 87.7 / 2 / 207 (22 braces, 119 glanced hits: the late
  reader swings into the tell) -> **73.7 / 1 / 157** (7 braces).
- `press` at 5: not down in 150 s, 76 % hp left, 9 deaths (lane: down in 64.6 s with 4 deaths).
Rows: `brace_hits` 5 (King above his shrug's 4, so his own told shove answers first), 6 on Kronk (the
longest tells). Full unit run via `--changed`: 6748 passed, 3 failed (the three known native-DLL tests:
`test_city_cop_fire`, two in `test_city_police_run`), 2 skipped.

Also this cycle: the shared pick filter (`BossTrackCheck.fits`) steps aside for a boss that aims his
own tells (his lane's picks), and a perfect parry on a boss that answers it himself keeps the full
parry star (`BossParryFlash.perfect`): with no shield splitting above him it is the one cue besides his
longer reel. `tools/bosses/versus.mjs` prints the lane | unified table from the numbers folders.

## Cycle 4 (23:20-00:10): films, and what they show

Scenarios with every flag off: 71 ran, all ok, no digest moved (`city_chase.nav_max_us` could not be
judged: six other runs on the machine; a wall-clock budget, not a digest). Commit 163e5cae9.

Takes (25 s each, 32 px/m, zones off, same seed left and right; stills looked at as 3 s contact sheets):
- `01_king_duel_all_on_vs_unified.mp4`, the worst clash, `duel` bot. Left (the n38 layers simply on): the
  split shield opens above King after nearly every blow, he folds, a finisher lands; his bar is nearly
  empty at 15 s and he is off the car by 18 s. Right (unified): the full parry star at Rivet's guard on a
  perfect parry, King reels on his own stagger and fights on; a third of his bar is gone at 24 s.
- `02..06_<boss>_humanbot_lane_vs_unified.mp4`. The take tool's own count of ticks the boss moved:
  Servo 322 -> 747 of ~1370, Torque 584 -> 807, Kronk **127 -> 456** (he stood 90 % of the lane take),
  Krump 315 -> 684. That is the shared walk between blows (`between` = shared), the one thing no boss
  lane wrote. Kronk's row went from own to shared after this (his lane's idle-in-reach was 33-40 %).
- Seen and not fixed: Torque's `sole slide` goes 2.3 -> 2.7 with the shared walk (his gait does not step
  on every shared step: the view's job); Krump's fight sits against the top wall in both takes, half
  under the roof line; in the Torque pair the fight leaves my centre crop after 12 s (re-filmed with the
  camera on the pair's middle).

King `humanduel` on the final code, brace at 5 (seeds 1-2): 61.5 s / 2 deaths / 165 taken against the
lane's 55.2 / 2 / 123; 5-9 braces and 35-54 glanced hits a fight (the late reader trades with the car's
snap blows). Trial: King's `brace_hits` 7.

## Cycle 5 (00:10-00:45): the rows, boss by boss

Final-code cells, seeds 1-2 (lane-best -> unified; time to down / Rivet's deaths over both fights / hp
taken per fight):
- **Servo**, brace at 5: `duel` 60.1 s / 1 / 92 -> 49.1 / 0 / 25; `humanduel` 59.7 / 3 / 192 -> 70.6 / 4 /
  249 with 15 braces: the late reader is still braced too often. `brace_hits` 5 -> 8 on four bosses, 9 on
  Kronk ("about three of his blows traded through with no defence between them").
- **Kronk**, shared walk between blows, brace at 9: `duel` 65.4 / 0 / 31 -> 50.5 / 0 / 1; `humanduel` 56.3 /
  2 / 145 -> 56.5 / 2 / 127; idle-in-reach 33-40 % -> 2-3 %. Kept.
- **Krump**, brace at 8: `duel` 59.0 / 0 / 17 -> 45.0 / 0 / 0; `humanduel` 63.7 / 3 / 183 -> 56.3 / 2 / 165;
  idle-in-reach 10 % -> 2-3 %.
- **King**, brace 7 -> 8: `duel` 56.8 / 0 / 22 -> 50.1 / 0 / 30; `humanduel` 55.2 / 2 / 123 -> 51.6 / 2 / 120
  (at 5 it was 61.5 / 2 / 165); `press` down in 52.6 s with 3 deaths -> not down in 150 s, 55 % hp left,
  9 deaths.
- **Torque** is the one that did not come out ahead. Brace 8, shared walk: `duel` 60.5 -> 68.7 s (the
  defender SLOWER than in the lane and slower than `humanduel`), 10 dead gaps of 2 s or more against 5.
  Trial 1, his own footwork between blows: 65.3 s, `humanduel` 63.5 / 2 / 142 (lane 62.5 / 2 / 180). Still
  5 s behind. With 14-17 perfect parries a fight, each holding his recovery 0.4 s longer, the fight grew
  by about the held time: his own answer to a parry is a breath he stands through (`phrase.rebuffed`),
  not a reel, and the bot does not land more in the hold. Trial 2 (his final row): no hold,
  `perfect_k` 3 (the perfect parry pays through his stance only), own footwork.

Process slip: the queue's PAUSE wait is capped at 20 minutes and the film batch took 22, so one
measuring cell (Servo, later re-run) overlapped the last film for two minutes. And two queue lines I
added with `sed -i` never ran (the queue reads the old file): the Torque and Servo cells were run by
hand afterwards.

Torque, trial 2 result (no hold, `perfect_k` 3, own footwork): `duel` 68.6 s, `humanduel` 76.4 s / 3
deaths / 244 taken, 9 stance breaks in two fights. More breaks made his fight longer (2 s on the floor
each, and a downed boss's hp stops at the half-way line of his next phase). Final row: no hold,
`perfect_k` 1, own footwork: `duel` 59.3 s / 0 / 19 (lane 60.5 / 0 / 24), `humanduel` 68.1 s / 2 / 200
(lane 62.5 / 2 / 180), `press` not down in 150 s (37 % hp left, 7 deaths; lane: down in 64.6 s with 4).
Torque is the lane fight plus the brace: the perfect parry has nothing of his own to pay through.

Servo at brace 8: `duel` 46.8 s / 0 / 49, `humanduel` 63.2 s / 3 / 206 (lane 59.7 / 3 / 192), `press` not
down (42 % left, 8 deaths).

Correction (00:55), after reading the per-seed rows and Torque's own telemetry: the "more breaks made
his fight longer" line above is a guess I cannot stand behind. The triple-stance trial was 83.3 s on
seed 1 and 53.9 s on seed 2 (lane 58.1 / 62.9): one bad seed, not a trend. The hold trial was slower on
both seeds (62.7 / 67.9), and in it he cut 10 breaths short against 5 in the lane (`breaths_cut`), which
fits "a held recovery pushes his next phrase into the breath where the bot lands its chain" but does not
prove it. Two seeds cannot carry a Torque decision; his row went back to his lane's own answers because
nothing was reliably better, and the report says so.

Umbrella check: `--n39=on --boss=king`, `duel` seed 1, gives the same fight as `--duel-stack=on` to the
tick (51.5 s, 5.2 hp taken, 3208 ticks, same stance block).

## Cycle 6 (00:45-01:30): the last cells, and a hole found late

Final-rows cells (seed 1): `press` not down in 150 s on King (55 % hp left, 9 deaths), Servo (42 %, 8),
Torque (37 %, 7), Kronk (51 %, 9). But **Krump: down in 99.8 s with 6 deaths** (lane 85.6 s, 5 deaths),
the brace up once. `hug`: 0 braces on all five; King still down in 139.9 s with 3 deaths (lane 134.6 s,
2), Torque's hugger takes no damage in either configuration. `kite`: as in the lanes (0 braces; King
down in 145 s, the others not in 150 s; Kronk 36 % left against the lane's 37 %).

Cause, read in my own rule: `BossDefenceOwn.step` called ANY blow that hit nothing a window Rivet
earned. A presser Krump's blows miss, and a hugger every boss's blows miss, so the count reset each
time. n38's clean-miss rule had the condition I dropped: no hit of Rivet's during the live frames.
Fix written at 01:05 (uncommitted while it is measured): a miss is earned only when Rivet's last
contact is older than the strike's live frames, and a hit counts toward the brace only from inside
3.5 m of his body (the King's own shrug distance), so a kiter's shots never armour a boss. Two new
assertions; the stack's tests pass (28). Measuring `press` and `hug` on all five, then `duel` and
`humanduel`. If it is not clearly better by 01:30 it is reverted and the committed report stands.

Process slip, found at 01:03: queue 2 (started 22:47, the first unified pass) was never stopped when I
started queue 3 at 23:34. Both obeyed the same PAUSE file, so from 23:34 to 01:03 there were at times
two of my fights running at once, against the "one heavy job" rule. The cells in the report's table are
from queue 3 and from cells run by hand on the final rows; queue 2's own unified cells (`m/u3`) are
stale-row runs and are not used. Its lane cells (`hug`, `kite`) are used: lane-best does not read my rows.

Result of the late fix (01:07-01:14, `press` on five bosses, `hug` on King and Torque, seed 1): Krump's
presser fight identical to the tick (99.8 s, 6 deaths, 1 brace); King's hugger still wins (135.4 s, 3
deaths, 0 braces; before 139.9 s); Torque's hugger still takes 0; the pressed bosses kept 58 % (King,
before 55), 61 % (Servo, 41), 47 % (Torque, 37), 34 % (Kronk, 51). Not the cause on Krump, not the cause
for the hugger, mixed on the rest. **Reverted** (it was never committed); the committed rows and table
stand. Open: why the brace never builds on a hugger, and Krump's gaps against a presser (idle 50 %,
one gap of 5.2 s).

Close (01:15): `run_unit.mjs --changed` against main, then the report.

Close (01:20): `run_unit.mjs --changed` against main on the final tree: 6748 passed, 3 failed (the three
known native-DLL tests), 2 skipped. Scenarios (71, flags off, all ok) were run on 163e5cae9; nothing a
flag-off run reads has changed since. Full lint passed at d40b09238, scoped lint at every commit after.
One commit of mine (d40b09238) carried two failing tests of my own for ten minutes (the hook does not
run GUT; fixed in bd2b82b11). Report written from the final-rows cells (`build/unify/m/a` lane-best,
`build/unify/m/f` unified). Nothing of mine is left running.

# Round 2 (2026-12-13, 01:24 to 09:30; base d71fe9fec, all ten lanes merged)

## Cycle 1 (01:24-02:00): the stack next to the other nine lanes, and the seams

Read before filming (the three lanes that draw on my state): bossart's `BossHurt` (Krump, Servo, Kronk
reel 36 ticks from `BossStance.parry_tick`; King and Torque do not use it), impact's `ClashWatch` and
rivet's `RivetBeatsView`.

The clash, found in the code and not in a film: impact and rivet hear a duel through three things the
SHARED opening sends: `BossDefence.earned` moving (a perfect parry), `StanceTally.broke` (an opening)
and `StanceTally.finished` (the counter-strike). Under the stack every boss answers a perfect parry
himself, so `earned` never moved, nothing "broke" and nothing "finished": with `--n39=on` impact's
perfect-parry flare, its roll answer and its counter-strike frame, and Rivet's "now" crouch, can only
fire on a real stance break. Each lane ran `--n39=on` on its own branch, where the stack did not exist.

Built (seam decisions of round2.md):
- `BossDefence.perfect(timing, dodge)`: the ONE function that judges a perfectly timed parry or roll in
  a boss duel (was two inline tests). The rivet lane's single definition replaces its body.
- `BossDefence.turned`: the tick of Rivet's last timed parry. `BossDuelState.parried_age(f)` /
  `parried_k(f)` / `PARRIED_TICKS` (36): the same 0.6 s "he was just parried" read for all five, from the
  fight alone (no BossStance needed), with or without the stack.
- The reel floor (`BossDefenceOwn._reel_floor`, stack only): a parried boss's recovery never ends inside
  those 36 ticks. Verified cause: Torque's jab recovers in 15 ticks and his hook in 21, the King's jab in
  18 (his stagger then holds 48), Krump's jab in 21: a view drawing 0.6 s of "parried" on Torque would
  have drawn it over his next tell. A longer recovery or reel is not touched; the perfect hold comes on
  top (its ticks do not count toward the floor). This is also Torque's missing reel (round 1, call 5).
- `BossDuelState.opened(f)`: he is held open by a PERFECT parry or roll right now (his own reel under
  the stack, or the shared riposte). `BossDuelState.counter_age(f)`: ticks since Rivet's first hit in
  that opening (or the riposte's blow); -1 = none.
- `BossDefence.earned` now also moves on a perfect PARRY the boss answers himself, so impact's flare
  fires today without a change on its side (a roll is judged later and stays on `own.perfect_at`:
  moving `earned` there would make impact call the NEXT ordinary parry perfect). My own shield view
  ignores it for such a boss (no split shield, no burst: he is not laid open).
- The parry star is not touched. `boss_defence.gd` stays at its accepted 214 lines (telemetry moved to
  `BossDuelState.stats`).

Process slip (01:35): I edited boss scripts while the film queue ran; the Kronk take loaded a half-made
class and logged 263 script errors. Thrown away. Rule for the rest of the night: no `.gd` edit while a
run of mine is going; reading, tools and the journal only.

Films under `--n39=on` (humanduel, seed 1, 1500 ticks, the game's boss camera, 1280x720; looked at as
contact sheets and as 400x300 close-ups cut at the probe's event ticks: the take's probe now writes
`BossDuelState` per tick): no script error on any of the five. A perfect parry shows impact's flare
with rays, the star at Rivet's guard and the ring (King t643, Torque t183 and t816, Krump t804, Servo
t523); the brace's ink shield stands above Kronk, Servo and Torque. Nothing of mine is drawn over
another lane's layer. What a still shows and I do not own: Rivet standing north of a tall boss is drawn
inside his body (Kronk, Krump), and Krump's fight sits under the top wall and the boss bar (round 1's
note). The human bot parried perfectly once or twice in 25 s and never imperfectly: its guard came up
exactly 2 ticks before every blow it read. That is a bot, not a person (cycle 2).
Commit 3e5f909d7. The debt ratchet stopped the first try on two lines: my take probe (+14 dev lines)
and the squad lane's open `arena_squad.gd` line; both accepted in the ledger with the reason.

## Cycle 2 (02:00-): the bots more like a person, then the open points measured on them

Round 1's table reads wrongly in one way: the bots respawn and the boss keeps his damage, so "wins"
with deaths are not wins. `versus.mjs --lives` now prints the boss hp one Rivet life removes. On round
1's own cells that changes the list of open points:
- `press`: 17-25 % of the boss per life in the lanes, 4.5-8 % under the stack on four bosses, and
  **Krump 16.7 -> 14.3 %: not answered** (confirmed).
- `hug`: 12-33 % per life on King, Servo, Kronk and Krump (the hugger dies 3-5 times; their tables
  already hold rear blows: turn_sweep, claw_back, backhand, rotor_backhand / vault, and the picker
  uses them, 24 of the King's 70 picks). **Torque 80 % in 150 s with no death and no damage**: the
  one real hug exploit. Round 1's "no boss answers a hug with his own move" was wrong as written.
- `kite`: 50 % per life on King (145 s), 77 % on Torque in 150 s with no death: slow but safe on Torque.

Verified causes before building:
- Krump and the presser: Krump's shield turns or swallows the presser's hits outside his recoveries
  (clangs 38, swallowed 13, reflected 14 in that fight), so what the presser deals lands in the
  recoveries of blows that had just hit him. My round-1 rule called every recovery "between blows:
  fair, not counted", so the brace saw almost nothing (1 brace, 23 glanced hits; King 4 / 486).
- Torque and the hugger: his cones face front, his ward covers the front 70 degrees, and his one hop
  answers a swinging blade only. A Rivet with a gun at his back meets no move at all between his blows.

Built (stack only):
- A trade counts: a hit in the recovery of a blow that landed clean on Rivet (not parried, not blocked)
  counts toward the brace like a hit through the tell (`BossDefenceOwn.counts`).
- Torque makes room (`boss_duel.json` `crowd_s` 0.5, the other four 0): crowded by a gun (inside his
  hop's reach, no blade swinging, at his back or a shot in the last 45 ticks) for half a second, he
  hops out with his own hop, away from Rivet and facing him: the rounds meet his forearms again and
  the lunge has its distance. Body-told (the hop), answerable (chase or roll after him), no hazard.
- Bots: `BossBotRead.lead`: the human bot's guard comes up -2..+5 ticks off the perfect bot's lead,
  rolled per tell (1 in 8 too late, 3 in 8 perfect, 4 in 8 an ordinary parry); `humanhug` and
  `humankite` in `numbers.mjs` (the exploit styles with a person's late and missed reads).
- Telemetry `BossCrowd` (never hashed): the share of the fight Rivet hugged, the share behind, and the
  ticks his hits landed from behind.

Measured (02:00-02:06, seed 1 unless noted; `life` = boss hp one Rivet life removes):
- **Krump, `press`**: down in 99.8 s with 6 deaths (14 % per life) -> **not down in 150 s, 18 % left,
  8 deaths, 9 % per life**; the brace went up 8 times (224 glanced hits; before 1 and 23). Kept.
- **Torque's hop from a gun: not better, reverted.** `hug` (the perfect dodger): 80 % of his hp in
  150 s -> 87 %, 27 hops; the bot took 10 hp (before 0). The telemetry shows why the premise was wrong:
  the hugger is inside 2 m of his skin 53-70 % of the fight but in his rear 120 degrees only 1-2 % of it
  (he turns at 330 degrees a second; 8 of 331 hit ticks came from behind). He is shot from the FRONT at
  arm's length while he winds up, strikes and recovers (the ward is a standing guard), and each hop
  dropped the ward and delayed his next blow. What the perfect hugger "exploits" is frame-perfect
  dodging of 93 told blows, which no move answers and no person does:
- **`humanhug` on Torque** (the same style with a person's reads): lane 5 deaths, 12 % per life; stack
  4 deaths, 14 %. `humanduel`: 2 deaths, 33-50 % per life. So for a person hugging Torque is the worse
  way to fight him, in his lane already. Nothing more is built for it; the report's table carries
  `humanhug` for all five.
- **Torque with the reel floor**: `duel` 59.7 / 60.4 s (lane 58.1 / 62.9, round 1's row 59.3): the
  0.6 s reel changes nothing for the perfect defender's time. Everything downs Torque in 60-77 s; what
  defence buys on him is hp (18 taken against 130-277), not time. `humanduel` on the new bot: lane
  70.7 / 66.7 s, 4 deaths, 252 taken; stack 76.5 / 77.3 s, 3 deaths, 178 taken, 3 and 6 braces.
- The new human bot is weaker everywhere, as meant: of 15-17 parries a fight 9-13 are perfect (before
  all), and one tell in eight is guarded too late.

Commit 4d6e7df01 (trades, the human guard, `BossCrowd`, `humanhug` / `humankite`).

## Cycle 3 (02:10-02:50): the matrix on the new bots (King, Servo, Kronk, Krump), and who gets behind

Canary first: `king` lane-best `duel` seed 1 on the merged base is round 1's fight to the tick (60.9 s,
3771 ticks, 31.6 hp taken): with every n39 flag off the other nine lanes change nothing in a duel, so
round 1's lane cells for `duel`, `press`, `hug` and `kite` stand. `humanduel` was re-run in both
columns (the bot changed) and `humanhug` is new.

The hugger, with a person's reads (`humanhug`, seed 1, 150 s; "behind" = inside 2 m of the skin AND in
the boss's rear 120 degrees; hits = ticks one of Rivet's hits landed):

| boss | lane: behind | hits from behind | deaths | boss hp per life | stack: behind | hits from behind | deaths | per life |
|---|---|---|---|---|---|---|---|---|
| King | 22.8 % | 102 of 256 | 4 (down in 143 s) | 20 % | 1.3 % | 10 of 246 | 5 (not down) | 16 % |
| Servo | 14.7 % | 59 of 279 | 3 | 19 % | 0.6 % | 3 of 281 | 5 | 12 % |
| Kronk | 23.5 % | 82 of 275 | 3 | 21 % | 6.7 % | 19 of 240 | 5 | 12 % |
| Krump | 7.2 % | 33 of 198 | 6 | 11 % | 0 % | 1 of 157 | 7 | 7 % |
| Torque | 1.8 % | 8 of 294 | 5 | 12 % | (re-run without the hop) | | | |

So the hugger IS answered under the stack, by the bodies: the shared walk between blows keeps every
boss turned to Rivet (in the lanes King, Servo and Kronk stood while he walked round them: a fifth of
the fight at their backs, a third of his hits from there), the hugger ends in front of the blows and
dies 5-7 times. Nobody hugging gets a boss down in 150 s any more. The rear blows of each table
(turn_sweep, claw_back, backhand, rotor_backhand) stay as the answer for the 1-7 % that is left.
Round 1's sentence "no boss answers a hug with his own move" was wrong; what was missing was the
number that shows it.

The other cells (seeds 1-2 `duel` / `humanduel`, seed 1 the rest; lane -> stack):
- `humanduel` (new bot): King 55.3 + 58.3 s, 1 death, 126 taken -> 48.6 + 60.0 s, 1 death, 109;
  Servo 65.9 + 63.0 s, 3 deaths, 206 -> 59.8 + 66.2 s, 2 deaths, 135; Kronk 56.3 + 57.3 s, 2 deaths,
  156 -> 51.8 + 56.3 s, 1 death, 94; Krump 50.3 + 55.9 s, 1 death, 111 -> 50.3 + 56.4 s, 1 death, 102.
  The person-like defender is nowhere punished more than in the lane; Servo and Kronk are clearly kinder.
- `press` with trades counted: King 71 % left, 9 deaths (round 1: 55 %); Servo 48 % (42); Kronk 56 %
  (51); Krump 18 % left and 8 deaths (round 1: down in 100 s).
- `duel` with the reel floor against round 1 without it: King 50.1 -> 50.1 s, Kronk 50.5 -> 50.6,
  Servo 46.8 -> 49.5, Krump 45.0 -> **58.8** (48.3 and 69.3). One Krump seed is 25 s longer, with 6
  stance breaks against 4 and 26 blows against 19. Two seeds cannot say whether the floor did that:
  running Krump `duel` seeds 1-6 with the floor at 0.6 s and at 0 (it is a row value now,
  `boss_duel.json` `parried_s`), and Torque's row with the hold and the stance factor back on four seeds.

## Cycle 4 (02:50-03:15): what a longer reel costs, measured on six and four seeds

Krump `duel`, seeds 1-6, the reel floor at 0.6 s against 0 (`parried_s`): 48.3, 69.3, 40.7, 47.6, 42.5,
47.1 s (mean 49.3, median 47.4) against 45.3, 44.6, 44.0, 44.9, 45.1, 45.1 s (mean 44.8). Four seeds
2-3 s slower, two 3 s faster, one 25 s slower (the general's last stand on foot dragged: 12 sabre
blows against 4, 6 of Rivet's swings dodged). Cause, as far as the rows explain it: for the perfect
defender the parry itself is the weapon (a perfect parry costs Krump 32 of 50 stance, two break him),
so a boss who starts his next blow later gives the perfect bot fewer parries a second.
**Kept on all five** for what it is for: no tell begins while a body is still drawn parried (without it
the first 0.25 s of Krump's next jab would be drawn under the reel), and the person-like defender is
not slower on any boss and takes 8-40 % less (cycle 3). The price is 2-3 s on the frame-perfect bot on
Krump and Servo; he is still the fastest on all five.

Torque, four seeds, his row with the hold and the stance factor back (`perfect_hold_s` 0.4,
`perfect_k` 2) on top of the floor: `duel` 72.3, 65.1, 66.1, 67.7 s (mean 67.8) against 59.7, 60.4,
66.3, 59.8 (mean 61.6) on the kept row: slower on three seeds of four, the same on one. `humanduel`
71.3 s / 3 deaths / 133 taken against 72.2 / 4 / 139: no difference. **Not kept** (the third time a
hold on Torque measured slower: round 1 twice on two seeds, now on four). On Torque a reel buys
Rivet nothing in time: he is hit between blows anyway (hits in a reel are worth 1.25), a parry costs
5 of his 60 stance, and his own tempo is what the fight runs on. What defence buys on him is hp:
the perfect defender takes 19 a fight, the person-like one 139, the presser dies seven times.
The floor itself is good to the person on Torque: `humanduel` under the stack 72.2 s, 1.0 death and
139 hp a fight (four seeds) against the lane's 68.7 s, 2.0 deaths and 252 hp (two seeds): after a
parried jab there is 0.6 s before the next blow of the phrase instead of 0.25.

## Cycle 5 (03:00-): the `--n39=on` column, and the first real clash

King under `--n39=on` (seeds 1-2) against the stack alone: `duel` 61.9 s / 1 death / 118 taken and
69.9 s / 2 deaths / 242 against 51.5 / 0 / 5 and 48.7 / 0 / 54; `humanduel` 76.6 s / 2 / 254 and 82.5 s
/ 3 / 359 against 48.6 / 0 / 68 and 60.0 / 1 / 150. The perfect defender DIES under the umbrella, parries
6-7 blows instead of 10-11 and is braced 4-8 times a fight instead of never.
Cause, read in the code (not a guess): the rivet lane's sim half of `--rivet-feel` (64db134a9): "a melee
press under the raised guard starts the swing; the guard gives way and comes back on a new guard
press". The duel bot presses melee every 4th tick whatever it does, also on the ticks it holds the
guard for a parry (`BossBot._read`: the melee bit, then `|=` the guard bit). On the base that press was
lost; under `--rivet-feel` it throws the guard away two ticks before the blow lands. A person who
means to parry does not mash attack under the guard, so this is the bot, not the game: the bot drops
its melee press on a tick it guards, only when the rivet lane's rule is on (`RivetBeats.strikes()`), so
the lane and stack columns keep their fights tick for tick. The `press`, `hug`, `humanhug` and `kite`
bots never guard: their n39 cells of the running queue stand; `duel` and `humanduel` are re-run.

Before the fix the clash was on all five (seeds 1-2, `--n39=on`): the perfect defender died on King
(3 deaths in two fights), Servo (1), Krump (2) and Torque (4, 76 and 80 s); the person-like defender
needed 122 and 126 s on Torque with 9 deaths. After it (04:05, the same seeds) `--n39=on` plays the
stack's own fights: King 51.5 / 48.7 s, Servo 48.5 / 50.5, Torque 59.7 / 60.4, Krump 48.3 / 69.3 with
no death, `humanduel` to the same digits; only Kronk differs a little (56.0 and 51.0 s against 50.1
and 51.0; `humanduel` 53.7 s / 170 taken on seed 2 against 56.3 / 148). The canary (`king` stack
`duel` seed 1) is unchanged by the bot edit: 51.5 s, 5 hp. The four exploit styles gave the same cells
under `--n39=on` as under the stack alone before and after (they never guard).
For the owner's hands this means: under `--n39=on` a press of attack while the guard is held is a
swing and the guard is gone until guard is pressed again. Parry first, then swing.

# Round 3 (Opus, finish; 2026-12-13 from 13:05, base 25659b72c)

The cut-off session left one edit: `boss_duel.json` Torque `brace_hits` 8 -> 10, with no journal line. Its
cells exist (`build/unify/r2/m7`, 04:55): it was the next step of item 3 ("Torque, the weakest duel"): his
person-like defender was braced 3-6 times a fight under the stack and needed 72.2 s against the lane's 63.5.
On those cells (humanduel seeds 1-4, press seed 1) brace 10 gives humanduel 72.2 -> 64.7 s, 4 -> 2 deaths,
139 -> 110 hp taken, braces 15 -> 9 in four fights; the presser still fails (66 -> 56 % left, 8 -> 7
deaths). The perfect defender is never braced on Torque (0 in every fight), so his cells cannot move.
Finishing it: the hugger with a person's reads and the `--n39=on` column at 10, then keep or revert.

Item 1 (films per boss under `--n39=on`): the round-2 takes exist in the masters (`r2_<boss>_humanbot_base_vs_n39`,
`r2_krump_press_`, `r2_king_humanhug_`, filmed 04:05-04:36 after the bot-guard fix, 0 script errors each) but
were never written up. Looked at as contact sheets (a pair every 4 s) and at the perfect-parry strip on
Torque: bossart's poses, impact's flare and ring, rivet's crouch and my brace shield sit together with no
layer drawn over another and no frozen or doubled body. Nothing in my area to fix from them.

Torque at brace 10, `humanhug` seed 1: 31 % left, 4 deaths, 522 taken, 5 braces (at 8: 32 %, 4, 471, 5):
the same fight; hugging is still the worse way for a person. `kite`, `hug`, `humankite` and `duel` never
brace on Torque (0 in every fight), so 10 cannot move them.

`--n39=on` at brace 10 (Torque, seeds 1-2): `duel` 59.7 / 60.4 s, 0 deaths (identical to brace 8, never
braced); `humanduel` 57.9 / 69.8 s, 0 + 1 deaths, 83 / 179 hp, 1 + 3 braces (at 8: 76.5 / 77.3 s, 1 + 2
deaths, 130 / 227 hp, 3 + 6 braces). `press` 56 % left, 7 deaths; `humanhug` 31 % left, 4 deaths: the
same fights as the stack alone. **Kept: Torque's `brace_hits` is 10.** With it Torque's person-like duel
is as long as in his lane (64.7 s against 63.5, four seeds) with fewer deaths (2 against 5) and 41 % less
hp taken, and the presser still cannot down him. Round 2's item 3 for Torque ends here: the 0.6 s reel
floor (round 2) is his reel after a parry, the brace no longer taxes the late reader, the hugger is the
worse way for a person. What stays weak on him is listed in the report.

Checks for this step: `run_unit.mjs --changed` (it ran the suite): 7028 passed, 0 failed, 2 skipped.
Full lint: 21 of 22 checks pass; `tool-tests` failed on five `tools/lib/snapshot.test.mjs` tests (the
tooling lane's snapshot leases, timing under load); the same file alone: 8 pass, 0 fail. Not mine.

## Round 3 close

The film under `--n39=on` at brace 10 (Torque, humanduel seed 1, 25 s): the shield is up 71 ticks against
218 in the round-2 take at brace 8, and Torque ends at 241 hp against 253. Encoded beside the round-2
take as `r3_torque_humanbot_n39_brace8_vs_brace10.mp4`, raw take deleted. Round 2's list is done. The
single worst thing left in my area is Torque's perfect parry, which has no body to pay through, and that
is design (call 5), not something to start here.
Close: `run_scenarios --changed=main` 63 passed (flags off); `run_unit --changed=main` 7028 passed,
0 failed, 2 skipped; full lint 21/22 (the tooling lane's `snapshot.test.mjs`, which passes alone).
`REPORT.md` rewritten for the whole night; `frames.json` rewritten best first. Nothing of mine is running.

# Round 4 (verdict)

Opus 5.5, 2026-12-13 from 18:05. The owner approved every recommended call. My approved actions, in
order: (1) the umbrella plays the street with the stance book, (2) a death gives the boss back his
current phase, (3) Torque's designed reel, (4) the duel bots' human profile on `BotHand`; then the
"still weak" list. Worktree was clean on `79fecb14a`.

## 1. `--n39=on` implies `--stance=on` (18:10-18:25)

`DuelStack.imply` now has `UMBRELLA_SIDE = ["--stance"]`, added whenever `--n39=on` is on the line,
with or without the stack (`--n39=on --duel-stack=off` still has the book); an explicit `--stance=off`
wins (the implied value is only written when the flag is not named). Every CombatArena (the gauntlet,
quest 1's collect-call stage, survival) builds its `duel` from `Duel.from_flags()`, which reads
`--stance`, so one line reaches both. Test: `test_the_umbrella_alone_turns_the_stance_book_on_in_the_street_too`
(the book is built under the umbrella, absent with `[]`, `--n39=off`, `--duel-stack=on` alone).
Gauntlet bot, `--bot-style=duel`, average, seed 1, 3 waves, `--entry-flags="--n39=on"`: the run's
`style.stance` block exists (it is written only when the book is on) and reads 1 parry, 1 break,
1 finisher by wave 3. `test_duel_stack`: 9 passed.

## 2. A death gives the boss back his phase (18:25-18:45)

`BossPhaseBack` (new, `features/bosses/boss_phase_back.gd`), owned by `BossRespawn` and stepped on
the tick a death is counted (the arena's respawn; before the embedded check, so the gauntlet's boss
wave gets it too). Under the stack only: the boss's hp goes back to `spec.hp * phases[phase].hp_below`,
the hp his current phase began at (phase 1: all of it). A line already crossed stays crossed (held
at the next line, changing phase, defeated: nothing given). Nothing tuned: the value is the phase
table's own. Telemetry rides the brain block (`BossMeter.telemetry`: `phase_resets`,
`hp_given_back` as a share of his bar). Tests: `test_boss_phase_back.gd` (5).
The bots' meaning of a win: `versus.mjs` cells now carry `clean` (wins with no death, shown beside
the wins when a won fight had one) and `back` (boss hp % given back a fight), and `life` counts what
a death gave back; `numbers.mjs` adds `clean_downs` and `given_back_mean`. Under the stack a win with
deaths means the last life took his phase from its start; in the lane column he keeps his damage.

Re-measured once under the stack (`build/unify/r4/m1`, 18:28-19:11; `duel` and `humanduel` seeds 1-2,
Torque seeds 1-4, `press` seed 1; all wins kept, 0 script errors), against round 3's stack column:

| boss | `duel` r3 -> r4 | `humanduel` r3 -> r4 (wins, clean, ttk, deaths, taken) | `press` boss hp left r3 -> r4 |
|---|---|---|---|
| King | 50.1 -> 50.1 s | 2/2 (1 clean) 54.3 s 1 109 -> 2/2 (1 clean) 54.5 s 1 111 | 71 -> 100 % |
| Servo | 49.5 -> 49.5 s | 2/2 (0 clean) 63.0 s 2 135 -> 2/2 (0 clean) 85.3 s 3 217 | 48 -> 100 % |
| Torque | 61.5 -> 61.5 s | 4/4 (2 clean) 64.7 s 2 111 -> 4/4 (2 clean) 71.5 s 3 136 | 56 -> 87 % |
| Kronk | 50.5 -> 50.5 s | 2/2 (1 clean) 54.0 s 1 93 -> 2/2 (1 clean) 75.3 s 2 148 | 56 -> 100 % |
| Krump | 58.8 -> 58.8 s (seeds 1-2) | 2/2 (1 clean) 53.3 s 1 102 (r3 n39, s1-2) -> 2/2 (1 clean) 58.1 s 1 125 | 18 -> 95 % |

The perfect defender never dies, so nothing moves for him. A person-like fight with a death now costs
that phase again: Servo +22 s, Kronk +21 s, Torque +7 s; the resets gave back 12-28 % of his bar a
death. The presser, who dies 7-9 times, now leaves the boss at 87-100 % (each death undoes his chip):
the "win by attrition" is gone. Every `humanduel` fight is still won.

## 3. Torque's reel and his sway (19:10-)

Built (`features/bosses/torque/torque_reel.gd`, `torque_sway.gd`, hook lines in `torque_moves.gd`,
`torque_duel.gd`, `boss_defence_own.gd`; Torque's row `perfect_hold_s` 0 -> 0.7):
- `TorqueReel`: a perfect parry's hand-over (`BossDefenceOwn._reel_more`, as Kronk's) starts it. For
  the row's 0.7 s his recovery is set back (RECOVER, punish window open, `BossDuelState` STAGGERED /
  opened); the first 14 ticks he is driven back along the throw, facing frozen; no ward, no breath,
  no hop and no tell can start inside a recovery anyway.
- `TorqueSway`: in IDLE with Rivet within his keep + 1 m and nothing else moving him, he rocks
  across the line at 1.1 m/s, swapping sides every 0.4 s (no drift; stateless).
- `BossGaps.idle_why` gains `dazed` (telemetry only): a daze, his vent, the intro's squaring up were
  counted as `free` before.

Measured (stack, perfect defender `duel`, mean of seeds 1-4; base = round 4's reset cells, 61.5 s):
- A, reel 0.9 m + the breath after it cut by the reel: 75.0 s, idle in reach 27-35 %; the person-like
  bot 109.6 / 101.8 s on seeds 1-2. Worse: the rebuffed breath (he holds his ground and takes every
  hit) was the bot's best window, and cutting it let him hop away sooner.
- B, reel 0.5 m, no cut: 68.0 s. In a 21 s take the opening after a perfect parry grew 50 -> 76 ticks
  and the boss lost 7.2 -> 10.8 hp in it, but the fight still lengthened.
- C, B with his perfect parry costing stance x2: 62.7 s (breaks stay 3 a fight: one a phase).
- The split of idle in reach (B): almost all of it is now `dazed` (his vent: 1.4 s x 3-5 overheats,
  every hit x1.5 there, and the intro); standing with nothing to do (`free` + `gap` + `held`) is
  18-45 ticks, 1.5-3 % of his free ticks in reach. The sway does what it should.
- F, B plus "his breath step spent": from the reel until his next tell begins he cannot hop out of
  Rivet's chain (`TorqueReel.winded`): 59.5 s (52.3 / 68.1 / 63.3 / 54.1), hp taken 13.8 (base 19.3).
  This reads the brief's "breath step suppressed" as the hop back he takes to breathe. Extending to
  seeds 1-8 and measuring a sway-only base (reel off) to decide.

F over 8 seeds against a base measured the same way (reel off, `build/unify/r4/m7`): `duel` 61.8 ->
59.2 s, hp taken 20.2 -> 16.4; `humanduel` seeds 1-4: 71.5 -> 77.0 s, 3 -> 3 deaths (noise-sized,
a little worse for the late reader). The base run with the sway built in was tick-identical to the
cells without it: **the sway never fired**. Between blows the brain's walk always strafes him (strafe
0.7 at 7.5 m/s inside 7 m), so he is never still for the walk's reason; it is reverted (deleted).
What does stand: with the `dazed` reason split out, his idle in reach is 23.4 % = 16.3 % dazed (his
vent, 1.4 s x 3-5 a fight, and the 2 s intro) + 7.1 % standing (pinned on cover while strafing, the
phrase's delayed beat, a turn). The vent is the big one, so his own move goes there:
`TorqueVentWalk`: in the vent, with Rivet in reach, he staggers back out of his steam at 0.8 m/s,
facing Rivet, still open to x1.5 hits; Rivet steps after him. Measuring F + the vent walk on 8 + 4
seeds.

F + the vent walk inside his reach band only (keep + 1 m): the dazed share fell 14.4 -> 12.1 %; the
meter's "in reach" is any of his blows' bands (the cross reaches 3.8 m), so the walk now runs while
Rivet is inside one of them (`BossGaps.in_reach`). Final cells (`m9`, duel seeds 1-8, humanduel 1-4)
against the reel-off base (`m7`):

| | base `duel` | final `duel` | base `humanduel` | final `humanduel` |
|---|---|---|---|---|
| ttk | 61.8 s | 61.3 s | 71.5 s | 72.4 s |
| deaths | 0 | 0 | 3 | 3 |
| hp taken | 20.2 | 16.3 | 135.6 | 154.1 |
| idle in reach (stand + dazed) | 7.1 + 16.3 = 23.4 % | 6.8 + 9.4 = 16.2 % | 11.8 + 14.3 = 26.2 % | 2.4 + 9.1 = 11.5 % |

Queued: humanduel seeds 5-8 for the final, and the reel off (vent walk on) over 8 + 8 seeds, to
judge the reel alone.

The reel alone (both arms with the vent walk, 8 + 8 seeds; off = `m11`, on = `m9` + `m10`):
`duel` 62.2 -> 61.3 s, hp taken 19.9 -> 16.3; `humanduel` 76.3 -> 79.4 s, 7 -> 8 deaths, 157.9 ->
162.7 taken. **The reel does not buy time** for either bot: about a second for the perfect defender,
three seconds the other way for the late reader, both inside the seed spread (52-73 s, 57-110 s).
It buys the perfect defender 18 % less hp taken. Kept because it is the approved design and the state
the bossart lane draws from, and it costs nothing measurable; judged by hand next.

## 4. The duel bots' human profile on `BotHand` (20:25-20:35)

A few lines, so done: `BossBotRead` now holds `hand = BotHand.named(&"average", rng)` (the tooling
lane's shared table `bot_hands.json`) and asks it the two questions: `sees` on the tick a tell
begins (keyed on the fight, counted in ticks into the tell) and `reacts` (in the tell: noticed and
past its reaction time; in the blow: noticed at all, as before). The duel keeps its own two habits:
the guard's lead (`GUARD_EARLY`) and the slow aim sway. Panic (`feel`) is not fed: the call would
go in `boss_bot.gd` (247 lines). Tests: `test_boss_bot_read.gd` reads the hand's own numbers
(+1 test: the hand is the shared `average` row); `test_boss_bot_duel` unchanged and green.
Every bot that reads with `--bot-human` moves (`humanduel`, `humanhug`, `humankite`).

`humanduel` under the stack, old reader -> `BotHand` average (seeds 1-2, Torque 1-4; `m12`):
King 54.5 s / 1 death -> 83.0 / 3; Servo 85.3 / 3 -> 82.8 / 3; Torque 72.4 / 3 -> 88.3 / 5; Kronk
75.3 / 2 -> 94.6 / 3; Krump 58.1 / 1 -> 67.5 / 2. Every fight is still won. The shared hand reacts
sooner (16-26 ticks against 18-32) and still dies more: the duel bot's answers were tuned around the
old lateness (a roll that starts sooner ends before the blow). The shared "average" is a harder
player for the duels than the duel's own hand was; numbers before this commit used the old hand.

## Round 4 close (20:35-20:50)

Torque under `--n39=on` (seed 1): `duel` 69.9 s, 14 reels; `humanduel` 67.9 s, 1 death, 8 reels;
0 script errors. Film: `r4_torque_duel_n39_before_vs_reel.mp4` (before = this round's tree before the
reel was applied, after = final, both under the owner's play line, duel seed 1) and the reel strip.
Full lint: 23/23. `run_unit --changed=int-n39` (whole suite): 7365 passed, 0 failed, 2 skipped.
`run_scenarios --changed=int-n39`: 56 passed, flags off, no digest moved. REPORT `## Round 4`
written; `frames.json` has the round-4 takes on top. Nothing of mine is running.
Process note: one queue (`q9`) was started with a shell `&` instead of the tool's background
mode; it ran alone (nothing else of mine at the time) and finished.
