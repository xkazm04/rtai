# Blind test, protocol j3: scored

Protocol j3: 8 s clips centred on the old 4 s window; same-kind partners within 12 m are drawn as filled
blue-grey dots; three fresh judges per pack; mp4 tiles at 4 fps mandatory. Judge j3a (flip pack) read the
contact sheets only, not the mp4 tiles, against the brief; its score is therefore weaker evidence than the
other five. Scored with `node tools/gauntlet/dot_clips.mjs --score=<answers> --key=<pack>/key.json`.
A kind is "named" when at least 2 of the 3 judges named it correctly on at least one of its two clips.

## base_j3 (generic kind lines)

| kind | j3d | j3e | j3f | named |
|---|---|---|---|---|
| war_machine | 0/2 | 1/2 | 2/2 | yes |
| sentry_turret | 1/2 | 1/2 | 1/2 | yes |
| swat | 1/2 | 1/2 | 0/2 | yes |
| patrol_cop | 1/2 | 2/2 | 1/2 | yes |
| robot_gunner | 0/2 | 0/2 | 0/2 | no |
| riot_cop | 2/2 | 1/2 | 1/2 | yes |
| rocket_trooper | 1/2 | 1/2 | 0/2 | yes |
| robot_thug | 0/2 | 0/2 | 1/2 | no |
| contractor | 1/2 | 1/2 | 0/2 | yes |
| overall | 7/18 | 8/18 | 6/18 | 7 of 9 kinds |

## flip_j3 (signature kind lines)

| kind | j3a (sheets only) | j3b | j3c | named |
|---|---|---|---|---|
| riot_cop | 0/2 | 1/2 | 1/2 | yes |
| war_machine | 1/2 | 1/2 | 0/2 | yes |
| swat | 0/2 | 1/2 | 0/2 | no |
| contractor | 0/2 | 1/2 | 0/2 | no |
| robot_gunner | 0/2 | 0/2 | 0/2 | no |
| rocket_trooper | 1/2 | 0/2 | 0/2 | no |
| sentry_turret | 2/2 | 2/2 | 1/2 | yes |
| robot_thug | 0/2 | 0/2 | 0/2 | no |
| patrol_cop | 0/2 | 1/2 | 0/2 | no |
| overall | 4/18 | 7/18 | 2/18 | 3 of 9 kinds |

## Verdict

Bar: 8 of 10 kinds named (9 kinds are in the packs). base_j3 names 7, flip_j3 names 3. Verdict: MISS for both.

Earlier protocols, for the record (single judge, 4 s clips): base 4/18 (`blind/base/score.md`), flip 1/18
(`blind/flip/score.md`).

## Read

The flip's kind lines describe the signatures, and judges matched them worse than the base's generic lines
(3 of 9 kinds against 7 of 9). robot_thug and robot_gunner were never named in either pack. The per-judge
spread of 2 to 8 of 18 makes this a weak proxy: one judge's reading moves a pack more than the pack's
design does, and j3a saw sheets only.
