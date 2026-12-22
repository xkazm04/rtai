# n43-hunters: the squad knows only what it saw or heard

Two flags, both off by default, so each half can be judged by playing it:

- `--hunters-n43`: the **senses**. What they see and hear, the search, "Where'd he go?", claw men
  walking round cars, the rocket man's fix. `--n43=on` turns it on.
- `--hunters-plans`: the **plans**. Habits, tactics and their shouts, the split ring, men sent behind a
  turtle, the stand-off rule, the last winch. Needs `--hunters-n43=on`; `--n43=on` leaves it off.

## Known faults, first

1. **Plans: seed 43022, kite bot: 51.0 s without a hit** with both flags (main 11.9 s, but main's bot died
   in wave 2 and this one lived to wave 4, so it is not the same fight). The trace shows two causes:
   - A patrol cop stands on one spot for at least 36 s, 4 m from Rivet, with an attack token and no
     clear shot. My own stand-off rule (`SquadStandoff`) walks a gunman in to 5 m and holds him there.
   - A winch throws and misses at a Rivet who runs and has no gun.
   Letting the cop go inside 5 m (c6f8f96c7) made it 60.0 s, the point where the lab stops: the cop
   moved and died, and the winch was then alone for nearly a minute **on main's rules**. It is taken
   back (ccfa8427c). So a lone winch cannot catch a runner under main's rules either (one run).
   With the senses alone the longest stretch there is 9.5 s, but that bot died in wave 2 and never met
   the winch alone: not proof that the senses are free of it.
2. **Senses: men stood next to him and did not see him. Fixed in 65dc418fa.** Turtle bot, seed 43104: for
   about 94 s he stood in the 1 m strip between a crate and a building, and men 0.7 m away looked past
   him. Cause, proven by a unit test that fails without the fix for all 14 kinds: their eyes used the
   walking line, in which every prop is grown by a body's radius, and flat against the wall he stood
   inside the wall's padding. They now look past the props as they are; crates and cars still hide him.
   What is left: hiding at a crate's edge is shorter than before, because they see round its corner. A man
   may know where he is and still not attack: who may shoot or strike goes by main's line, as before.
3. **Plans: "Cut him off!" hardly ever comes.** In the four final kite fights that plan stood for no tick:
   the kite bot is read as a camper (flush) or as nothing (ring).

## How it plays against main

- Step behind something and they lose you: they ask "Where'd he go?", go where they last saw or
  heard you and look behind one box after another. On main they nearly always know where you are.
- A shot, a run, a car or a thrown bottle draws them. After six silent seconds they get a rough
  direction that narrows, in place of main's jump back to your true position.
- Hold your guard up and one of them calls "Get behind him!" and men walk round you. Rush them and
  the man you run at gives ground. How many may attack at once is not touched.

## Prediction, and whether it held

(a) An unseen Rivet in two places, identical bodies: held, for 14 kinds (unit test, main
fails it; the bosses Mulroney and the Warden are not in it). (b) The spot they work from is metres off while you are lost: held in part (median 1.2 to
2.4 m in the search lab, 0 to 3.5 m on main in the few cases it loses him). (c) Plan shares differ per
style and swap after a change: held for turtle, rush and duel, not for kite (fault 3); the swap was
measured before the last changes. (d) Attacks per minute within ten percent of main: held for turtle on
the ten new seeds (121 -> 115 senses, 121 both), not for brawl (127 -> 109) and slip (129 -> 109, older code).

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
| e64c6f7d6 | the senses and the plans on two flags |
| 65dc418fa | a man who stands next to Rivet against a wall sees him |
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
and for the plans `--case=turtle --guns --hunters-n43=on --hunters-plans=on`
(cases hide, away, camp, turtle, kite; `--guns` for SWAT and contractors)

## Measured (4 waves, average bot)

Longest stretch without a hit, kite bot, main -> flag, final code:

| seed | main | senses alone | both |
|---|---|---|---|
| 43003 | 9.0 s | 10.8 s | 6.8 s |
| 43021 | 45.6 s | not run | 20.1 s |
| 43022 | 11.9 s | 9.5 s | **51.0 s** |
| 43023 | 6.7 s | not run | 9.4 s |

"Both" was measured before the split; kite 43003 run again after it ends on the same tick. The senses
alone and the main bot died in wave 2 on 43003 and 43022, with both flags later.

### Is it harder for a turtle? Not shown

**Measured before the fix of fault 2 (65dc418fa) and not run again after it.** Ten new seeds, turtle bot,
average skill, four waves, code of e64c6f7d6. The rule was committed before the
first fight (JOURNAL, 07:37): harder = median life more than 20 % below main AND an earlier death than on
main on at least 7 of 10 seeds. Time of death:

