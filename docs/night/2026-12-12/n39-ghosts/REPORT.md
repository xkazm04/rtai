# REPORT - n39 lane ghosts (branch `n39-ghosts`, worktree `gtai-wt/n39-ghosts`)

Night n39, 2026-12-12 21:58 to 2026-12-13 01:15. Base `a333ec634`. Head `213949bfe` plus a
docs-only commit. Everything is behind
`--souls-n39=on` (off by default, on under `--n39=on`, an explicit `--souls-n39=off` wins).

## Design note in three lines

- In the gauntlet a soul is a one-press drop. Filmed in real waves, Kerf was the weakest (one cop
  per 10 s cooldown, the cops beside the victim carried on), nobody reacted to any soul, and
  defence had nothing to do with the souls.
- Chosen: Kerf's own idea (cut through a file of three), fear as the squad's existing panic
  entered from the souls' side, and a mechanic where a perfect parry or dodge pays the souls.
- Rejected: more damage or shorter cooldowns (table tuning), a new fear state inside the squad
  brains (the `squad` lane owns them), a HUD icon for the mechanic.

How it plays now against the base: Kerf is worth aiming (he shows the three bodies he will take
and takes them in a quarter of a second), a knot of cops breaks when a soul kills beside it, the
crowd under Tonnage turns and runs just before the dump, and a well-timed guard or roll brings
the souls back sooner and makes the last soul step out and strike back by itself. Ohm and
Tonnage are the same powers as before. Dent gained little.

## Ranking of the four as mechanics (weakest first)

Before: 1 Kerf, 2 Dent, 3 Ohm, 4 Tonnage. After: 1 Dent, 2 Ohm, 3 Kerf, 4 Tonnage.

| Soul | Before (base) | After (flag on) |
|---|---|---|
| Kerf | bracket and line on one body; one small split; neighbours carry on; no reason to pick him over the claw; skill: picking the target | the line runs on through up to three brackets; three cuts 7 ticks apart with a teal streak; the knot runs; 2.5 kills a press when given a file; skill: where Rivet stands |
| Dent | a skid shows the lane; a shove, 2 kills; the shoved stagger | the bodies he throws hit the men they land on (0.68 a press) with an ink and dust burst; still about 2.5 kills a press |
| Ohm | no preview; ring and X-ray kills; machines short out; a button | unchanged; the humans at the rim run |
| Tonnage | cracks spread in the charge; the strongest; nobody reacts; a button | the crowd breaks 13 ticks before the dump, the rim gets clear; still a button |

## The new mechanic in five lines (`SoulAnswer`, table `ghost_n39.json` answer)

1. A perfect parry is a round deflected or a blow blocked inside the first 12 ticks of a guard
   that was down for at least 24 ticks; a perfect dodge is a round or a landing blow crossing
   Rivet during the roll's invulnerable ticks (once per roll).
2. At most one perfect defence per 150 ticks (2.5 s) is paid.
3. Pay one: every cooling soul comes back 150 ticks sooner.
4. Pay two: the soul that struck last steps out and answers the attacker with its own strike
   (Kerf one cut, Ohm a bolt whose two forks hold the men beside him, Dent a shove, Tonnage a
   stamp on everything within 2.6 m). Never a boss.
5. A held or mashed guard never opens the window, and a broken guard coming back does not.

Seen without a HUD icon: a teal ring closes onto Rivet when it is paid, the soul's own body
stands where its strike lands with a teal stroke back to Rivet, and a ring opens out from him
when a soul is back. Design question it answers: can defence be the way a soul comes back,
with the soul itself as the reward the player sees?

How it was measured (bots: the shipped gauntlet bot, and `project/dev/bots/soul_guard_bot.gd`
which replaces its guard hand with a fixed pattern and takes its roll away). All four souls
owned, six waves, seeds 3 4 5, headless:

| arm | perfect defences | per minute | paid | answers | ticks refunded |
|---|---|---|---|---|---|
| average bot | 8 in 8979 ticks | 3.2 | 6 | 6 | 538 |
| expert bot | 11 in 14397 ticks | 2.8 | 8 | 6 | 817 |
| novice bot | 18 in 10720 ticks | 6.0 | 13 | 12 | 1169 |
| guard mashed (4 up, 4 down), no roll | 1 in 235718 ticks | 0.015 | 1 | 1 | 0 |
| guard held all run, no roll | 1 in 32116 ticks | 0.11 | 1 | 1 | 150 |

(Measured at `028575db6`, before Ohm's answer was cut to one wounding bolt; the detection
rules have not changed since.) Used: yes, 3 to 6 times a minute by bots that do not play for it. Degenerate by guard
mashing or holding: no (mashing about 200 times rarer than the average bot, holding about 30). The novice earns most because his profile raises the
guard 5 ticks before a round lands, which is the timed parry; the expert raises 18 ticks early
and holds, which is blocking and by the rules does not pay. Not shown: that it makes a run go
further. Waves reached, average bot, all four souls, six seeds (3-8, the last three on the
final code): 5, 5, 3, 3, 6, 5 off and 3, 5, 3, 5, 6, 5 on. The same sum.

