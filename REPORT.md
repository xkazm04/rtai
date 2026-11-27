# REPORT lane foes, run n33 (draft 3, 2026-11-27 ~20:10)

Branch `n33-foes`, worktree `gtai-wt/n23-prologue`, base `int-n32` = `e4927ff3c`. Owner's themes for this lane:
enemy design and animations, AI of different enemies. Running draft: replaced every ~6 hours.
Gate-1: PASS on `89cbb58f9` (17:25): lint 19/19, unit 4719/0, scenarios 68, parity bit-exact, selftest goldens 11/11 +
5/5, export-audit 1043/0; `build/gate/89cbb58f9560/gate.json`. Next lane gate in the 23:00-23:59 slot.

Every kind signature is behind `--foe-sig=<kind>|all` (default `none`, byte-identical to the base). The default flips once
for every accepted kind, with one digest re-pin, when each has numbers and a take.

## What works

- **Item 1, measuring what is wrong (done).** I read each kind's behaviour from the sim's own state on every tick a foe
  is alive. That is 20 seeds with the average bot in gauntlet waves 1-10 (`evidence/n33/foes/item1/base/kinds.md`).
  - **What it says:** every kind spends most of its life walking toward or away from Rivet (thug 76+9 %, riot 82+6 %).
    Nobody flanks (0 %), nobody uses cover (<= 4 %) and the gunner never telegraphs.
  - **Blind test (base):** from 4 s dot clips, a fresh judge named 4 of 18 clips, and 0 of 9 kinds on both of their clips
    (`evidence/n33/foes/blind/base/score.md`).
  - **Guard rail:** the average bot's damage taken in waves 1-4 has a mean of 61.9 and an sd of 22.9, so the rail is
    <= 71.2.
- **Robot thug: charge and pressure (accepted).** `d62be8ac7`, `bda2b6bcf`, `0c6238745`;
  `evidence/n33/foes/item1/sig_charge/sig_charge.md`, 10 paired seeds.
  - **Behaviour:** the thug charges straight at a Rivet it can see. A thug waiting for its turn to attack circles him
    at claw range instead of standing still.
  - **Numbers:** hold 9 -> 2 %, close+side 86 %, it fights at 4.3 m instead of 6.3 m, damage per minute unchanged, the
    bot's damage -11.7 HP (noise).
  - **What a player feels:** a pack of thugs stays on top of him and circles, so standing next to one is never safe.
- **Thug claw tell, now drawn in play.** `b56bb4c2b` and `dfe90e885`; `evidence/n33/foes/item2/tells/claw_tell.md`.
  - **Cause:** the thug card only drew its walk cell, because the claw wind-up is counted in `swing_left` and a melee
    strike never set `shot_tick`.
  - **Now:** it draws draw-back, then lock, then thrust, then recovery.
  - **Take:** `gtai-masters/n33/foes/claw_tell64_side.mp4` (64 px/m, seed 8 wave 6, main | HEAD, 15 s 1080p60).
  - **What a player feels:** a thug now winds up and rears its claw before it hits, so the hit can be seen coming and
    stepped out of.
- **Thug claw width.** The thug's claw was redrawn as a narrow forward thrust (`c03ac0335`), and its hit now matches the
  drawing (`claw.hit_half_width_m` 0.57 -> 0.25, `5657701dd`).
  - **Lab:** no unfair hits. A walk-speed sidestep started 0.25 s or more before the strike always clears it, the same
    window as the riot baton.
- **Riot cops: shield wall (accepted).** `46aff235b`, `e37cebdb6`, `401a2a031`, `4a8bfa7cd`, `a4b4c3ed3`;
  `evidence/n33/foes/item1/sig_wall/sig_wall.md`.
  - **Behaviour:** riot cops take slots in one rank across Rivet's line, 1.1 m apart, and walk forward together.
  - **Round 2 (10 paired seeds, front plate off under the signature):** in slot 75.6 % of their life, close 83 -> 66 %,
    damage per minute -5 %, life 6.75 s, the bot's waves 1-4 damage 59.9 (paired -1.8, sd 7.9). 5 of 5 bars.
  - **Take:** `gtai-masters/n33/foes/sig_wall_riot_side.mp4` (seed 9 wave 3): on the right, five shields stand in one rank
    across the street facing Rivet; on the left, a loose cluster.
  - **What a player feels:** riot cops come at him as one wall instead of one at a time.
