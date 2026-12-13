# JOURNAL - n39 lane ghosts (branch `n39-ghosts`)

## Design note (22:25, after the base runs and four filmed takes)

What I ran: the gauntlet with the `average` bot, seed 3, six waves, one soul per run
(`--start-loadout=ghost_<id> --pick-filter=ghost`), through a new dev entry `soul_take` that logs
every soul press and release. In the gauntlet a soul is a one-press "drop" (keys 1-4): the soul
stands in for under a second, strikes once and goes on cooldown (8-10 s). The full transformation
needs mastery and is rare. So "the four powers in a real fight" are the four drops.

Base numbers (kills per press, seed 3, waves 1-6, headless):
- Tonnage (7 m dump, 8 s): 4, 3, 9, 10, 3, 0 = 29 kills in 6 presses. It ends waves.
- Ohm (5 m discharge, 8 s; the bot only casts it on machines, so `--soul-eager`): 3, 4, 9, 0, 4, 1, 1 = 22 in 7.
- Dent (8 m ram lane, 8 s): 2, 3, 2, 0, 2, 2, 2, 0 = 13 in 8.
- Kerf (one cut, 10 s; `--soul-eager`): 1 per press, 6 in 6, and the bot died in wave 3.

What a player would notice first, worst first:
1. Kerf is a 10 s cooldown for one cop the claw also kills in one swing. In the take the cut cop
   stands in a knot of four; the other three walk on and keep shooting as if nothing happened.
   The brief describes Kerf as "blinks through up to three targets in a line"; the drop cuts one.
2. Nobody reacts to a soul. A robot three times Rivet's height lands among six cops with the
   ground cracking under them and they keep their stride until the dump kills them; the cops next
   to Kerf's victim do not flinch.
3. Defence and the souls do not talk to each other: a soul comes back on a clock, whatever the
   player does. The parry and the roll earn nothing a soul player wants.

Approaches weighed: (a) raise Kerf's damage or cut his cooldown - that is table tuning and leaves
him a button; (b) let the cut carry on through bodies standing in a line - that is his own idea,
it rewards where the player stands and whom he picks, and a lone target stays one cut; (c) fear as
a new brain state - the `squad` lane owns the brains; (d) fear as a short recoil plus the squad
mind's existing stun, written from my side - small hook, visible, safe.
Chosen: (b) for Kerf, (d) for the reaction, then the defence mechanic on top (a perfect parry or
dodge pays the souls). Tonnage's size is a call for the owner, not a table I touch tonight.

## Ranking before (weakest first, as mechanics)

| # | Soul | Ready / what it hits | Feels powerful | Enemies react | Reason to pick | Skill |
|---|---|---|---|---|---|---|
| 1 | Kerf | bracket + thin line on one body: clear | no: one small split | no | none over the claw, except a far shooter | picking the target |
| 2 | Dent | no preview; the lane is where you aim | a shove, 2 kills | the shoved stagger | a file of cops down a street | lining the lane |
| 3 | Ohm | no preview of the 5 m ring | yes: ring, X-ray kills | machines short out | machines, knots | where to drop it |
| 4 | Tonnage | cracks spread in the charge | yes: the screen shakes | no (they die) | always | none: a button |

## Cycle 1 (22:05-22:40): Kerf's chain, and enemies that answer a soul

Worst thing: Kerf (see the design note). Cause checked in the code, not the brief:
`GhostDeployStrike._kerf` hits exactly one `Fighter` (the lock) and nothing after it; no code
anywhere makes a hostile react to a soul except Dent's stagger on the bodies he shoves.

Built (all behind `--souls-n39`, table `ghost_n39.json`):
- `KerfChain`: after the first cut Kerf blinks on through up to 2 more bodies standing within
  1.2 m of the line from his wind-up spot through the first victim, at most 5 m past it, one
  every 7 ticks. A lone target is still one cut. Bosses are never chained into.
- `KerfChainView`: in the wind-up the sight line carries on through the planned victims with a
  small bracket on each; after the cuts a teal streak joins the bodies and fades.
- `SoulDread`: a living human within 3.5 m of a body a soul just struck breaks into the squad's
  own panic run (48 ticks, no shooting); the humans under a landing Tonnage or Ohm run after
  14 ticks of taking it in. Machines and bosses do not fear.
- The bot (`GhostDeployBotSpot._kerf`) now values a file: with the flag on it spends Kerf on
  ordinary cops when the cut will carry on through two more.

Tried and replaced: the first dread was a stun plus a scripted 1.3 m recoil. On film the held
cops wore the squad's yellow electric stun marks (that view belongs to Ohm's short circuit), so
it read as "electrocuted", not "afraid". Replaced by the squad's PANIC state, which has its own
flee pose. Tried and reduced: the appearance rout on the press tick let the whole rim outrun
Tonnage's dump (seed 3: his 9 and 10 kill dumps became 7 and 3). With a 14 tick reaction the
crowd breaks just before the dump and only the rim gets clear.

Numbers (average bot, seeds 3 4 5, six waves, headless; kills per soul press, waves reached):
| soul | flag off | flag on |
|---|---|---|
| Kerf, bot presses on any body | 16 kills / 16 presses = 1.0; waves 3, 3, 3 (died each time) | 32 / 20 = 1.6; waves 6, 6, 3 |
| Kerf, bot waits for a file | (never pressed on plain cops) | 35 / 14 = 2.5; waves 3, 6, 3 |
| Tonnage | 101 / 21 = 4.8; waves 5, 5, 6 | 95 / 23 = 4.1; waves 5, 5, 6 |
| Ohm, any body | 71 / 19 = 3.7; waves 5, 5, 5 | 74 / 19 = 3.9; waves 5, 5, 5 |
Routs per run with the flag on: Kerf 6-15, Tonnage 33-37, Ohm 28-29.

What I see on film (`n39-kerf.mp4`, seed 3, the press at tick 560, normal speed): the line runs
through three brackets before the cut, so it is clear which three will fall; the cut is three
beats in a quarter of a second with a teal zigzag left between the bodies; the cops beside them
turn their backs and run about 2.5 m, then come back (frame +45: backs to Rivet, spread; frame
+70: aiming again). The run is short: it reads as a flinch of the whole knot, not as a rout. It reads as an assassin going through a patrol, where the
base take reads as one cop dropping for no visible reason. Not better: with a single cop in
reach Kerf is exactly as before (one cut, 10 s), and the bot shows that without a file he is
still the weakest drop.

## Cycle 2 (22:40-23:10): defence pays the souls (`SoulAnswer`)

Design question: the owner cares that defence pays; the souls come back on a clock whatever the
player does. Can a perfect parry or dodge be the way a soul comes back sooner, and can the soul
itself be the reward the player sees, without a HUD icon and without a way to farm it?

Rules as built (`ghost_n39.json` answer):
1. A perfect parry is a round deflected or a blow blocked inside the first 12 ticks of a guard
   that was down for at least 24 ticks. A perfect dodge is a round or a landing blow that
   crosses Rivet during the roll's invulnerable ticks, once per roll.
2. At most one perfect defence per 150 ticks (2.5 s) is paid.
3. Pay 1: every cooling soul comes back 150 ticks sooner.
4. Pay 2: the soul that struck last answers the attacker (the dodged shooter when known, else
   the nearest hostile within 9 m in sight) with its own short strike: Kerf one cut, Ohm a
   forked bolt, Dent a shove and stagger, Tonnage a stamp on everything within 2.6 m of Rivet.
5. Never against a boss; a held or mashed guard never opens the window (the window closes when
   the guard drops and needs 24 ticks down to open again).
Readable without an icon: a teal ring closes onto Rivet on the paid tick, and the answer is a
teal stroke from him to the struck body in the soul's own hand (cut, bolt, heavy bar, ring).


What I see on film (`n39-answer-kerf.mp4`, seed 3, tick 1015, normal speed): Rivet raises the
guard into a rifle volley, a round is turned, a thin teal ring closes on him and in the same
frame a teal cut runs from him to a cop 8 m away, who splits. Kerf's chip on the HUD goes from
dim to lit two frames later (the refund ended his cooldown) and the bot drops Kerf on the next
file at once. The stroke reads; the ring is thin and easy to miss at 32 px/m.

