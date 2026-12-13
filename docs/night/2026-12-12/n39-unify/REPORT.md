# RTAI n39 · unify: one coherent boss duel (whole night: rounds 1, 2 and 3)

Lane `n39-unify`, branch `n39-unify`. Round 1 2026-12-12 21:57 to 02:00 (Fable), round 2 01:24 to the
cut-off at about 04:50 (Fable), round 3 2026-12-13 from 13:05 (Opus, finishing round 2's list). Flag:
`--duel-stack=on`, also on under `--n39=on`. Nobody has played any of this by hand: every number below
comes from bots, and every look comes from filmed takes seen as contact sheets and stills.

## The design note in three lines

1. Measured first: with n38's shared layers simply switched on, the perfect defender beat all five
   bosses in 28-32 s by one identical loop (a shared 1 s knock-down and a finisher after every blow).
   With those layers off, a Rivet who only attacks still downed every boss.
2. The cause, read in the code: a tell, a perfect parry and a stream of hits each had two owners (the
   boss lane's script and the shared layer), and the shared one always won.
3. Built: one switch and one small table (`boss_duel.json`) that names the owner of each concern per boss.
   Each boss keeps his own tell, his own dropped swing and his own answer to a parry. The shared layers
   supply only what no boss lane wrote: the walk between blows and the brace against a presser.

## How the duels play now against the base

- **Defence pays through the boss's own body.** A perfect parry staggers King, reels Kronk, bats Krump's
  arm wide and rocks Servo, and it costs the boss's own stance twice its parry cost. No boss is floored
  after every blow any more. The perfect defender is the fastest bot on all five (49-62 s).
- **A Rivet who only attacks no longer downs any boss.** Round 1 stopped this on four bosses; round 2
  stopped it on Krump too. In the lanes, `press` downed every boss in 52-86 s. Now each boss braces once
  Rivet has traded through about three of his blows: an ink shield stands above him, and hits glance
  until Rivet defends. Round 2 also counts a hit landed in the recovery of a blow that hit Rivet clean
  as a trade, and that is what stopped Krump.
- **A person who defends is not taxed by the brace.** Hits between blows are fair, and a window Rivet
  earned (a parried or whiffed blow) is never braced. The person-like bot (`humanduel`) dies as often as
  in the lanes or less on all five, and takes 9-41 % less hp.
- **Every parried boss reads "parried" for the same 0.6 s** (round 2), and no new tell starts inside it.
- **The hugger behind a boss is answered by the bosses' own bodies** (round 2, measured). The shared walk
  between blows keeps them turned to Rivet. A person hugging is behind the boss 0-7 % of the fight
  (lanes: 7-24 %), dies 4-7 times and downs nobody in 150 s.
- **Four bosses no longer stand still between blows.** Share of time idle with Rivet in reach: King 3 %,
  Servo 1-4 %, Kronk 2-3 %, Krump 1-5 % (lanes: 4-40 %). Torque keeps his own footwork and stands
  14-26 %.
- **Under `--n39=on` the duel is the stack's own fight.** On all five bosses, `duel` and `humanduel` give
  the same numbers as the stack alone (Kronk within a few seconds). That holds since round 2 fixed the
  bot pressing attack while it held its guard (below).

## Per boss: lane-best against unified against `--n39=on`, per bot

Labels: `lane` = `--boss-brain=on --duel-kit=on --stance=on`; `uni` = `--duel-stack=on` on the final
rows (round 3: Torque's brace at 10); `n39` = `--n39=on`.

How the fights were run: bot fights, zones off, `tools/bosses/numbers.mjs --quit=9000`. A fight with the
boss not down in 150 s counts as not won and shows the boss hp left. The boss keeps his damage when Rivet
respawns, so a "win" with deaths is not a win a player would have.

Per cell: fights won / fights, mean time to down, Rivet's deaths summed, mean hp he took per fight.

Seeds: `duel` and `humanduel` use seeds 1-2 (Torque 1-4 and Krump 1-6 in the lane and uni columns); every
other bot uses seed 1; the `n39` column uses seeds 1-2. `humankite` was not run under `--n39=on`.

The bots:
- `duel`: the perfect defender.
- `humanduel`: the same with a person's reads (the guard comes up -2..+5 ticks off; 1 tell in 8 is too late).
- `press`: always attacks.
- `hug`: stays behind the boss within 2.5 m and shoots, with frame-perfect dodges.
- `humanhug`: the same with a person's reads.
- `kite` / `humankite`: keeps away and shoots.

King | lane: wins | ttk | deaths | taken | uni: wins | ttk | deaths | taken | n39: wins | ttk | deaths | taken
---|---|---|---|---|---|---|---|---|---|---|---|---
duel | 2/2 | 56.8 s | 0 | 22.2 | 2/2 | 50.1 s | 0 | 29.6 | 2/2 | 50.1 s | 0 | 29.6
humanduel | 2/2 | 56.8 s | 1 | 125.4 | 2/2 | 54.3 s | 1 | 108.8 | 2/2 | 54.3 s | 1 | 108.8
press | 1/1 | 52.6 s | 3 | 318 | 0/1 | (71 % left) | 9 | 1049 | 0/1 | (71 % left) | 9 | 1049
hug | 1/1 | 134.6 s | 2 | 258 | 1/1 | 137.2 s | 3 | 354 | 1/1 | 137.2 s | 3 | 354
humanhug | 1/1 | 143.4 s | 4 | 417 | 0/1 | (5 % left) | 5 | 591 | 0/1 | (5 % left) | 5 | 581
kite | 1/1 | 143.5 s | 1 | 182 | 1/1 | 145.1 s | 1 | 200 | 1/1 | 145.1 s | 1 | 200
humankite | 0/1 | (31 % left) | 3 | 362 | 0/1 | (22 % left) | 2 | 294 | - | - | - | -

Servo | lane: wins | ttk | deaths | taken | uni: wins | ttk | deaths | taken | n39: wins | ttk | deaths | taken
---|---|---|---|---|---|---|---|---|---|---|---|---
duel | 2/2 | 60.1 s | 1 | 92.3 | 2/2 | 49.5 s | 0 | 49 | 2/2 | 49.5 s | 0 | 49
humanduel | 2/2 | 64.5 s | 3 | 206.1 | 2/2 | 63 s | 2 | 134.6 | 2/2 | 63 s | 2 | 134.6
press | 1/1 | 61.6 s | 3 | 342 | 0/1 | (48 % left) | 8 | 901 | 0/1 | (48 % left) | 8 | 901
hug | 0/1 | (17 % left) | 2 | 323 | 0/1 | (22 % left) | 4 | 529 | 0/1 | (22 % left) | 4 | 529
humanhug | 0/1 | (24 % left) | 3 | 404 | 0/1 | (27 % left) | 5 | 600 | 0/1 | (27 % left) | 5 | 600
kite | 0/1 | (27 % left) | 1 | 191 | 0/1 | (30 % left) | 1 | 197 | 0/1 | (30 % left) | 1 | 183

Torque | lane: wins | ttk | deaths | taken | uni: wins | ttk | deaths | taken | n39: wins | ttk | deaths | taken
---|---|---|---|---|---|---|---|---|---|---|---|---
duel | 4/4 | 63.3 s | 0 | 25 | 4/4 | 61.5 s | 0 | 19.3 | 2/2 | 60 s | 0 | 18.4
humanduel | 4/4 | 63.5 s | 5 | 187.8 | 4/4 | 64.7 s | 2 | 110.5 | 2/2 | 63.8 s | 1 | 130.7
press | 1/1 | 64.6 s | 4 | 450 | 0/1 | (56 % left) | 7 | 846 | 0/1 | (56 % left) | 7 | 846
hug | 0/1 | (19 % left) | 0 | 0 | 0/1 | (20 % left) | 0 | 0 | 0/1 | (20 % left) | 0 | 0
humanhug | 0/1 | (28 % left) | 5 | 555 | 0/1 | (31 % left) | 4 | 522 | 0/1 | (31 % left) | 4 | 522
kite | 0/1 | (23 % left) | 0 | 86 | 0/1 | (23 % left) | 0 | 132 | 0/1 | (23 % left) | 0 | 132
humankite | 0/1 | (50 % left) | 1 | 223 | 0/1 | (50 % left) | 1 | 223 | - | - | - | -

Kronk | lane: wins | ttk | deaths | taken | uni: wins | ttk | deaths | taken | n39: wins | ttk | deaths | taken
---|---|---|---|---|---|---|---|---|---|---|---|---
duel | 2/2 | 65.4 s | 0 | 30.7 | 2/2 | 50.5 s | 0 | 1.4 | 2/2 | 53.5 s | 0 | 1.4
humanduel | 2/2 | 56.8 s | 2 | 155.4 | 2/2 | 54 s | 1 | 93.4 | 2/2 | 52.8 s | 1 | 104.4
press | 1/1 | 56 s | 4 | 405 | 0/1 | (56 % left) | 9 | 996 | 0/1 | (56 % left) | 9 | 996
hug | 0/1 | (20 % left) | 3 | 302 | 0/1 | (21 % left) | 4 | 442 | 0/1 | (21 % left) | 4 | 442
humanhug | 0/1 | (17 % left) | 3 | 353 | 0/1 | (26 % left) | 5 | 595 | 0/1 | (26 % left) | 5 | 595
kite | 0/1 | (37 % left) | 1 | 167 | 0/1 | (31 % left) | 1 | 180 | 0/1 | (31 % left) | 1 | 180

Krump | lane: wins | ttk | deaths | taken | uni: wins | ttk | deaths | taken | n39: wins | ttk | deaths | taken
---|---|---|---|---|---|---|---|---|---|---|---|---
duel | 6/6 | 55 s | 0 | 17 | 6/6 | 49.3 s | 0 | 3.9 | 2/2 | 58.8 s | 0 | 0.8
humanduel | 6/6 | 55 s | 2 | 94.4 | 6/6 | 50.1 s | 2 | 80.9 | 2/2 | 53.3 s | 1 | 102
press | 1/1 | 85.6 s | 5 | 524 | 0/1 | (18 % left) | 8 | 920 | 0/1 | (18 % left) | 8 | 920
hug | 0/1 | (23 % left) | 5 | 348 | 0/1 | (27 % left) | 4 | 300 | 0/1 | (27 % left) | 4 | 300
humanhug | 0/1 | (26 % left) | 6 | 431 | 0/1 | (42 % left) | 7 | 503 | 0/1 | (42 % left) | 7 | 503
kite | 0/1 | (62 % left) | 4 | 193 | 0/1 | (54 % left) | 4 | 267 | 0/1 | (54 % left) | 4 | 267

Reading notes:
- Krump's `n39` `duel` figure of 58.8 s comes from seeds 1-2 only (48.3 and 69.3 s, the same two fights
  as the stack alone). His six-seed mean under the stack is 49.3 s.
- The `n39` column equals `uni` on every cell except Kronk (a few seconds) and the King's `humanhug`
  (10 hp). Those gaps are the other lanes' feel around the same duel.

## The weakest duel: Torque

Plainly: Torque is still the weakest of the five. Round 3 closed the gap that mattered most for a person.

- **What is fixed: his person-like duel.** At brace 10 (round 3), `humanduel` takes 64.7 s with 2 deaths
  and 110 hp taken over four seeds. His lane gives 63.5 s / 5 deaths / 188 hp, and the stack at brace 8
  gave 72.2 s / 4 / 139. Under `--n39=on` it is 63.8 s / 1 death / 131 hp (was 76.9 s / 3 / 179).
  After a parried jab there are now 0.6 s before the next blow of the phrase instead of 0.25 s (the reel
  floor, round 2). The presser still fails (56 % left, 7 deaths), and hugging is the worse way for a
  person (4 deaths, 31 % left).
- **What is not fixed: a perfect parry buys hp, not time.** The perfect defender's `duel` takes 61.5 s
  against his lane's 63.3 s; on the other four bosses the stack is 6-15 s faster than the lane. Three
  times, a held reel or a higher stance cost on his perfect parry measured slower (round 1 twice on two
  seeds, round 2 on four seeds). His own answer to a parry is a breath he stands through, not a reel, so
  the timing has no body to pay through.
- **He still stands still with Rivet in reach** for 14-26 % of his free time (the other four: 1-5 %).
  That is his breath, his lane's design. The shared walk drove his fight into the lot's wall (round 1)
  and was refused.
- **The frame-perfect hugger takes no damage from him** (0 hp in 150 s, 80 % of his hp gone). That bot is
  in front of him at arm's length, not behind him: it is in his rear 120 degrees only 1-2 % of the
  fight, and it dodges all 93 told blows. No move answers frame-perfect dodging. With a person's reads,
  the same style dies 4 times.
- **What he needs is design, not a number:** a reel that a parry forces on him (a pose, 0.6-0.8 s he
  cannot breathe through), made with the art lane, then the hold and the stance factor back.

## Round 2's list, item by item

1. **Every boss under `--n39=on`: a human-bot fight filmed per boss, clashes fixed.** Done in round 2,
   written up in round 3. One real clash was found and fixed in 25659b72c:
   - The cause: the rivet lane's sim half of `--rivet-feel` makes a melee press under a raised guard throw
     the guard away. The duel bots pressed melee every 4th tick while guarding.
   - The effect: under the umbrella the perfect defender died on four bosses (King 3 deaths in two
     fights, Torque 4), and the person-like bot needed 122-126 s on Torque.
   - The fix: the bots drop the melee press on a guarding tick, only when that rule is on. The lane and
     stack columns keep their fights tick for tick.
   - For the owner's hands: under `--n39=on`, parry first, then swing.
   - The takes of all five (`r2_*_base_vs_n39.mp4`) show bossart's poses, impact's flare and ring,
     rivet's crouch and the brace shield together, with no layer drawn over another and 0 script errors.
2. **Seams.** Done in round 2.
   - `BossDuelState.parried_age` / `parried_k` / `PARRIED_TICKS` (36) give the same 0.6 s "parried" read
     on all five, King and Torque included, with or without the stack. Under the stack the reel floor
     keeps the recovery at least that long (`boss_duel.json` `parried_s`).
   - `BossDuelState.opened` says he is held open by a perfect parry or roll right now; `counter_age`
     counts the ticks since Rivet's first hit in that opening.
   - Perfect detection sits behind ONE function, `BossDefence.perfect(timing, dodge)`, for the rivet
     lane's single definition to replace.
   - `BossDefence.earned` also moves on a perfect parry the boss answers himself, so impact's flare fires
     with no change on its side. The parry star is not touched.
3. **Open points.** Done as far as behaviour can take them.
   - The hugger: the bodies answer it under the stack. The shared walk keeps the boss turned, and the rear
     blows in each table take the rest. Measured with a new hugger that reads like a person. Torque's hop
     away from a crowding gun was built, measured worse (the hugger dealt more) and reverted.
   - Krump against `press`: not downed in 150 s (18 % left, 8 deaths; in round 1 he fell in 99.8 s). His
     longest gap against the presser went from 5.2 s to 3.2 s; idle is 50 % (lane 47 %). The trades
     now count.
   - Torque: the reel floor (round 2) and brace 10 (round 3). See "The weakest duel".
4. **Bots more like a person.** Done in round 2.
   - `BossBotRead.lead`: the human bot's guard comes up -2..+5 ticks off the perfect lead, rolled per
     tell: 1 in 8 too late, 3 in 8 perfect, 4 in 8 an ordinary parry. Before, it was perfect on every
     tell it read, 2 ticks early.
   - New styles `humanhug` and `humankite` in `numbers.mjs`.
   - What changes: of 15-17 parries a fight, 9-13 are perfect instead of all of them, and one tell in
     eight is missed. Every boss's `humanduel` row was re-measured in both the lane and stack columns.

## The owners (`project/data/tables/boss_duel.json`, read only under the stack)

| boss | tell (`windup`) | dropped swing (`check`) | between blows (`between`) | perfect parry (`perfect`) | stream of hits (`stream`) |
|---|---|---|---|---|---|
| King | his own (KingTrack) | his own | shared walk | his own stagger, +0.4 s, stance x2 | brace at 8 (his shrug at 4 first) |
| Servo | his own (ServoTrack) | his own (2 m drop) | shared walk | his own rock, +0.4 s held, stance x2 | brace at 8 |
| Torque | his own (TorqueAim) | his own (TorqueCover) | his own footwork | his own breath (no hold, stance x1) | brace at 10 (round 3) |
| Kronk | his own (the crane) | his own (1.5 m past reach) | shared walk | his own stumble and reel, +0.4 s, stance x2 | brace at 9 |
| Krump | his own (KrumpWindup) | his own | shared walk | his own batted arm and reel, +0.4 s held, stance x2 | brace at 8 |

All five have `parried_s` 0.6 (the reel floor). The brace is poise through his own blows:
- Only a hit while he tells or strikes counts toward it, plus (round 2) a hit in the recovery of a blow
  that hit Rivet clean.
- A hit between his blows is fair.
- A window Rivet earned is never braced.
- A braced boss can still drop a swing Rivet left.

## What landed

| commit | round | what the player gets |
|---|---|---|
| 5a13e90a3 | 1 | `--duel-stack`, `boss_duel.json`, every boss's own tell and own answer to a perfect parry; the two pending Kronk tests run again |
| e91cea800 | 1 | `BossDuelState`: the duel's state in one word for views and sound |
| 163e5cae9 | 1 | the brace as poise through his own blows, the earned window, `brace_hits` per boss, `tools/bosses/versus.mjs` |
| d40b09238, bd2b82b11 | 1 | the final rows by measurement; brace tests read the row's count; `docs/bosses/next.md` |
| 3e5f909d7 | 2 | one 0.6 s parried read on all five, the reel floor, `opened` / `counter_age`, `BossDefence.perfect` as the one detection function, `earned` moving for impact |
| 4d6e7df01 | 2 | trades count toward the brace (Krump's presser stopped); the human bot's guard is a person's; `humanhug` / `humankite`; `BossCrowd` telemetry |
| 689e44d60 | 2 | the reel floor as a row value (`parried_s`), kept at 0.6 s on all five by measurement |
| 25659b72c | 2 | the duel bots no longer throw their guard away under `--rivet-feel` (the `--n39=on` clash) |
| f444e5805 | 3 | Torque's brace at 10: his person-like duel is as long as his lane's, with fewer deaths |
| (last commit) | 3 | this report and the journal |

Round 3 also found one uncommitted edit left by the cut-off session (Torque `brace_hits` 8 -> 10, already
measured on four seeds of `humanduel` and one of `press`). Round 3 finished it: measured `humanhug` and
the `--n39=on` column, then kept it (f444e5805).

Tried and reverted (numbers in the journal):
- the n38 bot habit of rolling into a blow (round 1);
- King's shrug alone as his answer to a stream of hits (round 1);
- the brace counting every contact, and the brace at 5 (round 1);
- on Torque: the shared walk, a 0.4 s hold and a triple stance cost (round 1), then the hold again on
  four seeds (round 2);
- a stricter earned window (round 1);
- Torque's hop away from a crowding gun (round 2: the hugger dealt more).

## Flag, and how to see it

- `--duel-stack=on` (row `duel_stack`, experiment, default off, sim true). `--n39=on` turns it on;
  `--duel-stack=off` beside the umbrella turns it off. It implies `--boss-brain`, `--boss-track` and
  `--defence-pays` everywhere, and `--duel-kit` and `--stance` only with `--boss=<id>`.
- To play it by hand on the second screen (checked with `--dry-run` only):
  `node tools/dev/run.mjs res://dev/arena/arena.tscn --windowed -- --boss=torque --n39=on --rigs --boss-cam`.
  Any of `king servo torque kronk krump` works.
- To rebuild the table: `node tools/bosses/numbers.mjs --boss=<id> --bots=duel,humanduel --seeds=1-2
  --quit=9000 --game-flag=--n39=on --out=<dir>/<boss>-n39-x`, then
  `node tools/bosses/versus.mjs --a=lane --b=uni --c=n39 <dir>`.

## Shared edits (outside my row)

- `project/boot/launch_args.gd`: one line in `parse()`, `DuelStack.imply(args, _values)` (round 1).
- `project/features/player/melee_hit.gd` (the rivet lane's folder): three lines (round 1). `default_duel()`
  answers true for the stack in a boss arena unless `--duel-kit=off` is named.
- `project/data/tables/launch_flags.json`: the row `duel_stack` (round 1).
- `project/dev/n37_torque/torque_take.gd`: the take probe writes `BossDuelState` per tick (round 2, +14
  dev lines, accepted in the debt ledger).
- `docs/decisions.md`: lines for the owners, the brace, the rows, the reel, the state and Torque's brace.
- `tools/debt/accepted.jsonl`: `boss_defence.gd` at 214 lines; the take probe; and the squad lane's open
  `arena_squad.gd` line, which round 2 accepted so its commit could pass.

## Checks at the end, stated exactly

- Unit: `node tools/tests/run_unit.mjs --changed=main` on f444e5805 (it selected the whole suite):
  **7028 passed, 0 failed, 2 skipped**. No known failures remain.
- Scenarios: `node tools/tests/run_scenarios.mjs --changed=main`, flags off: **63 passed**. No digest moved.
  `boss_duel.json` is read only under the stack.
- Lint: full `node tools/lint/lint.mjs` on the round-3 tree: 21 of 22 checks passed. `tool-tests` failed
  on five tests in `tools/lib/snapshot.test.mjs` (the tooling lane's snapshot leases, timing on a loaded
  machine). The same file run alone: 8 pass, 0 fail. The pre-commit lint for f444e5805 passed all 22.
- Script errors in the measured fights and the round-3 take: 0.
- Not done: the full gate (`tools/evidence/run.mjs`), more than one or two seeds on most cells, the
  `--n39=on` `humankite` cell, and any hand play.
- Process, rounds 1-2 (detail in the journal): the measuring matrix ran as a background queue. Twice in
  round 1, two of my fights overlapped. In round 2, a Kronk take loaded a half-written class (thrown
  away). Round 3 ran one job at a time; the machine was at 85-97 % CPU from other lanes during the
  close, and my runs waited on the governor.

## Takes worth two minutes (`C:\Users\kazda\kiro\gtai-masters\n39\unify\`, best first)

1. `01_king_duel_all_on_vs_unified.mp4` (round 1): on the left the n38 layers are simply on, a shield
   splits above King after almost every blow and he folds; on the right, unified, he reels and fights on.
2. `r2_krump_press_base_vs_n39.mp4` (round 2): the presser against Krump, `--n39=off` | `--n39=on`.
3. `r3_torque_humanbot_n39_brace8_vs_brace10.mp4` (round 3): Torque and the person-like bot under
   `--n39=on`, brace at 8 | at 10, same seed. The shield is up 3.6 s against 1.2 s in 25 s, and he ends at
   253 against 241 hp.
4. `r2_s1_torque_perfect_parry_n39_strip.png` (round 2): a perfect parry on Torque under the umbrella,
   with impact's flare and ring.
5. `r2_king_humanhug_base_vs_n39.mp4` (round 2): the hugger behind King, base | umbrella.
6. `07_torque_press_lane_vs_unified.mp4` (round 1): the presser meets the brace.
7. `r2_<boss>_humanbot_base_vs_n39.mp4` for King, Servo, Kronk and Krump (round 2).

## Calls for the owner

1. **Should a perfectly timed parry floor the boss at once, or stagger him through his own body?**
   Recommendation: keep the body's answer. The instant floor is one word in a row (`perfect: opening`).
2. **Should a boss armour up only while he tells or strikes, after about three blows traded through?**
   Recommendation: keep it, and judge by hand whether the small ink shield tells a player why his hits
   stopped counting. Bossart has `BossDuelState.braced` to pose from.
3. **Should a death reset the boss's health in a duel?** Recommendation: reset it, or at least give back
   the current phase. The bots "win" with deaths only because he keeps his damage.
4. **Under `--n39=on`, a melee press while the guard is held swings and drops the guard** (the rivet
   lane's rule). Recommendation: keep it, but play a boss by hand with it: a player who mashes attack
   while guarding will lose every parry.
5. **Torque: what should a parry do to him?** Recommendation: design a reel for him with the art lane (a
   pose he cannot breathe through) before touching his numbers.

## What I would do next

1. A hand-play pass on all five under `--n39=on`.
2. Torque's reel (call 5), then the hold and stance factor back on him, measured on ten seeds.
3. Seeds 1-10 on the final rows for every cell (most cells use one or two seeds).
4. Retire the two-owner paths once the stack is the default: `boss_track.json`, `boss_defence.json` and
   `boss_duel.json` become one row per boss.

## Round 4 (the owner's verdict)

Opus 5.5, 2026-12-13 18:05-21:00, on `int-n39` `79fecb14a`. The owner approved every recommended
call. Four approved actions were mine, plus the "still weak" list. Still nobody has played any of it
by hand: every number below is from bots, every look from takes.

### What landed

| commit | what the player gets |
|---|---|
| 10a8fd8e7 | `--n39=on` alone turns the stance book on, in the street too |
| 20dca461c | a death gives the boss back his phase in a duel; the bots count clean wins |
| c66b4d3f7 | Torque reels from a perfect parry and vents on his feet (state for the art lane) |
| 2d740456f | the duel bots read tells with the shared `BotHand` (`average` row) |
| (last commit) | this section, the journal, `frames.json` |

### 1. The umbrella plays the street with the stance book

- `DuelStack.UMBRELLA_SIDE = ["--stance"]`. It is applied in `DuelStack.imply` whenever `--n39=on` is
  given, with or without the stack. An explicit `--stance=off` wins. With `--n39` off nothing changes
  (test, and the scenario digests below).
- Every CombatArena builds its book from `Duel.from_flags()`: the gauntlet, quest 1's collect-call
  stage and survival. So one line reaches all of them.
- Gauntlet bot (duel style, average, seed 1, 3 waves) under `--n39=on` alone: the stance block is
  written and reads 1 parry, 1 break and 1 finisher by wave 3. Before, the gauntlet had no stance
  block under the umbrella.
- Quest 1: covered by the unit test, which checks that the book exists under the umbrella. It was not
  run with a bot: there is no quest-1 bot, and the scripted clip needs a window.

### 2. A death gives the boss back his phase

- `BossPhaseBack` works under the stack only. When Rivet dies, the boss's hp goes back to what his
  current phase began at: all of it in phase 1.
- A phase line already crossed stays crossed. Nothing is tuned: the hp comes back to the phase
  table's own value.
- Telemetry: `phase_resets`, `hp_given_back`.
- What a win means for the bots now: `versus.mjs` shows "2/2 (1 clean)" when a won fight had a death,
  carries `back` (the boss hp given back per fight), and its `life` column counts that hp.
  `numbers.mjs` adds `clean_downs`.

Re-measured once under the stack (old bot hand; `duel` and `humanduel` on seeds 1-2, Torque on 1-4;
`press` on seed 1), round 3 -> round 4:

| boss | `duel` | `humanduel` (wins, ttk, deaths, hp taken) | `press`: boss hp left |
|---|---|---|---|
| King | 50.1 -> 50.1 s | 2/2 (1 clean), 54.3 s, 1, 109 -> 2/2 (1 clean), 54.5 s, 1, 111 | 71 -> 100 % |
| Servo | 49.5 -> 49.5 s | 2/2 (0 clean), 63.0 s, 2, 135 -> 2/2 (0 clean), 85.3 s, 3, 217 | 48 -> 100 % |
| Torque | 61.5 -> 61.5 s | 4/4 (2 clean), 64.7 s, 2, 111 -> 4/4 (2 clean), 71.5 s, 3, 136 | 56 -> 87 % |
| Kronk | 50.5 -> 50.5 s | 2/2 (1 clean), 54.0 s, 1, 93 -> 2/2 (1 clean), 75.3 s, 2, 148 | 56 -> 100 % |
| Krump | 58.8 -> 58.8 s | 2/2 (1 clean), 53.3 s, 1, 102 -> 2/2 (1 clean), 58.1 s, 1, 125 | 18 -> 95 % |

Krump's round-3 figures are from the `--n39=on` cells on seeds 1-2, the same seeds as round 4.

- The perfect defender never dies, so none of his numbers move.
- A person-like fight with a death now costs that phase again: up to 22 s longer.
- The presser's chip is gone: he dies 7-9 times and leaves the boss at 87-100 %.
- Every `humanduel` fight is still won.

### 3. Torque's reel, and his vent on his feet

**The reel.** The state is `TorqueReel` at `TorqueMoves.reel`. Views find it with `TorqueReel.of(f)`
and read `active()`, `k()` (1 at the parry, falling to 0), `stumbling()`, `away` (the throw's
direction) and `winded`. The bossart lane draws "Torque's reel" from it. Do not confuse it with the
existing `TorqueMoves.reeling()`, which is the rebuffed breath after a turned phrase.

What a perfect parry does under the stack:
- His row's `perfect_hold_s` is 0.7 (was 0). For that long his recovery is set back: the punish window
  stays open and `BossDuelState` reads STAGGERED and opened.
- For the first 14 ticks he is driven 0.5 m back along the throw, with his facing frozen.
- His breath step is spent: until his next tell begins he cannot hop out of Rivet's chain.

**The vent walk.** `TorqueVentWalk`: in his 1.4 s vent, with Rivet inside one of his bands, he
staggers back out of his steam at 0.8 m/s, facing Rivet. He still takes x1.5 from every hit there.

**A new reason in the idle count.** `BossGaps.idle_why` now has a `dazed` reason (telemetry only).
It shows that his standing still in reach was mostly his vent and the intro: 16 % dazed against
7 % plain standing.

Before -> after, on Torque under the stack (`duel` on 8 seeds, `humanduel` on 8):

| | before (no reel, no vent walk) | the reel alone (vent walk on in both arms) | round 4 final |
|---|---|---|---|
| `duel` ttk / hp taken | 61.8 s / 20.2 | 62.2 -> 61.3 s / 19.9 -> 16.3 | 61.3 s / 16.3 |
| `humanduel` ttk / deaths | 71.5 s / 3 (4 seeds) | 76.3 -> 79.4 s / 7 -> 8 | 79.4 s / 8 |
| idle in reach, `duel` | 23.4 % (7.1 standing + 16.3 dazed) | - | 16.2 % (6.8 + 9.4) |
| idle in reach, `humanduel` | 26.2 % (11.8 + 14.3) | - | 12.6 % (2.6 + 10.0) |

- In a 21 s take (`duel` seed 1, `--n39=on --stance=on --warm-kills=on`), the opening after each
  perfect parry grew from 50 to 73 ticks. The boss lost 14.2 -> 18.0 hp in the 2 s after each
  perfect parry. Both takes still end at 228 hp.
- **Honest result: the reel does not buy time.** It is about a second faster for the perfect defender
  and three seconds slower for the late reader, both inside the seed spread. It buys the perfect
  defender 18 % less hp taken.
- I kept it because it is the approved design, it is the state the art lane draws from, and it costs
  nothing I could measure.
- Tried and reverted (numbers in the journal):
  - a 0.9 m throw with the following breath cut by the reel (75.0 s);
  - no "winded" (68.0 s);
  - his perfect parry at stance x2 (62.7 s; breaks stay one per phase);
  - a sway between blows (`TorqueSway`). It never fired: between blows the brain's walk already
    strafes him at 5 m/s. Deleted.
- Idle in reach is down from 23-26 % to 12-16 %. That is still above the other four (1-5 %), because
  the vent's remaining stand and the 0.9 s intro still count.
- Under `--n39=on` (seed 1): 14 and 8 reels a fight, 0 script errors.

### 4. The duel bots on `BotHand`

- It took a few lines, so it is done. `BossBotRead` asks `BotHand.named(&"average")` whether a tell
  was seen and when the bot reacts. It keeps the duel's guard lead and its aim sway.
- Panic (`feel`) is not fed: that call belongs in `boss_bot.gd`, which is at 247 lines.
- `humanduel` under the stack, old hand -> `BotHand` (seeds 1-2, Torque 1-4):

  | boss | old hand | `BotHand` |
  |---|---|---|
  | King | 54.5 s, 1 death | 83.0 s, 3 deaths |
  | Servo | 85.3 s, 3 deaths | 82.8 s, 3 deaths |
  | Torque | 72.4 s, 3 deaths | 88.3 s, 5 deaths |
  | Kronk | 75.3 s, 2 deaths | 94.6 s, 3 deaths |
  | Krump | 58.1 s, 1 death | 67.5 s, 2 deaths |

- All fights are still won. The shared hand reacts sooner (16-26 ticks against 18-32) and still dies
  more: the duel bot's answers were tuned around the old lateness.
- Every number above section 4 used the old hand.

### Still weak

- **Torque's perfect parry still does not buy fight time** with the bots. What could pay is his
  stance, but he breaks once per phase whatever the factor. The next step is hand play, not a number.
- **Torque's idle in reach is 12-16 %.** The rest of it is the end of his vent and his intro.
- **The frame-perfect hugger** still takes no damage from Torque. Not worked: it is the bot's ceiling
  (it dodges every told blow), and a person-like hugger dies.
- **The person-like bot dies more on `BotHand`.** The duel bot's answer timing (when it starts a
  roll) was tuned for the old hand. Whether the "average" row is the right person for a boss duel is
  the owner's call when he plays.

### Shared edits (round 4)

- `project/data/tables/launch_flags.json`: the note of my own row `duel_stack` (the umbrella implies
  `--stance`).
- Everything else is in my row: `features/bosses/`, `boss_duel.json`, `tools/bosses/`, and the tests.

### Checks at the close, stated exactly

- Lint: full `node tools/lint/lint.mjs`: **all 23 checks pass** over 3600 GDScript files.
- Unit: `node tools/tests/run_unit.mjs --changed=int-n39` (it selected the whole suite):
  **7365 passed, 0 failed, 2 skipped**.
- Scenarios: `node tools/tests/run_scenarios.mjs --changed=int-n39`, flags off: **56 passed**, no
  digest moved. No default was flipped. Torque's reel writes nothing to the replay state before his
  first reel, and everything else in round 4 runs only under the stack or the umbrella.
- Script errors in every measured fight and take of round 4: 0.

### Takes (`C:\Users\kazda\kiro\gtai-masters\n39\unify\`, round 4 at the top of `frames.json`)

1. `r4_torque_duel_n39_before_vs_reel.mp4`: Torque and the perfect defender under the owner's play
   line, before | round 4, same seed, 25 s, cropped 2x. The reel holds him open longer after each
   perfect parry, and in his vent he backs out of the steam.
2. `r4_torque_reel_strip.png`: one perfect parry and the reel, four frames over 0.75 s.

### Calls for the owner

1. **Torque's reel does not shorten his fight for the bots.** Should a perfect parry on him buy fight
   time at all, or is a longer open window enough? Recommendation: play him under `--n39=on` first.
   If the reel reads but feels like nothing, let the next lever be his stance (breaks per phase), not
   hp.
2. **The shared "average" hand dies more in boss duels than the duel bot's old hand** (1-2 more
   deaths a fight, every fight still won). Which one is the player we balance for? Recommendation:
   keep the shared row and judge it against your own play.
