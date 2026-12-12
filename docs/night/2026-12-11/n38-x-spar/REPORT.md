# Latch / n38 x-spar

**Keep the drill for a blind playtest.** My strongest recommendation for the
five bosses is to leave a shoulder visible during each close wind-up and let a
good defence steal the rest of a combination. I would hold off on making
Latch a shipped encounter.

## Design note

Watching Torque with the floor marks off, I kept losing the wind-up behind
Rivet's head. I considered copying Rivet's last input and switching stance
on near misses. Both needed cues that would get lost in the same overlap.
A turnstile attendant with a sprung gate gives me a large readable shape on
a small body. Show the face, show the edge, hold it high or duck behind it.
Turn him aside and the gate opens. The generated shield_robot sheet already
had the stripe and tank. I posed it in code. The replacement request is in
`docs/night/2026-12-11/n38-x-spar/ART-BRIEF.md`. No new art.

## Playing with the zones off

**Gap 1 — Body.** The first build showed the sweep 111 times in 118 human-like
   picks. Now the face leads into the edge, and the second phase can return
   high and drop on three. Knock and Catch share the first ten ticks. Wait
   if the striped corner rises. In a 15 s phase-two sample the outside
   step reduced potential overlap from 275/366 close tell ticks to 28/365.
   Clearing the practice pit brought it to 0/366.
   That proxy means both alive within 3 m, horizontal separation below
   1.15 m and vertical below 2.2 m. The final 75 s film has three such ticks
   out of 1,554 close wind-up ticks. All three are after the plant. The
   claw flash still crosses the plate. The raised shield looks more like a
   tilted slab than an overhead blow.

**Gap 2 — Attention.** Follow to the plant, freeze direction and stopping distance,
   brake on contact and walk through recovery. A short attack that cannot
   reach can be abandoned before the lock. The fresh one has its full tell.
   A straight runner used to leave him standing for 414 ticks. In the film
   Rivet crosses the pit edge at tick 95 and gets caught at 120.
   In the full human-like take the body's facing stayed fixed through
   all 43 locks, across 571 locked wind-up and active ticks. The only
   two stationary idle ticks with both alive were on leaving DOWN.
   Latch can still stick on props if you leave the open floor. There
   is no navigation around other stations.

**Gap 4 — Defence.** Parry or roll through a real threat and get up to 72 ticks
   of exposure. Start a new swing before he rises. The finisher itself
   needs 12 ticks to land. The human-like bot converted 64 of 69 openings.
   Two strikes into the plate shorten the next gap without taking away the
   recovery. Holding attack killed the pressure bot 36 times in three runs.
   Blind rolling won none either. The hug bot survived with a near-perfect
   series of 65 timed evasions in 66 attacks each run. It left 41% health on Latch. A gun
   and that precision might still win a longer fight. His answer is the
   sweep and held change of timing. I would keep rewarding those rolls.

**Verdict.** The best moment is the parry that erases the second stroke.
The weakest is the high return under a claw swing. The bot knows which
move is coming before a player can see it. I would borrow the outside step
and the interrupted combination now, and test the shared crouch with people
before adopting it. The study kept Latch at 380 hp with the original
damage values. Every answer comes from his movement or a stroke.

## Evidence

Torque was the pre-build scale reference. The human-like bot won all three
in 81.1 s on average, taking 213.1 with five deaths. See
`evidence/bosses/n38-spar-reference-torque.json` (label n38-base).
For the comparison below both sides are Latch. Left is
`evidence/bosses/n38-first-spar.json` and right is
`evidence/bosses/n38-return-spar.json`. Three seeds, 160 s cap, retries
included. Down counts victories. Time and damage are means. Deaths and
quiet intervals are totals. The buckets are under half a second, 0.5-1 s,
1-2 s and at least 2 s. A dash means no sample. Only the two duel bots vary
across seeds. For sustained fire, reaction ticks mostly reflect pick spacing.

