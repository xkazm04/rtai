# 10 audio-feel: week plan, 2026-12-02 to 2026-12-08

> **Director note (2026-12-01, cross-area resolution; see `../README.md`).**
> - **The hit reaction:** owner call C4 here and 06's C3 (HUD option defaults) are shown as one call on the verdict page.
>   10 tunes the feel values in `hit_tone.gd` and `hurt_feel.json`; 06 keeps the setting and `combat_overlays.gd`.
> - **Robot hit reactions** (the drawn jolt and brace) belong to 03 (CB-04). AF-04's resisted-hit cue reads the same
>   `damaged.mult` thresholds (0.5 or less is resisted).
> - **The flaky audio test** (214 records) is AF-01's. 09 does not duplicate it.

Area 10 covers music, SFX, the mix, and game feel: hit-stop, camera shake, the player's hit reaction, haptics and impact punch.
This plan was written on 2026-12-01 against `main` at `28ab137b1` and the n36 integration branch `int-n36` at `502fba491`.
The analysis was read-only. Nothing was launched in Godot. Where a number says "computed for this plan", it comes from ffprobe and ffmpeg `ebur128` run over the tracked files with a scratch script. That script is not committed; AF-09 turns it into a tool.

**Assumptions**

- **n36 lands on `main` before Day 1.** `int-n36` (not on main yet) carries the pieces this plan builds on:
  - `CombatArena.damaged(victim, amount, weapon, at, k)`
  - the red edge tone `HitTone` and `FeelCam.hurt`
  - `CombatOverlays` and `PlayerSettings.shared()`, with `hit_reaction`
  - the shooting range `dev/range/range.tscn` and the test menu `dev/test_menu/test_menu.tscn`

  Lanes A and B depend on n36. If it has not landed by Day 1 09:00, they branch from `int-n36`. Lanes C and E do not depend on it.
