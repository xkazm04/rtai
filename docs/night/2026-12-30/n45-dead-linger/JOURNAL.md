# n45 dead-linger: journal

- 00:59 Started. Seen in look-whole's films (street, machine pistol, seed 11, 14 s): a man a few steps from Rivet turns black and shrinks to nothing
  in half a second while the others lie on. The worst of it: it happens at one's feet, in the middle of the fight, and only to some.
  What will be different: in the picture a body lies as it fell. To tell: watch every dead body tick by tick and give a row whenever nothing draws it any
  more, or it darkens or fades, with whether it lay in the picture.
- Searched `docs/decisions.md` and `docs/night/`. The rule is the owner's of 2026-11-04 (hordes without a floor full of bodies): 6 s, then 1.2 s of ink
  and shrinking, 16 bodies. Alpha was rejected then because the part print stipples a faint part. `CrowdRemains` (n45) keeps the city crowd's dead by
  taking over the rig's lying sprites; that way is used here again.
- 01:03 The brief's folder is not where the street's fault sits. The gauntlet has no `CorpseDecayHook`. Its bodies blacken by a second clock, a copy of
  the same rule inside `RobotDeathDecay` (`features/combat/kills/`), which every finale kill and every robot is on.
- 01:08 Count before, seed 11, 45 s: 23 dead, 22 went, 14 of them in the picture, every one 366 ticks after his death. At most 8 bodies at once.
- 01:10 Built: the sim's clock runs on untouched (its ledger is in the replay hash); the drawings ask a ledger of their own (`LingerLedger`).
