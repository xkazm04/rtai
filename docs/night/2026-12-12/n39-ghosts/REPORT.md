# REPORT - n39 lane ghosts (branch `n39-ghosts`, worktree `gtai-wt/n39-ghosts`)

One report for the whole night: round 1 (2026-12-12 21:58 to 01:15, base `a333ec634`), round 2
(2026-12-13 01:26 to about 04:50, on the merge `d71fe9fec`, cut off by the usage limit) and round 3
(2026-12-13 13:05 on, a fresh session that finished the round-2 plan and closed the lane). Everything is behind `--souls-n39=on` (off by
default, on under `--n39=on`, an explicit `--souls-n39=off` wins). Nobody has played any of this
by hand: every claim below is a bot run, a staged take or a unit test, and says which.

Status: round 4 (the owner's verdict) worked and closed; its section comes first below. Round 3: closed. All five round-2 items were already landed when round 2 was cut
off (the journal shows each); round 3 committed the report and journal that session left,
filmed the area once more under the umbrella, found no lane clash, and ran the close.

## Round 4

Round 4 (2026-12-13, from 18:10) was a fresh Opus session working the owner's verdict. Every
recommended call was approved. Branch `n39-ghosts` on int-n39 `79fecb14a`. As in every round,
nobody has played this by hand.

**1. Ohm's teal bands are fixed (a base bug).** Before: on every Ohm drop after the first, five
inked teal bands ran from off-screen into him while he faded in, about 25 m long, over Rivet,
for about half a second. This happened with all flags off too. Cause, found with a probe in
the base: during the next drop's 18-tick charge, `GhostDeployStrike.release_tick` still names
the last release. `GhostDeployEffects._draw` only checked that the cached hits landed on that
tick, so it redrew the last drop's bolts from the new Ohm to the old victims (x 2534 px to
1620-1730 px). Ohm's bolt keeps a faint floor, multiplied by his body's alpha, so the bands
faded in with him. Kerf's and Dent's marks had the same stale draw, but they had already faded
at that age, so nobody saw them. After: `GhostDeployEffects.shows_hits` draws only the hits of
this deploy's own release. The fix is unconditional: view only, no sim, no digest (DECISION
line). Filmed at the same tick: the bands are gone and the discharge is unchanged
(`r4-ohm-bands-before-after.mp4`). Commit `899a3c16d`.

**2. The street cars are parked under the umbrella.** I ran and filmed one run: seed 3, all
four souls, `--n39=on --stance=on --warm-kills=on --street-cars=on`. SCRIPT ERROR 0. The bot
reaches wave 5, the same as without the cars. The sedan and the taxi read as inked parked cars
at the curbs, at Rivet's scale. The squad takes cover at them, and the souls play over them
with no clash (`r4-umbrella-street-cars.mp4`). So `--n39=on` now implies `--street-cars=on`. An
explicit `--street-cars=off` wins, and `--duel-stack` alone parks no cars. Smoke, windowed, 420
frames, under the umbrella: quest 1, the prologue, survival and the gauntlet all ran with SCRIPT
ERROR 0. Each printed the two exit-time leak notices the base gauntlet prints too.
- **Seam:** the hook first went into `DuelStack.imply`, as the brief said. The commit hook
  reported a conflict with `n39-unify`, which rewrote `imply` this round (its `UMBRELLA_SIDE`
  list turns the stance book on under the umbrella). So the rule moved off their lines, into a
  new souls file `SoulsStreetCars.imply`, called by one line in `LaunchArgs.parse` right after
  `DuelStack.imply`. The director can later fold `--street-cars` into unify's `UMBRELLA_SIDE`
  and drop that line. Commits `864040f62`, `4314cb95f`.
- **Digest note:** the cars sit behind the umbrella only. With flags off nothing changes.

**3. A parry that pays now shows one teal ring.** Before: on the paid tick the souls drew two
rings next to the impact lane's flare and the rivet lane's deflect. One was `SoulAnswerView`'s
ring closing onto Rivet ("the souls paid"). The other was `SoulReadyView`'s ring opening out
("a soul is back"), set off by the payment's own refund. After: the closing ring stays.
`SoulReadyView` ignores a soul that came back through that refund (`by_refund`). A cooldown that
runs out on its own still opens its ring. Filmed: street, seed 3, `--n39=on`, timed guard bot,
the paid parry at tick 3013 whose refund brings a soul back. The frames differ only by that
inner ring (`r4-one-ring-before-after.mp4`). Commit `f52b641b5`.

