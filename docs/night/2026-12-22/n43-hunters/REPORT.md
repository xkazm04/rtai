# n43-hunters: the squad knows only what it saw or heard (`--hunters-n43`, off by default)

## Known faults, first

1. **Seed 43022, kite bot: 51.0 s without a hit** on the final code (main 11.9 s, but main's bot died
   in wave 2 and this one lived to wave 4, so it is not the same fight). The trace shows two causes:
   - A patrol cop stands on one spot for at least 36 s, 4 m from Rivet, with an attack token and no
     clear shot. My own stand-off rule (`SquadStandoff`) walks a gunman in to 5 m and holds him there.
   - A winch throws and misses at a Rivet who runs and has no gun.
   Letting the cop go inside 5 m (c6f8f96c7) made it 60.0 s, the point where the lab stops: the cop
   moved and died, and the winch was then alone for nearly a minute **on main's rules**. It is taken
   back (ccfa8427c). So a lone winch cannot catch a runner under main's rules either (one run).
2. **The turtle bot dies sooner with the flag**, on both seeds measured (43001, 43002): at 104 s and
   90 s in wave 2, on main at 190 s and 177 s in wave 3. Attacks per minute are not higher (120
   against 146). He guards as much (56 % and 58 % of the time, main 53 % and 58 %) but dies after 238
   and 129 attacks, on main after 420 and 358: more of each attack gets through. The logs do not record
   where a hit came from, so whether it is from behind or outside the arm is **not known**. This is the
   "hidden difficulty" risk of the brief, and it is open.
3. **"Cut him off!" hardly ever comes.** In the four final kite fights that plan stood for no tick:
   the kite bot is read as a camper (flush) or as nothing (ring).

## How it plays against main

- Step behind something and they lose you: they ask "Where'd he go?", go where they last saw or
  heard you and look behind one box after another. On main they nearly always know where you are.
- A shot, a run, a car or a thrown bottle draws them. After six silent seconds they get a rough
  direction that narrows, in place of main's jump back to your true position.
- Hold your guard up and one of them calls "Get behind him!" and men walk round you. Rush them and
  the man you run at gives ground. How many may attack at once is not touched.

## Prediction, and whether it held

(a) An unseen Rivet in two places, identical bodies: held, for all fifteen kinds (unit test, main
fails it). (b) The spot they work from is metres off while you are lost: held in part (median 1.2 to
2.4 m in the search lab, 0 to 3.5 m on main in the few cases it loses him). (c) Plan shares differ per
style and swap after a change: held for turtle, rush and duel, not for kite (fault 3); the swap was
measured before the last changes. (d) Attacks per minute within ten percent of main: did not hold for
turtle, brawl (127 -> 109) and slip (129 -> 109).

## What landed

| commit | what the player gets |
|---|---|
| 46fe4c70b, 1c84f7fdf, 723e6a4db, 092b1de27 | the gate in front of Rivet's position, ears, habits and plans, the search box by box |
| a9af8be14 | runners go ahead of a kiter; the losing search is deleted |
| c4b47324d | what a cop shouts is on a scrap of paper you can read |
| 302b16328 | the ring splits in two groups; the cornered rocket man really gets out |
| fefbb3451 | "Get behind him!" sends men with a move of their own too; the stand-off rule (fault 1) |
| b11db29a8 | a claw man really comes round a parked car |
| 0095ebbcb | a last winch fights by main's rules; nobody shouts "Flush him out!" |
| 5162d0066, 0327aa452, d2e007d1e | merges of n43-conductor; 163cb49e8 makes the two read the same place |

**Two commit messages are wrong.** d4f9d0927 says the rocket man's stall is fixed; it was not until
302b16328. a393caeff says a claw man walks round a car; for a real car that holds only since b11db29a8.
Two ledger lines of b11db29a8 carry the gauge's reason; one of them is the longer memory test file.

**Rival that lost:** searching four spots round the last place in turn: men walked past the box he
stood behind; longest quiet stretch 1105 ticks against 627 for box by box.

