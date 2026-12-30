# n45 dead-stand: journal

- 22:19 Started. Seen in body-jumps' film of fight seed 14: an officer killed by a rocket lies, kneels, stands for four ticks
  and lies down again. The worst of it: he looks alive. What will be different: no dead man's drawing ever goes back up. To tell:
  count each dead man's drawing tick by tick, how far down it is, and give a row whenever it rises.
- Searched `docs/decisions.md` and `docs/night/`: nobody tried to mend this before; only body-jumps names it.
- The count: `RiseWatch` in body-jumps' own lab (`project/dev/body_jumps/`), no second lab. It also asks the kill's own copies.
- 22:29 Seed 14 replayed. The brief's guess (`hold()` lets the knockdown run out on a dead man) is the last link, not the cause.
  The kill was the overkill card's jump (`MoveCarry._jump`), which ends a man through `CombatArena.damage` and emits no
  `struck`. So `ReactLink` played no death; the rocket's wound, queued on the same tick, played its knockdown on the dead man.
  Every blow without a `struck` does this: the ram, the stomp, Dent's car, Ohm's and the ghosts' strikes (read, not each seen).
- 22:43 Count before, 45 runs with the extra loadouts. Second kind: a man killed as he lies whose kill has its own copy: it stands him up.
- 22:47 `DeathOwed`: a kill no hit tells of is played as a death; no wound plays on the dead; one who lay dies from there.
  The unit test fails on the old code (3 of 5) and passes on the new. Same seeds: no rises, no man flat without a fall, hashes equal.
- 23:00 `KillLying`: the kill's own copy of a man who lay keeps his lying card, no standing cells. In `features/combat/kills/`, not my
  folder; the brief counts those kills in, and no other builder's brief that I know of names it.
- 23:29 After, same seeds: 0 up again, 0 without a fall, all 39 paired runs with equal hashes. Report written; the turret not looked at.