**3b. Follow-up: one ring in a duel too.** On Kronk's paid parry the director still saw two
rings. The second was the duel hold's dashed chain at the boss's feet (`SoulDuelView`), which
starts on the same tick as Rivet's closing ring. When a payment begins a hold
(`SoulAnswer.paid_held`), Rivet's ring is now skipped, so the chain is that parry's one ring. The
chain itself is unchanged: it is the approved hold, and it lasts while his clock stands. Filmed
before and after on Kronk (`r4-kronk-one-ring-stills.png`). Commit: see the journal's follow-up.

**4. Kept as approved, unchanged:** the one definition of "perfect" (4 ticks), Tonnage's circle,
Ohm's line, the hold in a duel, and the rule that the last soul to strike answers.

**5. Next weakness worked: Dent's car bomb in real waves (measured, no game change).** With the
cars now parked, Dent alone on seeds 3, 4 and 5 blew 0 cars in 44 presses (round 2: 1 in 21).
The bot already values a car on its lane, so I checked the street instead. The soul log now
records the nearest car at every press (`SoulTakeLog._cars`, dev). Over 27 presses on seeds 3
and 4:
- a car was within Dent's 8 m reach on 7 presses, and nobody stood beside it any of those times;
- bodies stood within the 4.5 m blast of a car on 2 presses, and both times that car was 11.4 m
  away.

The cars sit at the curbs, two to a segment (none in some segments), and the fights happen in
the road. The car bomb needs a player who takes the fight to a car on purpose. Changing that is
for the vehicles lane (more cars in `street_cars`) or the squad lane (men holding a car as
cover), not this lane. The extra dev log lines were accepted in the debt ledger. Commit
`26f9969f5`.

The cut list stays a list (not approved to cut).

**Shared edits (round 4):**
- `project/boot/launch_args.gd`: one line, `SoulsStreetCars.imply(args, _values)`, after
  `DuelStack.imply` (the umbrella parks the cars).
- `project/features/bosses/duel_stack.gd`: touched in `864040f62` and restored to int-n39 in
  `4314cb95f`, so it is unchanged against int-n39.
- `tools/debt/accepted.jsonl`: one line for the lane's dev log.
- `docs/decisions.md`: three DECISION lines.

**Gates at the close (on `26f9969f5`):**
- `node tools/lint/lint.mjs`: all 23 checks pass.
- `node tools/tests/run_unit.mjs --changed=int-n39`: 7362 passed, 0 failed, 2 skipped. The diff
  reaches the `LaunchArgs` autoload, so the map ran the whole suite.
- `node tools/tests/run_scenarios.mjs --changed=int-n39`, flags off: 71 of 71 passed (also FULL,
  for the same reason). No digest moved.

**Still weak:**
- Dent's car bomb needs a fight at a car (numbers above). In a bot run it is still Dent's round 1
  drop.
