# RTAI · CHORES2 · 2026-12-01

## Reel tests with a stale PNG

In a scratch copy of the project scripts and tables, I copied a real PNG to a fresh path, touched it, and created an empty Godot import-cache directory. The production checker reported exactly one stale source. On base commit `815fe866c`, 7 of the 19 scout and lifetime tests failed when the film stub received an import request.

Commit `2ee9d44d0` lets the tests supply a clean asset check to both scout and beat films. The default still checks the filmed tree before launch, imports stale assets and checks them again. With the same PNG still stale, all 19 reel tests passed. The separate production-path test also passed with the real checker. Its runner received only `--import` when the stale bytes survived the import.

Files changed in `tools/film/` were `film.mjs`, `kill_reel.mjs`, `kill_reel_scout.break.test.mjs` and `kill_reel_life.break.test.mjs`. The import-order test is `tools/film/film_import.test.mjs`.

A second scratch check exercised a successful import through the production asset checker. The runner wrote matching import metadata for the PNG. The call sequence was import, then film, and the still passed the film verdict.

## Warden catch audio

The combat arena emits the catcher's position and simulation tick as it sets the pin. The prologue view plays the shipped `foe_warden` cue through Mulroney's audio service. The regression test opens the play view and checks the positioned voice, the tick, a held pin, a second catch, a baton hit and a pole hit that dealt no damage. Two landed catches produced zero plays on the base and two plays with the fix. The prologue entry accepts the existing dev switch `--hit-cues=off`.

In matched 1080p60 yard recordings, the seed-7 pilot takes its first pin at tick 2,234. The 15-second baseline had a sample peak of zero. The new take has one release at 7.257 seconds, within two frames of contact, peaking at −10.81 dBFS. At 64 px/m the pole is extended from Rivet's right. Its sound now marks the moment his movement is caught.

The takes are local to this worktree under `build/chores2-scratch/`: `before/pin.mp4`, `after/pin.mp4`, `after/catch-64.png` and `frames.json`. Both films cover ticks 1,800–2,699 at 32 px/m. The older staged two-warden capture missed every catch on the base, so the comparison uses the campaign pilot in the actual yard.

The source changes are in `project/boot/prologue/prologue_combat.gd`, `project/boot/prologue/prologue_view.gd`, `project/boot/prologue/prologue_command_view.gd` and `project/boot/prologue/prologue_game.gd`. The test is `project/tests/unit/test_prologue_warden_catch.gd`. The audio choice is recorded in `docs/decisions.md`, and the file-size ratchet tightened in `tools/debt/baseline.json`.

## Verification

| Check | Result |
|---|---|
| Scout, lifetime and import-order Node tests with the stale scratch PNG | 20 passed |
| `node tools/tests/run_unit.mjs --changed=815fe866c` | 153 passed, 0 skipped |
| `node tools/lint/lint.mjs` | All 20 checks passed, including tool tests |
| `node tools/tests/run_scenarios.mjs --only=prologue_pilot` on the base and the fix | All 25 runs reached the end card. The before and after evidence files matched byte for byte |

Seed 7 in the default yard finished at tick **9,916**, with result SHA-256 `19b276925cd0708be9d741a3497adced1fd4e06447067467c279a4c5c9f117b6`. The yard used its original digest throughout.

A separate seed-7 probe opened the view and counted plays on tick 2,234. The default produced one `foe_warden` play and `--hit-cues=off` produced zero.

At commit `b0ea68448`, the mutation runner killed **1/1** valid combat mutant by deleting the signal emission. Its two view deletions failed to compile and were excluded from the score. Two compilable view faults were then planted individually in a local scratch copy. Changing the cue to `foe_shield` and deferring the connection each failed the new regression at the expected play count. That check killed **2/2** valid view faults.

Elapsed time was about 29 minutes. Both items are complete.
