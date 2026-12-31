# n45 hit-felt: journal

**Seen first (31 December, 05:50 to 05:59, four counted runs of 40 s, seed 7, switch off):** the brief's guess was half
right. In the street and in survival every hit on Rivet is answered already: red edge, a push of the camera, sparks, a
flinch, a pad pulse (n36 `HitTone` and `FeelCam.hurt`, n39 `HitSpray` and `RivetBeats`). A pistol round is a small
answer, a pounce (18 % of his health) a big one with a shake.

**The worst thing:** the boss arena never mounts `CombatOverlays`. Krump's shell takes 26 % of his health and his
megaphone 22 %: no red edge, no push, no shake. Kronk's sweep (17 %) shakes but does not tint or push. And oil is
spilled by nothing but the tazer, in every mode.

**What will be different:** in a boss arena the same tone and push, with the same numbers; everywhere a hard blow
(15 % or more) costs him oil. Rounds stay as they are. **How to tell:** `node tools/hits/hit_count.mjs`, switch off and on.

**Two ways weighed:** mounting the whole `CombatOverlays` in the arena (one line) also brings enemy bars, damage
numbers and the stance marks over the boss's own bar: lost. Oil for every hit would mean a trail that never ends in the
street (15 rounds in 40 s, 6 s of dripping each): lost, only hard blows spill.
