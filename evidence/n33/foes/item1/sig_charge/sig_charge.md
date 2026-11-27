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