**Taken back:** "Flush him out!" (men on his open side 1.3 at the shout, 1.3 after; the rule that would
have shouted it only with a side open failed its test); a gunman pouring his burst into the corner; a
trial that sent the winch round cars.

**The lone-winch switch does not cure anything measured.** It works (the test compares him step for
step with the flag off), but it did not shorten the stretch on 43022. It is kept as agreed.

## See it

`node tools/dev/run.mjs dev/squad_belief/show.tscn --windowed --case=hide --hunters-n43=on`
(cases hide, away, camp, turtle, kite; `--guns` for SWAT and contractors)

## Measured (4 waves, average bot)

Longest stretch without a hit, kite bot, main -> flag, final code:

| seed | main | flag |
|---|---|---|
| 43003 | 9.0 s | 6.8 s |
| 43021 | 45.6 s | 20.1 s |
| 43022 | 11.9 s | **51.0 s** |
| 43023 | 6.7 s | 9.4 s |

Turtle bot, seeds 43001 and 43002, final code:

| | main | flag |
|---|---|---|
| share of time somebody is at his back | 0.64 | 0.60 |
| on the far side when the order comes, of the men near him | 2.5 of 5.2 (48 %) | 1.2 of 4.8 (24 %) |
| the same 8 s later | 3.5 of 7.9 (45 %) | 5.2 of 8.8 (59 %) |
| orders in which the count rose | 9 of 13 | 5 of 6 |

On main nobody calls; the count is taken when the order would have come. So the player is **not**
flanked more often than on main, and that the order moves men is a hint, not proof: 6 orders
on two seeds, and those fights started with fewer men on the far side.

Older code (before the split), attacks per minute, main -> flag: camp 97 -> 95, duel 140 -> 128, rush
132 -> 142, turtle 146 -> 105, brawl 127 -> 109 (seeds 43001-6), kite 122 -> 125.

**Not proved:** the brief's "no stalled wave on 24 seeds". The final code was run on 6 seeds (4
kite, 2 turtle): no stretch of 60 s, one of 51 s. With the conductor on, kite seed 43003 did stall for 60 s on older code;
the final code was not measured with it.

## Shared edits (hooks behind the flag)

`arena_squad.gd`, `combat_arena.gd`, `foe_walker.gd`, `foe_rocket.gd`, `foe_turret.gd`,
`foe_sig_charge.gd`, `war_cannon_lead.gd`, `new_foe_brain.gd`, `lobber_brain.gd`, `squad_n40.gd`,
`squad_marks_view.gd`, `squad_call.gd`, `squad_shout_cue.gd`, `bot_style.gd` (two bot styles),
`conductor/squad_conductor.gd`, `conductor/conductor_check.gd`, `en.po`.

## Checks

Run on ccfa8427c; only this report and the journal came after.

- `run_unit --changed=int-n43`: 4367 passed, 0 failed, 0 skipped.
- `run_scenarios --changed=int-n43`: 42 of 42 passed.
- `lint.mjs`: all 23 checks pass over 4475 files.
- Digests: no golden, replay or parity file changed, and the replay scenarios pass with the flag off.
- Not run: the full suites, and the final code with `--conductor-n43=on` or `--n43=on`.

The hunt lane ran all ten lanes together at b11db29a8 (round 5, 21 runs): no fault for any lane. The
later commits are not in a hunt round.

## Takes

`C:\Users\kazda\kiro\gtai-masters\n43\hunters\` holds two same-tick pairs, each one staged scene:
turtle on/off and hide on/off, with stills and `frames.json`.

## Calls for the owner

1. Keep the squad's blindness? Recommendation: yes. It is the part you feel, and it stands on its own.
2. Keep the plans and shouts on together with it? Recommendation: not before faults 1 and 2 are
   understood; the turtle dying in about half the time could come from the plans.
3. The winch against a player who runs. Recommendation: a small piece of work on the winch himself, with
   or without this flag.

## Still weak

- Kiting is misread, so its plan and shout are close to dead.
- Orders were counted on two seeds and one bot style.
- The search looks good in the staged scene; nobody but a bot has played against it.