| Style | Down /3 | Time s | Taken | Deaths | Picks/min | Bits | React ticks | Dead time | Repeat % |
|---|---|---|---|---|---|---|---|---|---|
| duel | 3 → 3 | 41.4 → 44.6 | 13.6 → 13.2 | 0 → 0 | 41.5 → 42.2 | 0.219 → 1.833 | 5.3 → 8 | 86/0/0/0 → 93/1/0/0 | 96.4 → 2.2 |
| humanduel | 3 → 3 | 53.6 → 59.6 | 185.6 → 182.8 | 4 → 4 | 45.1 → 42.5 | 0.322 → 1.827 | 4.1 → 7.5 | 118/0/0/0 → 105/19/0/0 | 90.5 → 0 |
| orbit | 0 → 0 | - → - | 180 → 228 | 3 → 6 | 32.1 → 40.6 | 1.321 → 1.506 | 78.9 → 55.6 | 138/114/0/3 → 288/33/0/0 | 75 → 11.3 |
| hug | 0 → 0 | - → - | 12 → 12 | 0 → 0 | 24.8 → 24.8 | 0.551 → 1.497 | 116.7 → 117 | 9/189/0/0 → 9/189/0/0 | 80 → 0 |
| kite | 0 → 0 | - → - | 252 → 204 | 3 → 3 | 44.1 → 39.2 | 0.66 → 1.54 | 45 → 55.4 | 351/3/0/0 → 261/48/3/0 | 74.1 → 20.4 |
| turtle | 0 → 0 | - → - | 745.8 → 707.4 | 21 → 18 | 49.8 → 52.6 | 0.899 → 1.473 | - → - | 336/39/6/0 → 309/78/21/0 | 58.7 → 35.1 |
| sparpress | 0 → 0 | - → - | 1416 → 1290 | 39 → 36 | 56.1 → 54.1 | 0.523 → 1.713 | 6.7 → 6.9 | 357/0/0/0 → 195/156/0/0 | 77.1 → 0 |
| sparroll | 3 → 0 | 146.9 → - | 867 → 960 | 21 → 27 | 37.3 → 39.1 | 1.796 → 1.805 | 14.2 → 12.7 | 90/159/12/0 → 102/150/24/0 | 15.1 → 0 |

Openings, follow-ups and guard counters are totals. Replies count picks
with a counter pending, including those already due as links. Still is
stationary ticks over idle or recovery ticks in reach, including the first
tick leaving a stationary strike. Breaks count heavies through a facing guard.
The turtle never reaches phase two in this batch.

| Style | Parry | Roll | Finishes | Replies | Links | Still | Breaks |
|---|---|---|---|---|---|---|---|
| duel | 69 → 69 | 0 → 8 | 69 → 69 | 83 → 71 | 16 → 16 | 2/1859 → 4/1531 | 0 → 0 |
| humanduel | 66 → 57 | 0 → 12 | 66 → 64 | 115 → 111 | 40 → 44 | 32/2443 → 26/2383 | 0 → 0 |
| orbit | 0 → 0 | 144 → 150 | 0 → 0 | 201 → 168 | 63 → 141 | 432/4386 → 9/1518 | 0 → 0 |
| hug | 0 → 0 | 192 → 195 | 0 → 0 | 195 → 195 | 3 → 3 | 186/7098 → 189/7179 | 0 → 0 |
| kite | 0 → 0 | 75 → 138 | 0 → 0 | 204 → 177 | 159 → 132 | 3/264 → 9/1692 | 0 → 0 |
| turtle | 9 → 21 | 0 → 0 | 0 → 0 | 0 → 0 | 186 → 192 | 81/2907 → 108/7740 | 0 → 0 |
| sparpress | 0 → 0 | 0 → 0 | 0 → 0 | 354 → 345 | 177 → 195 | 138/6327 → 147/7710 | 0 → 0 |
| sparroll | 0 → 0 | 78 → 66 | 78 → 63 | 21 → 12 | 135 → 144 | 165/7662 → 153/8202 | 0 → 0 |

I also started directly in phase two, with the same three seeds and a 40 s
cap. See `evidence/bosses/n38-guard-spar.json` for the feel summary. In the
individual logs, turtle had eight guard breaks in each run, no openings
and six deaths overall. The human-like bot had no guard breaks, took all
31 openings (20 parries, 11 rolls), died twice and won once. The drill
shows what a held guard costs. It cannot tell us whether a person
will recognise the cue in time.

## Changes by cycle

* 5ccc03cc3 gave Latch a local table, a two-phase drill and a defence reward.
* c4444f29f stopped hit pressure from overriding every link with Hinge.
* 08206c156 stepped outside while gathering and cleared the pit's cover.
* abc81e0ae locked a stopping point and braked on contact. Both 4.8 m minimum
  approaches let the kiter evade every stroke in the opening take. Reverted.
* e69744691 removed the invisible leash and budgeted the runner's planted lead.
* 8880d82df raised the carrier and gave Catch a shared gather and visible pause.
* a41df1d5e planted the four-cell diagonal. Dropped the eight-cell trial
  because the drawing jumped sideways. A small snap remains at some footfalls.
* 05770e2b8 let Knock follow the shove. The first ten Drives against hug became
  one Drive and a proper pair that Rivet could interrupt.
* d24e0364a turned the door upright over the last 12 ticks of a stolen
  opening. All 4,029 probe rows matched cycle 8 outside drawing data.
* 3ca0a92a5 isolated the second phase and documented the cost of guarding
  through the lift, which the main batch never tested on the turtle.
* d65974430 tested the low parry and late roll against real input timing.
  The first flash comes too early for a parry on Knock.
* 8fd63383d corrected the follow-up advice. In seed 1 the bot got back
  into range with 10 and 11 ticks left on two missed returns. The third
  left 38 ticks of the recorded opening and paid out.

## Shared edits