- **SWAT pairs (numbers pass, not yet legible).** `89cbb58f9`, `62ff58c3c`, `cec0cc571`;
  `evidence/n33/foes/item1/sig_pair/sig_pair.md`.
  - **Behaviour:** SWAT pair up. One holds and fires; the other launches on its partner's shot and runs to a flank past
    Rivet, then they swap.
  - **Numbers:** flank 0.5 -> 17 %, hold+fire+cover 16 -> 26 %, walking toward or away 83 -> 45 %, damage unchanged.
- **Robot gunner plant (3 of 5 bars).** `e4c7c2d88`, `90e119705`, `6748dedc3`;
  `evidence/n33/foes/item1/sig_plant/sig_plant.md`.
  - **Behaviour:** the gunner stops, aims for 0.9 s (tell 0.3 -> 17 % of its life), fires a five-round stream that turns
    at 50 deg/s, then sidesteps.
  - **Take:** `gtai-masters/n33/foes/sig_plant_gunner_side.mp4`.
  - **What a player feels:** the gunner warns before it fires, and its stream can be outrun sideways.

## What does not

- **The SWAT pair does not read on screen.** In two takes (`sig_pair_swat_side.mp4`, `sig_pair_swat2_side.mp4`) the SWAT
  stand in a loose arc. The cause: the "run" is the SWAT's 3.4 m/s walk cap, so the mover never sprints. Round 3 gives
  the mover 1.6x speed while running (Astra b15c, queued).
