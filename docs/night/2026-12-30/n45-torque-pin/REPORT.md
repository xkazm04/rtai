# n45 torque-pin: report, second round

**Now against before** (`--torque-pin-n45=on`, off by default)
1. Beside a parked car or the kerb Torque steps off the way out between his blows. Before, his body shut the corner.
2. Rivet no longer sticks in the metre between a prop and the kerb wall: his feet go when one pushes.
3. The longest time without any way out: 5.8 s before, 2.0 s now. The goal of half a second is missed in two fights of ten.

**Does he walk or slide?** He slid. On enlarged frames the first form drifted in the tell on one attack drawing, half turned from
Rivet, and 0.8 m doubled over after a kick. Both are taken back. He now gives way only between blows and in the last quarter
of a recovery, when he is upright. That costs: the first form had 0.67 s as its longest, this one has 2.0 s.
**What still glides:** between blows he looks at Rivet, but his side-skip holds one drawing for about a fifth of a second. A blind reader
called it sliding. It is the skip he always circles with, not something this switch adds; I left it alone.

**Expected, and whether it held.** I expected the longer pockets to come back in the recovery. They did not: giving way in the whole
recovery left 255 ticks without a way, the upright end alone 234. What the tell gave is what is lost.

**Earlier work used.** `n45-together` (seeds, flood fill), `n45-torque-walls` (`TorqueGround`), `n45-torque-walk` (when he is doubled over),
the fuzz hunt's tapes for film and hash.

## The count
Every fifth tick: a way on foot, else by dodge, else by vault, else none. Random player on the street, after the merge of `int-n45`
(aea0bb688), everything of today as in a normal launch plus `--n45=on`; only `--torque-pin-n45` differs.
| | off | first form | now |
|---|---|---|---|
| street, seeds 206-210: times without a way | 22 | 9 | 8 |
| their ticks in all / the longest | 1585 / 350 | 115 / 40 | 175 / 120 |
| street, seeds 211-215: times without a way | 7 | 1 | 3 |
| their ticks in all / the longest | 604 / 294 | 5 / 5 | 59 / 50 |
| Torque's blows a minute, mean of the ten | 39.9 | 40.2 | 39.6 |
| his own arena, seeds 1-5, human-like bot: times | none | none | none |
| blows a minute there | 33.5 | 33.3 | 33.6 |

## What landed
- `TorquePin`: no step in a tell, none while doubled over. A new test holds it.
- `PlayerGap` (Rivet's own files) has `wedged()`; `PlayerVault` names no class of Torque's any more. Same switch, same counts to the tick.
- The probe `torque_pin` writes tapes (`--tapes=<dir>`) and says where he gives way. **Taken back:** the two slides above.

**See it:** `node tools/dev/run.mjs torque_pin --part=street --first=206 --seeds=5 --gauntlet-boss=on --n45=on --torque-pin-n45=on`

**Films and stills** in `C:/Users/kazda/kiro/gtai-masters/n45/torque-pin/`, listed in `frames.json`. The pair for a card:
`card_off_t2150.png` and `card_on_t2150.png`, seed 206, the same tick and the same inputs. Films `s206_off.mp4`, `s206_on.mp4`, 4.5 s each.

## Checks
- Lint: all 23 checks green, by the commit hook.
- Unit, `--changed=int-n45`: 8967 passed, 0 failed, 3 skipped. It became the full suite because `int-n45` had moved on. Afterwards I only
  split one function of the dev probe; the probe has run since.
- Scenarios, `--changed=aea0bb688` (the `int-n45` I merged): 39 passed.
- Hash, switch off: tapes of seeds 206 and 211, whole fights, come out with the same final hash on the base's `torque_duel.gd`,
  `torque_moves.gd`, `player_vault.gd` as on mine. The same tape with the switch on diverges, so the check can fail.
- Not merged: `int-n45` newer than aea0bb688 (neck-stand). Cost not measured again; the first form took 44 microseconds a tick, at most 3.7 ms.

**Outside my folders:** `player_vault.gd`, `player_gap.gd` (new), `launch_flags.json` (one row), `test_torque_pin.gd`, `docs/decisions.md`,
`tools/debt/accepted.jsonl` (dev only: the probe, 920 lines in `dev/together`).

## Found, not mine
- `pocket_probe --part=fights` carries what a boss learned from one seed into the next.
- Props of block 4 (`gauntlet.json`, segment 3) stand 1.0 m off the kerb wall, Rivet is 1.2 m wide.
- Torque's side-skip: one drawing for each 0.55 m. More drawings there would help everywhere he circles.

## For the owner
On by default? I recommend yes: the pair shows a Rivet who gets out where he was shut in. Health and damage are untouched, but Torque
is easier to get away from.

## Still weak
- Seed 210: 2.0 s, blow chained on blow with no pause in which he could step off. Seed 213: 0.8 s.
- At the end of a recovery he steps while still looking where his blow went, not at Rivet (seed 206, about 0.2 m).
- A vault counts as a way out; in seed 213 it is the only one for up to 2.9 s.
- Random player and one bot; nobody played it by hand. Street enemies in the way are counted, not mended.
