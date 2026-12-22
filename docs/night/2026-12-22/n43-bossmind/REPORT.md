# n43 bossmind: a boss learns your habit, remembers it after you die, and says so

**How it plays now, against main**
- Repeat yourself and all five bosses answer with moves they already have: press parry on the beat and he holds the blow; always leave by one side and he steps across and aims there.
- Change and he is caught: the bet misses or is parried, he slides past you, his recovery stays open longer and he trusts that read half as much.
- Die, and he remembers. If he clearly knows a habit he says so as you come back, and his first blow that can answer it does.

Flag `--bossmind-n43`, default off. Off plays as main does (no replay digest moved).

## The owner's question: how does a player know he is remembered?

- **He is told.** As Rivet comes back, one line hangs under the boss bar for 3 s: "Same way out again? I'll be there first." or "Same beat again? I can wait." The strip (`BossTaunt`) was already in the game, but nothing used it.
- **It is a promise.** He speaks only about a habit he has clearly seen, and then owes that answer. Over all five bosses he said 76 lines and kept 72; 2 were withdrawn because Rivet had changed by then, 2 were still open when the run ended. A mixed player died 52 times and heard none.
- **What clears it:** beating that boss, or closing the game. Nothing is saved to disk. Each death or retry fades it by 15 %, new blows push old ones out, and a lost bet halves the read. Each boss has his own memory.

## Prediction, and whether it held

| Predicted | Result |
|---|---|
| A one-habit player is hit 25 points more often | **Mostly missed.** Parry on the beat: +14 to +34, only the King passes 25. One-sided rolls: 0 to +26, only Krump passes |
| A mixed player draws bets on under 10 % of blows | Held: 3 to 5 % |
| He falls back within 3 exchanges of a change | Held on Krump, the one boss measured for it: blows through .67 in the three before the change, .13 in the three after (cycle 7 code) |

## Measurements

Share of blows that got through (hit or blocked) after the first twelve, off > on. Phase 1, seeds 1-4, 90 s, bots that also swing.

| Boss | parries on the beat | always rolls left | mixed | waits for the release |
|---|---|---|---|---|
| King | .13 > .47 | .62 > .62 | .62 > .56 | .13 > .13 |
| Krump | .18 > .40 | .47 > .73 | .46 > .52 | .18 > .06 |
| Torque | .01 > .15 | .13 > .33 | .33 > .32 | .01 > .00 |
| Servo | .09 > .31 | .52 > .66 | .58 > .59 | .09 > .11 |
| Kronk | .41 > .61 | .50 > .71 | .67 > .69 | .41 > .38 |
| Deaths, all five | 22 > 31 | 48 > 60 | 52 > 52 | 22 > 21 |

- **A held blow is fair:** a player who waits for the release and reacts like a human (0.2 to 0.3 s) is hit about as often as on main (110 of 800 blows, 121 of 807 on main); one who presses on the beat is hit by nearly every hold.
- **He bets sooner:** first bet after 14 to 29 s of a parry habit (was the 9th to 17th exchange, now the 6th to 12th).
- **Replays:** a run that began with a memory replays exactly, through a saved tape. The hunt lane's boss waves replay, and its rounds 3 to 5 found nothing for this lane to fix.

## What landed

- `3853bb03a` the shared model, the two bets, the memory across retries, habit bots and the lab
- `0c35d71f8` tests for the bets and what a lost one costs
- `cd396795b` no bet on a guess; the cut goes to where the roll ends
- `c97a14704` how it works, in `docs/bosses/brain.md`
- `fac67f02f` he tests your timing sooner
- `aaf3ba4b1`, `e707e26c0` hold length set by a human reaction; no hold against a player who rolls straight back
- `572bae551`, `748ea8990` the first blow after a death or retry answers a habit he has seen; one loss fades the memory once
- `d0fa179e4`, `42a12488f` the spoken line, and the promise behind it

**Losing rival:** the same memory only changing which moves he picks, with no held beat and no cut. King phase 3, seeds 1-3: one-sided rolls .42 (bets .67, off .44), parry on the beat .01 (bets .17, off .02). A player would not notice it.

**Reverted or corrected:** a 21-tick hold (a reacting player was hit more; now 19); a quicker trust in thin evidence (false bets on the King 4 > 7 %); a first version of the greeting that took an untested guess for knowledge.

## See it

`& "C:/Users/kazda/kiro/tools/godot-4.7.2/Godot_v4.7.2-stable_win64.exe" --path C:\Users\kazda\kiro\gtai-wt\n43-bossmind\project --position 0,1440 res://dev/arena/arena.tscn -- --boss=king --bossmind-n43=on`

Roll to the same side every time until he kills you, then do it again.

Takes in `C:\Users\kazda\kiro\gtai-masters\n43\bossmind\` (`frames.json` has the seconds):
- `king-remembers-on.mp4` against `king-remembers-off.mp4`, same seed: he dies at 4.2 s, the line comes at 5.0 s, the charge lands where he rolls at 7.0 s. Without the flag it sails past.
- `krump-switch-on.mp4`: 1.0 s the held cut lands; 11.0 s Rivet has changed, parries, and Krump is thrown open. Its off clip is not a clean opposite: Krump already held some cuts by chance. Filmed on `e707e26c0`, before the greeting.

## For the merge

- **Gates on `42a12488f`** (only this report and the journal came after): lint 23 of 23 checks; unit `--changed=int-n43` 4482 passed, 0 failed; scenarios `--changed=int-n43` 66 passed. No digest moved.
- **Files outside the lane's own:** `core/clock/sim_loop.gd` and `core/replay/replay_log.gd` (memory in the tape), `boss_fight.gd`, `boss_hook.gd`, `boss_respawn.gd`, `boss_view.gd` (one line: mounts the strip), `king/king_wits.gd`, `kronk/kronk_moves.gd`, `data/loc/en.po` (two lines).
- **Debt accepted:** 10 ledger lines: `boss_brain.gd`, `boss_mind.gd` (211 lines) and `test_boss_mind.gd` (201) past the 200-line soft cap, and the size of `dev/boss_mind`.
- No health, damage, cooldown or time-to-kill number was changed.

## Calls for the owner

1. **Whose voice?** All five bosses share the same two lines. I recommend two lines each in their own voices, written or approved by you; the slot is ready.
2. **Should a win clear the memory?** It does now, so a rematch starts fresh. I recommend keeping that.

## Still weak

- The King gains nothing against one-sided rolls in phase 1: his cuts land, but his other blows already hit such a player just as often.
- After a first, early death he often has not seen enough, so he says nothing. In the King's phase 3 runs he spoke after 12 of 17 deaths.
- The strip and the memory were filmed in the arena only. A retry as a new fight is tested, but I have not watched one in the gauntlet.
- All numbers come from bots. Nobody has played it by hand.