| seed | main | senses alone | both |
|---|---|---|---|
| 43101 | 140 s, wave 2 | 143 s, wave 3 | 82 s, wave 2 |
| 43102 | 173 s, wave 3 | 192 s, wave 3 | 111 s, wave 2 |
| 43103 | 162 s, wave 3 | 170 s, wave 3 | 199 s, wave 3 |
| 43104 | 112 s, wave 2 | 253 s, wave 3 (fault 2) | 156 s, wave 3 |
| 43105 | 123 s, wave 2 | 168 s, wave 3 | 139 s, wave 2 |
| 43106 | 260 s, wave 4 | 90 s, wave 2 | 168 s, wave 3 |
| 43107 | 174 s, wave 3 | 129 s, wave 3 | 212 s, wave 3 |
| 43108 | 166 s, wave 3 | 101 s, wave 2 | 119 s, wave 2 |
| 43109 | alive, all four waves done, 200 s | 119 s, wave 2 | 260 s, wave 4 |
| 43110 | 161 s, wave 3 | 224 s, wave 3 | 140 s, wave 3 |
| **median** | **164 s** | **156 s (5 % below)** | **148 s (10 % below)** |
| earlier than main | | 4 of 10 | 6 of 10 |
| attacks per minute | 121 | 115 | 121 |
| at his back | 0.59 | 0.56 | 0.66 |

- By the rule neither setting is harder. I had expected "both" to be; that was wrong.
- This is not "equal": lives run from 82 to 260 s, so ten fights cannot show a small difference.
- Fault 2 helped him in two fights. Run again with the fix, those two seeds only:

  | seed | setting | life | longest without a hit | longest time lost |
  |---|---|---|---|---|
  | 43104 | senses alone | 253 -> 91 s (main 112 s) | 31.2 -> 10.7 s | 47.7 -> 3.9 s |
  | 43109 | both | 260 -> 234 s (main alive) | 27.1 -> 9.0 s | 27.7 -> 1.0 s |

  The other 18 fights with a flag on may change too, so do not put these two into the table. Had he died
  first of all in both, the rule would still say no (senses 17 % below and 5 of 10, both 15 % and 6 of 10).
- The two older seeds that raised the question are not in the count: 43001 main 190 s, senses 113 s, both
  104 s; 43002 main 177 s, senses 188 s, both 90 s. Added afterwards they give senses 8 % below and 5 of
  12, both 18 % below and 8 of 12: still under the rule, but "both" leans to harder.

Turtle bot, seeds 43001 and 43002, both flags (senses alone: at his back 0.63):

| | main | both flags |
|---|---|---|
| share of time somebody is at his back | 0.64 | 0.60 |
| on the far side when the order comes, of the men near him | 2.5 of 5.2 (48 %) | 1.2 of 4.8 (24 %) |
| the same 8 s later | 3.5 of 7.9 (45 %) | 5.2 of 8.8 (59 %) |
| orders in which the count rose | 9 of 13 | 5 of 6 |

On main nobody calls; the count is taken when the order would have come. So the player is **not**
flanked more often than on main, and that the order moves men is a hint, not proof: 6 orders
on two seeds, and those fights started with fewer men on the far side.

Older code (before the ring was split in two), attacks per minute, main -> flag: camp 97 -> 95, duel 140 -> 128, rush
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

Run on 65dc418fa, the last code commit; only documents came after.

- `run_unit --changed=int-n43`: 4386 passed, 0 failed, 0 skipped. The unseen-Rivet proof is among them.
- `run_scenarios --changed=int-n43`: 50 of 50 passed.
- Full lint: all 23 checks pass.
- Digests: no golden, replay or parity file changed; the replay scenarios pass with both flags off.
- Split: `--n43=on` leaves the plans off, the plans do nothing without the senses, and with the plans off
  no plan reaches the conductor (unit tests).
- Not run: the full suites, and fights of the final code with `--conductor-n43=on` or `--n43=on`.

The hunt lane ran all ten lanes together at b11db29a8 (round 5, 21 runs): no fault for any lane. The
later commits are not in a hunt round.

## Takes

`C:\Users\kazda\kiro\gtai-masters\n43\hunters\` holds two same-tick pairs, each one staged scene:
turtle on/off and hide on/off, with stills and `frames.json`.

## Calls for the owner

1. Keep the senses (`--hunters-n43`)? Recommendation: yes, play them first and alone. It is the part you
   feel. Look whether hiding behind a crate still lasts long enough for you (fault 2).
2. Turn on the plans (`--hunters-plans`) as well? Recommendation: not yet, because of faults 1 and 3. The
   turtle is no longer a reason against them: ten seeds do not show a harder fight (before the last fix).
3. The winch against a player who runs. Recommendation: a small piece of work on the winch himself, with
   or without this flag.

## Still weak

- Kiting is misread, so its plan and shout are close to dead.
- Orders were counted on two seeds and one bot style.
- Every fight number except 43104 and 43109 "with the fix" is older than the eyes (65dc418fa): the kite
  and turtle tables, the search lab and the attacks per minute.
- The search reads well in one staged scene; nobody but a bot has played against it.
