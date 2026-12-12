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
