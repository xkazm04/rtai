# Blind behaviour test, base (e4927ff3c), judge j1 (sonnet, names + one-line docs only)

Pack: `node tools/gauntlet/dot_clips.mjs --tracks=<base seeds 1-3 tracks> --out=evidence/n33/foes/blind/base --per-kind=2 --seed=1`
(18 clips, 9 kinds: shield_robot had no eligible 4 s window). Score: `dot_clips.mjs --score=answers.json --key=key.json`.

| kind | named |
|---|---|
| contractor | 1/2 |
| riot_cop | 1/2 |
| war_machine | 1/2 |
| robot_gunner | 1/2 |
| swat | 0/2 |
| sentry_turret | 0/2 |
| robot_thug | 0/2 |
| rocket_trooper | 0/2 |
| patrol_cop | 0/2 |
| **overall** | **4/18** (chance ~1.8) |

Kinds named on both clips: 0 of 9. Judge: "sure about none"; the still kinds (turret, rocket, war machine,
shield) look alike, the slow walkers (thug, riot, shield) blur, the ranged (contractor, swat, gunner) all "hold or
drift". Bar after the signatures: 8 of 10 kinds named (a kind counts when both its clips are named).
