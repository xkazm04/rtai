# n33 fight 06a: why a flagged take does not replay (read only; paths under `project/`)

## 1. The header today
- Written: `ReplayLog.to_dict` `core/replay/replay_log.gd:128-146` = schema `gtai.replay/1` (:8), master_seed, build, tick_rate,
  ticks, final_hash, checkpoint_every, checkpoints, timeline, input_ticks, inputs, merged with meta `record_options` (:143-144).
- `record_options` is the only extensible slot: set by `ControlsReplay.bind` `features/player/controls_replay.gd:7-12`
  (`{"controls": {mode, wheel_start}}`), called from `features/arena/arena_session.gd:52` and `boot/collect_call/quest1_session.gd:60`;
  `SimLoop.start_recording` copies it to the log (`core/clock/sim_loop.gd:27-29`).
- Read: `ReplayLog.load_file` `replay_log.gd:32-58` takes a fixed key list; `:48` keeps only `controls` into the meta.
  `first_divergence` (:116-127) compares build, seed, ticks, checkpoints, timeline, final hash. No flag is stored or compared.
- Entry points: `boot/world.gd:35-47` (`--replay` before `start`), `boot/quest1_game.gd:61,211-218`.
  `ControlsReplay.load_for_playback` `controls_replay.gd:17-37` is the precedent: it re-parses LaunchArgs with the recorded
  `--controls`/`--wheel-start` appended (:36), so the recorded value wins over the command line (later arg wins in `LaunchArgs.parse`,
  `boot/launch_args.gd:217-225`).

## 2. Flags that change sim results (flag -> code -> kind)
Two reading styles matter. (a) `LaunchArgs.value/has`: live, re-parsable. (b) `OS.get_cmdline_user_args()` read straight from the
engine: `LaunchArgs.parse(...)` cannot change it.
SIM-affecting:
- `--melee-sweep=off` -> `MeleeHit.sweep` static, `features/player/melee_hit.gd:14,45-47` (style b, set at script load; `MeleeSweep.on`
  setter `melee_sweep.gd:14-19` writes it). Drives hit timing, `player_melee.gd:51-53,83`. Default ON, so a take made with `=off` replays ON.
- `--plasma-wide` -> `MeleeHit.plasma_wide` `melee_hit.gd:15,50-52` (style b); hit arc clamp `melee_hit.gd:70`. Default OFF.
- `--hit-shove=off` -> `FightShove.on` `features/combat/weapons/fight_shove.gd:12-14` (a, live getter).
- `--foe-fire`, `--foe-shooters`, `--foe-gun-damage` -> `EnemyRoster` `combat/ai/enemy_roster.gd:117-120`, `squad_fire_flags.gd:10-30` (a, at roster build).
- `--foe-moves`, `--foe-cover` -> `combat/squad/foe_gait_drive.gd:7`, `squad_cover_hold.gd:7` (a).
- `--enemy-brain` -> `arena/arena_stage.gd:61` via `ArenaArgs` (arena options, not LaunchArgs; the gauntlet pins it, `gauntlet_session.gd:26`).
- `--vault/--no-vault`, `--cover/--no-cover` -> `player/player_vault.gd:31`, `player_cover.gd:34` (a, `apply_flags`).
- `--car-doors` -> `vehicles/vehicle_doors.gd:26`; `--bikes`, `--traffic-yields` -> `boot/world.gd:53-59` (a, city sim).
- `--sim-police`, `--quest-guns`, `--quest-blade` -> `boot/quest1_game.gd:48-50` (statics on StagePolice/Quest1Session; quest 1 only).
- `--wound-hold=off` -> `combat/hit_feel/hit_feel.gd:71` (style b; changes hit-stop ticks, so sim).
- `--shard-pop` -> `combat/kills/brutality_hook.gd:24` (ArenaArgs); `--kill-card-fall` -> `kills/kill_card_fall.gd:14` (unverified, treat as sim);
  `--ohm-bolt-delay=on` -> `souls/ohm_cast.gd:12`; `--kill-feed` -> `kills/signature_kills.gd:45` (street feeds kills).
- `--controls`, `--wheel-start` -> `player/controls_mode.gd` (already recorded). `--seed` -> `world.gd:176` (from the header).
- `--bot`, `--bot-salt`, `--pick-filter`, `--pick` -> `gauntlet/bot/gauntlet_bot.gd:18,26`: they steer the bot, so they shape the INPUT tape,
  not the replay. The tape already holds that input; not needed on replay.