## What landed

- `c102c23a5` Kerf cuts through a file of three (`KerfChain`, `KerfChainView`); humans run from
  a soul (`SoulDread`); a perfect parry or dodge pays the souls (`SoulAnswer`,
  `SoulAnswerStrike`, `SoulAnswerView`); dev entry `soul_take` (the gauntlet bot film with a
  soul log).
- `028575db6` Dent's thrown bodies hit the men they land on (`DentBowl`); a returning soul
  shows on Rivet (`SoulReadyView`); a broken guard never opens the parry window; the guard
  pattern bot (`project/dev/bots/soul_guard_bot.gd`).
- `2f7c3e26a` the answering soul itself steps out and strikes (`SoulAnswerBody`); the bowl's
  impact frame (`DentBowlView`); `docs/ghosts/ghost-attacks.md`.
- `9bef84d29` a soul's answer is one strike: Ohm's forks hold instead of kill; the answering
  body stays solid until its last 10 ticks.
- `68ecd79f5` this report, the journal, three decision lines.
- `213949bfe` the bowl's impact frame made visible (a cream ring on the
  bowled man), and the smoke runs with `--n39=on` in the arena ghost reel and a Torque duel.

Tried and replaced or reduced:
- Fear as a stun plus a scripted recoil: on film the frightened cops wore the squad's yellow
  electric stun marks. Replaced by the squad's own PANIC run.
- The rout on the press tick: the whole rim outran Tonnage's dump (seed 3: 9 and 10 kill dumps
  became 7 and 3). Now they need 14 ticks to take it in.
- Dent's bowl at 0.9 m reach: 0.32 bodies a press, not felt. Raised to 1.4 m: 0.68.
- No images were generated (cap 8, used 0): no soul form in the drops is a placeholder.

## Flag and one command

`--souls-n39=on` (row `souls_n39` in `launch_flags.json`, sim true).
See it: `node tools/dev/run.mjs soul_take --windowed --pick-view --bot=average --seed=3
--start-loadout=ghost_kerf --pick-filter=ghost --souls-n39=on` (the chain at tick 560, the
first paid parry at tick 1015). The same headless prints the soul log. To play it:
the gauntlet with `--n39=on`, pick a soul card, keys 1-4, raise the guard late or roll through
a round.

## Numbers, baseline -> final (average bot, seeds 3 4 5 unless said, six waves, one soul owned)

| | base | flag on |
|---|---|---|
| Kerf kills per press | 1.0 (six seeds: 0.9) | 1.6 (any body), 2.5 (the bot waits for a file; six seeds: 2.2) |
| Kerf alone, waves reached (six seeds 3-8) | 3, 3, 3, 3, 4, 5 | 3, 6, 3, 3, 6, 6 (bot waits for a file) |
| Dent kills per press | 2.4 | 2.5 (0.68 bodies bowled a press) |
| Ohm kills per press | 3.7 | 3.9 |
| Tonnage kills per press | 4.8 | 4.1 |
| humans routed per run | 0 | Kerf 6-15, Dent 21-24, Ohm 28-29, Tonnage 33-37 |
| perfect defences paid per minute (all four souls owned) | - | 2.4 (average), 2.0 (expert), 4.4 (novice) |

## Shared edits

