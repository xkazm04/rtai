# Hostile attack audio

The register computed 4 of 12 audio passes at fc3b26793. It now computes 12 of 12. Each of the eight formerly waived kinds played its assigned sound in a recorded gauntlet encounter. The ordinary gauntlet still needs its stage audio attachment at integration.

## What plays

| Enemy | Release | Description | One-shot LUFS at cue gain |
|---|---|---|---:|
| Riot cop | foe_baton | Air cut ending in a hollow baton knock | −26.3 |
| Robot thug | foe_claw | Three close steel scratches, high to low at the tail | −23.1 |
| Shield robot | foe_shield | A low, flexing plate at the end of the shield lunge | −27.6 |
| Appliance warden | foe_warden | Two spring-loaded stops, 81 ms apart | −25.7 |
| Sentry turret | foe_turret | A 79 ms bolt tick that follows the sentry’s actual burst spacing | −28.9 |
| Rocket trooper | foe_rocket | An ignition cough opening into half a second of motor hiss | −21.5 |
| Sergeant Mulroney | shotgun | A broad, short blast. In the prologue, the pump plays between discharges. | −22.6 |
| War machine | foe_war_cannon | A low report with a descending tail lasting 540 ms | −22.3 |

U1–U2. The registered weapon list contains seven IDs. The two shove carriers share one weapon ID and get different releases from their archetypes. The melee hook reads completed swings even when Rivet dodges. A cancelled wind-up makes no release. Shield release follows the end of its lunge. Mulroney’s prologue already voiced a discharge with a pitched-down rifle sample. That hook and Rivet’s shotgun share the shotgun table row, so both get the new blast.

U3. The baton draws with a short scrape at −28.4 LUFS. The cannon charges with two rising motor harmonics at −27.0 LUFS. The cannon’s stomp has a separate tell and does not play the charge. The first take triggered the generic warning alongside the positional cues. It measured −18.6 to −17.3 LUFS, about 10 LU above them. The two positional cues now replace it. The existing tell-cues off switch restores the generic warning.

All ten source WAVs are original 44.1 kHz mono synthesis, peak-normalized to −3 dBFS and imported as QOA with trim enabled. The day generator’s ElevenLabs key was absent. Its local synthesis mode uses seeded noise and sine sweeps and requires no sample library or download. A second generation reproduced all ten SHA-256 hashes. The generator log in the masters folder records each layer’s seed, frequencies, gain, timing, envelope and output hash. The comparison used the base revision’s audio sources and cue table. No launch flag or simulation digest changed.

The source and import files are under `project/assets/audio/sfx/`. Playback and tuning are in `project/features/audio/stage_audio.gd`, `project/features/audio/tell_cues.gd` and `project/data/tables/audio_cues.json`. Generation, measurement, capture and the scoped GUT fixture are under `tools/audio/`. Provenance is in `steam/ai-provenance/2026-12.jsonl`. The gain and routing decision is recorded in `docs/decisions.md`.

## Gauntlet proof

The masters are in **C:\Users\kazda\kiro\gtai-masters\n35\audio**. Start with **street_after_32.mp4**, an uninterrupted 24-second take with the game’s stereo mix. Seed 35’s fifth wave contains a riot cop, rocket trooper, war machine and patrol cop. The expert bot used greedy picks and wheel controls. The audio service recorded nine baton releases, five launches, two cannon discharges, ten baton draws and two cannon charges. The patrol pistol, footsteps and impacts remain in the mix. **street_before_32.mp4** uses the same wave, bot and frame window.

**enemy_attacks_after_32.mp4** and **enemy_attacks_before_32.mp4** isolate the eight enemy kinds in the table order above. Each three-second chapter is a real one-enemy gauntlet wave at seed 35, with Rivet holding position. The capture fixture selects the roster and starting distance. This includes the warden and sergeant, both excluded from the stock gauntlet composer. It plays no cues itself. On the base, the four melee kinds had no release cue and the four ranged kinds played the rifle. The new mix admitted all eight distinct cues, 22 releases in total. The sentry alone went from eight admitted rifle samples to thirteen short bolt ticks.

The two shoves differ in both register and rhythm. The shield has one low plate flex, while the warden closes with a second, higher clack. The rocket hisses for 508 ms against the sentry’s 79 ms tick. The cannon follows its rising motor with a falling low tone. These descriptions come from the rendered cue timings, synthesis layers and level checks. Direct listening and a blind identification score were unavailable in this session.