- The three aimed rules (Ohm's line, Tonnage's pin, Dent's car) are still unfound by the wave
  bot. Whether a person finds them is unmeasured.
- The pay from a perfect defence is still rare at 4 ticks (kept as approved: play first).
- Tonnage is still a button with a big circle (kept as approved).

**Takes (in `C:\Users\kazda\kiro\gtai-masters\n39\ghosts\`, top of `frames.json`):**
- `r4-ohm-bands-before-after.mp4`
- `r4-one-ring-before-after.mp4`
- `r4-umbrella-street-cars.mp4`
- stills `r4-ohm-bands-stills.png`, `r4-one-ring-stills.png`, `r4-umbrella-street-cars.png`

## Design note in three lines

- In the gauntlet a soul is a one-press drop. Filmed in real waves, Kerf was the weakest (one cop
  per 10 s cooldown), nobody reacted to any soul, and defence had nothing to do with the souls.
- Round 1 chose Kerf's own idea (cut through a file of three), fear as the squad's existing panic,
  and a mechanic where a perfect parry or dodge pays the souls. Round 2 put the souls next to the
  other nine lanes, gave Dent's car a fuse to ride and a lane preview, gave Ohm and Tonnage
  something to aim, and decided what a soul does in a boss duel (it holds, it never strikes).
- Rejected all night: more damage, shorter cooldowns, smaller circles (table tuning), a HUD icon
  for the mechanic, a new fear state inside the squad's brains.

How it plays now against the base: Kerf is worth aiming (he shows the three bodies he will take),
a knot of cops breaks when a soul kills beside it, Ohm shows his reach before he fires and his
current runs on through Rivet to the men at his back, Tonnage clamps the machine he lands on,
Dent's seized car has a fuse that grows from a 2.7 m to a 6.75 m blast while the car bucks and
its bonnet pulses, and on a street with parked cars his one-press ram blows the car on its lane
and takes the men behind it. A timed parry or roll brings the souls back sooner and makes the
last soul step out and strike back (a small teal mote circling Rivet says a soul is listening),
and in a boss duel that soul chains the boss for 0.4 s more of the window Rivet earned. Next to
the new foes the souls are what carries the bot past wave 2 (below).

## Ranking of the four as mechanics, weakest first (base -> round 1 -> final)

Base: 1 Kerf, 2 Dent, 3 Ohm, 4 Tonnage. Round 1: 1 Dent, 2 Ohm, 3 Kerf, 4 Tonnage.
Final: 1 Dent (in the gauntlet as the owner will launch it: no cars), 2 Tonnage, 3 Ohm, 4 Kerf.
With `--street-cars=on` beside the umbrella Dent's drop has its car and moves above Tonnage.

| Soul | Base | Round 1 | Final (round 2) |
|---|---|---|---|
| Kerf | one cut, one cop, neighbours carry on; no reason to pick him over the claw | cuts through a file of three with brackets in the wind-up; the knot flinches; 0.9 -> 2.2 kills a press when the bot gives him a file | unchanged in round 2; the one soul whose result depends on where Rivet stands at every press: the strongest as a mechanic (not in kills) |
| Ohm | a 5 m ring with no preview; a button with the best look | the humans at the rim run | a teal dashed ring shows the reach through the charge; the current runs from Ohm through Rivet and as far again behind him and takes what stands on that line (staged: 5 -> 7 kills); the answer to a pouncer or a winch (it frees Rivet from the cable on that tick) |
| Tonnage | a 7 m circle that ends waves; nobody reacts | the crowd breaks 13 ticks before the dump, the rim gets clear | he pins for 1.5 s the body that survives inside his 2 m crush circle (brackets in the charge, a clamp after); still the strongest in kills and still mostly a button |
| Dent | a ram lane, 2 kills; in the full form a car that blows at one size on its first contact | thrown bodies hit the men they land on (0.68 a press) | the full form: brackets on the car a seize will take, the lane the car will drive, a fuse to ride (2.7 m -> 6.75 m), a bucking car with a pulsing bonnet. The drop: on a street with cars (`--street-cars=on`) the ram blows the car within 2.8 m of its lane, with brackets on the car in the wind-up (staged: 2 -> 5 kills). Under `--n39=on` alone the gauntlet parks no cars and the drop is round 1's: there he is still the weakest |

## The mechanic's rules (`SoulAnswer`, table `ghost_n39.json` answer and duel)

1. A perfect parry or dodge is the night's ONE definition (`Perfect`, `perfect.json`, the rivet
   lane): a round or a blow met in the first 4 ticks of a fresh guard (down 24 ticks before the
   raise, not broken since); a round or a blow that crosses Rivet in the first 5 ticks of the
   roll's invulnerable frames (for the souls once per roll). Round 1's own rule (12 ticks after
   24 down) is gone; this lane merged the rivet lane's commit to adopt it (see Git).
2. At most one perfect defence per 150 ticks (2.5 s) is paid.
3. Pay one: every cooling soul comes back 150 ticks sooner.
4. Pay two, on the street: the soul that struck last steps out and answers the attacker with its
   own strike (Kerf one cut, Ohm a bolt whose two forks only hold the men beside him, Dent a
   shove, Tonnage a stamp on everything within 2.6 m). Never a boss.
5. Pay two, in a boss fight (`SoulDuel`): when the boss's own blow is the one that was parried,
   the soul holds his recovery clock for 24 more ticks inside the punish window, after the boss's
   own hold has run out. No hp. A blocked blow, a roll, an add's round: nothing.
6. A held or mashed guard never arms the window, and a broken guard coming back does not.
7. Which blows count for a dodge is the souls' own list: a hostile round passing within 0.45 m,
   a swing's last tick within 2.4 m, and (round 2) a pouncer's leap reaching Rivet or a lobber's
   canister landing on him. The dodged attacker is the one the soul answers.

Seen without a HUD icon: a teal ring closes onto Rivet when it is paid, the soul's own body
stands where its strike lands with a teal stroke back to Rivet, a ring opens out from him when a
soul is back; on a boss the soul leaves Rivet as a teal streak and a chain of teal links closes
round the boss while his clock stands (no soul body in a duel: filmed, Tonnage's covered both
fighters). While a soul would answer, a small teal mote circles Rivet; it is gone for the 2.5 s
after a paid defence.

## The farm measurement

Round 1, on the lane's own 12 tick rule (all four souls, six waves, seeds 3 4 5, headless,
`--souls-n39=on`):

| arm | perfect defences | per minute | paid | answers |
|---|---|---|---|---|
| average bot | 8 in 8979 ticks | 3.2 | 6 | 6 |
| expert bot | 11 in 14397 ticks | 2.8 | 8 | 6 |
| novice bot | 18 in 10720 ticks | 6.0 | 13 | 12 |
| guard mashed (4 up, 4 down), no roll | 1 in 235718 ticks | 0.015 | 1 | 1 |
| guard held all run, no roll | 1 in 32116 ticks | 0.11 | 1 | 1 |

Final, on the night's single definition (4 ticks; the same arms, `--souls-n39=on` alone, seeds
3 4 5, plus the bot that parries on purpose):

| arm | perfect defences | per minute | paid | answers | waves |
|---|---|---|---|---|---|
| average bot | 6 in 13870 ticks | 1.6 | 5 | 4 | 5, 5, 6 |
| guard raised 3 ticks before a round lands (`--guard-bot=timed`) | 15 in 12180 ticks | 4.4 | 12 | 10 | 5, 6, 3 |
| guard mashed (4 up, 4 down), no roll | 1 in 235718 ticks | 0.015 | 1 | 1 | 6, 5, 3 |
| guard held all run, no roll | 0 in 32562 ticks | 0 | 0 | 0 | 4, 3, 4 |

Read: mashing is 290 times rarer than playing for it and holding earns nothing; the shipped
average bot (it raises the guard 10 ticks early) earns a third of what a timed guard does. The
rivet lane has since added a whiff rule to the definition (a fresh raise that turns nothing
doubles the wait); it is not in this branch and can only lower the mash arm further.
Under the umbrella (`--n39=on --stance=on`, average bot, seeds 3-8) the souls' answer fires 3
times in 23218 ticks (0.5 a minute): the shipped bot does not play for it.
Not shown, in either round: that the mechanic makes a run go further. The timed bot reaches
waves 5, 6, 3 against the average bot's 5, 5, 6: raising late is what a perfect parry asks and
it is also where a bot gets shot.

## The souls next to the other nine lanes (`--n39=on --stance=on`)

- **The new foes end the shipped bot's run in wave 2** (4 of 4 seeds; isolated: `--new-foes`
  alone does it; the bot stands beside a pouncer and rests). With one line of this lane (the bot
  spends Ohm on a lone pouncer, winch or lobber) the same seeds reach wave 5. With one soul
  alone the bot reaches waves 6, 5, 6 (Tonnage) and 6, 5, 5 (Ohm). The souls are what answers
  the new kinds for the bot; that is worth knowing before anyone tunes the kinds or the souls.
- A pouncer in the air: Kerf's cut kills it; a shove or a stamp ends the leap where it is.
- A winch hauling Rivet: any soul's hit cuts the cable. Clash fixed: Ohm's short circuit did
  not (the stun skipped the winch's step, the cable stayed taut on Rivet until it ran out). Now
  a soul that holds a new kind ends its attack on that tick (`SoulFoes.drop`).
- A canister in flight: nothing of the souls touches it (it is state in the lobber's brain).
- Fear and the squad's slots: a routed cop keeps his slot for the 0.8 s he runs and walks back
  to it; nothing fills the gap and nothing needs to at that length.
- A roll through a pounce or through a canister's landing was not a dodge for the souls (they
  looked at rounds and at a swing's last tick). Fixed in the souls' own list of blows
  (`SoulFoes.crossing`); the winch's hook is not in it (a rolled hook takes no hp either way).
- The impact lane's cream flare and damage number sit on every body a soul strikes: six "1" on
  one Tonnage dump. Teal against the print look reads; the numbers are the busiest thing there.
- Round 3, filmed again (seed 3, `--n39=on --stance=on --street-cars=on`, six waves cleared,
  SCRIPT ERROR 0, 13 soul presses): Ohm's reach ring, thread and brackets read next to the
  impact lane's flares; Dent's drop takes 6 in a knot; Kerf chains three. The worst thing on
  screen is not a clash: on Ohm's drop a bundle of wide teal bands runs 25 m from him across
  the screen and over Rivet for half a second. It is the base (n31) look of his arrival: round
  1's `base-ohm.mp4`, all flags off, shows it too. Throwaway probes ruled out this lane's views,
  his deploy body and the ghost tail; the drawing node is not found.
- The vehicles lane: Dent's car steers by `GearboxLink`, not by the handling preset, and the
  crash fuse acts only in the free-roam city, so a blown car is a wreck at once in the arena and
  in a quest stage; under `--n39=on` the wreck carries their flame. No clash.

## What landed

Round 1:
- `c102c23a5` Kerf cuts through a file of three (`KerfChain`, `KerfChainView`); humans run from
  a soul (`SoulDread`); a perfect parry or dodge pays the souls (`SoulAnswer`); dev `soul_take`.
- `028575db6` Dent's thrown bodies hit the men they land on (`DentBowl`); a returning soul shows
  on Rivet (`SoulReadyView`); the guard pattern bot.
- `2f7c3e26a`, `9bef84d29`, `213949bfe` the answering soul's own body, the bowl's impact frame,
  one strike per answer (Ohm's forks hold).

Round 2:
- `7adce5c87` the souls next to the new foes (`SoulFoes`), the detection behind one call, the bot
  spends Ohm on a lone new machine, `test_souls_meet_foes`.
- `99f3d11e5` Dent's fuse (`DentFuse`, `DentFuseView`), the seize brackets and the lane preview
  (`DentAimView`), the reel's `--ghost=dent-early|dent-ride`.
- `07e87644d` Ohm's circuit and reach preview (`OhmCircuit`, `OhmCircuitView`), Tonnage's pin
  (`TonnagePin`, `TonnagePinView`), the staged take `soul_stage`.
- `14fdeb3d6` the merge of `n39-rivet@259c80e06`: the souls ask the single definition.
- `b65f7a8a0`, `b770bcc33` the hold in a boss duel (`SoulDuel`, `SoulDuelView`: a streak and a
  chain, no soul body over a boss), the riding mote (`SoulRideView`), Dent's drop sets off the
  car on its lane (`DentCarBomb`, `DentCarBombView`), the held car bucks, `--guard-bot=timed`.
- `ff66d27d0` a roll through a pounce or a canister's landing pays the souls
  (`SoulFoes.crossing`), humans run from a full form's strike, the pin only on a squad body,
  no boss in the car bomb, `tests/integration/test_souls_n39_replay.gd`, the ghosts doc.

Round 3 (finish):
- `40ba53122` the round-2 report and journal the cut session left (finished text, committed as
  it stood). No game code changed in round 3: the umbrella take showed no clash to fix (below).

Tried and replaced or reduced (all rounds):
- Fear as a stun plus a recoil: the cops wore Ohm's yellow stun marks. Replaced by the squad's
  own PANIC run. The rout on the press tick let the rim outrun Tonnage: now 14 ticks later.
- Dent's bowl at 0.9 m reach: 0.32 bodies a press. Raised to 1.4 m: 0.68.
- `SoulPerfect` (round 2, my own single function): deleted an hour later for the night's.
- Dent's fuse with "a body still sets it off": in a street the car reaches any body in 1.5 s, so
  the fuse could only be ridden by missing on purpose. Replaced by the plough.
- Ohm's line only from Ohm to Rivet: 0 hits in 26 bot presses. Replaced by the line through him.
- No images were generated in either round (cap 8, used 0): no soul form is a placeholder.

## Flag and one command

`--souls-n39=on` (row `souls_n39` in `launch_flags.json`, sim true), or `--n39=on`.
- The gauntlet with the bot and the soul log: `node tools/dev/run.mjs soul_take --windowed
  --pick-view --bot=average --seed=3 --start-loadout=ghost_kerf,ghost_ohm,ghost_dent,ghost_tonnage
  --pick-filter=ghost --n39=on --stance=on`.
- Dent's car and its fuse: `node tools/dev/run.mjs arena --windowed --any-flag --bot=ghosts
  --ghost=dent-ride --arena=city --cam=car --n39=on` (`dent-early` blows it on the first armed
  tick; `dent` is the old beat).
- Ohm's line, Tonnage's pin and Dent's car bomb, staged: `node tools/dev/run.mjs soul_stage
  --windowed --case=ohm --n39=on` (`--case=tonnage`; `--case=dent --street-cars=on`).
- The hold in a duel: `node tools/dev/run.mjs arena --windowed --any-flag --rigs --boss-cam
  --boss=torque --boss-brain=on --duel-kit=on --stance=on --bot=boss --bot-style=duel --n39=on`.
- To play: the gauntlet with `--n39=on --stance=on --street-cars=on`, pick a soul card, keys
  1-4; raise the guard as the round arrives, or roll through it; with Dent, aim the ram along a
  parked car. The seized car by hand (untried): the arena with `--arena=city --film-form=dent
  --n39=on`, G to Dent, Q, fire on a car, melee blows it.

## Numbers, baseline -> final

| | base | round 1 | final |
|---|---|---|---|
| Kerf kills per press (six seeds) | 0.9 | 2.2 (the bot waits for a file) | as round 1 |
| Dent's drop, kills per press | 2.4 | 2.5 (0.68 bowled a press) | as round 1 |
| Ohm's drop, kills per press | 3.7 | 3.9 | staged, two knots on one axis: 5 -> 7 |
| Tonnage's drop, kills per press | 4.8 | 4.1 | 1 to 3 pins in 6 to 10 presses when the bot values a pin |
| Dent's car, reel on the city block (10 cops, 3 riot cops, a pair) | blast 4.5 m on the first contact | - | blown early: 2.7 m, 9 of 12 down, 26 hp lost; fuse ridden: 6.75 m, 10 of 12 down, 37 hp lost |
| average bot, all four souls, `--n39=on --stance=on`, waves (seeds 3-8) | - | 2, 2, 2, 2, 2, 2 with `--souls-n39=off` (the bot holds Ohm back and dies beside the pouncer) | 5, 5, 3, 3, 5, 6 |

Boss duels, souls on against `--souls-n39=off` (`tools/bosses/numbers.mjs`, `--n39=on` with the
arena's duel flags, seeds 1-5 for the two defenders, 1-2 for `press`; fight length in seconds
with Rivet's restarts, Rivet's deaths summed):

| boss | bot | souls on | souls off |
|---|---|---|---|
| Torque | duel (perfect defender) | 5/5 won, 87.7 s, 14 deaths | 5/5 won, 86.5 s, 14 deaths |
| Torque | humanduel (reads late) | 5/5 won, 90.3 s, 15 deaths | 5/5 won, 83.7 s, 13 deaths |
| Torque | press (never defends) | 0/2, boss at 14 %, 25 deaths | the same two fights tick for tick |
| King | duel | 5/5 won, 61.0 s, 5 deaths | 5/5 won, 62.5 s, 5 deaths |
| King | humanduel | 5/5 won, 62.4 s, 8 deaths | 5/5 won, 59.9 s, 7 deaths |
| King | press | 1/2 won | the same two fights tick for tick |

Holds a fight: about 10 on Torque and 5 on the King for a defender, 0 for `press`. Read: the
hold is not a way to win without defending (a bot that never defends plays identical fights);
it gives the perfect defender nothing (+1.2 s, -1.5 s) and the late reader ends 2.5 to 6.6 s
later (4 of 5 Torque seeds). The hold puts about 4 s (Torque) and 2 s (the King) of boss
recovery into a fight, and these bots cannot turn that into anything: the duel style holds the
blade down whenever it reaches (`BossBotStyle.fires`), in a window or out of one, so a longer
window gives it no extra swing. What the hold changes for a bot is only when the boss's next
blow comes. A player who hits in windows and backs off between them is who it is for, and no
bot here plays like that.

## Shared edits

Outside `features/souls/`, `ghost_n39.json` and its schema, `docs/ghosts/`:
`project/data/tables/launch_flags.json` (the lane's flag row, round 1), unit tests,
`project/dev/n39_ghosts/` (dev: `soul_take`, `soul_stage`), `project/dev/bots/soul_guard_bot.gd`
(dev), `project/dev/ghost-powers/dent_beat.gd` and `ghost_reel.gd` (the ghosts' own dev reel: the
fuse variants), `tools/debt/accepted.jsonl` (accepted lines: the lane's dev code, and the squad
lane's open `arena_squad.gd` 203 -> 211, which failed every lane's hook; it is theirs to trim),
`docs/decisions.md`.
Reaching into another lane's state without editing its files: `SoulDread` sets the squad's
PANIC; `SoulFoes.drop` calls `NewFoeBrain.interrupt`; `SoulDuel` reads `BossFight` and
`BossDefenceOwn` and holds `BossFight.t` (as `BossDefenceOwn` does for the boss's own hold).

## Git: one thing the director should know

`14fdeb3d6` is a merge of `n39-rivet@259c80e06` into this branch. That commit re-points
`soul_answer.gd` in place and this lane had restructured the same lines; the conflict was in
this lane's file and is resolved here. It brings the rivet lane's commit into this branch, and
with it that commit's two conflicts with `n39-impact` (`clash_watch.gd`) and `n39-unify`
(`boss_defence.gd`): the director meets them once, with whichever of the two branches comes
first. `git diff main...n39-ghosts` therefore also shows the rivet lane's files.

## Digests, lint, unit, scenarios

At the close (round 3, on `40ba53122`; no game code changed after round 2's `ff66d27d0`):
- `node tools/lint/lint.mjs`: all 22 checks pass. With the governor env sourced, `tool-tests`
  fails 5 tests in `tools/lib/snapshot.test.mjs` (the tooling lane's): the governor sets
  `GTAI_SNAPSHOT_KEEP_MIN=15`, which keeps the snapshots those tests expect removed. Without
  that variable the file passes 8 of 8 and lint passes 22 of 22. Not this lane's code; the
  tooling lane or the governor should isolate the test from the variable.
- `node tools/tests/run_unit.mjs --changed=main`: 7082 passed, 0 failed, 2 skipped (the diff
  reaches the `LaunchArgs` autoload, so the map ran the whole suite).
- `node tools/tests/run_scenarios.mjs --changed=main`, flags off: 64 of 64 passed, no digest
  moved.
- Determinism with the lane's flag on: `tests/integration/test_souls_n39_replay.gd` (in the
  unit run above).

## Takes (in `C:\Users\kazda\kiro\gtai-masters\n39\ghosts\`)

Best first; `frames.json` lists all 39 with a line each. A pair is `--n39=off | --n39=on` at
the same staged set-up or seed unless its label says otherwise.
1. `r2-dent-carbomb-before-after.mp4` (5 s): Dent's ram | the car on his lane goes up.
2. `r2-ohm-circuit-before-after.mp4` (5 s): a ring with no preview | the reach shown, the bolt
   through Rivet to the men at his back.
3. `r2-dent-fuse-early-vs-ride.mp4` (9 s): the seized car blown early | the fuse ridden.
4. `r2-duel-hold-torque.mp4` (10 s): a perfect parry on Torque, the streak, the chain, the mote.
5. `n39-answer-kerf.mp4` and `kerf-before-after.mp4` (round 1): the answer; Kerf's file of three.
6. `r3-umbrella-four-souls.mp4` (7 s, round 3): all ten lanes and the street cars on, the four
   souls in one run: Ohm twice, Dent through a knot, Kerf's chain.
7. `r2-umbrella-wave2-souls-and-foes.mp4` (25 s): all ten lanes on, four souls among the new foes.
8. `r2-tonnage-pin-before-after.mp4`, `r2-dent-before-after.mp4`, `tonnage-before-after.mp4`.
Stills: `r2-dent-carbomb-stills.png`, `r2-ohm-circuit-stills.png`, `r2-dent-fuse-stills.png`,
`r2-duel-hold-stills.png`, `r2-tonnage-pin-stills.png`, and round 1's.

## Calls for the owner

1. **Should the gauntlet park its cars under `--n39=on`?** Dent's drop now blows the car on its
   lane, and it only shows with `--street-cars=on` (a w07 flag, off by default, two cars a
   segment as low cover). The form with the seized car runs only in the dev arena (quest 1
   locks him). Recommendation: play one run with `--n39=on --stance=on --street-cars=on`; if
   the street reads well with the cars, put them under the umbrella. It changes the street's
   cover for the squad and the new foes, so it is not this lane's switch to flip.
2. **The perfect window is 4 ticks now** (67 ms) for everything, the souls too. The shipped bots
   hardly ever earn the souls' answer with it. Recommendation: keep one definition; play it, and
   if you cannot earn it by hand either, widen the ONE row, not the souls' copy.
3. **Tonnage still ends waves.** The pin gives his centre a meaning; it does not change the 7 m
   circle. Recommendation as in round 1: do not shrink it before you have played it.
4. **Ohm's line through Rivet.** It reads and it pays when you stand between two groups; the bot
   never stands like that. Recommendation: keep it one night; cut it if you never use it.
5. **The hold in a boss duel is 24 ticks**, the same as the duel stack's own bonus for a perfect
   parry, and with the bots it buys nothing (table above). Recommendation: judge it by hand in
   one Torque fight: if the chain does not feel like an opening you can use, set
   `duel.hold_ticks` to 0 (one row) and the soul only shows that it rides.
6. **Which soul answers.** The one that struck last (no extra input). Unchanged from round 1.

## What I would cut

- `DentBowl` if you do not feel it (0.68 bodies a press, a detail inside a bloody ram).
- The rattle marks at the possessed car's corners: nobody will see them at 32 px/m.
- Ohm's circuit line if call 4 goes against it (keep the reach ring).
- `SoulReadyView` if two rings on Rivet at a paid parry are noise; on a boss the perfect parry's
  tick already carries the rivet and impact lanes' star, my paid ring and the chain.
- The hold in a duel (`duel.hold_ticks` 0) if call 5 goes against it.
- The riding mote if a teal point circling Rivet in every fight with a soul is one thing too
  many: it is the only tell for "a soul is listening" and it is small.
- The appearance rout for Ohm (the humans run for 4 ticks before the discharge: invisible).

## Where it is still mediocre

- (Fixed in round 4: Ohm's 25 m teal bands were the last drop's bolts redrawn during the next
  drop's charge; see Round 4.)

- Dent in the gauntlet: since round 4 the umbrella parks the cars, but no body stands by a car
  in his reach in the bot's waves (2 of 27 presses had bodies by a car, both 11.4 m off).
- The three aimed rules (Ohm's line, Tonnage's pin, Dent's car) pay in staged takes and the wave
  bot finds none of them by itself: 0 line hits in 26 presses, 1 car in 21, 1 to 3 pins in 6 to
  10. Whether a person finds them is unmeasured.
- The hold in a duel is a feeling, not an advantage (the duel table).
- Tonnage is still a button with a big circle.
- The mechanic's pay is rare on the single definition and nothing shows it wins waves.
- Dent's fuse is a real decision against heavies and nearly free against cops: the car kills a
  cop on touch, so riding costs 11 hp and buys one body in a crowd.

## What I would do next

0. (Done in round 4: Ohm's bands.)

1. Play it by hand for an hour: the 4 tick window with souls owned, Ohm between two groups, the
   fuse on a street with machines, Dent's ram along a parked car.
2. The seized car in the gauntlet: the full form with the street's cars (a driven car leaves its
   cover box behind today), and the cars under the umbrella if call 1 says yes.
3. A duel bot that hits only in the boss's open windows (as a careful player does), then the
   hold measured again: today's bots swing whenever the blade reaches, so a longer window is
   worth nothing to them.
4. A longer rout for the full forms (they use the drops' 0.8 s), with the squad lane: its slots
   should skip a panicking member once a rout lasts seconds.
5. A scenario with a digest for the lane's flag on (the integration test checks determinism,
   nothing pins the numbers).