First play numbers (average bot, seed 3, Kerf alone, six waves, 4766 ticks = 79 s): 5 perfect
parries, 4 paid (one fell in the gap, 2 ticks after a paid one), 4 Kerf answers, 4 kills by
answers, 595 ticks of cooldown refunded (Kerf's cooldown is 600). The run reached the end of wave 6 at 84 hp; the
same seed with the flag off died in wave 3.

Lint taught me two things I then fixed before the commit: new feature files may not name the
boot classes `CollectCallStage` / `StagePilot` (LAY-05 ratchet), so the lane's classes take the
stage from `TonnageDump.stage_now` (set each tick by `GhostPilot.drive`); and the two deploy
files were at the 200 line cap, so the hooks went into `TonnageDump._land` and `GhostPilot`
instead (`ghost_deploy.gd` is untouched, `ghost_deploy_strike.gd` only renames `_boss`).

Committed `c102c23a5` (23:07; full lint 22/22 in the hook).

## Cycle 3 (23:10-): Dent, the next weakest: thrown bodies are missiles

Worst thing after Kerf: Dent. His ram shoves bodies 2.6 m out of the lane and they simply land;
2 kills a press, and nothing in it says "bomber". Cause in code: `GhostDeployStrike._dent` moves
each rammed body with `push_out` and stops there. Dent's idea is that he turns what is on the
street into missiles (cars in the full form). In the drop there are no cars, but there are the
cops he just threw.

Built: `DentBowl` (table `ghost_n39.json` dent_bowl): a body the ram shoves hits every hostile
standing within 0.9 m of where it lands: 1 damage once per hostile per ram (the kill is Dent's,
it plays his own blowback death), a survivor is knocked 1.2 m on and held 45 ticks. Aim the lane
along the edge of a crowd and the shove carries into it. Dent's seized-car side is untouched
(the `vehicles` lane's seam).

Film (`n39-dent.mp4`, seed 3, the press at tick 1386, flag on; `base-dent.mp4` is the base's
press at tick 719 of the same seed, the runs diverge after the first soul): four cops go down in
one ram with a hit star on each; two of them stood beside the lane, not in it. The two survivors
at the top turn and run. At normal speed I cannot tell a bowled body from a rammed one: they
fall in the same frame with the same blowback. It reads as "Dent hit a bigger group", which is
the point, but there is no moment that says "that one was hit by a thrown cop".

Numbers, Dent alone (average bot, seeds 3 4 5, six waves): flag off 50 kills in 21 presses
(2.4 a press, waves 5, 5, 5); flag on 68 kills in 32 presses (2.1 a press, waves 5, 6, 6). Kills
per press did not rise: with the flag on the runs last longer, the refund brings Dent back
sooner and the bot spends him on thinner groups, and the running survivors spread the wave.
The bowl itself is counted from the next census on (`bowled=` in the soul log).

Also in this cycle:
- `SoulAnswer`: a broken guard coming back never opens the parry window (the first raise after a
  break is spoiled). Found by reading `PlayerGuard`: holding the button through a break raised
  the guard again after the refill delay, which looked like a fresh raise to my detector.
- `SoulAnswerView`: the paid ring is heavier (ink 9 px, teal 5 px, eight short spokes, 18 ticks):
  the first one was easy to miss on film.
- `SoulReadyView`: when a soul's cooldown ends a teal ring opens out from Rivet with one tick
  mark per returned soul (in = the souls took it, out = one is back).
- `project/dev/bots/soul_guard_bot.gd`: the shipped bot with its guard hand on a fixed pattern
  (`--guard-bot=mash|hold`, no roll), to measure farming.

## Measurement of the mechanic (23:27-23:45): is it used, is it degenerate

All four souls owned from wave 1 (`--start-loadout=ghost_kerf,ghost_ohm,ghost_dent,ghost_tonnage`),
six waves, seeds 3 4 5, headless, `--souls-n39=on` unless said. Per run: perfect defences seen /
paid / answers / kills by answers / ticks refunded; soul presses; last wave reached; ticks.

| arm (bot) | perfect / paid / answers / answer kills | refunded ticks | soul presses | kills by drops | waves | ticks |
|---|---|---|---|---|---|---|
| flag off, average | - | - | 8, 4, 1 | 30, 28, 7 | 5, 5, 3 | 4200, 3900, 2636 |
| on, average | 2/1/1/1, 4/3/3/2, 2/2/2/2 | 145, 393, 0 | 4, 9, 4 | 16, 32, 16 | 3, 5, 3 | 2761, 3659, 2559 |
| on, expert | 4/2/2/1, 4/3/3/2, 3/3/1/1 | 287, 357, 173 | 9, 8, 13 | 30, 36, 44 | 5, 5, 6 | 3972, 3796, 6629 |
| on, novice | 5/4/4/4, 5/3/2/0, 8/6/6/5 | 600, 269, 300 | 6, 4, 4 | 19, 17, 27 | 5, 5, 5 | 3415, 3654, 3651 |
| on, guard mashed 4 up / 4 down, no roll | 1/1/1/1, 0, 0 | 0, 0, 0 | 9, 10, 4 | 40, 36, 21 | 6, 5, 3 | 216000 (tick cap), 11812, 7906 |
| on, guard held for the whole run, no roll | 1/1/1/0, 0, 0 | 150, 0, 0 | 4, 6, 7 | 28, 27, 32 | 3, 3, 4 | 9048, 9182, 13886 |

Read:
- Used: the three shipped bots earn 8 (average), 11 (expert) and 18 (novice) perfect defences
  in 8979, 14397 and 10720 ticks: 3.2, 2.8 and 6.0 a minute, about two thirds of them paid, and
  the paid ones return 0 to 600 ticks of cooldown a run.
- The novice earns the most. Not skill at the game: his profile raises the guard 5 ticks before
  a round lands (the average 10, the expert 18), and a raise that late is exactly the timed
  parry; the expert raises early and holds, which is safe blocking and by the rules does not
  pay. A bot that parried on purpose would do better than all three; none exists.
- Not farmable by the guard alone: mashing earned 1 perfect defence in 235718 ticks (65 minutes
  of play: 0.015 a minute), holding 1 in 32116 ticks (0.11 a minute). Both single events come
  from the guard being forced down for more than 24 ticks by something else (a soul drop, a
  melee swing) and the pattern raising it again as a round arrived.
- Not shown: that the mechanic makes the run go further. Waves reached with all four souls are
  5, 5, 3 off and 3, 5, 3 on (average bot): three seeds cannot tell these apart, and seed 3 is
  worse with the flag on. The Kerf-alone gain in cycle 1 (3, 3, 3 -> 6, 6, 3) is the chain and
  the rout, not the answer.
- Dent's bowl with reach 0.9 m bowled 9 bodies in 28 presses (0.32 a press): too rare to be
  felt. Raised to 1.4 m (the mechanic's own number): 17 in 25 presses (0.68 a press), kills per
  press 2.5 (off 2.4). Still a small effect; it needs a tight crowd beside the lane.

Committed `028575db6` (23:50, full lint 22/22 in the hook). Takes re-filmed with
the heavier ring and the "soul is back" ring: `n39-answer-kerf.mp4` now shows two rings on
Rivet at the paid parry (the paid ring closing, Kerf's return ring opening with one tick mark).

Note for whoever runs lanes side by side: the session scratchpad is shared by all ten
builders. Another lane overwrote my `films.sh` there (and I may have overwritten a file of
theirs with the same name before I noticed). From 23:50 my scripts live in
`scratchpad/n39_ghosts/`.

## Ranking after (weakest first, as mechanics; flag on)

| # | Soul | What changed | Why it sits here |
|---|---|---|---|
| 1 | Dent | thrown bodies hit the men they land on (0.68 bowled a press) | still about 2.5 kills a press for an 8 s cooldown; the bowl cannot be told from the ram on film; the reason to pick him is a file of cops along a street, which the gauntlet's knots rarely give |
| 2 | Ohm | the humans at the rim run | unchanged as a power: a button with the best look of the four and a real role against machines; nothing to aim but the spot |
| 3 | Kerf | cuts through a file of three, shows the three before the cut, the knot breaks | from 1.0 to 2.5 kills a press when the player gives him a file; the only soul whose result depends on where Rivet stands |
| 4 | Tonnage | the crowd breaks a third of a second before the dump, the rim gets clear (4.8 -> 4.1 kills a press) | still the strongest and still a button; placement matters a little now |

Scenarios with the flag off (`node tools/tests/run_scenarios.mjs --changed=main`, 23:54-00:05, on
`028575db6`): 43 of 43 passed, no digest moved (ghost_attacks, city_replay, moves_replay,
react_line and the smoke set among them).

## Cycle 4 (00:06-): the soul itself answers

Worst thing left in the new mechanic: the answer was a teal line. Nothing on screen said a soul
did it; it could have been a beam weapon. The souls are bodies in this game.

Built: `SoulAnswerBody` (view only). On an answer the soul's real deploy body
(`GhostDeployBody`, the same rig and wash the drops use) stands for 26 ticks where the answer
lands, in its strike pose: Kerf past the body he cut, Dent at the end of his shove, Ohm at
Rivet's side, Tonnage in front of him. A puppet `GhostDeploy` only carries the pose; the sim
never sees it.

Film (`n39-answer-kerf.mp4`, same seed and tick as before): two frames after the parry the
spectral Kerf is behind the cop in his cut pose with the teal line running back to Rivet, and
two rings on Rivet. Now it reads as "Kerf stepped out of him and cut the man who shot".

The other three souls' answers, filmed to check the bodies (no script error in any log):
- `n39-answer-ohm.mp4`: a perfect dodge (Rivet is in his roll), Ohm stands at his side for
  half a second and the bolt forks to three cops who die his X-ray death. Three kills for one
  dodge is a lot; the bolts start at Rivet's middle, not at Ohm's hand.
- `n39-answer-tonnage.mp4`: Tonnage stands in front of Rivet, half faded from the first frame
  (his fade is a third of his 81 tick life), the ring knocks one cop down. In this take the
  bot's own Tonnage drop stands two metres away at the same time: two Tonnages in one frame.
- `n39-answer-dent.mp4`: Dent punches out beside Rivet with the heavy teal bar; one cop falls.

## Cycle 5 (00:20-): the bowl gets its frame

`DentBowlView`: where a thrown body hit a standing man, seven ink rays and two tan dust puffs
fan out along the knock for 14 ticks (Dent's own ground palette: dust, soot, ink, no teal).
`DentBowl` records the spots for it (view data only). Film pending: at 00:26 the machine sat at
86-99 GB against the 75 GB cap and the launcher held my Godot back.

Committed `2f7c3e26a` (00:26). At 00:27 I stopped my own two waiting film processes (pids 42256
and 32372, both mine, both still held by the memory governor, no Godot started) so that the
next edits could not land under a launching Godot.

## Cycle 6 (00:27-): three fixes to the answer, from the films

- Ohm's answer killed three cops for one dodge (his bolt forked with full damage). An answer is
  one strike: now the attacker takes the bolt and the two forks only hold the bodies beside him
  (a machine shorts out, a human is held 45 ticks). Kerf, Dent and Tonnage were already one
  body or a small ring.
- Ohm's bolts started at Rivet's middle; they now leave from where Ohm stands.
- Tonnage's answering body was half faded from its first frame (the deploy body fades over a
  third of the soul's own life, 27 ticks for him): the puppet now holds every soul solid until
  its last 10 ticks.

Films after the fixes (00:31-00:40, the machine above its memory cap for most of it, so each
launch waited): `n39-answer-ohm.mp4` now shows Ohm solid at Rivet's side, three bolts leaving
him, the shooter dead in his X-ray, two cops beside him wearing the yellow stun marks (the
right marks this time: it is Ohm). `n39-answer-tonnage.mp4`: Tonnage solid in front of Rivet
with his fists down, one cop thrown. `n39-dent.mp4` (the press at tick 739, bowled=1): the
third man, outside the lane, falls with a hit star and a tan dust puff; zoomed 2x in
`dent-n39-bowl-zoom.png`. At normal speed the puff is there if you know where to look. Honest
verdict on the bowl's frame: better than nothing, still a detail.

Committed `9bef84d29` (00:41). The umbrella alone (`--n39=on`, no lane flag) filmed as
`build/n39/takes/n39-umbrella-kerf.mp4`: the chain at tick 560 and the paid parry at tick 1015,
the same ticks as with `--souls-n39=on`, no script error.

## Close (00:42-)

On `9bef84d29`: `run_unit.mjs --changed=main` 849 passed, 0 failed; `run_scenarios.mjs
--changed=main` 43 of 43 passed with the flag off (no digest moved). Full lint ran 22/22 in
the hooks of the first two commits, the staged-scope lint in the last two.

## Cycle 7 (00:54-01:10): smoke with the umbrella in other modes, and the bowl's frame again

- Smoke, headless, 240 s each, `--n39=on` alone: `arena --bot=ghosts --ghost=kerf`, `arena
  --bot=ghosts --ghost=dent`, and a boss duel `arena --boss=torque --boss-brain=on --duel-kit=on
  --stance=on --bot=boss --ghost=kerf` (Torque defeated at tick 5482+). SCRIPT ERROR 0 in all
  three. (The runner reports FAIL timeout: the headless arena never quits by itself.)
- The bowl's frame was a dust puff nobody would find. `DentBowlView` now draws a cream ring
  with an ink edge on the bowled man for 5 ticks, nine longer rays and the dust for 20 ticks.
  Re-filmed (`n39-dent.mp4`, zoom in `dent-n39-bowl-zoom.png`): the third man now carries a
  mark the lane's own victims do not have. It reads at 2x; at 32 px/m and full speed it is a
  flash, which is what an impact should be.

Committed `213949bfe` (01:10). Final check on it: `run_unit.mjs --changed=main` 849 passed,
0 failed (01:12). The scenarios were not run again: the only code change since `9bef84d29`
(43 of 43, flag off) is the view-only `dent_bowl_view.gd`. None of my processes is left running;
no raw `.avi` remains in `build/n39/takes` (330 MB of mp4, stills and logs).

## Three more seeds (01:13-01:16, on the final code)

Seeds 6 7 8, average bot, six waves, headless:
- Kerf alone, flag off (bot presses on any body): 18 kills in 20 presses, waves 3, 4, 5.
  Flag on (bot waits for a file): 35 kills in 18 presses, waves 3, 6, 6.
  Six seeds together: 0.9 -> 2.2 kills a press; waves 3, 3, 3, 3, 4, 5 -> 3, 6, 3, 3, 6, 6.
- All four souls, flag off: waves 3, 6, 5. Flag on: waves 5, 6, 5, with 11 / 4 / 5 perfect
  defences, 9 / 3 / 3 paid, 9 / 1 / 2 answers, 450 / 491 / 300 ticks refunded.
  Six seeds together: waves 5, 5, 3, 3, 6, 5 off and 3, 5, 3, 5, 6, 5 on: the same sum (27).
  The mechanic fires 28 times in 22006 ticks (4.6 a minute, 21 paid) and does not carry the
  average bot further.

# Round 2 (2026-12-13, 01:26 -> 09:00; a fresh session on the merge `d71fe9fec`)

Read first: `briefs/common.md`, `briefs/round2.md`, this journal, the round-1 report.
The "three small answer fixes" the round-1 session was said to be about to make: they are
cycle 6 above (Ohm's forks hold instead of kill, the bolts leave from Ohm, the answering body
stays solid) and they landed in `9bef84d29`, which is in the merge. Checked in the code
(`SoulAnswerStrike._ohm`, `SoulAnswerBody`): nothing left to redo, nothing wanted twice.

## R2 cycle 1 (01:26-02:00): the souls next to the other nine lanes (`--n39=on --stance=on`)

Run: the gauntlet, average bot, all four souls owned, six waves, headless, then filmed (seed 3).

**The first thing the umbrella showed is not mine, and it decides every measurement.** With
`--n39=on --stance=on` the average bot died in wave 2 on four of four seeds (3 4 5 6), by the
pouncer or by a patrol cop while the pouncer stood on him. Isolated on seed 4, one flag at a
time: base wave 5, `--squad-tactics` 5, `--rivet-feel` 5, `--souls-n39` 6, `--new-foes` wave 2,
`--n39=on --souls-n39=off` wave 2. Filmed: the bot stands in the plaza with the pouncer at his
shoulder, alternates REST and ADVANCE for 15 s, never spends a soul (four chips lit) and dies.
The shipped bot does not read the new kinds (the foes lane's report says so).

What a person with souls would do is drop Ohm on the machine. The bot's own rule (mine:
`GhostDeployBotSpot._fits`) held Ohm back for two machines or a turret. One line: with the
lane's flag on, a pouncer, a winch or a lobber in reach is worth Ohm by itself. Same seeds,
same flags, after: seed 3 wave 5 (9 soul presses), seed 4 wave 5 (8 presses). So next to the
new foes the souls are not a bonus any more: they are what gets the bot past wave 2.

**The questions of the brief, answered by tests** (`tests/unit/test_souls_meet_foes.gd`, 7):
- A pouncer in the air: Kerf's cut kills it (4 robot damage on 4 hp); Dent's shove and
  Tonnage's stamp hold it, and a held kind's attack is cancelled, so the leap never lands.
- A winch hauling Rivet: any soul's hit cuts the cable (the winch's own rule: a hit on it).
  **Clash found:** Ohm's short circuit did NOT. The stun skips the winch's step, so the cable
  stayed taut on Rivet (drawn, not pulling) until the stun ran out, and the machine killer was
  the one soul that did not free him at once. Fixed on my side (`SoulFoes.drop`): a soul that
  holds a new kind (short circuit, shove, stamp) ends its attack on that tick.
- Fear: the three kinds are machines; they never run from a soul (as built in round 1).
- A canister in flight: nothing of mine touches it (it is state inside the lobber's brain, not
  a round in `arena.shots`); kill or hold the lobber and it still lands. Left to the foes lane.
- **Clash found:** under `--stance` a timed parry of a blow is taken by the stance's own parry
  (`DuelParry.takes`) before the guard counts a block, so my detector (which reads the guard's
  block count) never saw it: a perfectly parried pounce, hook or canister paid the souls
  nothing. Now the stance's parry counts (`SoulPerfect.turned`, the tally's own counter).
- Not fixed, handed to the rivet lane's single definition: a roll through a pounce or a
  canister's landing is not a perfect dodge for me (I look at rounds and at `swing_left == 1`
  within 2.4 m; a pouncer's blow lands from its leap, a canister is no round).

**One function.** The whole detection moved out of `SoulAnswer` into `SoulPerfect`
(`features/souls/soul_perfect.gd`); `SoulAnswer.step` asks `perfect.kind(stage)` in ONE line,
marked. The rivet lane replaces that line and the file goes.

**The squad's tactics next to the rout.** Read in `SquadSlots._members`: a member in my 48
tick panic is still alive and still sees Rivet, so it keeps its slot while it runs and walks
back to it. Nothing fills the gap and nothing needs to: 0.8 s is a flinch. A long rout (the
full forms) would need the slots to skip a panicking member; that line is the squad lane's.

**On film** (`r2-umbrella-s3.mp4`, the print look, all lanes on): Ohm's discharge on the
pouncer's knot is the yellow ring, teal bolts, and on every struck body the impact lane's cream
flare plus a white damage number. Tonnage's dump shows six "1" in one frame. Teal against
cream reads (teal is the only cold colour on the paper); the numbers are the busiest thing in
the frame and they are the impact lane's.

Committed `7adce5c87` (02:10; full lint 22/22 in the hook after one ledger line: the hook failed
on the squad lane's open `arena_squad.gd` 203 -> 211, which the round-2 brief names as theirs;
I accepted it in `tools/debt/accepted.jsonl` with that reason so this lane can commit at all).
`run_unit.mjs --changed` before the commit: 7029 passed, 0 failed (the new test names `World`,
so the map selects nearly everything).

## R2 cycle 2 (02:10-02:35): Dent's car, the fuse as a decision

Where Dent's car form can be seen: not in the gauntlet (a soul there is a one-press drop and the
street parks cars only under `--street-cars`), not in quest 1 (it locks Dent). It runs in the
dev arena's city block (`--bot=ghosts --ghost=dent --arena=city`), a real street with parked
cars, an ambulance and buildings. Filmed there with the flags off first.

What the base does: fire seizes the car on the aim line (teal paint, a webbing strap from his
hands to the roof), the car drives at 14 m/s to the aim point, an amber dashed ring of the
blast's size (4.5 m, fixed) rides with it and a wedge fills as it heats; past 1.2 s the first
body or wall it touches blows it. Worst things: (1) nothing says which car the press will take
before it is pressed, or where the car will go; (2) the blast is one size and goes off on the
first contact, so there is nothing to decide after the seize; (3) the car slides like a prop.

Built (behind `--souls-n39`, table `ghost_n39.json` dent_fuse):
- `DentFuse`: an armed car ploughs through bodies without blowing; a wall, the melee command or
  the full fuse (4 s) set it off. The blast is 0.6 of the table's radius on the tick it arms
  (2.7 m) and grows to 1.5 (6.75 m) at full heat. Damage untouched.
- `DentAimView`: hands free, teal corner brackets and a dashed reach on the car the seize would
  take (none = the press would miss). A car held: the lane it will drive in the next 50 ticks
  (the link's own turn and speed stepped ahead), two edges and a chevron, brackets on the
  bodies it crosses.
- `DentFuseView`: a faint amber ring at the full fuse's size (the live ring grows toward it),
  a flash on the tick it arms, a bonnet pulse that beats faster as it grows, ink rattle marks
  at the car's corners, and the whole ring flashing in the last 15 % before it goes by itself.

The first version of my reel bot showed me the thing I had not expected: the car is already a
mower. It kills a cop on touch (car_damage 2 against 1 hp), in the base too, before it arms.
Numbers from the reel (`--ghost=dent-early|dent-ride`, a wide knot of 10 with three riot cops
at the rim plus the pair, `--n39=on`): **early** (the command on the first armed tick beside a
body) blast 2.7 m at tick 152, 9 of 12 down, Rivet 26 hp lost; **ride** (no command, the car
circles through the knot until the fuse is full) blast 6.75 m at tick 320, 10 of 12 down, Rivet
37 hp lost (he stands slowed under fire while he steers). So riding the fuse costs 11 hp and
2.8 s and buys one more body in a crowd of cops: the ram does the killing, the blast is for
what the ram cannot kill (riot cops 2.5 hp, machines 4-8 hp; blast_damage 6). That is honest
and it is thin: the decision is real against heavies and nearly free against cops.

On film (`r2-dent-ride.mp4`, `r2-dent-early.mp4`, `r2-dent-reel-off.mp4` the base): the ride
reads. The strap turns amber, the ring swells toward the faint outer ring, the bonnet dot
beats, and the last blast fills a third of the frame where the early one is the size of the
ambulance. The lane preview is thin (2 px teal) but it is the only cold line on the road and it
bends as he aims. The rattle marks are too small to see at 32 px/m: they stay, they cost
nothing, but nobody will notice them.

The vehicles lane's seams: Dent's car steers by `GearboxLink` (powers.json gearbox: 14 m/s,
140 deg/s), not by the handling preset, so `--cars-n39` does not change how it drives; the
crash fuse acts only in the free-roam city (their `e00576495`), so in the arena and in a quest
stage a blown car is a wreck at once, as before. Under `--n39=on` the wreck carries their
flame; it does not blow a second time. No clash found.

Also seen, not mine: `WeaponFxDebris._slab` logs "Invalid polygon data, triangulation failed"
on Dent's blast with the flags off too (2 lines off, 4 on).

Committed `99f3d11e5` (02:25, full lint 22/22 in the hook).

## R2 cycle 3 (02:25-03:10): Ohm and Tonnage get something to aim

Both were buttons: a circle so large that where it lands hardly matters. No table number of
theirs is touched; each got one rule with its own row in `ghost_n39.json`.

**Ohm: the current runs through Rivet** (`OhmCircuit`, ohm_circuit half_m 0.9). On the
discharge the current also runs along the straight line from Ohm to Rivet and as far again
behind him, and takes every body within 0.9 m of it that the ring does not already hold, as
the ring takes its own. So there is an axis to choose: the ring on one knot, the line through
the men at your back. The line is read from where Rivet stands on the discharge tick, so a
step during the 0.3 s charge swings it. And the preview he never had (`OhmCircuitView`): in
the charge a thin teal dashed ring at the discharge's reach, the thread through Rivet, and
corner brackets on the bodies the thread will take.
- First version: the line only from Ohm to Rivet. Census with the eager bot (seeds 3 4 5,
  `--n39=on --stance=on`): 0 line hits in 26 presses. The ring is 5 m and Ohm stands at most
  9 m out, so only 4 m of that line lay outside the ring. Replaced by the line through him.
- Second version, same census: still 0 in 26. The bot keeps every enemy on one side of itself
  (it backs away from the wave), so nobody stands behind it on the axis. The bot values the
  line now (`GhostDeployBotSpot._on_circuit`) and still never finds one.
- Staged (`dev/n39_ghosts/soul_stage.tscn --case=ohm`: a knot of five 7 m ahead, three cops
  4.6-6.9 m behind Rivet, free brains): flag off 5 kills (the knot), the three behind keep
  shooting; flag on 7 kills, the bolt runs through Rivet to the two who were still on the
  line (the third had stepped off it and his bracket was gone before the discharge: the
  preview told the truth).
- Honest: it reads at a glance and it pays when Rivet is between two groups, which is what
  the squad's surround is for. The game's bot never stands like that, so I have no number
  from a real wave. If the owner does not find himself using it, cut the line and keep the
  ring preview.

**Tonnage: he pins what he lands on** (`TonnagePin`, tonnage_pin hold_ticks 90). A body that
lives through the dump with its centre inside his own crush circle (the tonnage block's
crush_m, 2 m) is held 1.5 s and its attack is ended. Cops die anywhere in the 7 m circle; a
machine with more than 3 hp (pouncer 4, lobber 5, thug 6, winch 8) only stops when he lands on
it. In the charge the body that will be pinned carries heavy teal brackets closing in; after
the dump it wears a clamp that opens as the hold runs out (`TonnagePinView`).
- Census (average bot, seeds 3 4 5, Tonnage alone, `--n39=on --stance=on`): 0 pins in 5
  presses until the bot was told a pin is worth two bodies (`_pin_worth`); then 1, 2, 3 pins
  in 10, 6, 9 presses, waves 6, 5, 6.
- Staged (`--case=tonnage`, a winch in a knot of five): 5 kills both ways; with the flag on
  the winch is clamped. It did NOT save hp in that take (flag on: 24 hp lost later, off: 0):
  the winch's own rule already staggers it when a hit cuts its cable, and the scripted Rivet
  stands still, so after the pin it simply attacked again inside the filmed window. Against
  a pouncer or a thug (no such rule of their own) the 1.5 s is a free finish; I did not stage
  that.
- Honest: the smallest change of the round. It gives the centre of his circle a meaning and
  it does not make Tonnage less of a button: the 7 m circle still ends the wave.

Under `--n39=on --stance=on` one soul alone now carries the average bot to wave 5-6 on seeds
3 4 5 (Tonnage 6, 5, 6; Ohm with the eager switch 6, 5, 5), with 3 to 13 perfect defences a
run (the stance's parry counts since cycle 1).

Dev: `soul_stage` is the staged take (one drop, named case), because the wave bot never makes
either situation. A body with `brain_owned` is not drawn by the arena rigs any more, so the
staged cops think for themselves and the press comes at tick 50.

Committed `07e87644d` (02:45, full lint 22/22 in the hook).

## R2 cycle 4 (02:45-03:00): one meaning of "perfect", adopted

The hook's merge preview said `1 known` clash: `git merge-tree` against each sibling named
`n39-rivet` and my own `soul_answer.gd`. The rivet lane had landed the night's single
definition at 02:29 (`259c80e06`: `Perfect`, `perfect.json`, a contact in the first 4 ticks of
a fresh guard, a crossing in the first 5 ticks of the roll's invulnerable frames) and re-pointed
`SoulAnswer.parried` and `dodged` in place, on the lines I had moved into `SoulPerfect` at
02:10. The conflict is in my file, so it is mine to resolve, and round 2's duel work needs the
final definition. Decision (in `docs/decisions.md`): merge `n39-rivet@259c80e06` into this
branch, take their detection whole, delete `SoulPerfect`. Merge commit `14fdeb3d6` (02:50,
lint 22/22). My stance seam test is rewritten on their rule: a pounce parried two ticks after
the raise pays the souls, a guard held up 30 ticks early blocks it and pays nothing. Their
definition also closes the clash I found in cycle 1 (a stance parry never reached the guard's
block count): `PlayerGuard.turned` adds the timed parries.

Carried with that commit, not mine: the hook warns that it conflicts with `n39-impact`
(`features/fx/impact/clash_watch.gd`) and `n39-unify` (`features/bosses/defence/boss_defence.gd`).
Those are the rivet lane's own re-pointing hooks meeting those lanes' round-2 edits; they are the
same two conflicts the director meets when merging `n39-rivet`, once, whichever branch brings
the commit first.

**The mechanic on the single definition** (average bot, all four souls, six waves, headless):
| arm | perfect / paid / answers per run (seeds 3 4 5) | waves |
|---|---|---|
| `--n39=on --stance=on` | 1/1/1, 0/0/0, 1/1/1 | 5, 5, 3 |
| `--souls-n39=on` alone | 0/0/0, 3/2/1, 3/3/3 | 5, 5, 6 |
| `--n39=on --stance=on`, guard raised 3 ticks before a round (`--guard-bot=timed`) | 3/3/3, 3/3/1, 6/4/4 | 3, 5, 3 |
With a 4 tick window the shipped bots (they raise the guard 5 to 18 ticks early) almost never
earn it: 2 in 11452 ticks under the umbrella (0.6 a minute; it was 3 to 6 with my 12 ticks). A
bot that parries on purpose (`SoulGuardBot` pattern `timed`, the new arm) earns 12 in 8485
ticks (5.1 a minute, 10 paid, 8 answers) and goes LESS far (waves 3, 5, 3): raising late is
what a perfect parry asks, and late is where this bot gets shot. So the claim stands as in
round 1 and is now sharper: the mechanic pays a timed parry and nothing else, and nothing
shows that playing for it wins more waves.

## R2 cycle 5 (03:00-): a soul in a boss duel

Rule kept: a soul never strikes a boss. What can it do that fits "defence pays, no damage
tuning"? The duel stack (unify) pays a perfect parry through the boss's own body: his stance
costs double and his reel is held 0.4 s longer with the punish window open. The smallest thing
a soul can add in the same language: more of that window, and only there.

Built (`SoulDuel`, ghost_n39.json duel hold_ticks 24, wait_ticks 150): when a perfect parry is
paid in a boss fight (the same 150 tick gap as the street's answer, the same refund) and the
boss's blow is the one that was parried (he is striking, or his recovery is at most 2 ticks
old), the soul that rode last holds his recovery clock for 24 more ticks: inside the punish
window, after the ticks his script judges the blow on, only in a window Rivet earned, and only
once the boss's own hold (his reel, the King's stagger, Kronk's set-back) has run out, so the
two never count the same tick. A blocked blow, a roll, a parry of an add's round, a blow that
landed: nothing. `SoulDuelView`: a chain of teal links closes round the boss, stays shut while
the clock stands and springs open; the soul's own body stands at the boss with a teal stroke
from Rivet (the street answer's views).

Measured with the duel bots (`tools/bosses/numbers.mjs`, `--n39=on` with the arena's duel
flags, seeds 1 2, souls on against `--souls-n39=off`; `versus.mjs` table; time to down, Rivet's
deaths, hp taken per fight):

| boss | bot | souls on | souls off |
|---|---|---|---|
| Torque | duel (perfect defender) | 3/3, 76.7 s, 7 deaths in 3, 296 hp | 2/2, 78.0 s, 4 deaths, 253 hp |
| Torque | humanduel (reads late) | 2/2, 95.5 s, 7 deaths, 442 hp | 2/2, 80.8 s, 6 deaths, 350 hp |
| Torque | press (never defends) | 0/2, boss at 14 %, 25 deaths | 0/2, boss at 14 %, 25 deaths (the same fights tick for tick) |
| King | duel | 2/2, 58.3 s, 2 deaths, 156 hp | 2/2, 60.0 s, 2 deaths, 180 hp |
| King | humanduel | 2/2, 69.0 s, 5 deaths, 270 hp | 2/2, 61.3 s, 4 deaths, 256 hp |
| King | press | 1/2, 273.1 s, 38 deaths | 1/2, 273.1 s, 38 deaths (identical) |

Holds per fight: the perfect defender 10-12 on Torque (216-240 ticks of standing clock) and
5-6 on the King; humanduel 9-11 and 4-6; press 0.
- **It is not a way to win without defending**: a bot that never defends earns no hold and its
  fights are identical with the souls on and off.
- For the perfect defender it is worth 1.3 to 1.7 s of a 60 to 78 s fight: nothing.
- **The late-reading defender is 8 to 15 s slower with the souls on, on both bosses** (two
  seeds each: four fights against four). I do not know why. A longer recovery also means the
  boss's next blow comes later, and a bot that wins through his blows (parry, stance break)
  gets fewer of them a minute; or it is the noise of two seeds, since one hold shifts every
  later roll of the boss's brain. More seeds are queued; until they say otherwise the honest
  line is: the hold is a feeling, not an advantage, and it may cost a sloppy defender time.

Also in this cycle:
- The hold comes before a street answer when the boss's own blow was parried (an add standing
  near no longer takes the soul away from the boss).
- `SoulRideView`: a small teal mote circles Rivet while a soul would answer a perfect defence
  (one rides and the gap has run out); it is gone for the 2.5 s after a paid one and drifts
  back in. That is the body tell for "the souls are listening" that round 1 could not find.
- `DentFuse.buck`: the held car itself shudders and wobbles harder as the fuse grows (the
  rattle marks were not visible; the car's own body is).
- `--guard-bot=timed` (the timed-parry arm of `SoulGuardBot`).

## R2 cycle 6 (03:25-03:40): Dent where the owner plays: a car on his lane goes up

The gauntlet's street parks two cars a segment under `--street-cars=on` (w07; static, each a
low cover box). Dent's one-press drop had nothing to do with them. Built (`DentCarBomb`,
ghost_n39.json dent_car reach_m 2.8, behind `--souls-n39`): the live car nearest his ram lane
with its centre within 2.8 m of it goes up on the ram tick: the dent block's own blast (4.5 m,
6 damage, hostiles only) at the car, and the car is a wreck (it stays where it is, so its
cover box stays true). One car a ram. In the wind-up the car carries teal brackets
(`DentAimView`); the blast is `DentCarBombView` (amber star, cream core, an ink ring to the
blast's reach). The men who took cover behind a parked car are the ones it takes: aim the lane
along the car, not at a man.
- First version wrote the blast into `DentStage.blast_tick` so that `DentView` would draw it:
  nothing showed, the gauntlet's view never mounts the full forms' views. Own view instead.
- Staged (`soul_stage --case=dent --street-cars=on`: a sedan 2.1 m beside the lane, three cops
  behind it, two in the lane): flag off 2 kills and Rivet ends at 88 hp; flag on 5 kills, 100 hp.
- In real waves the bot almost never does it (1 car in 21 presses over seeds 3 4 5, after I
  taught it that a car is worth the men around it): it fights in the middle of the street and
  the cars stand at the kerbs. A person who sees three cops behind a taxi will.
- The owner only sees it with `--street-cars=on` beside `--n39=on`: the umbrella does not park
  the cars, and switching them on for every lane is not this lane's call (it changes the
  street's cover for the squad and the new foes). `--n39=on --stance=on --street-cars=on` ran
  three seeds with no script error (waves 5, 5, 3).

Committed `b65f7a8a0` (03:39, lint 22/22) and `b770bcc33` (03:49).

## R2 cycle 7 (03:40-04:00): looking at the duel hold, and what I saw was wrong

Filmed Torque against the perfect-defender bot under `--n39=on` (`r2-duel-hold-torque.mp4`).
First version reused the street answer's views: the riding soul's own body at the boss. The
riding soul in the arena is Tonnage, and Tonnage is three times Rivet: for half a second his
teal body covered the boss AND Rivet. In a duel the boss's body is what the player reads, so
that is the one place a soul's body must not stand. Second look: the chain was drawn on
`arena.boss`, which is the quest's boss, not the arena fight's (`BossFight.body`): no chain at
all on the first take, then a 0.7 m ring at his waist (his hit circle; his drawn body is three
times that). Now: no body in a duel; the riding soul leaves Rivet as a teal streak, and ten
teal links close round at least 1.15 m of the boss, drawn over the rigs, shut while the clock
stands, springing open after. On film it reads as "something teal has him" for 0.4 s; with the
rivet and impact lanes' parry star and my paid ring on Rivet the perfect parry's tick itself
is crowded (three effects on one tick), the half second after it is clean.

The mote (`SoulRideView`): in the 2x crop it is there, a teal point with a short tail at
Rivet's feet, gone after a paid parry. At 32 px/m it is small; I made it a third larger and
left it. It moves, which is what makes a 9 px thing findable.

Masters and `frames.json` rewritten best first for the whole night (16 round-2 entries on top,
round 1's after them): the car bomb pair, Ohm's circuit pair, the fuse pair, the duel hold,
round 1's answer and Kerf pairs, the umbrella wave, the pin pair.

The other lanes at 03:55 (read from their branches, nothing merged): the rivet lane added a
whiff rule to the single definition (a fresh raise that turns nothing doubles the wait) and one
more hook line in `soul_answer.gd` (`PerfectStreet.duelling`: no street answer while a boss
lives); `git merge-tree` says it still merges cleanly onto my file and it agrees with my rule
(the hold comes first, a soul never strikes in a duel). The foes lane taught the shipped bot to
roll a pounce, so the wave-2 death I found is being answered from their side too. Every symbol
my lane reads in another lane's files (`BossDefenceOwn.earned/held`, `BossFight.t/body`,
`NewFoeBrain.interrupt`, `SquadMind.stun_until`) still exists at that lane's head.

Running since 03:50, one Godot at a time: the farm census on the single definition (average,
timed, hold, mash; seeds 3 4 5), the umbrella with the souls off against on (seeds 3-8), then
three more duel seeds (3 4 5) for the late-reading and the perfect defender on Torque and the
King. No code of the lane is edited while it runs.

Found by re-reading my own diff while it runs, to fix after it: `TonnagePin` counts and draws a
pin on a body the squad does not own (the stagger does nothing there: a clamp on a free body);
`DentCarBomb` does not skip a boss (a parked car beside a boss would be 6 damage of a soul's on
him; the lane's rule is that a soul's new strikes never touch a boss).

## The farm measurement on the single definition (03:50-04:05)

All four souls owned, six waves, seeds 3 4 5, headless, `--souls-n39=on` alone (round 1's arms):
| arm | perfect | per minute | paid | answers | waves |
|---|---|---|---|---|---|
| average bot | 6 in 13870 ticks | 1.6 | 5 | 4 | 5, 5, 6 |
| `--guard-bot=timed` (guard 3 ticks before a round) | 15 in 12180 | 4.4 | 12 | 10 | 5, 6, 3 |
| guard mashed 4 up / 4 down, no roll | 1 in 235718 | 0.015 | 1 | 1 | 6, 5, 3 |
| guard held, no roll | 0 in 32562 | 0 | 0 | 0 | 4, 3, 4 |
Mashing: the same single event as in round 1 (the guard forced down long enough by something
else, then the pattern raising it as a round arrived). Holding: nothing at all now.

The umbrella, souls off against on (`--n39=on --stance=on`, average bot, seeds 3-8): waves
2, 2, 2, 2, 2, 2 with `--souls-n39=off` and 5, 5, 3, 3, 5, 6 with the lane on; 3 perfect
defences in 23218 ticks. The difference in waves is the bot spending Ohm on the pouncer (that
line is behind the lane's flag), not the answer mechanic.

## More duel seeds (04:05-04:25) and what the hold is worth

Five seeds each defender now (1-5), fight length in seconds (ticks / 60, Rivet's restarts
included), souls on against off:
| boss | bot | on | off |
|---|---|---|---|
| Torque | duel | 87.7 (5120, 3932, 6163, 6016, 5070 ticks) | 86.5 (4832, 4775, 6020, 5119, 5192) |
| Torque | humanduel | 90.3 (5743, 5956, 5200, 5387, 4812) | 83.7 (5492, 4448, 5380, 5027, 4748) |
| King | duel | 61.0 | 62.5 |
| King | humanduel | 62.4 | 59.9 |
| both | press | identical fights | identical fights |
Holds a fight: about 10 on Torque, 5 on the King; each is 24 ticks of the boss standing in his
recovery, so the hold itself puts about 4 s (Torque) and 2 s (the King) of boss recovery into
the fight. The perfect defender ends level (+1.2 s, -1.5 s); the late reader ends 6.6 s and
2.5 s later, slower on 4 of 5 Torque seeds. Reading: the bots do not use the longer window.
They read the window from `BossDuelState.window_left`, which knows the boss's own hold and not
mine, so they stop hitting when the boss's own window would have closed and then wait out my
24 ticks. A person sees the chain and keeps hitting; a bot does not. So, by the bots: not a way
to win without defending (proved), no gain for a defender (measured), a small cost in fight
length. It stays because the owner's question is how it feels, and it is one row to turn off
(`duel.hold_ticks` 0); if it does not feel like an opening by hand, cut it.

## R2 cycle 8 (04:25-04:40): fixes from the re-read, a pounce rolled, the forms' rout

- `TonnagePin` pins only a body the squad owns (no clamp on a body nothing can hold).
- `DentCarBomb` skips a boss.
- `SoulFoes.crossing`: a pouncer whose leap reaches Rivet on this tick (still coming at him,
  nothing landed yet) and a lobber whose canister lands on him now are blows that cross him:
  `SoulAnswer.dodged` asks it after rounds and swings, so a roll through either inside the
  night's dodge window (the first 5 ticks of the roll's invulnerable frames) pays the souls,
  and the answering soul strikes that pouncer or lobber. This was the item I had handed to the
  rivet lane in cycle 1; their definition is about WHEN (the 5 ticks), which blows count is the
  caller's list, and that list is in my file. First version counted the whole fly-past (10
  ticks, the leap overshoots by 1.6 m): a roll begun after the pouncer had passed would have
  paid. Now only while it is still coming and has not touched.
- Humans run from a full form's strike too (`GhostPilot.drive`: watch before the four forms'
  drives, react after): a slam of Tonnage's full form that kills a man sends the man beside
  him running, as a drop does. It was round 1's "next" item 3; a mastered soul in a long
  gauntlet run is where a player meets it.
- `tests/integration/test_souls_n39_replay.gd`: all four souls dropped by a scripted pad in the
  gauntlet street, twice with the flag on: the same world state hash; once with it off: another
  hash and no rout. (No scenario runs the lane's flag on; this is the determinism check.) It
  takes its InputMap actions out again, so it needs no line in the leak allowlist.
- Smoke, windowed, 420 frames each, `--n39=on --stance=on --street-cars=on`, nobody at the
  controls: quest 1, the prologue, survival, the gauntlet: SCRIPT ERROR 0 in all four.

Correction (04:45) to "what the hold is worth" above: I wrote that the bots read the window
from `BossDuelState.window_left` and wait my 24 ticks out. I had not read the bot. It does not
read a window at all: the duel style holds the blade down whenever it reaches
(`BossBotStyle.fires` -> `BossBotDuel.fires`), in a window or out of one. So a longer window
gives these bots no extra swing; the hold only moves when the boss's next blow comes, which is
why the perfect defender ends level and the late reader (who dies to blows it misreads) ends a
little later. The conclusion is the same and the cause is this one. The report says it this
way.

Committed `ff66d27d0` (04:39). Two tests had grown past 200 lines; split instead of accepted
(`test_souls_round2_dent.gd`, `test_souls_dodge_foes.gd`). Early gate on it (04:40-04:49):
`node tools/tests/run_scenarios.mjs --changed=main`, flags off: 64 of 64 scenarios passed, no
digest moved (the selection grew from round 1's 43 because the branch now carries the rivet
lane's single-definition commit).

# Round 3 (Opus, finish; 2026-12-13 13:05-)

Read: the three briefs, this journal, the report, `git log int-n39..HEAD` (8 commits, last
`ff66d27d0`). Left uncommitted by the cut session: the journal's 04:45 correction and the
report's round-2 fill-in (the duel table, the takes, the calls, what next). Both are finished
text, not a half step: committed as they stand. The "measurement queue in the background" was
not running (no Godot process, governor at cpu 51 / ram 23); nothing to kill.

The round-2 list against this journal:
1. The wave under `--n39=on --stance=on`: done (R2 cycle 1; the winch and stance clashes fixed,
   a rolled pounce or canister fixed in cycle 8; the canister in flight is the lobber's own state,
   left to the foes lane; Dent's car beside the vehicles lane: no clash, cycle 2).
2. Dent in a real street: done (cycles 2 and 6: aim view, lane, fuse, buck, the car bomb).
3. Ohm and Tonnage: done (cycle 3).
4. Souls in a boss duel: done and measured (cycles 5, 7, the five-seed table).
5. One function: done (cycle 4, the rivet lane's `Perfect` merged).
So the list is done. Round 3 does what the brief says for a done list: film the area under
`--n39=on`, fix the single worst thing a player would notice, then the close.

## R3 cycle 1 (13:05-13:45): the area under the umbrella, filmed again

Run: the gauntlet, average bot, all four souls owned, seed 3, `--n39=on --stance=on
--street-cars=on`. Headless: six waves cleared, SCRIPT ERROR 0, 13 soul presses (Kerf chained
three in one press once, Ohm's line took a body once, Dent's drop 6 kills in a knot), one paid
perfect dodge (Tonnage answered, 0 kills). Filmed windowed to tick 2800 and looked at the four
moments (Ohm wave 2, Dent wave 2, Ohm wave 3, Kerf wave 4) frame by frame. Keeper:
`r3-umbrella-four-souls.mp4` (7 s: Ohm then Dent in the plaza, Ohm on the street, Kerf's chain).

What I saw, next to the other lanes: Ohm's reach ring, thread and brackets read; the discharge
lands with the impact lane's flares and numbers on top; Dent's drop is a faint teal body, the
dark ram lane and bodies thrown, under a vermilion target ring of another lane's on a cop;
Kerf's file of three reads. No clash in my area that a player would see as broken.

The single worst thing on screen was not a clash: on Ohm's drop a bundle of four or five wide,
wavy, translucent teal bands runs from his head 25 m across the screen and over Rivet for half
a second. I spent this cycle finding its owner with throwaway probes (each reverted at once,
none committed): it is NOT my circuit thread (view hidden: bands stay), NOT his deploy body or
its subviewport (body hidden: bands stay), NOT the ghost tail or its wisps (draw disabled: bands
stay), no GhostFlight jumps, and no node is visible at the second drop that was not at the
first. Then the deciding look: round 1's `base-ohm.mp4` (all flags off) shows the same bands at
6.0 s. So it is the base's (n31) look of Ohm arriving, the same with `--n39=off`, and not a
lane clash. I did not find the drawing node and I am not rebuilding a base look with no brief
for it: it goes to the report as a finding for the owner. (Machine note: the load hit cpu 99 %
from other lanes at 13:41; my probe runs waited it out; nothing of mine ran in parallel.)

## Close (round 3, 13:45-14:15)

- Lint: 22 of 22. The first run failed `tool-tests` on 5 tests in `tools/lib/snapshot.test.mjs`
  (tooling lane): the governor's `GTAI_SNAPSHOT_KEEP_MIN=15` leaks into them. Without it the
  file passes 8 of 8 and lint passes clean. Not mine; written in the report.
- `run_unit --changed=main`: 7082 passed, 0 failed, 2 skipped.
- `run_scenarios --changed=main`: 64 of 64, no digest moved.
- Masters: `r3-umbrella-four-souls.mp4` added to `frames.json` (39 entries, 7th place); the
  raw AVI deleted; the probe frames stay in the git-ignored `build/n39/r3/` (62 MB).
- REPORT.md rewritten as one report for rounds 1-3. Nothing of mine is running.

# Round 4 (verdict)

18:10. Fresh Opus session. The owner approved every recommended call. Mine, in order:
1. Find and fix Ohm's 25 m teal bands on his drop (the first thing a player sees of Ohm).
2. Play one run `--n39=on --stance=on --street-cars=on`; if the street reads well and the smoke
   modes stay clean, make `--n39=on` imply `--street-cars=on` through `DuelStack.imply` (hook line).
3. One teal ring on a parry that pays (impact's ask): drop one of the souls' two rings.
4. Keep (no change): one perfect definition, Tonnage's circle, Ohm's line, the duel hold, the
   last-struck soul answers.
5. Then the next weakness in the report; the cut list stays a list.

## R4 step 1 (18:10-18:25): Ohm's teal bands found and fixed

Looked first at round 1's `base-ohm.mp4` frame by frame: the bands are 5 jagged inked teal
strokes from off-screen left into the arriving Ohm, during his fade-in, before his discharge.
A throwaway probe in `GhostDeployEffects._bolt` (start, target, body, fade per tick), the base
(`soul_take`, seed 3, Ohm alone, `--soul-eager`, windowed): the third press at tick 1200 drew
bolts at age 463 from Ohm at x 2534 px to targets at x 1620-1730 px, i.e. the previous drop's
victims (release 737) 25-28 m back. Cause: the strike's `release_tick` still names the last
release while the next drop charges (18 ticks), and the draw only checked `_hit_tick ==
release`, which the old hits satisfy. Ohm's bolt fade holds a floor (`glow_age` cap) times the
body's alpha, so the stale bolts faded IN with his body; Kerf's cut and Dent's ram marks were
already faded at that age (same bug, invisible). The predecessor's probes missed it because the
drawing node is this file's own `_fx`, not the body, flight or tail.
Fix: `GhostDeployEffects.shows_hits(hit_tick, release, start_tick)`: hits show only when they
landed on this deploy's own release (`release >= start_tick`). Unconditional (a base bug, view
only). Test `test_ghost_deploy_stale_hits.gd` (4). Filmed before | after at the same tick
(`r4-ohm-bands-before-after.mp4`, `r4-ohm-bands-stills.png`): the bands are gone, the drop's own
discharge is the same frame for frame.

## R4 step 2 (18:25-18:50): the street cars under the umbrella

Played (bot) one run, seed 3, all four souls, `--n39=on --stance=on --warm-kills=on
--street-cars=on`: SCRIPT ERROR 0, the bot reaches wave 5 (round 2 without the cars: 5 on
seed 3). Filmed wave 4 into wave 5 (`r4-umbrella-street-cars.mp4`, 20 s; still
`r4-umbrella-street-cars.png`) and looked: the sedan and the taxi read as inked parked cars at
the curbs at Rivet's scale, two a segment, none on a crossing; the squad's "COVER" happens at
them; Ohm, Tonnage and Kerf play over them without a clash. Wave 4's segment has barricades and
no cars, so Dent's car bomb did not fire in this run (the bot pressed Dent once, 0 kills, no
car in reach): the bot still does not aim along a car (known since round 2).
Landed: `DuelStack.imply` (the unify lane's file) parks the cars under `--n39=on` unless
`--street-cars=off`; `--duel-stack` alone parks none. Test `test_n39_street_cars.gd` (4).
Smoke, windowed, 420 frames, `--n39=on --stance=on --warm-kills=on` (cars implied): quest 1,
prologue, survival, gauntlet: SCRIPT ERROR 0 in all four; each prints the two exit-time leak
notices the base gauntlet prints too.
Seam: the commit hook's merge-clash check said my lines in `duel_stack.gd` conflict with
`n39-unify`, which rewrote `imply` this round (an `UMBRELLA_SIDE` list that turns the stance book
on under the umbrella). Moved off their lines: `duel_stack.gd` is back to int-n39, the rule is a
new souls file `SoulsStreetCars.imply`, called by one line in `LaunchArgs.parse` right after
`DuelStack.imply`. The director can later fold `--street-cars` into unify's `UMBRELLA_SIDE` and
drop the line.

## R4 step 3 (18:50-19:05): one teal ring on a parry that pays

The two rings on the paid tick: `SoulAnswerView`'s ring closing onto Rivet (the souls paid) and
`SoulReadyView`'s ring opening out (a soul is back), which the refund itself set off when it
brought a cooling soul back on that tick. Kept the closing one; `SoulReadyView` now skips a return
that falls in the same step as a payment (`by_refund(paid_tick, seen, tick)`), so a cooldown the
refund ends opens no second ring; one that runs out on its own still rings. Test added to
`test_soul_ready_view.gd`. Filmed (street, seed 3, `--guard-bot=timed`, `--n39=on`, the paid
parry at tick 3013 whose refund brings a soul back): before, a thinner teal ring inside the
closing one for the first frames; after, only the closing ring (frames diverge from the paid
tick on, by that ring only). `r4-one-ring-before-after.mp4` (crop, half speed),
`r4-one-ring-stills.png`. In a duel the same rule holds (the duel beat's second ring was this
one when a refund brought a soul back); the chain round the boss is not a ring on Rivet and stays.

## R4 step 5 (19:05-19:40): the next weakness, Dent's car bomb in real waves

With the cars now under the umbrella, Dent alone (`--soul-eager`, `--n39=on --stance=on
--warm-kills=on`, cars implied), seeds 3, 4, 5: 14, 13, 17 presses, **0 cars blown** (round 2
without the umbrella's cars: 1 in 21). The bot already values a car on the lane
(`GhostDeployBotSpot._car_worth`), so I asked the street, not the bot: the soul log's press line
now carries the nearest live car's distance from Rivet and the hostiles within Dent's blast
radius (4.5 m) of it (`SoulTakeLog._cars`, dev). Seeds 3 and 4, 27 presses: a car within his
8 m reach on 7 presses, with nobody beside it every time; bodies by a car on 2 presses (4 and
3), both times that car 11.4 m away. So the cars sit at the curbs (two a segment, y 4.7-4.9 m,
none in some segments) and the fights in the road: the car bomb needs a player who takes the
fight to a car on purpose, and the bot does not. Not this lane's to change: more cars is the
vehicles lane's `street_cars` table, men holding a car as cover is the squad's. No game change;
it goes to the report as a finding with the numbers.

## R4 close

- Lint: 23 of 23.
- `run_unit --changed=int-n39`: 7362 passed, 0 failed, 2 skipped. FULL, because the diff reaches
  the `LaunchArgs` autoload. The governor held it for a while: the machine was at 93-99 % CPU
  and 93-99 GB of RAM from the other lanes.
- `run_scenarios --changed=int-n39`, flags off: 71 of 71, no digest moved.
- The REPORT has a `## Round 4` section; `frames.json` has the round-4 takes on top. Raw takes in
  `build/n39/r4` deleted. Nothing of mine is running.

## R4 follow-up (the director: two teal rings on Kronk's paid parry)

Merged int-n39 (fast-forward to `bff70e2ff`). The impact lane's still: Rivet's closing ring plus
a dashed teal ring at Kronk's feet. That dashed ring is `SoulDuelView`'s chain (10 teal links
round the boss), the duel hold's picture, which starts on the paid tick, the same beat as
`SoulAnswerView`'s closing ring. The chain is the approved hold and lasts while the boss's clock
stands, so it stays; in a duel it is the one ring. `SoulAnswer.pay` latches `paid_held` when the
payment began a hold (view only, never read by the sim), and `SoulAnswerView.shows_ring` skips
Rivet's ring then. On the street (no hold) Rivet's ring is unchanged. Tests: `test_soul_duel.gd`
(shows_ring), `test_soul_answer_pay.gd` (a street payment holds nothing). Filmed Kronk, duel bot,
`--n39=on`, ticks 440-508, before | after: before, the spiked ring on Rivet and the chain on one
beat; after, the chain alone (`r4-kronk-one-ring-stills.png`).