| Stereo mix | Base LUFS | New LUFS | Base dBTP | New dBTP |
|---|---:|---:|---:|---:|
| Natural wave five | −16.7 | −17.6 | −3.9 | −5.6 |
| Eight isolated enemies | −18.1 | −18.7 | −3.3 | −7.5 |

Both A/B pairs have byte-identical H.264 video streams. Every 32 px/m film has 1,440 frames at 1920×1080, 60 fps and 48 kHz stereo AAC. Audio and video both start at zero and end at 24 seconds. A full-band waveform search matched the right release in all eight chapters of the final AAC track. Own-cue normalized correlations were 0.857–0.998, against 0.053–0.290 on the base. A high-frequency-weighted trial missed the shield’s low flex. The natural wave began at tick 4,587 and both arms ended at 5,935. On the base, the rocket and cannon shared seven rifle reports. The separate 64 px/m still **war_machine_64.png** shows the projectile clear of the barrel with its target ring on Rivet. **frames.json** links the comparisons. All raw AVI files were removed after encoding.

The takes can be reproduced from the worktree root after a Godot import.

```powershell
$outDir = 'C:/Users/kazda/kiro/gtai-masters/n35/audio'
node tools/audio/foe_take.mjs $outDir --kind=street
node tools/audio/foe_take.mjs $outDir --kind=street --base=fc3b26793
node tools/audio/foe_take.mjs $outDir
node tools/audio/foe_take.mjs $outDir --base=fc3b26793
node tools/audio/foe_take.mjs $outDir --kind=war_machine --ppm=64
node tools/audio/foe_take.mjs $outDir --test
python tools/audio/foe_levels.py $outDir
```

## Verification

- Full pre-commit lint passed all 20 checks. The full headless GUT run passed 5,039 tests with zero failures and two skips. The earlier changed-suite run passed 5,023 with two skips after the radio-action test passed an isolated retry.
- The dedicated audio GUT fixture passed seven tests with 41 assertions. It covers imported sounds and allegiance, skipped and repeated release frames, cancelled swings, the shield lunge, and the first and last frame of a tell. It also checks that the rocket keeps its own warning when the cannon charges.
- The repo mutation runner initially caught 15/20 attack-routing faults and 10/19 wind-up faults. One additional wind-up mutation did not compile. The lane fixture was mounted in the runner’s private test project alongside the existing enemy-round and tell suites. After expanding the fixture, exact replays caught all five remaining attack faults and seven of nine remaining wind-up faults. Final scores were **20/20 for attacks and 17/19 for wind-ups**, with zero timeouts. The two survivors let an inactive tell retain a countdown of zero. The absent entry already defaults to zero, so both versions fire on the same positive countdowns. The restored production sources passed the fixture after each replay.
- The levels tool uses the repo’s PCM decoder and FFmpeg’s EBU R128 meter. The table above measures each release at its cue gain with a 400 ms padded meter window, before distance attenuation. The ten WAVs matched their provenance hashes and import settings. The masters folder contains the full levels.json measurement and gen_log.jsonl recipes.
- No simulation code, Quest 1 script, native source or parity digest changed. The two comparison pairs retained identical video through all 1,440 frames. There are no calls for the owner.

## Register and integration

The eight waivers ready for retirement are **riot_cop/audio, robot_thug/audio, shield_robot/audio, appliance_warden/audio, sentry_turret/audio, rocket_trooper/audio, sergeant_mulroney/audio and war_machine/audio**. Each per-kind register command prints **pass** in the audio column. Its trailing text still quotes the recorded baseline waiver until the director syncs the ledger. The full command output is in register.txt in the masters folder.

- NEED director — `project/dev/gauntlet/gauntlet.gd:124`. In the visible gauntlet’s _open_view, call StageAudio.attach(self, session.stage, null, Events, run.seed) once. Both filmed arms use that attachment. The arena already does this in `project/dev/arena/arena_game.gd:92`.
- NEED director — `project/boot/prologue/prologue_combat.gd:33`. The prologue’s successful catch_pole pin is a scripted attack outside the squad shove hook. Forward a new catch to the existing prologue audio service and play foe_warden at the catcher. Mulroney’s shotgun already reaches that service in `project/boot/prologue/prologue_command_view.gd:75`.
- NEED director — sync the eight audio passes, tighten the waiver baseline and regenerate `docs/enemies/register.md` at integration. The full register check reports one issue, the stale generated page. The lane left both director-owned register files intact.

Time spent was approximately 70 minutes, including the paired captures and sequential verification runs.