No file outside my row was edited except: `project/data/tables/launch_flags.json` (my flag
row), `project/data/schemas/ghost_n39.schema.json` (my table's schema),
`project/dev/n39_ghosts/` and `project/dev/bots/soul_guard_bot.gd` (dev), unit tests,
`tools/debt/accepted.jsonl` (four lines appended by `debt.mjs --accept-regression` for the dev
code), `docs/decisions.md`.
Reaching into another lane's state without editing its files: `SoulDread` sets a squad mind to
the squad's existing PANIC (`SquadMind.motion`, `EnemyAgent.enter`, `SquadMind.walk_to`). The
`squad` lane may want to own that call.

## Digests, lint, unit, scenarios at the end

- Digests moved with the flag off: none. `node tools/tests/run_scenarios.mjs --changed=main`
  on `9bef84d29` (00:43-00:53): 43 of 43 scenarios passed (ghost_attacks, city_replay,
  moves_replay, react_line and the smoke set among them); the same 43 passed on `028575db6`.
  Not run again on `213949bfe`: the only code change after it is the view-only `dent_bowl_view.gd`.
  With the flag on the sim changes (the row is `sim: true`); no scenario runs flag on.
- Unit: `node tools/tests/run_unit.mjs --changed=main` on `213949bfe` (01:12, and the same on
  `9bef84d29` at 00:42): 849 passed, 0 failed, 0 skipped (24 leak-allowlisted scripts, none mine). The lane's own tests: 8 files,
  56 tests (`test_kerf_chain`, `test_kerf_chain_plan`, `test_soul_dread`, `test_soul_answer`,
  `test_soul_answer_pay`, `test_dent_bowl`, `test_souls_n39`, `test_soul_ready_view`). The full
  suite was not run (no 20 quiet minutes: the machine sat above its memory cap from 00:26).
- Lint: full lint 22 of 22 in the pre-commit hook of `c102c23a5` and `028575db6`; the hook's
  staged-scope lint passed on `2f7c3e26a`, `9bef84d29` and `213949bfe` (21, 22 and 21 checks).
- Debt: four accepted lines in `tools/debt/accepted.jsonl` (dev code only: `dev_loc` for
  `project/dev/n39_ghosts` and `project/dev/bots`, `lane_named_dev_dirs` for
  `project/dev/n39_ghosts`). No file of the lane is past the 200 line soft cap.
- Smoke with `--n39=on` alone, headless, 240 s each: the arena ghost reel as Kerf and as
  Dent, and a Torque duel with the boss bot and Kerf (`--stance=on`): SCRIPT ERROR 0 in all three.
- Not done: no scenario exercises the flag-on paths (unit tests do); nothing was run next to
  another n39 lane.

## Takes worth two minutes (in `C:\Users\kazda\kiro\gtai-masters\n39\ghosts\`, best first)

1. `n39-answer-kerf.mp4` (10 s): the new mechanic. Guard raised late into a volley, the rings
   on Rivet, Kerf himself behind the cop he cut, his chip lighting up, the next drop at once.
2. `kerf-before-after.mp4` (10 s): one cut | a file of three, with the brackets in the wind-up.
3. `tonnage-before-after.mp4` (10 s): nobody reacts | the crowd breaks before the dump.
4. `n39-answer-ohm.mp4`, `n39-answer-tonnage.mp4`, `n39-answer-dent.mp4`: the other three souls
   answering.
5. `dent-before-after.mp4`, `ohm-before-after.mp4`: the smaller changes.
Stills: `kerf-n39-preview.png`, `kerf-n39-cut.png` | `kerf-base-cut.png`, `answer-kerf.png`,
`tonnage-n39-crowd-breaks.png` | `tonnage-base-nobody-reacts.png`. `frames.json` lists all.
The before | after pairs are the same seed, not the same moment: a run diverges after its
first soul press.

## Calls for the owner

1. **Tonnage is a button that ends waves** (7 m circle, 4.8 kills a press in the base). With
   the flag on the rim runs clear (4.1). Do you want him to stay the "press to win" soul?
   My recommendation: keep his damage, let the crowd react sooner (the `react_ticks` number,
   14 now) so where he lands matters; do not shrink the circle before you have played it.
2. **Which soul answers a perfect defence.** Built: the soul that struck last. The alternative
   is the soul selected with RB. Recommendation: last struck. It needs no extra input and the
   player always knows who it is (he just used him).
3. **How long humans run from a soul.** 48 ticks (0.8 s) reads as a flinch of the knot, not a
   rout, and they come straight back. A 2-3 s rout would change how a wave breathes.
   Recommendation: keep it short for the drops; let a full transformation (when mastered)
   cause the long rout. That one belongs with the `squad` lane.
4. **Answers against bosses.** Off tonight: a boss duel pays defence with `--defence-pays`.
   Recommendation: one rule for both, decided with the boss work: Kerf's capped cut as the
   boss answer would fit.
5. **Kerf's chain takes three bodies.** Your brief's own number. With three he is the third
   strongest drop; with four or five he would pass Ohm. Recommendation: stay at three.
6. **The parry window.** 12 ticks after 24 down here; the stance lab uses 8 after 18.
   Recommendation: one table for both when the stance lab is judged; until then the street
   window stays the wider one because rounds are harder to read than a baton.

## What I would cut

- `DentBowl` if you do not feel it: the smallest effect of the night (0.68 bodies a press),
  and even with its impact frame it is a detail inside a bloody ram.
- `SoulReadyView` (the ring that opens out when a soul is back) if two rings on Rivet at a paid
  parry are noise: the HUD chip already lights up.
- The appearance rout for Ohm: his charge is 18 ticks, the humans react at 14, so they run for
  4 ticks before the discharge. It does nothing a player can see. It is one rule for both area
  souls; Tonnage's is the one that shows.
- The `--soul-eager` dev switch once the takes are no longer needed.

## Where it is still mediocre

- Dent. Still the soul I would not pick in the gauntlet. His identity is cars and the gauntlet
  drop has none; the `vehicles` lane's street cars are the place to give it to him.
- Ohm and Tonnage are unchanged as powers: buttons with a good look.
- The mechanic was measured with bots that do not play for it. Nobody has shown that a player
  who parries on purpose gets a better run, only that it fires 3 to 6 times a minute and
  cannot be mashed.
- The readiness of a perfect parry is not telegraphed: a player learns the 12 tick window by
  feel. I did not find a body tell for "the souls are listening" that was not a HUD icon.

## What I would do next

1. Play it by hand for an hour and tune `window_ticks`, `gap_ticks` and `refund_ticks` by feel;
   then a bot that parries on purpose, to measure the ceiling.
2. Give Dent a street car in the gauntlet (with the `vehicles` lane): seize, steer, overload.
3. The full transformations (mastered souls) have none of tonight's reactions: a human should
   run from a three metre Tonnage walking at him. The rout hook is one call.
4. Move `SoulDread`'s panic entry behind an interface the `squad` lane owns.