- **The patrol cop's hide-and-peek never engages.** After three rounds, cover is 3 % (bar 15-35). The cop has about 7 s
  alive in the gauntlet street and never reaches a usable peek spot first
  (`evidence/n33/foes/item1/sig_peek/cause.md`). The last attempt is running (Astra b7f: the box corner on Rivet's side).
  If it misses, the patrol signature becomes "hold at cover and fire from it", and that becomes a call for the owner.
- **The thug circling is not visible in normal play.** The bot kills a thug within about 1.5 s of contact. Take 2 (seed 3
  wave 7) showed no difference. The next take uses a scripted Rivet who never attacks. No gauntlet wave has a majority of
  any one kind: thugs top out at 4 of 12.
- **Gunner misses 2 bars.** It still walks 56 % of its life (bar 50), and its damage per minute fell 32 % (noisy). Round
  2 is briefed.
- **Item 3, the cop walk.**
  - The diagonal columns missed in 10 Codex redraws and one offline leg build (slide 19-25 px, bar 4). They are parked.
  - The S/N film from b20a did not keep the cop in frame, so its slide reading of 2 px or less is not trusted. A
    re-film with a following camera is running.
- **Not built yet:** rocket trooper (briefed: a still Rivet gets a 0.35 s tell instead of 0.8 s), contractor, shield
  robot screen.
- **Not run yet:** the blind test after the signatures, and the silhouette test (item 4: the lineup must first draw all
  12 kinds).

## What blocked or slowed you (minutes)

- **Pre-commit hook on a loaded machine: ~145.** The b1 commit was killed at 20 min with a stale index lock. a2's 70-minute
  call landed nothing because of a timing flake in `tools/merge/morning_run.break.test.mjs:134`.
- **Briefs: ~60.** My allowlists missed callers (b7) and missed film framing (b20a, 31 min).
- **Gauntlet waves are mixed crowds: ~50.** The rule "film a wave where one kind is the majority" cannot be met, so two
  takes did not show their kind.
- **Side worktree: ~12.** Astra's working directory is fixed, so one call was abandoned.

## Calls for the owner

- **Riot wall front plate.** Under the wall signature, does the shield block frontal bullets?
  - At 1.0 (shipped under the signature: the shield does not cut frontal ranged damage): bot damage in waves 1-4 is 59.9,
    the cops live 6.75 s.
  - At 0.5 (half damage from the front): bot damage 88.2 (+26 HP, over the rail of 71.2), the cops live 8.5 s.
  - Clip: `gtai-masters/n33/foes/sig_wall_riot_side.mp4`.
- **The default flip:** each signature that passes its bars ships on in one flip. That flip is listed here with its
  numbers as soon as the takes are in.

## Merge notes

- `NEED director`: `project/dev/gauntlet/gauntlet.gd` declared `KNOWN_FLAGS`: append `"--foe-sig"`.
- `NEED director`: `tools/merge/morning_run.break.test.mjs:134` is a timing test that fails under load.
- `NEED fight`: `project/features/combat/react/react_link.gd:95`: a visible riot cop outside the full-rig pool skips the
  blocked reaction, so a frontal plate hit there has no feedback.

## Next steps

1. **Item 1 kinds:** b7f patrol peek (running), then b15c SWAT run, b9b gunner round 2, b22 rocket still, contractor,
   shield screen. Then the default flip, and the blind test re-run with a fresh judge.
2. **Item 2 tells:** the thug stalk take (b12d), then the sidestep takes at 64 px/m (riot baton and thug claw,
   main | HEAD), and a check of the riot baton tell in play.
3. **Item 3 walk:** the S/N re-film with the slide read on the drawn boot (b20a2, running), then even S steps if it fails.
4. **Item 4 silhouettes:** the lineup of all 12 kinds, the pack, and a judge.
5. **Item 5 cover and shooters:** mutate pins, `enemy_weapon.gd` mutate, the novice bot at 0.9.

## Builder ledger (so far)

| call | min | verdict |
|---|---|---|
| b1-kind-probe (opus) | 78 | accepted |
| a1-dot-clips (Astra) | 31 | accepted |
| b2-claw-art (opus) | 60 | accepted |
| a2-land-sweep (Astra) | 70 | bounced (hook flake, nothing landed) |
| b6-sig-frame-charge (Astra) | 1 | abandoned (cwd) |
| b4-cop-diagonals (opus) | 56 | accepted (negative result) |
| b5-sig-cause (opus, read-only) | 17 | accepted |
| b8-base-seeds (sonnet) | 49 | accepted |
| j1-blind-judge (sonnet) | 1 | accepted |
| b10a-claw-ship (sonnet) | 12 | accepted |
| a4-land-then-frame (Astra) | 72 | accepted (partial) |
| b9-sig-gunner-plant (Astra) | 60 | accepted (partial: 3/5 bars) |
| b13-cop-diag-legs (opus) | 18 | accepted (negative result) |
| b11a-silhouette-tool (sonnet) | 5 | accepted |
| b12-thug-charge (sonnet) | 63 | accepted (partial) |
| b7-sig-patrol-peek (Astra) | 2 + 37 | bounced, then accepted partial (factory not wired) |
| b12b-thug-pressure (sonnet) | 66 | accepted |
| b7c-peek-wire-measure (sonnet) | 12 | accepted (1 of 4 bars) |
| b7d-peek-cause (opus) | 20 | accepted |
| b15-sig-swat-pair (Astra) | 59 | accepted (partial: 4/6 bars, not legible) |
| b17-tell-audit (sonnet) | 48 | accepted (partial: found the missing claw tell) |
| b7e-peek-fix (Astra) | 30 | accepted (negative) |
| b19-thug-claw-tell (sonnet) | 16 | accepted |
| b19b-thug-strike-row (sonnet) | 10 | accepted |
| b19c-claw-take (sonnet) | 41 | accepted |
| b18-sig-riot-wall (Astra) | 64 | accepted (partial: difficulty) |
| b20a-cop-sn-film (sonnet) | 31 | bounced (cop out of frame) |
| b15b-swat-pair-legible (Astra) | 36 | bounced (partial: no real run) |
| b18b-riot-wall-fair (Astra) | 30 | accepted (5/5) |
| b12c-thug-retake (sonnet) | 22 | bounced (take shows nothing new) |

What I would brief differently: name every caller of a changed signature; say that the subject stays in frame and check
the first and last frame before any number; pick the take window from the track before filming; do not count on
single-kind waves in the gauntlet.