VIEW-only (no hash effect): `--look`, `--view`, `--rig-order` (`rig_tick_order.gd:18`), `--hit-class` (`street_hit_class.gd:190`), `--ghost-look`,
`--dent-tether`, `--kerf-*`, `--gore/--blood/--kill-beat` (FX), `--reduced-motion`, `--held-pitch`, `--shot-lift`, `--showcase`, `--pickup-*`,
`--hud-weapon`, `--feel`, `--rigs`, `--crowd-readback`, `--strip-prefetch`, `--frame-cap`, `--menu-idle`, `--delta-smooth`, `--device`, `--perf-hud`,
`--ink-sparks`, and all of CastFlags (below).
TOOLING-only: `--replay`, `--record`, `--result`, `--devtools`, `--autostart`, `--skip-prologue`, `--clip`, `--prologue-stills`, `--save-cross`,
`--squad-overlay`, `--yard-dressing`, `--cast-*-trace`, `--pick-view`, `--pick-hold`, `--waves`.
`CastFlags` (`features/characters/cast_flags.gd:46-82,89-138`) is style b (default arg `OS.get_cmdline_user_args()`, once via `_read` :35-41). It sets
`RivetPlan.form`, `PartMaterials.*`, `RivetFrames.height_k`, `RivetStrips.*`, `RivetWalk/Stride/Swipe/Bob/Lean/CellFeet/FireTurn/NoFlash/Thrust/GunDiag`,
`RivetKnock`, `RivetReload`, `RivetWindup`, `Ghost*` statics: drawn-cell choices, VIEW only. There is no `RivetThrust.staged`; `RivetThrust.enabled/recover`
are cell picks. Owed: grep `RivetKnock.enabled` and `RivetReload.enabled` for a sim reader before excluding them (not done, time).

## 3. Order on replay
LaunchArgs is parsed in its `_init` (`launch_args.gd:84-87`); `ControlsReplay.load_for_playback` re-parses it (:36) before `World.start` (`world.gd:40`)
and `_register_features` (:41), so style (a) flags set there are in place before tick 1. Style (b) statics (`MeleeHit.sweep`, `plasma_wide`, HitFeel :71,
all CastFlags) are initialised from the real command line at first script load and ignore the re-parse. So a replay today plays the REPLAY command
line's melee flags, not the take's. Recorded flags belong in `load_for_playback` right after the controls re-parse; recorded wins over the command
line (the same rule `--controls` already has).

## 4. Smallest fix
- Record: `ControlsReplay.bind` (or a sibling `ReplayFlags.bind`) adds `record_options.flags = ["--melee-sweep=off", ...]`, sorted, from LaunchArgs,
  filtered to a const SIM list (the sim rows above, minus controls/seed/bot). Store `flag=value`; a bare flag stays bare. Write the key only when non-empty.
- Read: `ReplayLog.load_file` line 48 keeps `flags` beside `controls` (array of strings only; anything else rejected like bad controls). Old logs have
  no key: no flags, unflagged as today; they still load.
- Apply: in `load_for_playback`, append the recorded flags to the `LaunchArgs.parse` list (:36) AND set the style-b statics explicitly:
  `MeleeHit.sweep = not flags.has("--melee-sweep=off")`, `MeleeHit.plasma_wide = flags.has("--plasma-wide")` (and HitFeel :71 if kept in the set).
  `ReplayLog` stays core and names no feature class; the apply lives in `features/player/` beside ControlsReplay, so no layers breach.
- Log `Log.info("replay", "recorded flags win: ...")` when the recorded list differs from the command line.
- Schema: add the optional key under `gtai.replay/1`. `load_file` ignores unknown keys, so old readers load new logs; a /2 would reject every
  existing tape at `replay_log.gd:37` for no gain. Recommend add-optional, no bump.
- Tests (`project/tests/unit/`): new `test_replay_flags.gd` (round-trip via to_dict/load_file; old log without key loads and applies nothing; recorded
  `--melee-sweep=off` beats a command line without it; non-array or non-string `flags` rejected; sorted and sim-only filter); extend
  `test_replay_log.gd` and `test_controls_guard.gd`. One scenario: record 120 ticks with `--melee-sweep=off`, replay with none: identical.
- Digests/tapes: none should move. Unflagged runs write no key; `first_divergence` ignores the field (do not add it to the comparison); committed
  tapes stay byte-identical and loadable.

## 5. Files and lint
- `core/replay/replay_log.gd` 153 lines (+~6), `features/player/controls_replay.gd` 37 (+~25, or a new `replay_flags.gd` ~50), `features/player/melee_hit.gd`
  73 (unchanged, statics set from outside), `boot/launch_args.gd` 237 (unchanged unless a flag is added). All far under 300.
- Lint: `launch-flags` needs any new `LaunchArgs.value/has("--x")` literal in KNOWN_FLAGS (a const list of strings is not a read). `flag-routes` fires
  only on a dispatch helper matching `"--x"` strings. Layers: core names no features class. Keep each function at 40 lines or fewer
  (split `_apply_flags` and `_set_statics`).