The local scene, table, behaviour, card poses, pressure controls and
movie probe live in `project/dev/n38_spar/`. The three GUT scripts are
`project/tests/unit/test_n38_spar.gd`,
`project/tests/unit/test_n38_spar_floor.gd` and
`project/tests/unit/test_n38_spar_pose.gd`.

* `tools/bosses/numbers.mjs` routes only the spar entry to the dev scene and
  accepts its two pressure controls. `tools/bosses/spar.test.mjs` checks the
  routing, schema and absence from the shipped list.
* `tools/debt/accepted.jsonl` records the temporary dev directory and size
  under the December 31 review date. `docs/decisions.md` records the choice
  of local fight, pose colours and defence. No shipped code, global table,
  flag, scenario digest or debt baseline edits.

## Reproduce

Run `node tools/dev/run.mjs spar --timeout=300 --boss-brain=on --duel-kit=on --stance=on --tell-zones=off --ppm=64 --fixed-fps=60 --quit-after=4800 --bot=boss --bot-style=duel --bot-human --seed=1`
with the governor loaded. Omit --boss. Add --phase=2 to start in Catch.
See `docs/bosses/spar.md` for the move guide and batch command. The dev
controls are sparpress, sparroll and the straight sprint probe sparrun.
No floor drawing even with debug zones enabled.

The film uses --view=combo and --boss-cam. To practise, use --windowed
and drop the flags from --fixed-fps onward. At close range, let the
low plate plant before raising a fresh guard. The first flash is ten
ticks before impact on Knock, longer than the eight-tick parry window.
If the corner comes up, wait and roll as the door tips forward.

## Checks

Full close ran from 09:15 to 09:43 local time, one command at a time
with the governor loaded.

| Command | Result |
|---|---|
| `node tools/lint/lint.mjs` | 22/22 passed over 3,237 scripts, including layers, debt and tool tests. |
| `node tools/tests/run_unit.mjs` | Exit 1. 6,546 passed, 3 failed, 2 skipped. All 26 Spar tests passed. |
| `node tools/tests/run_scenarios.mjs` | 71/71 passed. The runner rechecked city_chase alone after contention and it met budget. No digest changed. |

The three failures match the brief's known stale native DLL cases. One
is in `project/tests/unit/test_city_cop_fire.gd` and two are in
`project/tests/unit/test_city_police_run.gd`. All three read beyond the
end of a PackedInt32Array at index 6. The runner reproduced them and
reported no changed dependency for any of the three. I left the native
files alone. The pending tests concern missing Tonnage and Ohm card strips.

* Changed GUT 64/64. Changed scenarios 37/37 after the final combat
  edit. The last two tests exercise the guard and actual roll timing.
* The dev command above completed 4,800 frames. Its verdict was
  `ok exit 0; SCRIPT ERROR 0; unknown arg 0; flags checked against the project's flag literals (no declared spec): 9`.
  The 24 final rows and six guard trials have zero script errors.
* The headless arena logged a shader error involving custom_samplers
  and resource warnings at shutdown. Both also appear in the Torque
  reference. Film shutdown also logged resource warnings.
* I checked the manifest against all nine films and five stills.
  All movies are 60 fps. No generated art or raw movies were committed.

## Watch in two minutes

The folder `M/` means `C:/Users/kazda/kiro/gtai-masters/n38/x-spar`.
The before and after pairs show the earlier build on the left, same seed 1.
I reviewed sampled frames across the normal-speed 60 fps recordings and
closer sequences around the turns. I have no human playtest.

1. `M/shoulder.mp4` (15 s). At 8.7 s see the extra room for the held tell.
2. `M/human.mp4` (75 s). Two deaths, a first hold at 33 s and the last
   finisher at 69.5 s. Hit stops explain the difference from simulation time.
3. `M/shove.mp4` (20 s). A repeated point-blank ram becomes a close check.
4. `M/read.mp4` (7.5 s) compares the two timings at the same scale.
   The poses start together. The drawing changes 14 ticks before Knock
   hits, 41 before Catch. Small motion starts earlier. After the cut
   at 4 s the player parries left and rolls right.
5. `M/back.mp4` (2.5 s) shows why the return matters. Both rolls earn
   an opening. Only the player who turns straight back can finish.

Also `M/run.mp4` for the sprint, `M/lift.mp4` for the held return,
`M/rise.mp4` for the end of the opening and `M/guard.mp4` for two
responses to the same phase.
At 14.25 s the right-hand player rolls through the third high return
after taking the first two. Stills and notes are in `M/frames.json`.

## Calls for the owner

* Can a first-time player tell Knock from the high return by the third
  exchange? I recommend trying it blind before committing to a new sheet.
* Should repeated perfect rolls with a gun be allowed to last this long?
  I would leave the window intact and test a human hugger first.

Next I would record ten first attempts with the cue colours muted and
mark the first time each player waits through Catch, then check whether
they see the invitation to swing after a roll.
