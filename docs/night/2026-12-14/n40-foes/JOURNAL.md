# n40 foes: JOURNAL

Lane flag `--foes-n40` (also on under `--n40=on`; an explicit `--foes-n40=off` wins). Render only so
far: it changes how the four n39 street kinds (pouncer, winch, lobber, snapper) look when the
stance book breaks them and when a finisher kills them.

## Design note

- **What I saw on main under `--n40=on`** (foe lab, a scripted Rivet who parries: `--answer=parry`,
  and a new `--answer=parry-late`; a new dev counter `FoeStanceWatch` adds a `stance` block to the
  lab's tally line). The book works on all four mechanically: 40 s on seed 3, every kind was
  parried 4-5 times, broke on every parry and was finished every time (pouncer 5/5/5, winch
  5/5/5, lobber 5/5/5, snapper 4/4/4). A perfect parry breaks it outright, a late one costs 60
  stance (it breaks the pouncer and snapper, size 60, too).
- **What a player sees, though, is the same body for all four, and not theirs.** A broken kind
  freezes in whatever drawing its brain was in (always the hit drawing after a parry; the
  pouncer's recover pose and the snapper's walk pose in the pair labs, where the finisher's ring
  breaks the second one) and leans 22 degrees on the shared slump. A pouncer broken in its
  wind-up would keep its lock glint and its tremble for the whole break; a winch broken while
  reeling keeps a taut cable to a Rivet who walks away.
- **The finisher kill is the generic type death** (the claw's: the card cut in pieces that fly).
  Filmed at normal speed, perfect parry -> soul ring -> pieces, about 0.3 s: you never see the
  pouncer go down, and nothing says it was a pouncer.
- **Worst three:** (1) the break has no body of its own; (2) the finisher kill does not say what
  died; (3) a frozen tell (glint, tremble, taut cable) can lie about a broken kind.
- **Weighed:** (a) code only: a squash and a darker tint on the card while broken. Cheap, but a
  squashed standing card still reads as standing. (b) Generated DOWN sheets per kind (broken a,
  broken b, dying, wreck, five facings) packed like the n39 cards, plus code-drawn parts for the
  finisher kill. (c) A new break mechanic per kind (the lobber drops a live canister, and so on):
  that is a balance change on a doctrine "play first" kind. **Chose (b)**: the art cap allows it
  (4 of 8 images), it is render only (no digest can move), and a drawn collapse is what reads at
  normal speed. Item 3 (a new attack per kind) comes last and only if it films well.

## Cycle 1 (00:38-01:20): broken bodies and the finisher kill

- Lab: `--answer=parry-late` (raise the guard 6 ticks early: a plain, not perfect, parry) and the
  `stance` block in the tally (`FoeStanceWatch`, dev only).
- Art: 4 generated DOWN sheets (`gtai-art/foes-n40/out/<kind>_down.png`), each read before use.
  All four came back on the first try with 20 figures in the asked poses. Packed by the new
  `tools/art/new_foe_down_pack.py` into `art/<kind>_down.png` (5 facings x 4 rows, the card's
  cell and foot). The lobber came back olive and a touch large: packed at `--k=0.85 --green`
  (its mid-value plates moved to the card's green; the steel boom and cream canisters stay).
- Broken: `NewFoeCard` draws a broken kind from its down card, rocking between its two sways
  every 34 ticks, with the slump's lean taken off (the drawing already sags); no lock glint, no
  tremble, no leap lift; the winch's cable drops slack to the street, the snapper's tongs lie on
  it with the clamp open.
- Finisher: `NewFoeFinishFx` (a RobotDeathFx) claims a kind that died on the finisher's tick: the
  dying drawing is thrown 0.7 m along the blow in a low arc, the wreck lands with a small bounce
  and stays as the body; `NewFoeFinishParts` draws the part each kind's question was built on:
  the pouncer's two hock springs burst out and tumble, the winch's cable whips out and drops, the
  lobber's canister cooks off (cream flash, soot puff) and three canisters roll, the snapper's jaw
  claps (bone-white strokes) and its tongs shoot out and collapse.
- Seen (frames looked at): broken pouncer drawn crouched on its haunches against the prop, then
  up again; the pouncer finisher leaves it lying with its springs out beside it; the winch lies
  on its back with its cable in loops. Before: hit drawing + lean, then card pieces.
- Tests: `test_new_foe_down` (7): flag, the four down cards' size, broken only with the flag and
  the stance down, the card swaps to the down card and back, flag off keeps the card, the
  finisher's claim, the dying -> wreck timeline.
- Committed `n40(foes): a broken pouncer ...` (cycle 1). Lint 23/23 in the hook. Debt: accepted
  foe_lab.gd 200 -> 206 lines and the new `dev/n40_foes` (brief-named).

## Cycle 2 (01:20-01:40): hits and gun deaths

- **Hits.** Verified in code: `NewFoeCard` overrides `update_fighter` and never fed CastFarCard's
  MachineJolt, so a hit on a new kind was a flash only, and during a tell or strike drawing (the
  pose wins over the hit row) not even the hit drawing. Now (flag on) every hit shoves and tilts
  the card along the blow like every other machine card (`_jolt_on_hit`).
- **Gun deaths.** Most kills in a wave are rounds (pierce -> `robot_riddled`, a RobotDeathFall).
  With no cast fall sheet for these kinds it ends as the standing card tipped 75 degrees and
  squashed. `NewFoeFallFx` (extends RobotDeathFall) keeps the rounds, holes, dent or flames, then
  shows the dying drawing for 8 ticks and lands the drawn wreck (tick 32; 86 for fire). Cuts,
  holes and blasts keep the machines' deaths (they need the card itself).
- The one hook in `RobotDeaths.play` is now `NewFoeFinishFx.own(archetype, kind)` (null = the
  machines' own), so `make()` is untouched.
- Committed `n40(foes): a gunned, clubbed or burnt kind goes over ...` (cycle 2).
- Filmed (frames looked at, 64 px/m crops): the lobber gunned with the flag off and on, same seed,
  same kill ticks (3.3 s, 8.4 s): off, its standing card stands riddled until Rivet walks over
  it; on, it goes over in its dying drawing (canisters flying) and lies green in its wreck. The
  pouncer finisher with the 1.5 m throw lands the wreck clear of Rivet's feet. The snapper
  finisher lays it out flat, the neck sprawled, the jaw at its end, the tongs collapsed beside.
- The broken snapper's tongs now leave from the down drawing's jaw on the street, not from the
  standing card's mouth 1.45 m up.
- **Item 3 (a new attack per kind): not built, on purpose.** Every kind already asks a movement
  question with a body tell (sidestep the leap, leave the hook's line, change course under the
  lob, step off the strike and do not roll). A second question per kind needs a new generated tell
  sheet each and adds a fifth thing to learn on kinds the owner has not played once (his n39 call:
  keep all four through his play, then cut the one he notices least). I would rather he plays
  the four as they are, with bodies that answer him. Recorded as a decision.

## Cycle 3 (01:40-01:50): the play zoom, the game's own bot

- Filmed the `mixed` lab (pouncer pair, winch, lobber, three cops) at 32 px/m, the game's own
  bot, 30 s, seed 3, `--foes-n40=off` and `=on` under `--n40=on`. **Both tally lines are
  identical** (kills at 5.8, 9.7, 11.5, 24.6 s; the bot breaks and finishes the winch and the
  lobber by claw): the flag changes nothing a replay hashes.
- Looked at the frames: off, the winch's finisher cuts its card in two and an arm flies off; on,
  it is thrown in its dying drawing and lies on its back in its yellow wreck with the cable lashed
  out along the street, and the lobber lies green in its wreck beside Rivet. At play zoom the
  wrecks read as the kinds they were. The game's bot does use finishers, so this is what a
  player sees, not only a lab.
- Unit: a hit jolts the card along the blow with the flag and not without
  (`test_new_foe_down`, 9 tests).

## Cycle 4 (01:50-02:10): their own sound when broken and finished

- The book already plays one shared crack on a break and one slam on a finisher (StanceSound).
  Each kind now lays its own cue over them (`NewFoeBreakSound`, wired by one line beside
  `StanceSound.attach` in StageAudio, flag-gated): the pouncer's springs unload (servo whine
  slowed to 0.45) and pop out (nail-gun shot 2.2); the winch's motor dies (capacitor whine 0.45)
  and its cable whips off (tyre screech 0.6); the lobber's canisters knock (concrete hit 2.1) and
  one cooks off (concrete 0.8); the snapper's ratchet slips (step 2.5) and its jaw claps (metal
  2.6). All from the shipped library, by pitch; `test_new_foe_tells` keeps every one at least
  0.15 pitch from any other cue on its sample, and no other kind's sample is used.
- I cannot listen on this machine. Whether they read is for the owner's ear; the take's cue
  tally shows that they fire.
- **Found by the take's tally:** the finisher part cue never played. The lab's cue tally now
  also lists culled cues (`<id>:<why>`): `foe_pounce_finish:cap`. The finisher's frame already
  starts four sounds (AudioService's per-frame cap is 4: the slam, the kill, the hit, the soul's
  ring), and a deferred call landed on the death's frame, also full. The part cue now waits 0.09 s
  on a render timer (as the part flies out after the blow): `foe_pounce_finish: 1`.
- Committed `n40(foes): each kind sounds its own break and its own finisher part ...`; debt:
  accepted dev/n39_foes 895 -> 904 lines (the culled-cue tally).
- **Getting up.** The last 10 ticks of a break show the card's recoil drawing, so a broken kind
  goes slumped -> getting up -> standing instead of popping straight from the slump to its feet.
- Proof (four 9 s takes with sound, perfect parry then finisher, seed 3): every new cue fired
  once and none was culled: `foe_pounce_break 1, foe_pounce_finish 1`, `foe_winch_break 1,
  foe_winch_finish 1`, `foe_lob_break 1, foe_lob_finish 1`, `foe_snap_break 1, foe_snap_finish 1`.
  (`gtai-masters/n40/foes/<kind>_break_and_finish_with_sound.mp4`.)
  Filmed (winch, parried, Rivet does not finish): slumped on one knee, then for 10 ticks the
  recoil drawing with the hook arm flung up, then standing, then the punch wind-up.

## Cycle 5 (02:10-02:25): gates early, the chain

- Scenarios `--changed=int-n40` (41, the diff reaches the data tables): **41 passed**.
- Filmed a pouncer pair, perfect parry and claw, seed 3: parried 3, broke 4, finished 4, kills at
  3.9 / 4.7 / 8.7 / 9.6 s. The first lies in its wreck with its springs out; the finisher's ring
  takes most of the second's stance, one claw breaks it, it slumps in its own drawing ("recover"
  was its brain's phase), and the next finisher throws it in its dying drawing. Two wrecks side
  by side 0.8 s apart: the book's chain reads as a chain.

## Cycle 6 (02:25-02:45): the kinds stood dead after an electric kill

- Looking for the next worst thing: the machines' standard power-down (an electric kill: the
  electro baton, the tazer, Ohm's bolt; any type with no robot death row) is played on the cut
  rig, and the n39 kinds hide that rig under their card. **Filmed** (`--robot-death-as=electric`,
  lobber, pistol, seed 3): the dead lobber stays standing, bright green, until decay. That is on
  main under `--n39=on` too.
- Now (flag on) such a death is `NewFoeFallFx.SHUTDOWN`: it seizes standing for 20 ticks in a
  fine shudder while its plates grey, three short spark bursts, then its dying drawing and its
  wreck at tick 30. One more hook line in `RobotDeaths.play` (`NewFoeFallFx.death_for`).
  Filmed after, same seed and kill tick: seize, grey, over, wreck. Unit test added (10/10).
- Checked the other death types the same way (`--robot-death-as=plasma|slash|blast`, lobber,
  frames looked at): the plasma hole burns through and the card drops; the cut slides the halves
  apart; the blast throws the card's pieces over a scorch. Each reads as its weapon's machine
  death and none leaves the kind standing, so they stay the machines' own (not changed).
- **A stunned kind froze its wind-up.** The same freeze as the break, for any hold that skips the
  brain (a tazer or electro stun, a plain parry's 24-tick hold): a pouncer stunned in its crouch
  kept its crouch, its tremble and its lock glint. Verified in code (`arena_squad.step` returns
  before the brain while `stun_until` runs; `NewFoeCard.locked` reads an absolute end tick).
  Now (flag on) a held kind draws its recoil drawing with no glint, tremble or leap
  (`NewFoesN40.held`). Unit-tested (11/11). **Not filmed:** my one lab try with
  `--start-loadout=electro_gun` never drew the gun (the scripted Rivet clawed), so no stun
  happened on camera.
- Same family, the lobber's canister: if its lobber is stunned or broken while a canister flies,
  the canister arrives and (its burst waits for the brain) hung 0.6 m over the landing spot until
  the lobber was stepped again. Now (flag on) an arrived canister lies on the street while its
  lobber is held. The delayed burst itself is the n39 sim and stays as it is.
- And the cable and tongs: any hold cancels the attack when the brain is stepped again
  (`NewFoeBrain.resync` interrupts), so the winch's cable and the snapper's tongs now drop slack
  for every hold, not only a break (a stunned winch no longer keeps a taut cable to where Rivet
  stood).

## Gates at 02:53

- `run_unit --changed=int-n40`: 514 passed, 0 failed. `run_scenarios --changed=int-n40`: 41
  passed. Full lint: 23/23. Report written; work goes on while there is time, gates re-run if
  code moves.
- Filmed the snapper broken by a parry with Rivet not finishing (frames looked at): knees
  buckled, its jaw resting open on the street, sparks; then it gets up through its recoil and
  stands armed. (`gtai-masters/n40/foes/still_snapper_broken_after.png`.)
- Checked the stance book's marks on a broken kind: the bracket arcs are drawn round its feet
  (fine); the two ink sparks "over a slumped head" sit at the card cell's top, i.e. the standing
  head's height, so they float about a metre over a slumped new kind. Shared code (StanceMarks,
  FigureTop); left as is and listed as still weak.
- Fixed it after all, with one hook line in `FigureTop.figure_top`: `NewFoeCard.top_k(card)` is
  0.6 while a kind slumps in its down drawing (1 otherwise, and always with the flag off), so its
  hp bar and the book's sparks sit just over the slumped body. Filmed (snapper, parried, not
  finished): the bar over the buckled body, then back at standing height when it gets up.
  `run_unit --changed` mapped the hud file to the FULL suite: 7461 passed, 0 failed, 3 skipped.

## 03:15-03:30: final gates, a batch, and stopping

- Final gates on the final code: scenarios 41 passed, lint 23/23, unit FULL 7461 passed 0 failed.
- `foe_lab_batch` on the final build, waves 1-4, seeds 1-6, the game's own bot, `--n40=on` with
  `--foes-n40=on` and `=off`: **all six rows identical** (every field the batch writes:
  wave reached, hp lost, kills, the hits by weapon). The flag changes only what is drawn and heard.
  (`gtai-masters/n40/foes/batch_6seeds_foes_n40_{on,off}.jsonl`.)
- An electro-gun take to film a stunned kind failed again (the game's bot clawed the winch); the
  stun recoil stays unit-tested only.
- I stopped changing code at 03:15 so that the gates above hold for exactly what the director
  merges; another change would need another 20-minute scenario run on a machine at its cap.
