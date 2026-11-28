# Thug charge (`--foe-sig=robot_thug`) on vs none, 10 paired seeds (1-10), average bot, waves 10

none arm = base runs seeds 1-10 (`../base/runs`, copied to `none/runs`, aggregate `none/kinds.md`). on arm:
`node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/sig_charge/on --seeds=10 --waves=10 --game-flag=--foe-sig=robot_thug`
(`on/kinds.md`). Thugs: 23 none, 25 on (5 seeds have thugs). Both arms reach the same waves (1-5: 10 seeds, 6-8: 5, 9: 4, 10: 2).

| bar (robot_thug) | none | on | bar | verdict |
| --- | --- | --- | --- | --- |
| close | 77 % | 74 % | >= 85 % | MISS |
| back | 7 % | 2 % | <= 3 % | PASS |
| hold | 2 % | 9 % | <= 3 % | MISS |
| tell | 13 % | 14 % | (info) | |
| dist p50 | 6.3 m | 5.8 m | lower | PASS |
| dmg/min | 15.76 | 11.48 (-27 %) | within +-25 % | MISS (just) |
| life p50 | 8.3 s | 8.1 s | within +-30 % | PASS (no freeze) |

Cause of the close/hold misses: `foe_sig_charge.gd:13` returns Vector2.ZERO for a token-less thug within `attack_m`
of Rivet, so it counts as `hold` (+7 points) and not `close`; back fell 7 -> 2 points as intended. The dmg/min drop
follows from the thugs that wait there (fewer strikes). Not fixed (no product change in this brief).

Damage the bot took per seed (sum of damage_to_rivet over all kinds + unattributed), on - none:
seeds 1..10: +28, 0, -7, 0, -60, 0, +82, 0, -21, 0 (the 5 thug-less seeds are identical, so the arms are
bit-for-bit equal there). Paired mean diff +2.2 HP, sd 35.8 (n=10; over the 5 thug seeds mean +4.4, sd 49).
Seed 7 on reached wave 9 (none 8) and seed 9 on died at wave 8 (none 10), so the gauntlet is not measurably harder.

## Round 2: token-less thugs circle at the claw ring (b12b)

Code: `foe_sig_charge.gd` (`bda2b6bcf`, then the tweak below). A token-less thug inside `attack_m + 0.5 m` moves tangent
to Rivet (direction from `e.id` parity, speed `speed_mps * 0.6`) with a radial correction toward `attack_m + 0.3`; a thug
with the token keeps the straight line. Same 10 seeds, same command as `on`.

- `on2` (`on2/kinds.md`): radial correction both ways (pushes a too-close thug outward).
- `on2b` (`on2b/kinds.md`): the correction only pulls in (clamp `[-1, 0]`): a too-close thug just orbits. This is the committed code.

| bar (robot_thug) | none | on (round 1) | on2 | on2b | bar | verdict (on2b) |
| --- | --- | --- | --- | --- | --- | --- |
| close | 77 % | 74 % | 75 % | 73 % | | |
| side (extra) | 4 | 9 | 9 | 13 | | |
| close + side | 81 | 83 | 84 | 86 | >= 85 % | PASS (on2: MISS) |
| back | 7 % | 2 % | 10 % | 9 % | <= 3 % | MISS |
| hold | 2 % | 9 % | 1 % | 2 % | <= 3 % | PASS |
| tell | 13 % | 14 % | 14 % | 17 % | (info) | |
| dist p50 | 6.3 m | 5.8 m | 5.8 m | 4.3 m | lower | PASS |
| dmg/min | 15.76 | 11.48 | 11.80 (-25 %) | 15.65 (-1 %) | within +-25 % | PASS (on2: MISS by a hair) |
| life p50 | 8.3 s | 8.1 s | 6.8 s (-18 %) | 7.5 s (-10 %) | within +-30 % | PASS |

Thugs: 23 none, 25 on2, 24 on2b. back MISSes: circling at the ring puts steps with a small outward radial part into
`back` (the 38 % side band catches the rest), so it rose above none's 7 % and above round 1's 2 %. Hold is fixed.

Damage the bot took per seed, on2b - none (sum over kinds + unattributed): +15, 0, +20, 0, -117, 0, -84, 0, +50, 0
(thug-less seeds identical). Paired mean -11.7 HP, sd 50.0 (n=10). Waves reached on2b 1-5: 10, 6: 5, 7-9: 4, 10: 2
(seed 7 died at wave 6, none reached 8; seed 3 reached 10, none 9): inside the noise, no freeze.

`--foe-sig=none` is unaffected: `FoeSigCharge` only runs when the flag names robot_thug. Unit pins: tangent at
`attack_m`, parity flips the side, straight beyond the band, token thug straight.
