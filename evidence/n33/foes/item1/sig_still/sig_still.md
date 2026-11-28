# Rocket trooper against a standing Rivet

**MISS.** If Rivet stands still for 0.4 s before the trooper kneels, the same visible aim line gives him 0.35 s to dodge instead of 0.80 s. The average bot took 7 hits from 14 rockets fired at a still Rivet in each arm. The signature stays opt-in. The still-target result did not qualify for a take.

| Measure | None | Rocket signature | Bar | Result |
| --- | ---: | ---: | --- | --- |
| Hits / releases at a still Rivet | 7/14 (50.00%) | 7/14 (50.00%) | ≥1.50× base | MISS · 1.00× |
| Hits / releases at a moving Rivet | 50/126 (39.68%) | 54/126 (42.86%) | Within ±20% relative | PASS · +8.00% |
| Releases per living trooper-second | 0.20233 | 0.19712 | ≥base | MISS · −2.57% |
| Share of releases at a still Rivet | 14/140 (10.00%) | 14/140 (10.00%) | Descriptive | — |
| Trooper distance to Rivet, p50 | 10.25 m | 10.25 m | ≥10 m | PASS |
| Trooper distance to Rivet, p10 | 5.75 m | 5.75 m | Descriptive | — |
| Waves 1–4 damage taken, mean per seed | 61.69 HP | 64.30 HP | ≤70.94 HP | PASS |

Both arms fired 140 rockets across 85 troopers. Total living time rose from 41,517 to 42,613 ticks. Distances pool every living trooper-tick and report the centre of its 0.5 m histogram bin. [None runs](none/runs/) · [Signature runs](on/runs/)

The mean paired increase in waves 1–4 was **2.61 HP**, with a **sample SD of 14.79 HP**. Each seed contributes the sum of its four waves. Only seeds 6, 7 and 8 changed that sum, by −13.35, +42.98 and −3.51 HP respectively. [None aggregate](none/kinds.md) · [Signature aggregate](on/kinds.md)

## Measurement and checks

The average bot played seeds 1–10 with greedy picks, wheel controls and a ten-wave limit. The baseline revision was `90b396e10` and the signature revision was `fb7420cf8`. The earlier charge baseline lacked release-time motion records. A read-only observer in private revision snapshots recorded the speed from `pit.rivet_vel` when each rocket launched. The hit-rate denominator uses speed below 0.5 m/s on the release tick. The gameplay trigger requires 24 consecutive slow ticks. A hit counts when that same rocket’s blast damages Rivet, even if he moves or its shooter dies before impact. [Observer](measure_rockets.mjs)

The first baseline seed exposed a walker stomp on the shared burst signal. The observer now filters by rocket weapon. The corrected seed matched its uninstrumented pre-change run byte for byte. On all ten signature seeds, the observed gameplay results and per-kind tallies matched the ordinary `tools/gauntlet/kinds.mjs` runs byte for byte. The recorded launches matched the per-kind release counts on all 20 runs. [Recovery record](none/kinds.json) · [Ordinary signature run record](on/kinds.json)

Seed 1 with `--foe-sig=none` produced identical before/after bytes for the gameplay result (10,193 bytes, SHA-256 `79edd0b51efe5bfad0fd96bcc01a55ebdbe195910a6fb59385a43c4c8c86d91d`) and the kind tally (9,032 bytes, SHA-256 `80145f91277f90c33931469bad431550d4cfc8615424809582f842b5e98bfd92`). [Before result](none/runs/average-1.result.json) · [After result](parity/average-1.result.json) · [After tally](parity/average-1.json)