- **Builders cannot listen.** Every sound claim in a REPORT is a measurement. The owner's ears decide every default that is a matter of taste.
- **Builders have no API keys** (memory override of 2026-11-25). New sounds come from in-repo synthesis unless the owner picks another route (call C1).
- **Run id and paths.** "w1" below is a placeholder; the director renames it to the real run id. Branches are `w1-af-<lane>`. Masters go to `C:\Users\kazda\kiro\gtai-masters\w1\af-<lane>\`. Committed evidence goes to `evidence/w1/af-<lane>/`.

## 1. Summary

These are the five outcomes worth the week, in order of value.

### 1. Hits sound like what they hit, on the frame (AF-02, AF-04, AF-05, AF-13)

**The problem today:**

- **Body hits sound like walls.** A non-lethal round into a body plays the concrete wall tick, `projectile_end`. The shot feed only plays a body sound when a kill happened in the same frame (`project/features/audio/stage_audio.gd:84`).
- **Robots bleed.** A robot kill plays the human kill punch with a blood-spurt layer (`project/features/audio/audio_hooks.gd:119`, and `audio_cues.json` row `rivet_kill` with layer `blood_spurt` at line 400).
- **Plates and shields sound like walls too.** A round that hits a riot shield or a robot's front plate plays the same concrete tick.
- **Melee is silent until it lands.** Rivet's swings, whiffs and shield blocks make no sound. HitCues only listens to `wounded` and `kill_landed` (`hit_cues.gd:27-29`). A blocked swing arrives on `MeleeContact.blocks(arena).landed` (`project/features/player/melee_contact.gd:12`), and nothing listens to it.

**The fix:** a data-driven hit-confirm layer on n36's `damaged(victim, amount, weapon, at, k)`. It gives:

- every landed hit a material sound: flesh, metal, shield or boss;
- a resisted or effective variant (ping or bite), read from `k` with the n35 type thresholds;
- a kill layer that matches the material;
- swing, whiff, block and deflect sounds;
- fatality beats for the 31 signature kills.

**Why it matters:** this is the sound half of the three problems the owner named: impact consistency, melee hit registration and fatalities.

### 2. The player's hit reaction is finished, and safe (AF-03, AF-12)

n36 built the visual half: the red edge tone `HitTone` and the camera kick `FeelCam.hurt`, both behind the `hit_reaction` setting (`int-n36:project/features/hud/hit_tone.gd`). These parts are still missing:

- **Sound.** Rivet's only hurt cue, `player_hit`, is a flesh thud on a robot hero (`audio_cues.json` row `player_hit`, sound `impact_flesh`). It fires only for the robo-tazer (`project/features/combat/arena_projectiles.gd:134`) and the dev pit (`project/features/combat/ai/enemy_pit.gd:244`).
- **Rumble on a desktop pad.** The desktop device row has no `rumble` (`project/data/tables/devices.json:5`).
- **Tunable strength.** The strengths are hard-coded constants.
- **A safety check under sustained fire.** A blood-red edge with alpha up to 0.55 restarts on every hit. Under a 10 Hz gun that is a red-flash risk under WCAG 2.3.1. `FlashBudget` already enforces that rule for the kill beat (`project/features/fx/noir/flash_budget.gd:1-10`).

The fix: move the strengths into a data table with three presets the owner picks from, add robot hurt sounds and a hurt pulse, and add a flash-safe hold.

### 3. One mixer the whole game shares, with Rivet first (AF-01, AF-06, AF-07, AF-08)

**The problems:**

- **Five owners fight over one mix.** StageAudio, WorldAudio, the prologue, BossMusic and ServoHorn each build their own `AudioService`, with their own 24 voices and their own listener. Each new one writes every bus back to its table level (`audio_buses.gd:32`) and takes the listener (`audio_service.gd:54`).
- **The radio bus is gone.** It was removed from the mix table on 2026-11-03 (`a228bf376`), so the car radio has played unfiltered on Master ever since.
- **Enemies outrank Rivet.** Rivet's pistol cue has priority 2 and the cop's pistol has 3 (`audio_cues.json` lines 8 and 53). In 150 s of the quest-1 slice, Rivet's own kill punch was dropped 5 times (`evidence/mix/slice_q1_audio_cues.json`).
- **The first scene is nearly silent.** The prologue is the first thing a new game plays. It voices only Mulroney's shotgun, its pump and the catch pole (`project/boot/prologue/prologue_view.gd:14-27`).

**The fix:**

- one shared mixer;
- a priority-sorted limiter that never drops Rivet's cues;
- a prewarmed sound bank (`SoundBank.prewarm` exists but is never called, `sound_bank.gd:34`);
- the radio bus back;
- the prologue on StageAudio.

### 4. The mix follows AST-07 to AST-09 and has a clear order (AF-09, AF-10)

**The problems:**

- **SFX are peak-normalised, not loudness-normalised.** At their cue and bus gains, the one-shot sounds span 28.5 LU (computed for this plan).
- **The order is wrong where it matters.** The generic wind-up whine `attack_telegraphed` plays at -15.1 LUFS. Rivet's own pistol plays at -26.8 and his SMG at -30.6.
- **Loops have no loop data.** None of the 8 loop files carries it (AST-09).
- **Most WAVs import without trim.** 60 of 70 have trim off (AST-07).
- **The provenance check is a TODO.** LEG-05 promises it, but the lint does not have it (`steam/ai-provenance/README.md`).

**The fix:**

- a loudness sidecar file, the `suggestedGainDb` that AST-08 asks for;
- loudness targets per sound family, set relative to dialogue;
- the import fixes;
- an `audio-assets` lint check.

### 5. A musical direction chosen by the owner, and the plumbing to play it (AF-16, AF-18)

The game has a boss loop and three placeholder radio stations, and no other music: nothing on the title screen, in combat or while exploring.

The three radio loops were generated from prompts for three directions: night jazz, industrial synth and garage punk (prompts in `steam/ai-provenance/2026-11.jsonl`). So the owner can pick a direction on Day 1 from sound already in the build.

After the pick, the plumbing is:

- a music director with a combat-intensity estimate;
- changes that land on bar lines;
- a filter-and-gain layer that works on the one loop the build already has.

It ships behind `--music`, off until the owner rules.

## 2. Current state

### 2.1 Audio inventory (computed for this plan; read-only ffprobe and ffmpeg `ebur128`)

| Group | Files | Format | Size | Duration | Loudness per file (padded integrated, the n35 `foe_levels.py` method) |
|---|---:|---|---:|---|---|
| SFX one-shots `assets/audio/sfx/*.wav` | 70 | PCM WAV, mono 44.1 kHz, imported QOA (`compress/mode=2`) 70/70, import trim on 10/70 (only the n35 foe set) | 4.68 MB | 0.08-2.48 s | -32.4 .. -11.8 LUFS, median -21.6 (peak-normalised to -3 dBFS by `tools/audio/process.py`, not loudness-normalised) |
| SFX beds `assets/audio/sfx/*.ogg` | 9 | Ogg Vorbis mono | 0.90 MB | 3.7-23.5 s | -26.2 .. -14.3 |
| Music `assets/audio/music/*.ogg` | 4 | Ogg Vorbis mono | 0.49 MB | 59.4 s in total | -21.7 .. -19.7 (the boss loop is in `sfx/`: -22.4) |
| Voice `assets/audio/voice/*.ogg` | 23 | Ogg Vorbis mono | 2.62 MB | 271.5 s | -18.9 .. -17.9 (within 1 LU: AST-08 holds); TEMP TTS (`docs/decisions.md` 2026-11-03 audio) |
| **Total** | **106** | | **8.69 MB** | | |

- **Cue table.** `project/data/tables/audio_cues.json` has 71 cue rows built on 41 sample families, plus 14 `hits` rows.
  - `rifle_shot` voices 8 rows: 8 different guns, each at a different pitch.
  - `impact_metal` voices 6 rows and `shock_crackle` 6. The shock crackle is Rivet's tazer hurt, three of his guns, the melee zap and the ghost bolt.
  - `impact_flesh` voices 4 rows, among them Rivet's own `player_hit`.
- **Loop data (AST-09).**
  - 8 loop files carry no loop data: `engine_loop_01`, `siren_loop_01`, `crowd_roar_01`, `city_ambience_01`, `boss_loop_01` and `radio_loop_1..3`. Every `.import` has `loop=false`, `bpm=0`, `beat_count=0`.
  - Looping is switched on at runtime instead (`sound_bank.gd:43-47`, `car_radio.gd:97`).
  - Bpm values are known from the prompts: radio 85, 110 and 150 bpm; the boss loop 120.
- **Provenance (LEG-05).**
  - Status: 106 of 106 files have a provenance line whose sha256 matches. All 106 say `accepted_by: agent:audio-lane (owner review pending)`.
  - Routes: ElevenLabs sound generation 68, TTS 23, ElevenLabs music 5, local NumPy synthesis 10 (n35).
  - Gap: no check keeps the matches true. The README says "CI (TODO, the lint job)".
- **Heard by a human: nothing, as far as the record shows.**
  - The first audio lane: "Nobody has heard any of this" (`docs/day/2026-11-03/audio/REPORT.md`).
  - n7-ranged: every re-voiced gun was "measured, not listened to (call 7)" (`docs/polish/ranged.md`).
  - n35: "direct listening and a blind identification score were unavailable" (`docs/day/2026-12-01/n35-audio/REPORT.md`).

### 2.2 Effective loudness at cue and bus gain (computed for this plan)

These numbers are the file loudness plus the cue `gain_db` plus the bus `volume_db`. Pitch and distance attenuation are left out. That is fair for non-positional cues and for Rivet's own sounds, which play at distance 0.

- **Dialogue reference:** voice files at -18.4 plus the voice bus at -2 gives about **-20.4 LUFS**.
- **One-shot SFX:** they span **-40.0** (`footstep`) to **-11.5** (`car_wreck`, `blast`), a range of **28.5 LU**. The median is -23.1, inside AST-08's "3-6 LU below dialogue".

Loud:

| Cue | LUFS |
|---|---:|
| `car_wreck` | -11.5 |
| `blast` | -11.5 |
| `tazer_charge` | -14.1 |
| `ghost_slam` | -14.1 |
| `attack_telegraphed` (non-positional whine) | -15.1 |
| `crash` | -15.1 |
| `player_hit_robo_tazer` | -15.9 |
| `shot_electro` | -15.9 |

Rivet's own:

| Cue | LUFS |
|---|---:|
| `rivet_kill` | -23.3 |
| `melee_cut` | -22.1 |
| `melee_claw` | -23.0 |
| `shot` (pistol) | -26.8 |
| `shot_rivet_rifle` | -26.6 |
| `shot_smg` | -30.6 |

Body and wall hits:

| Cue | LUFS |
|---|---:|
| `hit_flesh` | -24.1 |
| `projectile_end` (concrete tick) | -36.3 |

Music and beds:

| Sound | LUFS | Note |
|---|---:|---|
| `boss_loop` | -34.4 | 14 LU under dialogue; AST-08 asks for 9-12 |
| radio stations | about -23 to -25 | on Master; only 3-5 LU under dialogue |
| `city_ambience` | -41.0 | |

Recorded mixes, from the evidence:

| Take | Integrated | True peak | Source |
|---|---:|---:|---|
| n35 gauntlet wave 5 | -17.6 LUFS | -5.6 dBTP | `docs/day/2026-12-01/n35-audio/REPORT.md` |
| quest-1 slice, 150 s | -19.5 LUFS | -2.9 dBTP | `evidence/mix/mix_levels.md` |
| riot | -20.4 LUFS | | `evidence/mix/mix_levels.md` |

AST-08 asks for -18 LUFS integrated and a -1 dBTP ceiling.

### 2.3 Buses and the mixer

| Bus | Parent | Level | Effects | Note |
|---|---|---:|---|---|
| Master | | player volume (`PlayerSettings.volume`, `player_settings.gd:87`) | HardLimiter, ceiling -1 dB (`audio_buses.gd:75-81`) | the only volume a player can set |
| sfx | Master | +3 dB | none (no compressor) | ducked -3 dB while a voice line plays |
| sfx_far | sfx | 0 | low-pass 2.5 kHz | positional sfx beyond 22 m |
| voice | Master | -2 dB | | |
| music | Master | -8 dB | | ducked -9 dB under voice |
| ui | Master | -4 dB | | |
| **radio** | **missing** | | (high-pass 320 Hz and low-pass 5.2 kHz expected, `audio_radio.json`) | removed in `a228bf376` (2026-11-03). `car_radio.gd:12` still plays on it and `car_radio.gd:102` skips its filter when the bus is missing, so the radio plays full-band on Master, outside the music level and outside the duck |

- **How the buses are built.** `AudioBuses.ensure()` builds the buses from the data file at boot. There is no `default_bus_layout.tres` (decision 2026-11-03 audio). Each call writes every bus back to its base level (`audio_buses.gd:32`).
- **Player gains are per instance.** `set_user_gain()` exists and is tested, but the gains live inside one AudioBuses instance (`audio_buses.gd:49-67`), and no setting reaches it.

### 2.4 Who plays sound (services, voices, priorities)

| Owner | Built where | Listener | What it plays |
|---|---|---|---|
| StageAudio | quest 1 (`boot/quest1_game.gd:125`); gauntlet (`dev/gauntlet/gauntlet.gd:155`); survival; arena (`dev/arena/arena_game.gd:92`); range (`int-n36:project/dev/range/range.gd:95`) | Rivet | shot feed, Events hooks, HitCues, TellCues, the bed, radio, quest voice |
| WorldAudio | the city World / bench riot (`boot/world.gd:78`) | camera focus | FX trigger sink (shot, projectile_end, death, player_hit), hooks, RiotBed |
| bare `AudioService` | prologue (`boot/prologue/prologue_view.gd:14`) | Rivet | shotgun, pump, catch pole only |
| BossMusic | act bosses (`features/bosses/boss_view.gd:48`) | never set, so (0, 0) | stinger and boss loop |
| ServoHorn | Servo boss (`features/bosses/servo/servo_horn.gd:20`) | never set | shift horn |

**How each service manages voices:**

- 24 pooled `AudioStreamPlayer2D` per service.
- At most 4 new starts per rendered frame, first come first served (`audio_service.gd:96`).
- Per-cue cooldown and max voices.
- A steal that compares cue priority only (`audio_service.gd:141`).
- Every service makes its own `AudioListener2D` current (`audio_service.gd:54`), so the last one to start wins.

**Suspected from the code, to be confirmed on Day 2 (AF-06):**

- **The listener jumps during act-boss fights.** In arena King or Servo fights, BossMusic's listener at the world origin takes over from Rivet's.
- **Boss music plays twice.** The stinger and boss loop play twice: from StageAudio's hooks on `boss_engaged` (`audio_hooks.gd:81`, raised at `combat_arena.gd:87`) and from BossMusic. BossMusic's own doc still says "the dev arena attaches no StageAudio", which n7-ranged changed (`docs/decisions.md`, 2026-11-05 audio/arena).

**Evidence of drops:**

- In 150 s of the slice, `rivet_kill` was dropped 5 times: 3 by its 6-tick cooldown and 2 because its voices were taken (`evidence/mix/slice_q1_audio_cues.json`).
- The 300-person riot played 399 cues and dropped 2,021, mostly to per-cue voice caps (`evidence/mix/riot_cues_blood.json`). That is right for crowds, but no rule protects the player's own sounds.
- The first use of each of the 79 take files loads it mid-fight: the sink costs 25 µs on average but 2,144 µs at most (`evidence/audio_cost.json`). `SoundBank.prewarm` exists and is never called.
- Pausing does not stop the sound. `Quest1Game.set_paused` (`boot/quest1_game.gd:175`) stops the world and input, but StageAudio's loops and the voice line play on under the pause card.

### 2.5 Feel systems (where they live; `features/camera/` holds only a README)

| System | File | What it does |
|---|---|---|
| CameraRig | `core/render/camera_rig.gd`, `data/tables/camera.json` | zoom modes, look-ahead; shakes by id (gunfire 1.5 px, hit 4, crash 7, explosion 10, nuke 14); hit-stops by id (slice 2, rivet_hit 3, melee_hit 4, kill 6, boss_hit 8 ticks); a 16-tick cooldown; reduced motion scales them to 0 |
| Hit-stop | `core/clock/sim_clock.gd` `hold()` | withholds wall time; every tick stays the same, so replay and parity cannot see it (decision 2026-11-03 render hit-stop) |
| HitFeel | `features/combat/hit_feel/hit_feel.gd`, `data/tables/hit_feel.json` | 12 classes (hitstop, shake, kick, flash, reaction, knockback, stagger, plate shock), 21 weapon rows, the caps. `knockback_scale`, `stagger_ticks` and `shove*` are read by the sim (`hit_link.gd:44-55`, `fight_shove.gd:57`); everything else is view only |
| FeelCam, FeelBudget | `features/combat/hit_feel/feel_cam.gd`, `feel_budget.gd` | the camera side in every `CollectCallView` (quest 1, prologue, gauntlet, survival, arena, range): kicks, shakes, stops; caps of 1 kick per tick, 3 shakes and 12 stop ticks per second, sum at most 8 px. On main it ignores hits on Rivet (`feel_cam.gd:137`); n36 adds `FeelCam.hurt` |
| MeleeFeel, MeleeWound | `features/combat/react/` | melee and ghost hits onto FeelCam via `wounded` / `kill_landed` |
| HitLink | `features/combat/hit_feel/hit_link.gd` | victim flash, drawn lean, and the sim knockback (struck) |
| Special beats | `souls/hauler_kick.gd`, `souls/kerf_glide.gd`, `combat/hit_feel/blast_lead.gd`, `core/render/plate_shock.gd`, `bosses/boss_cam.gd` | stomp shake, blink glide, nuke lead, plate shock, handheld boss camera |
| FlashBudget | `features/fx/noir/flash_budget.gd` | WCAG 2.3.1: at most 3 flashes in any second; a flashes-off mode |
| Impact visuals | `fx/muzzle_pop.gd`, `combat/hit_feel/type_sparks.gd`, `spark_body.gd`, `combat/kills/*` | the visual half of every impact |
| DeathVeil | `boot/collect_call/view/death_veil.gd` | ink veil on Rivet's death |
| HandheldRumble | `core/platform/handheld_rumble.gd`, `data/tables/devices.json` | pad pulses from Events plus reads of `hurt_tick`; only on device rows that set `rumble`, all of them handheld (desktop: none) |
| HitTone, CombatOverlays (n36, `int-n36`) | `features/hud/hit_tone.gd`, `combat_overlays.gd` | the red edge tone on Rivet's hp loss; mounts the tone, enemy bars and damage numbers |

### 2.6 What makes a sound today (by this plan's reading of the code; AF-19 recounts it on Day 1)

"F" marks an event that happens often in play.

| Event | F | Today | Where it comes from |
|---|---|---|---|
| Rivet footstep | F | yes (one surface; servo whine 12 % of steps) | `audio_hooks.gd` |
| Rivet melee swing start | F | **silent** | none |
| Rivet melee hit, non-lethal | F | yes, family cue | HitCues |
| Rivet melee whiff | F | **silent** | none |
| Rivet swing blocked by a shield | F | **silent** | `MeleeContact.blocks().landed`, no listener |
| Rivet gun shot | F | yes, own cue per gun | `weapons.json` `shot_cue`, StageAudio |
| Rivet round into a body, non-lethal | F | **wrong**: concrete wall tick | `stage_audio.gd:84` |
| Rivet round into a robot or plate | F | **wrong**: concrete tick, or flesh on a kill frame | `stage_audio.gd:84` |
| Rivet kill, human | F | yes (kill punch plus blood) | `audio_hooks.gd:119` |
| Rivet kill, robot | F | **wrong**: blood layer | `audio_hooks.gd:119` |
| Reload / dry fire / weapon switch / pickup | F | **silent** | none |
| Dash or roll; vault | F / rare | **silent** | none |
| Electro charge-up | F | yes | `stage_audio.gd` |
| Molotov throw | F | partial (servo whine) | ranged audit |
| Plasma sword deflect | F | **silent** | `deflected`, camera only |
| Ghost transform in / out | F | **silent** | none |
| Ghost attacks: tells, hits, whiffs | F | yes | TellCues, HitCues |
| Refused ghost press | rare | **silent** (the chip shakes) | decision 2026-11-26 refusal cue |
| Signature kill beats (31 kills) | rare | **silent** beyond the generic punch | none |
| Rivet hurt by any weapon | F | **silent** (tazer: flesh thud plus crackle; the round: the concrete tick) | `arena_projectiles.gd:134` |
| Rivet low hp; death; respawn | rare | **silent** | none |
| Incoming near miss | F | **silent** | none |
| Enemy ranged tell (n36 glint) | F | **silent** | `int-n36` `RangedTell` |
| Enemy shots and melee releases (12 kinds) | F | yes (n35) | StageAudio |
| Enemy wind-ups (baton, cannon, generic) | F | yes | TellCues, hooks |
| City bed, crowd panic and roar | F | yes | loops, RiotBed |
| Cars: crash, metal, wreck, screech, horn, engine, siren | | yes (one engine loop) | VehicleCues, hooks |
| Payphone ringing | rare | **silent** (a drawn bell) | `prologue_view.gd` |
| Menu focus, confirm, back | F | **silent** (cues exist, nothing wired) | none |
| Pause | F | **wrong**: sound plays on | `quest1_game.gd:175` |
| Wave start / wave cleared | F | yes / **silent** | hooks |
| Cash, contract start and complete | | yes | hooks |
| Title, explore and combat music | | **none** | |
| Boss music | | yes (loop plus stinger) | hooks, BossMusic |

**Frequent events:** 11 of 31 have a correct sound, 1 is partial, 4 are wrong (counting pause, where the sound plays on) and 15 are silent. The reload / dry fire / switch / pickup row counts as four events.

### 2.7 The player's hit today

**On main:**

- A foe's round on Rivet moves nothing. FeelCam skips Rivet (`feel_cam.gd:137`).
- `player_hit` is not raised, because `CombatArena.damage` raises nothing for Rivet (`combat_arena.gd:188,195`). The only sound is the round's concrete end tick.
- Rumble comes only on handheld rows, through a per-frame read of `hurt_tick` (`boot/collect_call/view/hud_feed.gd:99`, `handheld_rumble.gd:85`).

**On int-n36** (decision n36 hudfx U2):

- The red edge tone: up in 2 ticks, out over 21. Peak alpha is 0.22 + 1.5 x the share of max hp lost, capped at 0.55.
- The camera kick: 2.5 + 40 x the share px, capped at 7, over 9 ticks. A hit of 15 % or more also plays the `hit` shake.
- The `hit_reaction` setting (default on) and the `--hud-fx=off` before.
- All values are constants. There is still no sound and no desktop pulse, and nobody has checked it under sustained fire.

### 2.8 Tools and tests that already exist

- **`tools/audio/`:**
  - `gen_sfx.py`: ElevenLabs, needs a key, not set.
  - `foe_sfx.py`: seeded NumPy synthesis, used by n35.
  - `process.py`: trim, peak and QC.
  - `foe_levels.py`: EBU R128 at cue gain.
  - `foe_take.mjs`: takes with sound.
  - `mix_intelligibility.py` and `stt_check.py`: a local Whisper.
  - `pan_check.py`, `env_check.py`, `provenance.py`, `voice_lengths.py`, `split_steps.py`.
- **Takes drop the sound in the shared tool.** `tools/fight_n33/gauntlet_take.mjs:59` runs with `--audio-driver Dummy` and line 65 encodes with `-an`.
- **Dev scenes:** `dev/audio/audio_beat`, `audio_riot`, `audio_pan`, `line_timeline`.
- **Tests:**
  - `test_audio`, `test_audio_hooks`, `test_audio_driving`
  - `test_hit_cues`, `test_tell_cues`
  - `test_feel_cam` (plus `_ignite`, `_spin`, `_wound_hold`, `_quest_rifle`)
  - `test_hit_feel`, `test_melee_feel`, `test_live_feel`, `test_camera_rig`, `test_handheld_rumble`
  - n36: `test_hit_tone`, `test_hudfx`
- **The worst flake in the repo is ours.** `test_audio_driving.gd:63` has 214 records in `%LOCALAPPDATA%/gtai/flakes.jsonl` since 2026-11-18. The next worst has 10.

### 2.9 Gaps, ranked

| # | Gap | Evidence | Items |
|---:|---|---|---|
| 1 | Hits do not sound like what they hit; melee swings, whiffs and blocks are silent; kills on robots bleed | 2.6; `stage_audio.gd:84`; `hit_cues.gd:27`; the owner's complaints (2026-11-25) | AF-02, AF-04, AF-05 |
| 2 | The player's hit reaction has no sound and no desktop rumble, uses fixed strengths, and its flash safety is unmeasured | 2.7; `flash_budget.gd` | AF-03, AF-12 |
| 3 | The first scene of a new game is nearly silent; sound plays on under pause | `prologue_view.gd:14`; `quest1_game.gd:175` | AF-07, AF-06 |
| 4 | Services fight over buses and the listener; radio bus missing; Rivet's cues can be dropped; samples load mid-fight | 2.3, 2.4 | AF-01, AF-06, AF-08 |
| 5 | No loudness pipeline; the hierarchy is inverted; loops lack loop data; trim off; provenance unenforced | 2.1, 2.2 | AF-09, AF-10 |
| 6 | Fatalities have no sound of their own | 31 rows in `signature_kills.json`; `signature_kills.gd:10` | AF-13 |
| 7 | 15 frequent events are silent: actions, states, threats, menus | 2.6 | AF-14, AF-15, AF-18, AF-19 |
| 8 | No music direction; no title, combat or explore music | 2.1 | AF-16, AF-18 |
| 9 | Nobody has heard anything; 41 samples behind 71 rows | 2.1 | AF-11, AF-17, the owner's listening page |
| 10 | The repo's worst flaky test is in audio | 2.8 | AF-01 |

## 3. Work items

**Conventions used in every item:**

- **Size** is in builder hours.
- **"Before"** is the flag value, or the data value, that restores today's behaviour from the same build.
- **View-only.** Every item reads the game and writes nothing the sim reads. Scenario digests, replays and parity must not move.

### AF-01 Day-1 plumbing: radio bus, the worst flaky test, a prewarmed bank, cue packs, and a stage hook

Lane C, Day 1, 6 h, no dependency. This is the small, verifiable item that lands on Day 1.

**Why.** Each part fixes a measured defect or removes a merge conflict:

- The radio has been unfiltered on Master since `a228bf376`.
- The flaky test has 214 records and re-runs in every lane's `--changed`.
- 79 take files load cold on their first cue. The sink peaks at 2.1 ms against a 25 µs average.
- This week five lanes add cues and stage hooks. One shared `audio_cues.json` and one shared `StageAudio.attach` would conflict at every merge.

**Change.**

- **Radio bus.** Add a `radio` row to `data/tables/audio_mix.json`, with parent `music` and 0 dB.
  - Before: the row removed.
- **Flaky test.** Find the cause of `test_the_radio_action_changes_the_station_only_while_driving` (`tests/unit/test_audio_driving.gd:63`) and fix it.
  - Suspects: InputMap state shared with `PlayerActions.install()`, the `radio_next` row, or a stations read.
  - Tools: `node tools/tests/flakes.mjs report` and isolated reruns.
  - No retries, no skips.
- **Prewarm.** `StageAudio.attach` and `WorldAudio.attach` call `service.bank.prewarm(service.tables.cues)` once and log the count and the ms.
  - Before: `--audio-prewarm=off`.
- **Cue packs.** Add the folder `data/tables/audio_cue_packs/<pack>.json`.
  - Every pack obeys the `audio_cues` schema, through one `LANE_TABLE_DIRS` line in `tools/lint/lint.mjs:126` (the precedent is `arena_stations` and `card_sets`).
  - `AudioTables.shipped()` loads the base table, then every pack.
  - A duplicate id logs `Log.error`, and a unit test fails.
  - Seed four empty packs: `impact`, `player`, `ui`, `music`.
- **Stage hook.** New `features/audio/stage_audio_parts.gd` with three empty static functions: `attach_impact(a)`, `attach_player(a)` and `attach_music(a)`.
  - `StageAudio.attach` calls all three.
  - Lanes A, B and D each fill only their own function, so their merges never touch the same lines.
- **Registry.** New `data/tables/audio_events.json` plus its schema `gtai.audio-events/1`. It holds every event from 2.6: `id`, `source`, `cue`, `frequency`, `area`, `status`.
  - It includes this week's planned cue names. Those names are the contract lanes A, B, D and E build to (the list is in AF-11).

**Acceptance.**

- Unit: `radio` exists, its parent is `music`, it has a 320 Hz high-pass and a 5.2 kHz low-pass, and a `CarRadio` player resolves to it.
- The radio test passes 100 isolated reruns and three full-suite runs, with no new flake record.
- Prewarm: all 79 take files are loaded before the first stage tick, and a 60 s quest-1 bot run logs 0 bank loads after tick 0. The added load time is logged; expect under 300 ms, spent behind the loading card, not on the menu's cold start (section 20).
- A pack row plays exactly like a base row, and a duplicate id fails.
- The registry is schema-valid, and every `wired` row names an existing cue.

**Tests.**

- Extend `test_audio.gd` (packs inside `test_every_cue_has_its_files`) and `test_audio_driving.gd`.
- New: `test_audio_packs.gd`, `test_audio_events.gd`.

**Risk and rollback.** Prewarm memory is about 1 MB of QOA. Rollback is the flag and the data row.

### AF-02 The impact matrix: measure every hit's sound, camera, stop, rumble and reaction together

Lane A, Day 1 for the baseline and Day 5 for the after-run, 6 + 2 h. Needs n36: the range and `damaged`.

**Why.** The owner's three complaints need a number before and after.

- The November polish audits scored sound separately (`docs/polish/melee.md`, `docs/polish/ranged.md`). Melee sound was 1 everywhere until n7-melee reused the bank.
- Nothing measures all the channels of one hit at the same moment.

**Change.** A headless dev probe, `project/dev/audio/impact_matrix.gd` with its `.tscn` and a declared `KNOWN_FLAGS`, plus `tools/audio/impact_matrix.mjs`.

**Where it runs.**

- On the n36 shooting range: all 12 enemy kinds stand pinned as real squad bodies (`dev/range/range.gd`, `RangeSquad`).
- Where the range cannot stage a case (a boss, Rivet as the victim), in the arena pit: `dev/arena/arena.tscn -- --bot=gunplay --lone`, `--boss=king`.

**What it scripts.** Rivet lands hits with every wheel weapon: the 14 table guns, plus claw, katana, plasma sword, electro baton and chainsaw. Each weapon hits each victim: patrol cop, riot cop front, SWAT, robot thug, shield robot front, sentry front, war machine, boss. Every enemy weapon also hits Rivet.

**What it logs per landed hit.** Each hit is keyed by its tick on `damaged`, `kill_landed`, `MeleeContact.blocks().landed` or `deflected`. For each it records:

- the cue ids started on that tick plus or minus 1 (a diff of `AudioService.played`, or the AF-08 cue log once it lands);
- what FeelCam started: kick, shake, hold ticks (`clock.held()`), budget refusals;
- the victim flash (`HitFeel.flash`);
- the reaction start tick where a public read exists (otherwise "n/a", plus a REQUEST to the react owner; ReactLink stays untouched);
- the rumble pulses, from a forced live `HandheldRumble` (`by_kind` diff);
- material correctness: robot means a metal family, human means flesh, a plate or shield means shield, a blocked swing means block.

**Output.** `evidence/w1/af-impact/impact_matrix_<label>.{json,md}`, one row per cell. Each row gives:

- the coverage of each channel;
- the cue ids;
- the latency in ticks;
- the kills that held a stop, and the kills without one, with the reason (cooldown, budget, reduced motion).

**Acceptance (Day 1).**

- Runs headless in under 10 minutes.
- Two runs give identical JSON.
- Covers at least 19 weapons x 8 victims, plus 12 enemy weapons x Rivet.
- What the code predicts is listed as a prediction until the table confirms it:
  - ranged non-lethal body hits play `projectile_end`;
  - robot kills play `blood_spurt`;
  - blocks are silent;
  - Rivet hit: on main only the concrete tick; on n36 the tone and kick, but no sound.

**Acceptance (Day 5).** The matrix re-runs on the lane head, and the table shows the AF-04 and AF-05 bars.

**Tests.** `test_impact_matrix_rules.gd` for the cue-to-material classifier and the latency maths.

**Risk and rollback.** A dummy that a weapon cannot reach is reported per cell. It is dev only.

### AF-03 Finish the player's hit reaction: sound, rumble, a flash-safe tone, a strength the owner picks

Lane B, Days 1-3, 9 h. Needs n36. The sound needs AF-01's stage hook and lane E's Day-1 sounds; until those land it uses bank placeholders.

**Why.** It is the owner's ask (n35 verdict, the last line of `docs/decisions.md`), and section 2.7 lists what is missing:

- no sound;
- no desktop pulse;
- fixed strengths;
- no check under sustained fire.

HitTone restarts "at the stronger of the two" on every hit (`int-n36:project/features/hud/hit_tone.gd`), so a sentry or a Gatling foe can re-raise a blood-red edge several times a second.

**Change: data.** New `data/tables/hurt_feel.json` plus its schema `gtai.hurt-feel/1`. It holds:

- presets `subtle`, `medium`, `strong` and `n36`. `n36` holds today's constants: the exact before. Each preset sets:
  - tone: peak minimum, maximum and per-hp share; rise and fade ticks;
  - kick: px minimum, maximum and per-hp share; ticks;
  - the shake id and the share that triggers it;
- a flash-safe hold: a re-hit within `hold_ticks` keeps the tone at or above `hold_floor` x the peak instead of dipping and re-rising, and the tone rises at most `max_rises_per_s` = 2 times a second;
- `side_bias`: 0 is an even ring; up to 0.6 makes the edge facing the blow stronger, so the tone also shows direction. The director sets this value;
- the hurt cue by share: `rivet_hurt_light` below `heavy_share` = 0.12, `rivet_hurt_heavy` above;
- the hurt pulses (consumed by AF-12);
- `preset`: the owner's pick (C4).

**Change: code.**

- `HitTone` and `FeelCam.hurt` read the table. Their constants become the `n36` preset.
- `HurtCues` (`features/audio/hurt_cues.gd`), attached in `StageAudioParts.attach_player`. On `damaged` with `victim == rivet` it plays:
  - the hurt cue, non-positional, with a priority above every enemy cue;
  - the weapon's own layer where one exists (the tazer crackle).
- `AudioHooks._on_player_hit` (`audio_hooks.gd:125`) no longer plays the flesh `player_hit` while the reaction is on.
- The round that hit Rivet stops also playing the concrete tick. This is a rule shared with AF-04: lane A implements it in StageAudio.

**Flag.** `--hurt-feel=off|subtle|medium|strong|n36`.

- `off` means no reaction: main as it was before n36. `n36` reproduces n36's look.
- The default is the owner's pick, else `n36`.
- How it combines with existing switches:
  - `--hud-fx=off` still hides the tone.
  - Reduced motion drops the kick and shake; the tone and the sound stay.
  - The `FlashBudget` flashes-off mode draws the tone as a steady edge that only grows and never pulses.

**Acceptance.**

- **Coverage:** in a scripted take (gauntlet seed 35, Rivet standing in wave 2, 20 s), every hp loss of Rivet's starts the tone, the kick (except under reduced motion), the hurt cue and the pulse (pad mocked) within 1 frame. Target 100 %.
- **Flash safety:** sustained-fire takes on a standing Rivet, 10 s each at 32 px/m: a sentry burst and a Gatling foe.
  - Measured by `tools/audio/flash_meter.py`, which extends n36's `evidence/n36/hudfx/tone_measure.py`:
    - a general flash is a pair of opposing changes of 10 % or more in relative luminance;
    - a red flash is a pair of opposing changes in the saturated-red share of the edge band.
  - Bar: at most 3 flashes in every 1-second window, for every preset. The `n36` preset's count is reported as the before.
- **Presets:** `subtle` peaks at alpha 0.30 or less, with a kick of 4 px or less. `strong` is at least n36's strength.
- **Takes for the owner (C4), with sound, same seed and ticks:** `hurt_{subtle,medium,strong,n36}_32.mp4`. Also `hurt_sustained_32.mp4`, with the meter's per-second counts in `frames.json`.

**Tests.** Unit tests for:

- the preset loader and its fallback;
- the hold (no dip below the floor inside `hold_ticks`);
- the rise cap;
- share to cue;
- the tazer dedupe;
- reduced motion;
- flashes-off.

**Risk and rollback.**

- The reel and look gates will see the tone wherever Rivet is hurt. That is expected; film it before and after.
- Rollback: `--hurt-feel=n36` or `=off`.

### AF-04 Hit confirm: every landed hit sounds like what it hit

Lane A, Days 2-3, 10 h. Needs AF-01's packs and n36's `damaged`. Lane E's sounds replace bank placeholders as they land.

**Why.** Section 1, outcome 1; section 2.6.

**Change: a new class.** `features/audio/impact/hit_confirm.gd` (`HitConfirm`, view only), attached in `StageAudioParts.attach_impact`. It makes one record per landed hit.

**Its inputs:**

- `damaged(victim, amount, weapon, at, k)`; a hit is lethal when the victim is dead after it;
- `MeleeContact.blocks(arena).landed`: a blocked swing, with no damage;
- `CombatArena.deflected`: the plasma sword's bat.

**How it classifies a hit:**

- **Material.**
  - A robot (`Fighter.machine`, or a non-human `body_class`) is metal.
  - A human is flesh.
  - A boss is heavy.
  - A block is shield.
- **Read** (the n35 type thresholds, as in `TypeSparks` and `TypeHint`).
  - `k <= 0.5` is resisted: a ping.
  - `k >= 1.5` is effective: a bite.
  - Anything else is normal.
- **Class.** It comes from `WeaponSpec.hit_class`. The melee ids map to `melee`.

**Its table.** New `data/tables/hit_confirm.json` plus its schema `gtai.hit-confirm/1`. It maps `class x material x read` to a cue, and holds:

- a `kill_layer` per material;
- dry variants for `--gore=reduced` (`SignatureKillTable.gore_from_args`);
- a per-class `melee_layer`. For melee it is `none`, so a claw hit keeps HitCues' weapon cue and gets no second metal sound.

**What it plays.** One impact cue per hit, at the victim, with Rivet's hits at high priority.

**Change: existing code.**

- **StageAudio.** A shot that ends within 1.5 m of a hit confirmed on the same tick plays no end tick. That includes a round that hit Rivet. Walls and range ends keep `projectile_end`, and blast `end_cue`s stay (`stage_audio.gd:82-90`).
- **Kill layers.** The material kill layer replaces `rivet_kill`'s blood layer on robots and bosses. Humans keep the punch, and its dry variant under `--gore=reduced`.
- **Cue rows.** They go in the `impact` pack. Until lane E's files land, they use bank placeholders:
  - metal is `impact_metal` at pitch 0.8 to 1.2;
  - shield is `impact_metal` at 1.6;
  - flesh is `impact_flesh`.

**Flag.** `--hit-confirm=off` is the before.

**Acceptance (impact matrix, before against after).**

- In every cell, every landed hit plays exactly one impact cue of its victim's material within plus or minus 1 tick. For melee, the HitCues weapon cue counts. Target 100 % of cells.
- 0 body hits play `projectile_end`. 0 robot or boss hits play a blood cue. 0 human hits play the robot kill layer.
- Typed hits on robots: resisted plays the ping and effective plays the bite in at least 95 % of the hits that cross a threshold.
- At most 3 cue starts per hit, and at most 2 per round of a Gatling stream.
- Take `impact_ab_32.mp4`: range dummies, before and after, with sound, 8 chapters of 3 s each:
  1. pistol on a patrol cop;
  2. pistol on a robot thug;
  3. pistol on a riot cop's front;
  4. plasma rifle on the shield robot's front;
  5. plasma rifle on the shield robot's back;
  6. Gatling on the war machine;
  7. claw on a robot thug;
  8. a rocket kill.
  `frames.json` carries each chapter's cue log.
- Mutation on `hit_confirm.gd`: at least 80 % killed.

**Tests.** `test_hit_confirm.gd` covers: material, read, class, dedupe, gore, kill layers, and the shot end inside 1.5 m.

**Risk and rollback.**

- Risk: double sounds where HitCues already plays. The `melee_layer` rule prevents that.
- The riot's FX sink path is untouched.
- Rollback: the flag.

### AF-05 Melee registration you can hear: swing, whiff, block, deflect

Lane A, Day 3, 7 h. Needs AF-04's pack and lane E's Day-2 swing sounds.

**Why.** The owner named melee hit registration as a problem.

- A swing is silent until it lands (`hit_cues.gd:42`).
- So a whiff, a block, and a hit the player expected but did not get all sound the same: nothing.
- `PlayerMelee` already counts what a view needs: `starts`, `landed`, `whiffs`, `deflects` (`features/player/player_melee.gd:23-29`, reached through `stage.pilot.melee`).

**Change: a new class.** `features/audio/impact/swing_cues.gd` (`SwingCues`, view only), attached in `attach_impact`.

**What it plays:**

- **Swing.** On a rise of `starts`, the weapon family's swing:
  - claw: `swing_claw`;
  - katana: `swing_blade`;
  - plasma sword: `swing_plasma`;
  - electro baton: `swing_baton`;
  - chainsaw: `swing_saw`.
- **Timing.** The swing is scheduled so its loudness peak lands on the strike's active tick: the start tick, plus the weapon's windup ticks from `melee_weapons.json`, minus the sample's `peak_ms` (a field on the pack row).
- **Combo.** Each step of a combo raises the pitch one notch.
- **Block.** A block plays `block_clank` at the victim.
- **Deflect.** A deflect plays `deflect_ping` at the blade.
- **Whiff.** A whiff adds nothing; the swing alone is the whiff.

**Flag.** `--swing-cues=off`.

**Acceptance.** Scripted on range dummies: claw combo, katana, electro baton and chainsaw, each on a riot cop's front, on a patrol cop and on air.

- Swings started = `starts`: 100 %.
- Block cues = block events. Deflect cues = `deflects`.
- On the rendered take, the swing's measured loudness peak falls within plus or minus 2 frames of the active tick. Measured with `tools/audio/onsets.py` against the cue log.
- A blind numeric judge sorts 10 shuffled clips into hit, whiff and block, at least 8 of 10 right. The judge is a subagent using the n32 method (`evidence/n32-melee/01-rounds/blind-sound/`).
- Take `melee_registration_32.mp4`, before and after.

**Tests.** `test_swing_cues.gd`:

- count rises;
- timing maths;
- combo pitch;
- block and deflect routing;
- no cue when no swing starts.

**Rollback.** The flag.

### AF-06 One mixer, one listener, one boss score, and a pause

Lane C, Day 2, 6 h. After AF-01.

**Why.** Section 2.4 lists five owners of `AudioService`. Music (AF-16), the per-bus sliders that lane 06 will add, and pause all need one owner of the mix.

**Change.**

- **A static mixer.** New `features/audio/audio_mix.gd`, a static class `AudioMix`. It holds:
  - the player's gain per bus;
  - the duck owner;
  - a pause snapshot.
- **No more resets.** `AudioBuses.ensure()` re-applies base + user + duck instead of the base level alone.
- **One listener.** The first service to register becomes `AudioService.primary` and owns the listener.
- **Boss music through the primary.** BossMusic and ServoHorn play through the primary service when one exists. They build their own service only in a dev scene that has none.
- **One boss score.** StageAudio's hooks leave the boss loop and the stinger to BossMusic whenever a BossMusic is attached.
- **Pause.** `AudioMix.pause(on)` pauses the loops and the voice line and ducks `sfx` to silence over 0.1 s. The same call restores them.
  - Called from `Quest1Game.set_paused` (`boot/quest1_game.gd:175`; one line, in C's write set) and from the test menu's pause path.
- **API for lane 06.** `AudioMix.set_user_gain(bus, linear)` for `music`, `sfx`, `voice` and `ui`.

**Flag.** `--one-mixer=off`.

**Acceptance.**

- **Unit tests:**
  - with two services in one tree, after 10 frames the bus levels equal the primary's base + user + duck;
  - only the primary's listener is current;
  - a user gain set before a second service attaches survives it;
  - BossMusic through the primary plays one stinger and one boss loop on engage, and stops on defeat (cue counters);
  - pause stops loops and voice within 1 frame and restores them.
- **Take** `king_fight_audio_ab.mp4`: the arena with `--boss=king`, 20 s. It confirms or refutes the two suspicions in 2.4:
  - the left-right level spread (`tools/audio/pan_check.py` method) and the cue log show the listener on Rivet;
  - one stinger plays, not two.

**Rollback.** The flag.

### AF-07 The prologue sounds like the game

Lane B, Day 2, 4 h. After AF-01's stage hook.

**Why.** From the main menu, Start opens the prologue first (`boot/new_game_path.gd`). Its view builds a bare service that only voices three sounds (`prologue_view.gd:14-27`, `prologue_command_view.gd:66-73`):

- Mulroney's shotgun;
- its pump;
- the catch pole.

There are:

- no shots from Rivet or from the squad;
- no hits;
- no steps;
- no ambient bed;
- no hurt sound.

**Change.**

- `PrologueView.attach_audio` attaches a `StageAudio` and returns its service, so the shotgun, pump and catch-pole hooks keep working. This works because `PrologueStage` extends `ArenaStage`, which extends `CollectCallStage`. The prologue therefore gets everything else: the shot feed, HitCues, TellCues, the hooks, steps, the bed, and lanes A and B's parts.
- Mulroney's shot is deduplicated, so each discharge (`shot_ticks`) plays exactly one report: the command view's report or the shot feed's, not both.

**Flag.** `--prologue-audio=off` gives back the bare service.

**Acceptance.** A prologue take: seed 7, 60 s through beat two. It shows:

- a cue count above 0 for Rivet's shots, the squad's shots, body hits, steps and the bed;
- exactly one `shotgun` per discharge;
- no SCRIPT ERROR;
- the take `prologue_audio_ab.mp4`.

**Risk.** The prologue belongs to area 01. This item touches one function of it.

### AF-08 A voice limiter that puts Rivet first

Lane C, Day 3, 7 h. After AF-06.

**Why.** Section 2.4:

- starts are first come, first served;
- the steal compares only cue priority;
- Rivet's shot (priority 2) ranks below a cop's (priority 3);
- Rivet's kill punch was dropped 2 times in the slice because its voices were taken.

**Change: a new class.** `features/audio/voice_limiter.gd` (`VoiceLimiter`).

- **Queue.** It queues the cue requests of a frame and flushes them once per frame. The service's `process_priority` puts the flush after the world and the views, so it adds no latency.
- **Order of the flush:**
  1. owner: Rivet's own cues first, then cues aimed at Rivet, then the rest;
  2. cue priority;
  3. distance.
- **Limits.** At most `starts_per_frame` new starts (data, default 6), and a global `voices_max` across the mixer (data, default 32).
- **Steal rule.** A Rivet-owned cue may steal any voice that is not Rivet's.
- **Owner argument.** Callers pass the owner as an optional argument. StageAudio knows `from_rivet`, and HitConfirm knows the attacker.
- **Debug cue log.** A log of tick, id, owner, position and outcome, used by AF-02 and the takes.

**Flag.** `--voice-sort=off` gives back today's behaviour.

**Acceptance.** Measured on `dev/audio/audio_riot.tscn` (30 s) and on the gauntlet wave-5 take:

- Rivet-owned drops: 0 (from `dropped`).
- Concurrent voices: 32 or fewer in every frame.
- New starts: 6 or fewer per frame.
- `AudioService.process_us`: mean 100 µs or less, p99 500 µs or less. These are headless runs; say whether the machine was busy.
- Latency from request to start: 0 frames for 99 % of cues.
- Unit tests:
  - 30 requests in one frame start the 6 best;
  - a cop's round never steals Rivet's shot;
  - the budget holds across services.

**Rollback.** The flag.

### AF-09 Loudness pipeline and the audio-assets check (AST-07, AST-08, AST-09, LEG-05)

Lane C, Days 3-4, 12 h. After AF-01.

**Why.** Row 18 of STANDARDS section 21 asks for an "Ogg path, LUFS pipeline". The Ogg path exists. The LUFS pipeline does not (2.1, 2.2):

- loudness is not normalised;
- there is no sidecar;
- there is no loop data;
- trim is off on most WAVs;
- the provenance check is still a TODO.

**Change.**

- **Measuring tool.** `tools/audio/loudness.py`, using ffmpeg `ebur128` with the padded 0.4 s method of `foe_levels.py`. For each file it records:
  - sha256 and duration;
  - integrated loudness, maximum momentary loudness, true peak;
  - the class, taken from the cue or pack row, or from the folder;
  - `suggested_gain_db` to its class reference.

  It writes `data/tables/audio_loudness.json` (schema `gtai.audio-loudness/1`). The file is generated. On a merge conflict, re-run `--write` instead of merging by hand.
- **Playback.** `AudioService` plays at `suggested_gain_db` plus the cue's `gain_db`, which becomes a trim. This runs under `--loudness=on`. `--loudness=off` is today: the raw `gain_db`.
- **Class references.** `audio_mix.json` gets `loudness_classes`; the values are in AF-10.
- **Import fixes.**
  - `edit/trim=true` on the 60 WAVs that have it off.
  - `loop=true` on the 8 loop Oggs.
  - `bpm` and `beat_count` on the music loops: 85, 110 and 150 bpm for the radio and 120 for the boss loop.
  - `tools/audio/loop_seam.py` checks each loop seam offline.
- **Lint check.** `audio-assets`: `tools/lint/audio_assets.mjs`, its test, and the registration lines in `lint.mjs`. It is cheap enough for pre-commit. Every tracked `.wav` and `.ogg` must have:
  - a provenance line with its current sha256 (this closes LEG-05 for audio);
  - a loudness row with its sha256;
  - for a WAV: 3 s or less, mono, QOA, trim on;
  - for an Ogg: longer than 3 s;
  - loop data, if any loop cue plays it.

**Acceptance.**

- The check passes on the lane head, and it fails on a planted bad fixture.
- `loudness.py --write` run twice gives identical output.
- All 8 loop seams pass. At the seam there is no step louder than -40 dBFS, and the spectral flux is at or below the file's own p95.
- The 23 voice lines stay within 1 LU of each other (AST-08).
- Mix takes: `dock9_mix_ab.mp4` (quest 1, Dock 9, 30 s) and `wave5_mix_ab.mp4` (gauntlet seed 35, wave 5, the n35 window). Both at -18 plus or minus 2 LUFS integrated and -1.0 dBTP or below. On the opening take, `mix_intelligibility.py` must score no worse than the before.

**Rollback.** `--loudness=off`. The import parameters are data.

### AF-10 A player-centric hierarchy

Lane C, Day 5, 5 h. After AF-09.

**Why.** The order is inverted today. A non-positional wind-up whine plays 11.7 LU louder than Rivet's pistol (2.2).

**Change: family targets.**

- Each target is set relative to the dialogue level D (about -20 LUFS) and measured at cue and bus gain.
- Each cue row names its `family` in a new optional column.
- The tolerance is plus or minus 2 LU. The director tunes the numbers and the owner listens.

| Family | Target (padded integrated) | Today, for example |
|---|---|---|
| Rivet's hit and kill confirm | D - 3 (-23) | `rivet_kill` -23.3, `melee_claw` -23.0 |
| Rivet's shots | D - 4 (-24) | `shot` -26.8, `shot_smg` -30.6, `shot_electro` -15.9 |
| Threats to Rivet: his hurt, tells, near misses | D - 5 (-25) | `attack_telegraphed` -15.1, `tazer_charge` -14.1 |
| Enemy shots and attacks | D - 6 (-26) | `shot_cop_pistol` -29.8, `foe_rocket` -19.7 |
| World one-shots | D - 7 (-27) | `crash` -15.1, `horn` -18.1 |
| Rare peaks: blasts, wrecks, the boss stinger | at most D - 1 (-21) | `car_wreck`, `blast` -11.5 |
| Details: steps, servo, UI ticks | D - 12 (-32) | `footstep` -40.0, `ui_click` -38.8 |
| Music (integrated) | D - 10 (-30) | `boss_loop` -34.4 |
| Beds (integrated) | D - 12 (-32) | `city_ambience` -41.0 |

**Change: glue compressor.** A gentle compressor on `sfx`: ratio 2:1, with threshold and release in `audio_mix.json`. A dense fight then stops stacking into the Master limiter.

**Acceptance.**

- At least 90 % of cue rows sit within plus or minus 2 LU of their family target (`loudness.py --report`).
- The family medians come out in the order of the table.
- Both mix takes stay at -18 plus or minus 2 LUFS and -1 dBTP or below.
- Take `hierarchy_ab_32.mp4`: gauntlet wave 5, before and after.

**Rollback.** `--loudness=off`.

### AF-11 Sound set v2 by synthesis

Lane E, Days 1-6, 16 h. The route depends on owner call C1.

**Why.** Everything new this week needs sound.

- The bank has 41 samples behind 71 rows.
- `gen_sfx.py` needs `ELEVENLABS_API_KEY`, which is not set.
- n35 already proved the local route: 10 seeded sounds with reproducible hashes and provenance lines (`tools/audio/foe_sfx.py`).
- Robot, metal, servo and UI sounds suit synthesis.

**Change: the tool.** `tools/audio/synth.py`. It generalises `foe_sfx.py`, which has seeded noise bands and sweeps, by adding:

- modal metal: inharmonic partials, each with its own decay, for pings, clanks and crunches;
- a transient click;
- a sub thump;
- soft saturation;
- a short room;
- pitch envelopes;
- layering of an existing take.

Recipes are data, one JSON per family, under `tools/audio/recipes/`. `--check` re-renders every recipe and compares the hashes.

**Change: the delivery.** The names come from the AF-01 registry. The order:

| Day | Sounds |
|---|---|
| Day 1 | `rivet_hurt_light`, `rivet_hurt_heavy`, `imp_metal_ping`, `imp_metal_bite`, `imp_shield_clank`, `block_clank` |
| Day 2 | impacts: `imp_flesh_light`, `imp_flesh_heavy`, `imp_metal_light`, `imp_metal_heavy`, `imp_boss_heavy`, `deflect_ping`, `kill_robot_crunch`, `kill_human_dry`; swings: `swing_claw`, `swing_blade`, `swing_plasma`, `swing_baton`, `swing_saw` |
| Day 3 | fatality beats, about 9 (`fat_slice_wet`, `fat_halves_thud`, `fat_char_crumble`, `fat_burnout_fizz`, `fat_dissolve_rise`, `fat_gib_scatter`, `fat_metal_collapse`, `fat_throw_skid`, `fat_hole_sizzle`); actions (`reload_light`, `reload_heavy`, `dry_fire`, `weapon_switch`, `pickup`, `dash`, `vault`) |
| Day 4 | `ghost_in`, `ghost_out`, `ghost_refuse`, `rivet_death`, `rivet_respawn`, `wave_clear`, `spin_up`, `payphone_ring`, `aim_click`, `near_miss`; `low_hp_alarm` if C4 says yes; `ui_focus`, `ui_pick`, `title_sting` |
| Days 5-6 | re-renders from the owner's and director's notes |

**Change: the format and records.**

- Two or more takes for anything that can repeat within a second.
- WAV, 44.1 kHz mono, 3 s or less, QOA, trim on.
- A provenance line per file: `tool: tools/audio/synth.py`, `model: procedural NumPy synthesis`, `prompt_ref: tools/audio/recipes/<family>.json#<name>`, and the seed.
- A loudness row per file, once AF-09 lands.
- If C1 picks another route, the same names and rules apply.

**Acceptance.**

- About 45 sounds (about 90 takes) by Day 4.
- `synth.py --check` reproduces every hash.
- Envelope QC passes for 100 %:
  - impacts peak in the first 120 ms;
  - the energy decays;
  - no file is mostly silence.
- Numeric blind judges, at least 3 and passing at two thirds (the n35 `JUDGE_SHARE` rule), separate the paired families:
  - ping, bite and clank;
  - the five swings;
  - light and heavy hurt.
- Take `sound_board_v2.mp4`: each sound in turn with a caption, preceded by the bank sound it replaces.

**Risk.** Synthesis sounds thin on organic sounds such as flesh and crowds. Keep the ElevenLabs bank for those unless C1 says otherwise.

### AF-12 Pad rumble on the desktop, for hits as well as hurts

Lane B, Days 3-4, 6 h. After AF-03.

**Why.**

- `HandheldRumble` pulses only on device rows that set `rumble`. The desktop row has none.
- Its sources are only the Events bus and two reads of `hurt_tick` (`handheld_rumble.gd:9-19, 85-96`).
- So a desktop pad never vibrates, and Rivet's own hits and kills never pulse anywhere. The handheld ledger lists both as owed (`docs/handheld/LEDGER.md:200-206, 439`).

**Change.**

- **Generic pulse.** `HandheldRumble.pulse(weak, strong, seconds, kind)`, with rest rules per kind read from data.
- **Desktop row.** The desktop row gets `rumble` at the C5 value (recommended 0.5). It is live only while a pad is connected.
- **Hit pulses.** HitConfirm sends class pulses for heavy hits and up, kills and blasts. Light rounds send none.
- **Hurt pulses.** The hurt reaction sends them (AF-03).
- **No buzz.** Rest rules keep a Gatling from buzzing: at most 8 starts a second.
- **Flag.** `--rumble=off|half|full` overrides the row, for A/B takes.
- **Settings.** A NEED to lane 06: show the rumble row on the desktop whenever a pad is connected.

**Acceptance.** Measured on a headless gauntlet wave with a forced live rumble:

- at most 8 pulses per second;
- motor duty at most 30 %;
- 0 hurts cut by a hit pulse;
- 0 calls with no pad connected.

There is a unit test for each rule. The owner feels it on a pad (call C5).

**Rollback.** The flag, or the data row.

### AF-13 Fatality sound beats

Lane A, Day 4, 9 h. After AF-04, with lane E's Day-3 beats.

**Why.** This is the third problem the owner named.

- There are 31 signature kills (`data/tables/signature_kills.json`), each a drawn death: splits that topple, burns that crumble, dissolves, gibs, throws, robot shutdowns.
- None has any sound beyond the generic kill punch.
- `SignatureKills.killed(victim_id, serial, row, at, dir)` announces each one (`features/combat/kills/signature_kills.gd:10`).

**Change.**

- **Table.** New `data/tables/kill_cues.json` plus its schema `gtai.kill-cues/1`, keyed by the row id or the row's style.
- **Beats.** Each beat is `{at, offset_ticks, cue}`, where `at` is one of: hit, hold end, topple, crumble, land.
- **Timing source.** The beats read the row's own timing keys: `hitstop_ticks`, `grind_ticks`, `stand_ticks`, `crumble_ticks`, and `split_topple_deg` together with `KillSplitHalves.TOPPLE_TICKS`.
- **Player.** `KillCues` (view only, in `attach_impact`) schedules the beats on the stage tick, so a hit-stop holds them too.
- **Gore.** Under `--gore=reduced` there are no signature kills, so there are no beats (`combat/kills/brutality_hook.gd:7`).

**Flag.** `--kill-cues=off`.

**Acceptance.**

- 31 of 31 rows are covered. A unit test reads both tables.
- The kill reel is filmed with sound (`tools/reel`, at `--feel=on`). Each beat's onset lands within plus or minus 1 frame of its drawn event.
- Take `fatality_reel_32.mp4`, before and after, with 10 kills:
  - katana split;
  - plasma hole;
  - chainsaw grind;
  - burn char;
  - ray dissolve;
  - electro shock;
  - rocket gib;
  - claw throw;
  - robot shutdown;
  - Gatling shred.

**Rollback.** The flag.

### AF-14 Actions and states that should be heard

Lane B, Days 4-5, 9 h. Uses lane E's Day 3-4 sounds.

**Why.** After AF-04 and AF-05, these frequent events are still silent (2.6):

- reload, dry fire, weapon switch, pickup;
- dash, roll and vault;
- ghost transform in and out;
- a refused ghost press;
- Rivet's death and respawn;
- a cleared wave;
- the Gatling spin-up (decision 2026-11-05: "no spin cue in the audio set");
- the ringing payphone, which is the prologue's call to action.

**Change: a new class.** `features/audio/action_cues.gd` (`ActionCues`, view only, attached in `attach_player`). It reads state edges that the views already read:

- the gun's trigger and reload state;
- the wheel's selection;
- the ground items of the carry;
- `PlayerMotionDash` and `PlayerVault`;
- the forms of `GhostPilot`;
- the refusal count of `GhostDeploy`;
- `rivet.alive()` and `DeathBeat`;
- the gauntlet's wave state;
- `Trigger.spin`;
- `stage.router.ringing(phone)`.

It plays the registry's cues at Rivet. The phone is the exception: positional at the phone, looping while it rings.

**Flag.** `--action-cues=off`.

**Acceptance.**

- Frequent-event coverage (AF-19) reaches at least 90 %.
- In a scripted take, each new cue starts within plus or minus 1 tick of its state edge.
- 10 s of idle play start 0 action cues.
- Take `action_board_32.mp4`.

**Rollback.** The flag.

### AF-15 Hear the threat: ranged tells and near misses

Lane B, Day 5, 5 h.

**Why.**

- n36 made enemy ranged wind-ups visible: `RangedTell` shows a glint on the sight and warns before 91 of 92 bursts, with `--ranged-tell` on (merge `62101d35f` on `int-n36`).
- Off screen, or in a crowd, those tells are silent.
- A round that misses Rivet makes no sound near him.
- In a top-down shooter, hearing where fire comes from is half of reading the fight.

**Change.** `TellCues` gains two cues:

- `aim_click`: positional at the shooter, once per tell, when `RangedTell.left` crosses into the tell span;
- `near_miss`: a short whiz panned to the side where a hostile round passed within 1.2 m of Rivet without hitting him, at most 3 a second.

**Flag.** `--threat-cues=off`.

**Acceptance.**

- In a scripted wave, one click plays per tell started.
- Near-miss cues stay at 3 a second or fewer, and 0 play on rounds that hit.
- The pan side matches the round's side in at least 95 % of cases (log).
- Take `threat_cues_32.mp4`.

### AF-16 Music: a direction, then an adaptive combat layer

Lane D, Days 3-6, 14 h. Needs owner calls C2 and C3, and AF-06.

**Why.** Section 1, outcome 5.

**Change: Day 1, done by the director, no lane.** The C2 page plays the four loops already in the build as direction references. Their prompts are in `steam/ai-provenance/2026-11.jsonl`.

| Loop | Direction | Tempo |
|---|---|---|
| `radio_loop_1` | night jazz | 85 bpm |
| `radio_loop_2` | industrial synth | 110 bpm |
| `radio_loop_3` | garage punk | 150 bpm |
| `boss_loop_01` | industrial metal | 120 bpm |

**Change: the music director.** `features/audio/music/music_director.gd` (`MusicDirector`, view only, attached in `attach_music`).

- **States.** `title`, `explore`, `combat`, `boss`, `victory` and `defeat`, mapped as follows:
  - gauntlet rest is `explore`;
  - a wave is `combat`;
  - a boss wave or `boss_engaged` is `boss`;
  - the death of the run is `defeat`.
- **Combat intensity** runs from 0 to 1 and comes from view reads:
  - the hostiles within 18 m that are alerted or firing;
  - the shots heard per second, counted the way `RiotBed` counts them (`riot_bed.gd`);
  - whether Rivet was hurt in the last 3 s.

  It is smoothed (1 s to rise, 4 s to fall) and has hysteresis: it enters combat at 0.6 or more held for 0.5 s, and leaves at 0.25 or less held for 5 s.
- **Changes on bar lines.** Bpm and beat count come from AF-09's import data or from `music.json`.
- **Two layering methods.**
  - Stems, layered vertically, when tracks arrive as stems.
  - For a single mixed loop, a low-pass filter and gain on the music bus that open with intensity. This works today on the boss loop.

**Change: data and level.**

- New `data/tables/music.json` plus its schema `gtai.music/1`.
- Music is ducked by voice through the existing duck, and sits 9-12 LU under dialogue (AST-08).

**Flag.** `--music=off|on`, off by default until the owner rules.

**Acceptance.**

- Transitions land only on bar lines: the log compares each transition tick with the bar grid, and the error is 1 frame or less.
- A gauntlet wave take shows at most 1 state change per 5 s, so the state does not flap.
- The music measures -30 plus or minus 2 LUFS integrated at the bus (D - 10).
- Takes:
  - `music_gauntlet_w1-3_{off,on}.mp4`;
  - `music_boss_king.mp4`.

**Risk.** If the owner rejects the direction, the plumbing stays and only the tracks change. Rollback is the flag.

### AF-17 Takes with sound, and the listening kit

Lane E, Day 1, 5 h.

**Why.**

- The shared take tool drops the sound (`tools/fight_n33/gauntlet_take.mjs:59,65`). Only n35's `tools/audio/foe_take.mjs` keeps it.
- The owner judges sound by ear, on the verdict page.

**Change: the take tool.** `tools/audio/take.mjs` films either of two sources:

- any dev entry, through the resolver of `tools/dev/run.mjs`;
- a gauntlet window, wrapping `gauntlet_take.mjs` with the audio kept.

How it films:

- windowed, on the secondary screen (`--position 0,1440`);
- with Movie Maker at 60 fps;
- encoded as H.264 with AAC at 192 kbit/s.

What it supports:

- `--arms=<flag sets>`: before and after, with the same seed and ticks, laid out side by side or in sequence;
- a caption;
- `<take>.json` with the integrated loudness, the true peak and the cue log;
- deleting the raw AVI before it exits, and checking that it is gone.

**Change: two more tools.**

- `tools/audio/flash_meter.py`, for AF-03.
- `tools/audio/onsets.py`: the onsets and loudness peaks of a take against its cue log, for AF-05 and AF-13.

**Acceptance.**

- One command makes `impact_ab_32.mp4` from two flag arms.
- The AVI is gone afterwards.
- The JSON holds the loudness, the true peak and the cue log.
- Node tests cover argument parsing and the cleanup (`tools/audio/take.test.mjs`).

### AF-18 UI sounds and title music

Lane D, Days 5-6, 5 h. After AF-06; the title track waits for C2 and C3.

**Why.**

- These screens are silent:
  - the title card;
  - the pause card;
  - the settings card;
  - n36's test menu.
- `ui_click`, `ui_back` and `ui_confirm` exist as cues, but nothing wires them. Only the completed-contract cue plays on the UI bus.

**Change: UI sounds.** `features/audio/ui_sounds.gd`, a static class `UiSounds`.

- It makes one player on the `ui` bus, lazily. It needs no AudioService.
- `UiSounds.attach(root: Control)` connects every `BaseButton` under a menu root:
  - `pressed` plays confirm or back, chosen by a meta tag;
  - `focus_entered` plays a focus tick, for pad navigation.
- Each menu needs one line. Those files belong to lane 06, so that is a NEED.

**Change: title music.** `TitleMusic.attach(card)`, one line, also a NEED.

- It loops the owner's title track. Until then the placeholder is the boss loop, low-passed.
- It fades out into play over 1 s.

**Flags.** `--ui-sounds=off` and `--title-music=off`.

**Acceptance.**

- A scene test presses every button of the title, pause, settings and test-menu cards. Each press plays exactly one UI cue, and each focus move plays one focus tick.
- The title loop's seam passes `loop_seam.py`.
- Take `menus_32.mp4`.

### AF-19 Audio event registry and coverage

Lane C, Day 1 (the contract, inside AF-01) and Day 6 (the report), 3 h.

**Why.**

- "Every frequent gameplay event has a sound" needs a list to check against.
- Section 2.6 reads the baseline as 11 of 31.

**Change.** `tools/audio/coverage.mjs` reads three sources:

- `audio_events.json`;
- the cue tables;
- the code: a grep for each cue id.

It prints:

- the coverage;
- the frequent events that are still silent;
- stale rows.

`--check` is there for CI later.

**Acceptance.**

- The Day-6 report shows at least 90 % of frequent events wired to a cue that exists, with files that exist.
- The list goes on the owner's page.

### AF-20 Flags, README, decisions

Lane C, Day 6, 3 h.

**Why.**

- The audio and feel flags read raw OS arguments, so the `launch-flags` lint cannot see them. The raw reads are:
  - `stage_audio.gd` `--end-cue`;
  - `HitCues.enabled`;
  - `TellCues.enabled`;
  - `HitFeel.feel_flag` and `wound_hold`.
- Three before-flags have been on by default since 2026-11-06: `--hit-cues`, `--tell-cues` and `--end-cue`.

**Change.**

- Route all of these flags through `LaunchArgs`.
- Propose to area 09 that the three old flags retire, with one decision line each.
- Update `features/audio/README.md` for:
  - the buses, including `radio`;
  - the packs;
  - the mixer;
  - the limiter;
  - loudness;
  - each new part.
- Add a DEVIATION line, with its re-check trigger, for any AST rule still open.

**Acceptance.**

- The `launch-flags` check lists the audio flags.
- 0 raw `get_cmdline_user_args` reads are left in `features/audio`.
- `node tools/evidence/cites.mjs` resolves every path in the README.

### Acceptance at a glance

| Metric | Today | Day 6 target | Instrument |
|---|---|---|---|
| Landed hits with a correct-material impact cue on the hit tick | melee only (predicted) | 100 % of matrix cells | impact matrix |
| Body hits that play the wall tick / robot hits with blood | all non-lethal ranged / all robot kills | 0 / 0 | impact matrix |
| Melee swings heard; blocks heard | 0 % / 0 % | 100 % / 100 % | SwingCues counters |
| Signature kills with sound beats | 0 / 31 | 31 / 31 | unit test, kill reel |
| Rivet's hp losses with tone, kick, sound and pulse | n36: tone and kick; sound 0; desktop pulse 0 | 100 % (pad mocked) | scripted-take log |
| Hurt-tone flashes per second under sustained fire | not measured | at most 3 in every 1 s window | `flash_meter.py` |
| Rivet-owned cue drops | 5 kill punches in 150 s (slice) | 0 | cue log |
| Concurrent voices | 24 per service, several services | at most 32 in total | limiter log |
| Audio script cost per frame | 30 µs mean, 335 µs max (Nov riot, headless) | mean 100 µs or less, p99 500 µs or less | `process_us` |
| Mid-fight sample loads | 79 cold (sink max 2.1 ms) | 0 after tick 0 | bank counter |
| Mix integrated / true peak | -17.6 / -5.6 (n35 wave 5) | -18 plus or minus 2 / -1 dBTP or below | ebur128 on takes |
| One-shot SFX loudness at gain | 28.5 LU spread, inverted order | 90 % of rows within plus or minus 2 LU of their family | `loudness.py --report` |
| Loops with loop data; WAVs with trim | 0 / 8; 10 / 70 | 8 / 8 with seams passing; 70 / 70 | `audio-assets` lint |
| Provenance enforced | by hand (106/106 today) | lint check | `audio-assets` lint |
| Frequent events with a correct sound | 11 / 31 | 28 / 31 or more | `coverage.mjs` |
| Music | boss loop only | 6 states behind `--music` | music log |
| The worst flaky test | 214 records | no new record | `flakes.mjs` |

## 4. Schedule

**Totals.** Five lanes, about 147 builder hours. A runs about 32 h, B 33, C 42, D 19 and E 21.

**The lane rule.** Each lane has its own worktree, its own branch, and an exclusive write set.

**Each day.**

- **Morning:** every lane merges the week's integration branch (`int-w1`) into its branch.
- **End of day:** the director merges the green lanes in this order: C, then E, A, B, D.

**If the director caps this area at three lanes:**

- E folds into A: A takes the sound assets after its code.
- D starts on Day 4.

| Lane | Branch | Items | Days | Exclusive write set |
|---|---|---|---|---|
| A impact | `w1-af-impact` | AF-02, AF-04, AF-05, AF-13 | 1-6 | `features/audio/impact/**` (new); `features/audio/stage_audio.gd`, `hit_cues.gd`; `StageAudioParts.attach_impact`; `data/tables/hit_confirm.json`, `kill_cues.json`, `audio_cue_packs/impact.json` with schemas; `dev/audio/impact_matrix.*`; `tools/audio/impact_matrix.mjs`; tests `test_hit_confirm`, `test_swing_cues`, `test_kill_cues`, `test_impact_matrix_rules`; `evidence/w1/af-impact/**` |
| B player | `w1-af-player` | AF-03, AF-07, AF-12, AF-14, AF-15 | 1-6 | `features/audio/hurt_cues.gd`, `action_cues.gd` (new); `features/audio/audio_hooks.gd`, `tell_cues.gd`; `StageAudioParts.attach_player`; `features/hud/hit_tone.gd` (feel values and the hold only; the mount stays 06's); `features/combat/hit_feel/feel_cam.gd` (`hurt` only); `data/tables/hurt_feel.json`, `audio_cue_packs/player.json` with schemas; `data/tables/camera.json` (rows); `core/platform/handheld_rumble.gd`; `data/tables/devices.json` (desktop row); `boot/prologue/prologue_view.gd` (`attach_audio`); `tools/audio/flash_meter.py`; tests; `evidence/w1/af-player/**` |
| C mix | `w1-af-mix` | AF-01, AF-06, AF-08, AF-09, AF-10, AF-19, AF-20 | 1-6 | `features/audio/{audio_service,audio_buses,audio_tables,audio_cue,sound_bank,audio_loops,car_radio,voice_channel,world_audio,riot_bed,quest_voice}.gd`; new `audio_mix.gd`, `voice_limiter.gd`, `audio_loudness.gd`, `stage_audio_parts.gd` (created empty, then each lane owns its function); `features/bosses/boss_music.gd`, `servo/servo_horn.gd`; `data/tables/audio_cues.json` (base), `audio_mix.json`, `audio_radio.json`, `audio_loudness.json`, `audio_events.json` with schemas; the `audio_cue_packs/` folder; `assets/audio/**/*.import` (parameters only); `tools/audio/{loudness.py,loop_seam.py,coverage.mjs}`; `tools/lint/audio_assets.mjs` and its lines in `lint.mjs`; `boot/quest1_game.gd` (`set_paused`, one line); `features/audio/README.md`; `test_audio*.gd`; `evidence/w1/af-mix/**` |
| D music and UI | `w1-af-music` | AF-16, AF-18 | 3-6 | `features/audio/music/**`, `ui_sounds.gd`, `title_music.gd` (new); `StageAudioParts.attach_music`; `data/tables/music.json`, `audio_cue_packs/{ui,music}.json` with schemas; `assets/audio/music/**` (new files); tests; `evidence/w1/af-music/**` |
| E sound | `w1-af-sound` | AF-11, AF-17 | 1-6 | `tools/audio/{synth.py,recipes/**,take.mjs,take.test.mjs,onsets.py}`; `assets/audio/sfx/<new names>_NN.wav` and their `.import`; `steam/ai-provenance/2026-12.jsonl` (append only); `evidence/w1/af-sound/**`. E never edits a cue table: each owning lane switches its own pack rows to E's files |

**Shared files the director resolves:**

- `boot/launch_args.gd` and the `KNOWN_FLAGS` of `dev/gauntlet/gauntlet.gd`, `dev/survival/survival.gd`, `dev/range/range.gd` and the arena entry. Each lane appends its flags in its own commented block.
- `docs/decisions.md` and `steam/ai-provenance/*.jsonl`. Both are `merge=union` in `.gitattributes`.
- `tools/debt/baseline.json`. Resolve with `node tools/debt/merge_baseline.mjs`.
- `data/tables/audio_loudness.json`. It is generated: re-run `python tools/audio/loudness.py --write`.

| Day | A impact | B player | C mix | D music and UI | E sound | Director and owner |
|---|---|---|---|---|---|---|
| 1 Wed 12-02 | AF-02 baseline matrix, headless | AF-03 part 1: `hurt_feel.json`, presets including `n36`, flash-safe hold, `flash_meter.py`, preset takes | **AF-01**: radio bus, the flaky test, prewarm, packs, registry, `StageAudioParts` | | AF-17 take tool; AF-11 `synth.py` and the first 6 sounds | Merge C, E, A, B. Owner page v1: calls C1, C2 (the four loops), C4 (the hurt takes), C5, C6, C7 |
| 2 Thu 12-03 | AF-04 HitConfirm v1, on bank placeholders and E's Day-1 sounds | AF-03 part 2: HurtCues, tazer dedupe; AF-07 prologue | AF-06 one mixer, listener, boss score, pause, `AudioMix` API for 06 | | AF-11 impacts, kill layers, swings | Merge. King-fight check of AF-06's two suspicions |
| 3 Fri 12-04 | AF-05 swings, blocks, deflects; AF-04 v2: E's sounds, ping and bite, gore | AF-12 generic pulse, desktop row (C5), hurt pulses, the pulse API for A | AF-08 limiter; AF-09 start: `loudness.py`, sidecar | AF-16 part 1: MusicDirector, intensity log, states, `music.json` | AF-11 fatality beats, actions | Owner page v2: impact and hurt takes with sound, and rumble |
| 4 Sat 12-05 | AF-13 fatality beats; HitConfirm pulses through B's API | AF-14 part 1: reload, dry fire, switch, pickup, dash, vault | AF-09 finish: apply, import fixes, `audio-assets` lint | AF-16 part 2: bar-synced changes, filter layer, gauntlet mapping, first takes | AF-11 ghost, state, threat and UI sounds; loudness rows | Merge |
| 5 Sun 12-06 | AF-02 after-run, holes fixed; takes `impact_ab`, `melee_registration`, `fatality_reel` | AF-14 part 2: ghost, death, respawn, wave clear, spin-up, phone; AF-15 threat cues | AF-10 hierarchy and glue compressor; mix takes (Dock 9, wave 5, riot) | AF-18 UI sounds and title music; tracks from C3 if delivered | Re-renders from the notes; `sound_board_v2` | Owner page v3: mix, fatality, threat, music |
| 6 Mon 12-07 | Default flips where a bar is met; mutation; full unit and scenarios; REPORT | same | AF-19 coverage report; AF-20 flags, README, DEVIATIONs; REPORT | Music takes on and off; REPORT | Final QC; provenance and loudness green; REPORT | Queue the gates |
| 7 Tue 12-08 | Standby for fixes | Standby | Standby | Standby | Standby | Integration in order C, E, A, B, D. Gates: lint, full unit, scenarios, evidence, reels. Verdict page with sound takes, the listening checklist (Appendix A) and the open calls. Defaults flip only after the owner has listened |

## 5. Cross-area interfaces

| Area | We need | We give | Shared files and the rule |
|---|---|---|---|
| 01 narrative-quests | Which lines and barks get a voice (the PoF voice room); `audio` fields on prologue lines (none today); the madness or whisper design if it should be heard | VoiceChannel (one line at a time, 2 pending, `voice_channel.gd`), the duck (music -9, sfx -3), the `voice_lengths.json` contract (`QuestLine.VOICE_BEAT_S`), a bark path spec (3 s or less, WAV, on `voice`, own cooldown, positional for foes); since AF-07 the prologue carries StageAudio, so voiced lines play there | `boot/prologue/prologue_view.gd`: B changes `attach_audio` only; the payphone ring is our cue on 01's mechanic |
| 02 core-loop-economy | Read-only accessors for the gauntlet and survival phases (rest, wave, boss wave, run death), wave cleared, pick | `wave_clear` and `ui_pick` cues; music states mapped to the gauntlet phases | none (we read state) |
| 03 combat-balance | Stable view signals on `CombatArena`: `damaged`, `kill_landed`, `wounded`, `deflected`, `struck`, `MeleeContact.blocks()`. No rename without a REQUEST. `weapons.json` `hit_class`, `shot_cue` and `end_cue` stay columns. The planned "soften light guns against armour" retune keeps `k`'s meaning. New enemy kinds arrive with a weapon id (register stage `audio`) | The impact matrix as a feel instrument for their TTK and armour work; `shot_cue` and `end_cue` rows for new weapons; HitConfirm's record stream if they want it | `data/tables/hit_feel.json`: 10 owns the view keys (hitstop, shake, `kick_*`, `hold_delay_ticks`, `flash_ticks`, `plate_shock_*`, `muzzle_k`, `trail_ticks`, `ignite_*`, `spin_*`); 03 owns `knockback_scale`, `stagger_ticks`, `shove*`, `reaction` (the sim reads them). `combat_arena.gd` stays 03's: we do not touch it |
| 04 ai | Tells exposed as state (`swing_left`, `tell_left`, `RangedTell.left` exist); a read of "this hostile is engaged" for music intensity; notice of any foe barks | Rules for audible tells (a positional tell replaces the generic whine, decision 2026-12-01 n35 hostile audio), `aim_click` and `near_miss` (AF-15), the crowd bed | none |
| 05 graphics-art | The director's sign-off on the hurt tone's colour and `side_bias`; the ticks of drawn impact and fatality events (KillStyles) so sound onsets align | Sound beats aligned to their drawn events; the tone counted inside the flash budget | `features/combat/kills/*`: read only for us |
| 06 frontend-ux | Settings: `music_volume`, `sfx_volume`, `voice_volume` (0..1) as keys and rows calling `AudioMix.set_user_gain`; the rumble row on the desktop when a pad is connected; one line per menu `UiSounds.attach(root)` and one `TitleMusic.attach(card)`; the range as the test bed | `AudioMix.set_user_gain` and `AudioMix.pause`; `hurt_feel.json` presets (the toggle `hit_reaction` exists since n36); `UiSounds`; the HitConfirm record (damage numbers could share it) | `features/player/player_settings.gd`, `boot/quest1_settings_panel.gd` (06 edits, we provide statics); `features/hud/hit_tone.gd` (10 tunes the feel values and the hold, 06 keeps `combat_overlays.gd` and the setting); `boot/quest1_game.gd` (C adds one line in `set_paused`) |
| 07 vehicles-city | A read-only driven-car speed, throttle or rpm and the vehicle class: today the engine pitch comes from Rivet's position change per frame (`audio_hooks.gd:160-168`); VehicleCues keeps its cue ids | Per-class engine rows and the pitch curve (`audio_mix.json` `engine_*`), the radio on its restored bus, the siren bed | `features/vehicles/vehicle_cues.gd` (07's), `boot/world.gd` (WorldAudio attach) |
| 08 performance | A bench probe for audio (`AudioService.process_us` and the voice count through `World.add_frame_probe`, one line in `boot/world.gd`); agreement on an audio budget for section 20 | The limiter (32 voices or fewer, 6 starts per frame or fewer), prewarm (no mid-fight loads), audio cost numbers | `boot/world.gd` (08's call) |
| 09 code-health | OK for the `audio-assets` check and its registration lines in `lint.mjs`, plus the `LANE_TABLE_DIRS` line for packs; the process to retire `--hit-cues`, `--tell-cues`, `--end-cue`; the debt ratchet accepting the new flags | The worst flaky test fixed; raw OS-arg reads moved to `LaunchArgs`; five audio services down to one mixer; the README | `tools/lint/lint.mjs`, `boot/launch_args.gd`, `tools/debt/baseline.json` |

**Interfaces agreed for the player's hit reaction (with 06).**

- **The settings key exists.** `hit_reaction` (bool, default on) was added by n36 in `PlayerSettings` and the pause card.
- **We add data, not settings.** Area 10 adds no settings key. The strength is the data preset in `hurt_feel.json`. Whether it ever becomes a player-facing option is the owner's call through 06.
- **No new Events signal, for three reasons:**
  - The player's hit reads n36's view-only `CombatArena.damaged`.
  - Widening `Events.player_hit` would move Rivet's oil, quest bark tags (F-12b `event_tags`) and the desktop; decision 2026-11-07 handheld/rumble-hurt already rejected it.
  - ARC-07 keeps per-hit data off the bus.

## 6. Calls for the owner

Each call below appears on the verdict page with its takes.

**C1. Where new sounds come from (this week and before release)**

- A: in-repo synthesis. Seeded and deterministic, copyright-clean (the recipe is the human-authored layer, LEG-11). Strong for robots, metal, servos and UI; weak for flesh, crowds and glass.
- B: an ElevenLabs session run by the owner or director. The lane prepares a prompt pack of about 30 sounds; it needs about one hour of the key. AI audio is already disclosed (LEG-07).
- C: a licensed royalty-free library. The owner buys it; a licence file and `human:`/licence provenance lines go with it.
- D: a commissioned sound designer.
- **Recommended:** A this week for everything mechanical; B for the organic sounds if the owner can run one session; C or D for the final weapon set before a public build.

**C2. Musical direction.** All four references are in the build.

- A: night jazz (`radio_loop_1`): upright bass, brushed kit, muted trumpet.
- B: industrial synth (`radio_loop_2`, `boss_loop_01`): analog bass pulse, clanking percussion.
- C: garage punk (`radio_loop_3`).
- D: a hybrid. Noir jazz while exploring, and the same tune's bass line under industrial machine percussion in combat.
- **Recommended:** D. It carries the ink-noir look and the robot-uprising theme, and it gives a natural calm-to-combat pair on one tempo and key.

**C3. Music: source and scope**

- Source:
  - A: an ElevenLabs session, consistent with today's placeholders;
  - B: library tracks that come with stems;
  - C: a composer delivering stems.
- Scope:
  - X: combat, boss and title only; the city keeps its ambience and the radio;
  - Y: a light score everywhere;
  - Z: radio and boss only.
- **Recommended:** A for this week's sketch, C before release; scope X.

**C4. The player's hit reaction: default and strength.** This merges n36's call 2.

- Preset:
  - A: subtle (peak 0.30 or less, kick 4 px or less);
  - B: medium;
  - C: strong;
  - D: as n36 built it;
  - E: off by default (opt-in).
- Plus: a low-hp warning below 25 % hp: an alarm sound with no lasting red / nothing.
- Plus: a 2-tick hit-stop on hits of 25 % hp or more: yes / no.
- **Recommended:** A; the alarm yes; the hit-stop no (the owner said "subtle").

**C5. Pad rumble on the desktop**

- A: off (today).
- B: half, whenever a pad is connected.
- C: full.
- And what rumbles:
  - his hurts, heavy and bigger hits, kills and blasts;
  - or hurts only.
- **Recommended:** B, with hurts, heavy hits, kills and blasts.

**C6. The tone of fatality sounds under full gore.** `--gore=reduced` is always dry (LEG-09).

- A: comic-noir. Dry and punchy, almost nothing wet.
- B: visceral. Wet slices and crunch.
- C: in between. A dry punch, with one short wet layer on human blade kills only. Robots get metal only.
- **Recommended:** C.

**C7. A "machine ear" for QC.** Builders cannot listen.

- A: download an AudioSet tagger (about 300 MB, dev-only Python, offline after the download) so a lane can check that a sound reads as a clang, a whoosh or a gunshot.
- B: no; numbers plus the owner's ears.
- **Recommended:** A.

## 7. Out of scope, or later

- **Vehicles and the world:** positional police sirens and per-car engines (with 07); per-surface footsteps; reverb zones and occlusion.
- **Voice:** voice casting and recording, foe and civilian barks (01 owns them); voice localisation and per-language PCKs.
- **Platform audio:** Steam Audio and HRTF.
- **Music:** composition itself (the owner's route, C3); a radio DJ or ads.
- **Deck checks** need a Deck: rumble on Steam Deck motors (`docs/handheld/LEDGER.md` "only a Deck can prove") and audio latency.
- **Seam checks in the exported build** if the export lane is busy (AST-09 asks for it). This week checks seams offline and in the editor binary, and says so.
- **Captions for sounds** (accessibility; with 06 later).
- **Replacing all 41 legacy samples.** This week replaces only the families it touches.
- **3D work** of any kind.

## 8. Builder briefs

### 8.0 Common rules (every lane reads these first)

```text
COMMON RULES, area 10 audio-feel. Plan: docs/week/2026-12-01/10-audio-feel/PLAN.md (read sections 1-3 for your items, 5 for interfaces).

Setup
- Worktree: git worktree add ../gtai-wt/w1-af-<lane> -b w1-af-<lane> <int-w1 or main>; cd there; node tools/dev/wt_init.mjs.
  If wt_init says the native DLL came from different code, rebuild it: cd native && scons platform=windows arch=x86_64 target=template_debug
  (copy godot-cpp from another worktree if empty; never keep an old DLL). git config core.hooksPath .githooks. One --import.
- Each morning: git merge --no-edit int-w1 (the week's integration branch).

Repo law (AGENTS.md, STANDARDS.md)
- Stage per path. No git add -A/./-u, no stash, no reset --hard. Commit each task as it lands; commit .uid and .import with sources.
- Type everything; files about 200 lines (hard stop 300); functions 40 lines or fewer; 5 params max. Log, never print.
- View/audio only: read the game, write nothing the sim reads. No global RNG (variation comes from AudioDice). Scenario digests,
  replays and parity must not move.
- Data is JSON with a schema in data/schemas (sorted keys, snake_case ids). New tables follow AGENTS "A data table".
- Flags: every behaviour change ships behind --<flag> whose =off (or the named value) is the before. Read flags through LaunchArgs
  and add them to boot/launch_args.gd KNOWN_FLAGS and to the KNOWN_FLAGS of dev/gauntlet/gauntlet.gd, dev/survival/survival.gd,
  dev/range/range.gd and the arena entry where the mode should accept them, in your own commented block. A default flips ON only after
  your bar is measured and a decision line says so; a taste call ships default OFF and goes to the owner.
- Shared append-only files: launch_args.gd and the entries' KNOWN_FLAGS, docs/decisions.md, steam/ai-provenance/2026-12.jsonl.
  data/tables/audio_loudness.json is generated (python tools/audio/loudness.py --write after a merge).

Ears
- You cannot listen. Measure: cue logs (tick, id, owner, position), ffmpeg ebur128 (integrated, momentary, true peak), onsets
  (tools/audio/onsets.py), spectral centroid and length. Write "measured, not heard". Never say a sound "sounds" like something.
- Blind checks: a fresh subagent gets shuffled clips without labels and sorts them from numbers (the n32 method,
  evidence/n32-melee/01-rounds/blind-sound/); report its score.

Takes (the owner judges sound by ear)
- Godot windows go on the secondary screen: --position 0,1440. Movie Maker: --write-movie <absolute .avi> --fixed-fps 60.
- Encode with sound: node tools/audio/take.mjs (lane E, Day 1). Until it lands, use tools/audio/foe_take.mjs's ffmpeg line
  (libx264 crf 20 + AAC 192k). DELETE every raw .avi right after encoding (the disk filled on 2026-11-27).
- Before|after = the same build, flag off then on, same seed and ticks; 30 s or less each. Masters to
  C:\Users\kazda\kiro\gtai-masters\w1\af-<lane>\ with frames.json: file, what, flag arms, seed, ticks, LUFS, dBTP, and one
  "listen for" line for the owner.

Gates
- Every commit: node tools/lint/lint.mjs (the pre-commit hook runs it) and node tools/tests/run_unit.mjs --changed.
- Before your REPORT: node tools/tests/run_unit.mjs (full); scenarios "$GODOT_BIN" --headless --path project -s
  res://tests/run_scenarios.gd (queue behind other runs; say if CONTENDED); mutation on each new logic file
  node tools/mutate/mutate.mjs --file=<project-relative .gd> --max=20 (commit first; at least 80 % killed; quote
  killed/(killed+survived)); node tools/evidence/cites.mjs on your REPORT text.
- Audio tools as your items require: python tools/audio/loudness.py --report, tools/audio/loop_seam.py, tools/audio/flash_meter.py,
  node tools/audio/coverage.mjs.

Play before reporting
- Play res://boot/quest1.tscn (through the prologue into the first fight) and res://dev/gauntlet/gauntlet.tscn -- --pick-view
  (two waves), windowed on the secondary screen. Say how it FEELS from what you saw (shake, tone, timing) and what the cue log says;
  mark sound as not heard.

REPORT (your final message; the director saves it as docs/week/2026-12-01/10-audio-feel/<lane>/REPORT.md)
- In short (3 lines) / What landed (commits) / Flags and their before / Bars: before -> after numbers with the instrument /
  Takes (paths, durations, LUFS, dBTP, listen-for) / Feel (seen, not heard) / Checks (lint, unit counts, scenarios, mutation) /
  Calls for the owner (2-4 options each) / NEED director / REQUEST <area> / What did not work.
- Decision lines in docs/decisions.md, one per behaviour:
  - [2026-12-0N] DECISION audio/<topic> (w1 af-<lane>): what was chosen, the measured why, the flag or data value that is the
    before, what was rejected. Re-check: <trigger>.
- Commit messages end with: Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
```

### 8.1 Lane A: impact

```text
LANE A (w1-af-impact): make every landed hit, swing and fatality sound like what happened, on the frame.
Read: PLAN.md sections 1, 2.4, 2.6, AF-02, AF-04, AF-05, AF-13; the common rules (8.0).
Code to read first: features/audio/stage_audio.gd, hit_cues.gd, audio_hooks.gd, audio_service.gd; features/combat/combat_arena.gd
(signals damaged/kill_landed/wounded/deflected/struck, n36); features/player/melee_contact.gd (Blocks.landed), player_melee.gd
(starts/landed/whiffs/deflects); features/combat/damage/type_stagger.gd; features/combat/hit_feel/type_sparks.gd (k thresholds);
features/combat/kills/signature_kills.gd (killed signal), kill_styles.gd, brutality_hook.gd (gore); dev/range/* (n36 range);
tools/audio/foe_take.mjs, foe_levels.py.

Write set (only these): features/audio/impact/** (new); features/audio/stage_audio.gd; features/audio/hit_cues.gd;
StageAudioParts.attach_impact (function body only); data/tables/hit_confirm.json, kill_cues.json, audio_cue_packs/impact.json
(+ schemas); dev/audio/impact_matrix.gd/.tscn; tools/audio/impact_matrix.mjs; tests test_hit_confirm, test_swing_cues,
test_kill_cues, test_impact_matrix_rules; evidence/w1/af-impact/**. Not yours: feel_cam.gd, hit_tone.gd, audio_hooks.gd (lane B),
the mixer files (lane C), assets (lane E makes them; you switch your pack rows to them).

Day 1: AF-02 baseline matrix (headless, deterministic, <10 min) committed with its .md table. Day 2: AF-04 HitConfirm v1 on bank
placeholders (--hit-confirm). Day 3: AF-05 SwingCues (--swing-cues), AF-04 v2 with lane E's sounds, ping/bite from k, gore dry.
Day 4: AF-13 KillCues and kill_cues.json (--kill-cues), 31/31 rows; HitConfirm pulses through lane B's HandheldRumble.pulse.
Day 5: AF-02 after-run, fix the holes it shows, takes impact_ab_32.mp4, melee_registration_32.mp4, fatality_reel_32.mp4.
Day 6: default flips that met their bars, mutation (hit_confirm.gd, swing_cues.gd, kill_cues.gd at least 80 %), REPORT.

Bars (from PLAN.md): every landed hit in every matrix cell plays exactly one impact cue of its victim's material within +-1 tick;
0 body hits play projectile_end; 0 robot/boss hits play blood; typed robot hits ping/bite in >= 95 %; <= 3 cue starts per hit;
swings heard = PlayerMelee.starts (100 %), swing peak within +-2 frames of the active tick, blind judge >= 8/10 on hit/whiff/block;
31/31 signature kills have beats, each within +-1 frame of its drawn event.
Owner calls you feed: C1 (sourcing), C6 (fatality tone). NEEDs to expect: a REQUEST to 03 if a needed CombatArena read is missing,
to the react owner if the reaction start tick is private.
```

### 8.2 Lane B: player

```text
LANE B (w1-af-player): finish the player's hit reaction (the owner's ask), then pad rumble, the prologue's sound, actions and threats.
Read: PLAN.md sections 1, 2.5, 2.7, AF-03, AF-07, AF-12, AF-14, AF-15, section 5 (06 interface); the common rules (8.0).
Code to read first (n36 must be on your base): features/hud/hit_tone.gd, combat_overlays.gd; features/combat/hit_feel/feel_cam.gd
(hurt); features/combat/combat_arena.gd (damaged); features/player/player_settings.gd (hit_reaction); features/fx/noir/flash_budget.gd;
evidence/n36/hudfx/tone_measure.py; core/platform/handheld_rumble.gd; data/tables/devices.json; features/audio/audio_hooks.gd
(_on_player_hit), tell_cues.gd; features/combat/squad/ranged_tell.gd (n36); boot/prologue/prologue_view.gd,
prologue_command_view.gd; docs/handheld/LEDGER.md (rumble section).

Write set (only these): features/audio/hurt_cues.gd, action_cues.gd (new); features/audio/audio_hooks.gd, tell_cues.gd;
StageAudioParts.attach_player (function body only); features/hud/hit_tone.gd (feel values and the hold; not the mount);
features/combat/hit_feel/feel_cam.gd (hurt() and its constants only); data/tables/hurt_feel.json, audio_cue_packs/player.json
(+ schemas); data/tables/camera.json (new rows only); core/platform/handheld_rumble.gd; data/tables/devices.json (desktop row);
boot/prologue/prologue_view.gd (attach_audio only); tools/audio/flash_meter.py; tests; evidence/w1/af-player/**.

Day 1: AF-03 part 1: hurt_feel.json with presets subtle/medium/strong/n36 (n36 = today's constants), the flash-safe hold, side_bias,
flash_meter.py; --hurt-feel default n36 (no visible change); takes hurt_{subtle,medium,strong,n36}_32.mp4 and
hurt_sustained_32.mp4 for the owner's Day-1 page (C4). Day 2: AF-03 part 2: HurtCues on damaged (victim == rivet), the tazer
dedupe in audio_hooks.gd, the shot-end rule shared with lane A; AF-07 the prologue on StageAudio (--prologue-audio).
Day 3: AF-12 HandheldRumble.pulse + rest rules, desktop row per C5 (default: none until the owner says), hurt pulses, --rumble.
Day 4: AF-14 part 1 (--action-cues). Day 5: AF-14 part 2 and AF-15 (--threat-cues). Day 6: flips, mutation (hurt_cues.gd,
action_cues.gd, the hold logic), REPORT.

Bars: 100 % of Rivet's hp losses start tone, kick (not under reduced motion), hurt cue and pulse (pad mocked) within 1 frame;
at most 3 flashes (general and red) in every 1 s window under sustained fire for every preset, n36's count reported; subtle peak
<= 0.30 alpha and kick <= 4 px; rumble <= 8 pulses/s, duty <= 30 %, 0 hurts cut, 0 calls without a pad; prologue cue counts > 0 for
Rivet's shots, squad shots, hits, steps, bed, one shotgun per discharge; action cues on their state edge +-1 tick and 0 in 10 s idle;
near-miss <= 3/s, 0 on hits, pan side right >= 95 %.
Owner calls you feed: C4 (preset, low-hp alarm, hurt hit-stop), C5 (desktop rumble). NEED 06: the rumble row on the desktop when a pad
is connected. NEED 01: nothing to change in their prologue beyond attach_audio; tell them voiced lines will now play there.
```

### 8.3 Lane C: mix

```text
LANE C (w1-af-mix): one mixer, Rivet first, a loudness pipeline to AST-07..09, and the Day-1 plumbing every lane builds on.
Read: PLAN.md sections 2.1-2.4, 2.8, AF-01, AF-06, AF-08, AF-09, AF-10, AF-19, AF-20; the common rules (8.0).
Code to read first: features/audio/* (all 16 files), features/bosses/boss_music.gd, servo/servo_horn.gd, boss_view.gd;
data/tables/audio_cues.json, audio_mix.json, audio_radio.json; tools/audio/process.py, foe_levels.py, provenance.py,
mix_intelligibility.py, pan_check.py; tools/lint/lint.mjs (dataTables, LANE_TABLE_DIRS at line 126); steam/ai-provenance/README.md;
boot/quest1_game.gd (set_paused); evidence/mix/*, evidence/audio_cost.json; tests/unit/test_audio*.gd.

Write set (only these): features/audio/{audio_service,audio_buses,audio_tables,audio_cue,sound_bank,audio_loops,car_radio,
voice_channel,world_audio,riot_bed,quest_voice}.gd and new audio_mix.gd, voice_limiter.gd, audio_loudness.gd, stage_audio_parts.gd
(you create it on Day 1 with three EMPTY functions attach_impact/attach_player/attach_music; after that each lane owns its function);
features/bosses/boss_music.gd, servo/servo_horn.gd; data/tables/audio_cues.json (base table), audio_mix.json, audio_radio.json,
audio_loudness.json, audio_events.json (+ schemas); the audio_cue_packs/ folder (four empty packs); assets/audio/**/*.import
(parameters only); tools/audio/{loudness.py,loop_seam.py,coverage.mjs}; tools/lint/audio_assets.mjs (+ test) and its registration
lines in tools/lint/lint.mjs (09 is told); boot/quest1_game.gd (one line in set_paused); features/audio/README.md; test_audio*.gd;
evidence/w1/af-mix/**.

Day 1 (lands first, small and verifiable): AF-01: the radio bus row, the flaky radio test fixed at its cause (214 flake records;
node tools/tests/flakes.mjs report), prewarm (--audio-prewarm), cue packs, StageAudioParts, audio_events.json with the planned cue
names (the contract for lanes A, B, D, E). Merge it early in the day if you can: three lanes build on it.
Day 2: AF-06 AudioMix + AudioService.primary + BossMusic/ServoHorn through the primary + one boss score + pause (--one-mixer); confirm
or refute PLAN 2.4's two suspicions with a King fight take. Day 3: AF-08 VoiceLimiter (--voice-sort); start AF-09 loudness.py and the
sidecar. Day 4: AF-09 apply (--loudness), import fixes (trim on all WAVs; loop data on the 8 loop Oggs, bpm 85/110/150/120),
loop_seam.py, the audio-assets lint check. Day 5: AF-10 family targets and the sfx glue compressor; mix takes dock9_mix_ab.mp4,
wave5_mix_ab.mp4, riot_limiter_ab.mp4, hierarchy_ab_32.mp4. Day 6: AF-19 coverage report, AF-20 LaunchArgs routing, README,
DEVIATION lines for anything open, mutation (voice_limiter.gd, audio_mix.gd, audio_loudness.gd), REPORT.

Bars: radio bus present with its two filters; the flaky test 100 isolated + 3 full runs clean; 0 bank loads after tick 0; two services
keep the primary's levels and one listener; one stinger and one boss loop per act boss; pause within 1 frame; Rivet-owned drops 0,
voices <= 32, starts <= 6/frame, process_us mean <= 100 us and p99 <= 500 us, latency 0 frames for 99 %; loudness.py deterministic;
8/8 seams; lint check passes and catches a planted fixture; voice lines within 1 LU; mix takes at -18 +-2 LUFS and <= -1 dBTP;
>= 90 % of cue rows within +-2 LU of their family; frequent-event coverage >= 90 % on Day 6.
NEED 06: AudioMix.set_user_gain rows for music/sfx/voice. NEED 08: one add_frame_probe line in boot/world.gd for audio cost and
voices. NEED 09: OK for the lint check and the retirement of --hit-cues/--tell-cues/--end-cue.
```

### 8.4 Lane D: music and UI

```text
LANE D (w1-af-music, starts Day 3): the music plumbing for the owner's direction, then UI sounds and title music.
Read: PLAN.md sections 1, 2.1, AF-16, AF-18, section 6 C2/C3; the common rules (8.0). Wait for the owner's C2/C3 answers on the Day-1
page; if they are not in, build with the boss loop as the placeholder and keep --music default off.
Code to read first: features/audio/riot_bed.gd (intensity from cue rates), audio_loops.gd, audio_buses.gd (duck), car_radio.gd;
lane C's audio_mix.gd and stage_audio_parts.gd (after the Day-2 merge); features/gauntlet/gauntlet_waves.gd, gauntlet_rest.gd
(phases, read only); features/bosses/boss_music.gd; boot/quest1_card.gd, dev/test_menu/test_menu.gd (n36) for the UI attach points.

Write set (only these): features/audio/music/** (new), features/audio/ui_sounds.gd, title_music.gd (new);
StageAudioParts.attach_music (function body only); data/tables/music.json, audio_cue_packs/ui.json, audio_cue_packs/music.json
(+ schemas); assets/audio/music/** (new files only, with provenance lines); tests test_music_*, test_ui_sounds;
evidence/w1/af-music/**. Menu files are 06's: hand them the one-line attach as a NEED.

Day 3: MusicDirector skeleton: states from the gauntlet phases and Events, the intensity estimate logged (no sound yet), music.json,
--music. Day 4: bar-synced changes, the low-pass and gain layer on the music bus (works on the boss loop), stems support; first takes.
Day 5: AF-18 UiSounds (--ui-sounds) and TitleMusic (--title-music); the owner's tracks if C3 delivered them (provenance, loudness rows,
loop data). Day 6: takes music_gauntlet_w1-3_{off,on}.mp4, music_boss_king.mp4, menus_32.mp4; mutation (music_director.gd,
the intensity maths); REPORT.

Bars: transitions on bar lines within 1 frame; at most 1 state change per 5 s in a gauntlet wave; music at -30 +-2 LUFS
integrated at the bus and ducked under voice; one UI cue per button press and one focus tick per focus move in a scene test; the title
loop seam passes loop_seam.py.
Owner calls you feed: C2, C3.
```

### 8.5 Lane E: sound

```text
LANE E (w1-af-sound): the take tool every lane needs on Day 1, then the week's new sounds by synthesis (or the owner's C1 route).
Read: PLAN.md sections 2.1, 2.8, AF-11, AF-17, section 6 C1/C7; the common rules (8.0).
Code to read first: tools/audio/foe_sfx.py, gen_sfx.py, process.py, env_check.py, provenance.py, foe_take.mjs, foe_take_mix.mjs;
tools/fight_n33/gauntlet_take.mjs (it drops audio: -an, Dummy driver); tools/dev/run.mjs (the entry resolver);
steam/ai-provenance/README.md and a foe_*.wav line in 2026-12.jsonl (the synthesis provenance precedent);
data/tables/audio_events.json (lane C, Day 1: the names you deliver).

Write set (only these): tools/audio/{synth.py,recipes/**,take.mjs,take.test.mjs,onsets.py}; assets/audio/sfx/<new names>_NN.wav
and their .import (QOA, trim on, mono); steam/ai-provenance/2026-12.jsonl (append only); evidence/w1/af-sound/**. You never edit a cue
table: lanes A, B and D switch their pack rows to your files.

Day 1: AF-17 take.mjs (any dev entry or a gauntlet window, sound kept, --arms before|after, LUFS/dBTP/cue log JSON, raw AVI deleted and
checked; node tests), onsets.py; AF-11 synth.py (modal metal, click, sub thump, saturation, short room, pitch envelopes, layering,
recipes as data, --check) and the first six sounds: rivet_hurt_light, rivet_hurt_heavy, imp_metal_ping, imp_metal_bite,
imp_shield_clank, block_clank. Day 2: impacts and kill layers, the five swings. Day 3: fatality beats and actions. Day 4: ghost, state,
threat and UI sounds; loudness rows once lane C's tool lands. Day 5: re-renders from the owner's and director's notes;
sound_board_v2.mp4 (each new sound with a caption, the bank sound it replaces before it). Day 6: final QC, provenance and loudness
rows green in the audio-assets check, REPORT.

Bars: about 45 sounds / 90 takes by Day 4 (two or more takes for anything that can repeat within a second); synth.py --check reproduces
every hash; envelope QC 100 % (impacts peak in the first 120 ms, energy decays, not mostly silence); WAV 44.1 kHz mono <= 3 s;
a provenance line per file (tool tools/audio/synth.py, model "procedural NumPy synthesis", prompt_ref the recipe, the seed);
blind numeric judges (>= 3, pass at two thirds) separate ping/bite/clank, the five swings, light/heavy hurt.
If the owner picks C1 B (an ElevenLabs session): write the prompt pack (under 450 characters each, the names above) and hand it to the
director; process the results with process.py and log them with provenance.py. If C7 A: add the AudioSet tagger as a dev tool and
report its labels per sound.
```

## Appendix A: The director's listening checklist (the owner's verdict page)

Listen at your normal game volume. The takes are mastered to about -18 LUFS. Headphones and speakers are both fine.

1. **`impact_ab_32.mp4`**: 8 chapters, before then after.
   - Does each hit sound like what it hit: flesh, robot metal, shield?
   - On the shield robot, can you tell a plate ping (the hit did little) from a bite (the hit worked)?
   - Does any sound jump out over Rivet's own gun?
2. **`melee_registration_32.mp4`**: swings on a riot cop, a patrol cop and air.
   - With your eyes closed, can you tell hit from whiff from block?
   - Does the whoosh land with the blade?
3. **`hurt_{subtle,medium,strong,n36}_32.mp4`**, same fight.
   - Pick one (C4).
   - Is the red noticeable but not in the way?
   - Does the shake feel like being hit, rather than the camera breaking?
   - Does the sound say "my robot took damage"?
   - `hurt_sustained_32.mp4`: under steady fire, is the red calm, not strobing?
4. **`fatality_reel_32.mp4`**: 10 kills.
   - Does each death have a sound moment that matches what you see?
   - Is the gore tone right (C6)?
5. **`dock9_mix_ab.mp4` and `wave5_mix_ab.mp4`**.
   - Do the voice lines stay clear?
   - Is the overall level comfortable?
   - Is anything too loud or too quiet?
6. **`riot_limiter_ab.mp4`**: do you still hear your own gun in a crowd of 300?
7. **`prologue_audio_ab.mp4`**: does the first scene of a new game now sound alive?
8. **`threat_cues_32.mp4`**: can you tell where fire is coming from with your eyes closed?
9. **`action_board_32.mp4` and `sound_board_v2.mp4`**: reject any sound that sounds wrong. There is one choice per sound on the page.
10. **The four music references, then `music_gauntlet_w1-3_{off,on}.mp4`**.
    - Which direction (C2)?
    - Does the music change at the right moments, without flapping?
11. **Rumble**, if a pad is at hand: play the gauntlet with `--rumble=half`, then `--rumble=full` (C5).

## Appendix B: Flags added this week (each `=off` is the before unless stated)

| Flag | Lane | Default after the bar | Before |
|---|---|---|---|
| `--audio-prewarm` | C | on | `=off` |
| `--one-mixer` | C | on | `=off` |
| `--voice-sort` | C | on | `=off` |
| `--loudness` | C | on after the owner listens | `=off` |
| `--hit-confirm`, `--swing-cues`, `--kill-cues` | A | on (C1 and C6 may tune) | `=off` |
| `--hurt-feel=off\|subtle\|medium\|strong\|n36` | B | the C4 pick (else `n36`) | `=n36` (n36's look); `=off` (no reaction) |
| `--rumble=off\|half\|full` | B | per C5 (desktop row) | the device row |
| `--prologue-audio`, `--action-cues`, `--threat-cues` | B | on | `=off` |
| `--music=off\|on` | D | off until the owner rules | `=off` |
| `--ui-sounds`, `--title-music` | D | on | `=off` |

## Appendix C: Data tables added or changed this week

| Table | Schema | Lane | New or changed |
|---|---|---|---|
| `audio_cue_packs/{impact,player,ui,music}.json` | `audio_cues` (`LANE_TABLE_DIRS`) | C creates; A, B, D fill | new |
| `audio_events.json` | `gtai.audio-events/1` | C | new |
| `audio_loudness.json` | `gtai.audio-loudness/1` | C (generated) | new |
| `audio_mix.json` | `gtai.audio-mix/1` | C | `radio` bus, `cue_packs` if needed, `starts_per_frame`, `voices_max`, `loudness_classes`, compressor |
| `audio_cues.json` | `gtai.audio-cues/1` | C | optional `family` and `owner` columns; priorities |
| `hit_confirm.json` | `gtai.hit-confirm/1` | A | new |
| `kill_cues.json` | `gtai.kill-cues/1` | A | new |
| `hurt_feel.json` | `gtai.hurt-feel/1` | B | new |
| `camera.json` | `gtai.camera/1` | B | a `hurt` shake row if a preset needs one |
| `devices.json` | `gtai.devices/1` | B | desktop `rumble` per C5 |
| `music.json` | `gtai.music/1` | D | new |