The 23 tests across the still signature, rocket cycle and firing sites passed. Each trooper owns its counter. Its step resets the count on movement or a gap in observations. The firing cycle applies the cap when a tell starts and while the aim line tracks. [Counter](../../../../../project/features/combat/squad/foe_sig_still.gd#L5) · [Per-tick call](../../../../../project/features/combat/squad/foe_rocket.gd#L48) · [Timing tests](../../../../../project/tests/unit/test_foe_sig_still.gd)

Mutation testing sampled 12 of 20 faults in the helper at `fb7420cf8`. The signature tests killed **11/12 (91.7%)**, with zero invalid mutants or timeouts. The survivor initialized the cap to one tick. Each production step resets the cap before the firing cycle can read it. [Mutation results](mutation.json)

## Round 2 (standing Rivet)

**MISS, sample too small.** The stalk pilot (`project/dev/foes_n31/stalk_pilot.gd`) is wired only into `play_take.gd`; `tools/gauntlet/kinds.mjs` runs the `kind_probe` entry, which has no `--stalk`, and a pass-through flag cannot reach it. Only the `novice` profile ran (seeds 1-10, ten waves, same revisions and observer as round 1, `--profiles=novice`). The novice bot dies early (waves reached 1-5), so it fired few rockets and stood still for almost none of them. No take was filmed because the still bar failed.

| Measure | None | Rocket signature | Bar | Result |
| --- | ---: | ---: | --- | --- |
| Still releases (speed under 0.5 m/s) | 3 | 4 | at least 40 per arm | MISS, sample too small |
| Hits / releases at a still Rivet | 1/3 (33.33%) | 1/4 (25.00%) | at least 1.50x base | MISS, not measurable |
| Hits / releases at a moving Rivet | 22/56 (39.29%) | 20/52 (38.46%) | within +-20% | PASS, -2.1% |
| Waves 1-4 damage taken, paired diff | 88.34 HP mean | 81.76 HP mean | report only | -6.58 HP, sample SD 20.81 (one seed, 8, moved it by -65.8) |

Totals: 59 releases (none), 56 (signature). Files: `r2/none`, `r2/on`, `r2/analyze.mjs` (reads the `.rockets.json` sidecars), `r2/analysis.txt`.

A player who stops in front of a trooper may well feel the shorter tell, but this run cannot say so: a bot that rarely stands still gives 3 to 4 still releases per arm, and a stalk run needs `kind_probe` to accept `--stalk` before it can be measured.

## Round 3 (stalk pilot)

**MISS on the sample bar and on the hit-rate bar; the signature is live.** `kind_probe --stalk --stalk-s=75` (commit `7006976a9`) plays the average bot until the first rocket trooper exists, then a `StalkPilot` walks to 6 m of the nearest living trooper, holds 4 s, rushes, walks away, and never presses a button; each seed ends 75 s after the first trooper was seen, or at Rivet's death. Seeds 1-10, profile average, greedy picks, wheel controls, same revision and rocket observer as round 1 plus a per-trooper tell-start record (`measure_rockets3.mjs`; `--foe-sig=none` vs `--foe-sig=rocket_trooper`). Every seed died in wave 3, the first trooper wave, so a stalker lives about 20 s. Files: `r3/none`, `r3/rocket_trooper`, `r3/analyze.mjs`, `r3/analysis.txt`.

| Measure | None | Rocket signature | Bar | Result |
| --- | ---: | ---: | --- | --- |
| Still releases (speed under 0.5 m/s) | 32 | 33 | at least 40 per arm | MISS (close) |
| Hits / releases at a still Rivet | 27/32 (84.38%) | 32/33 (96.97%) | at least 1.50x base | MISS, 1.15x (ceiling: base is already 84%, 1.19x is the most possible) |
| Hits / releases at a moving Rivet | 16/21 (76.19%) | 13/18 (72.22%) | within +-20% | PASS, -5.2% (small sample) |
| Median aim start to launch, still Rivet | 0.80 s (n 32) | 0.35 s (n 33) | about 0.8 to about 0.35 | PASS, the signature is live |

A player who stops in front of a trooper gets a 0.35 s warning instead of 0.8 s, but a rocket's blast already caught a standing Rivet 84% of the time, so the shorter tell turns a likely hit into an almost certain one and the player has to keep moving, which the opt-in signature does not yet earn over the base. The 0.35 s median is the read time of the tell; hit-rate differences are inside what 32 releases can show. No take was filmed: the still bar failed, take owed.
