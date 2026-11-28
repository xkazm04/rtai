# Brief b9 (foes n33, item 1): the robot gunner plants, spins up and fires a long burst (`--foe-sig` plant)

You are a builder in lane `foes` of run n33 of RTAI (Godot 4, internal id `gtai`). Worktree
`C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read `AGENTS.md` first (repo law). Wall clock:
hard stop 60 minutes after launch: report and END. Commit each finished part as soon as its checks pass, the
code by 30 minutes in; commit with a pathspec (`git commit -m "..." -- <paths>`); budget 15-25 min per
pre-commit hook. Before every Godot run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`.
If `.git/index.lock` exists, check `Get-Process git` for a live holder: wait; a dead holder's lock may go.

## Why

The owner wants each enemy kind to fight its own way; the robot gunner is meant to "plant and fire long bursts,
slow to turn". Measured base (`evidence/n33/foes/item1/base/kinds.md`): it closes/backs 83 % of its alive time,
tell 0 %, fire 0 %: it plays like a slow contractor. The cause (`evidence/n33/foes/item1/b5_cause_and_plan.md`
section 2): it fires `cannon` through `FoeOwnGun.trigger` with a 1-tick WINDUP, `telegraph_s 0.9` is never read
on that path, and plant/charge do not exist. The plan is b5 section 4 table row 1: read it in full.

## Build: signature `plant` for robot_gunner

`FoeSig` (`project/features/combat/squad/foe_sig.gd`, landed by a4: read it, `foe_sig_charge.gd` and its
decisions line first) gives each kind a signature behind `--foe-sig`. Add
`project/features/combat/squad/foe_sig_plant.gd` (<= 150 lines; a helper file if needed):
- When the gunner may fire (token, sight, range), it **plants**: stands still (`velocity` = ZERO) for `plant_s`
  with the shot armed, its state `WINDUP` for every one of those ticks (so the existing aim/tell views and the
  probe read a tell; check what the card view draws for WINDUP on the gunner: `foe_gunner_card_view.gd` `_planted`
  freeze; do not edit card views, report a `NEED` if a pose is missing).
- Then a **long burst**: `burst_rounds` rounds `burst_gap_s` apart (row data; start 5 rounds, 0.12 s), each at the
  squad's `own_weapon_damage.cannon` scaled so one burst's total is at most 1.6 x today's one round x the base
  release rate ratio: keep the gunner's **damage per minute within +-25 % of the base 6.9** (measure it, then set it).
  If FoeOwnGun cannot fire a multi-round burst, add the minimum to the sig, not to FoeOwnGun's shared path.
- While planted and firing, the turn is capped to `planted_turn_deg_s` (start 50 deg/s; `turn_cap` virtual): a
  player who moves sideways at walk speed outruns the stream. Find where the facing step happens
  (`EnemyMotor.steer` / `FoeGaitDrive.steer`) and pass the cap with the smallest change.
- After the burst: a short **sidestep** `side_step_m` perpendicular to Rivet (sign from `e.id` parity, flipped each
  plant), then it may plant again (cooldown = the cannon's `cooldown_s`).
- Never plant blind or within `danger_m` of Rivet (then today's movement), so it never freezes in melee.
- Row `robot_gunner`: `"signature": {"kind": "plant", "plant_s": 0.9, "planted_turn_deg_s": 50, "side_step_m": 2.5,
  "burst_rounds": 5, "burst_gap_s": 0.12}` (add the fields you use to the schema; keys sorted). Unit tests
  (`project/tests/unit/test_foe_sig_plant.gd`): velocity zero while planted, WINDUP for plant_s ticks, rounds
  `burst_rounds`, turn capped while planted, falls back when blind.

## Measure (the bar)

The gunner is rare in the base waves (16 in 3 seeds, waves 6+). If `kind_probe` has `--probe-mix` (b3, maybe
landed: `git log -- project/dev/foes_n33/kind_mix.gd`), use the mix `robot_gunner:3,patrol_cop:2`, waves 3, seeds
1-10, `--game-flag=--foe-sig=none` vs `--game-flag=--foe-sig=robot_gunner`; if not, `--waves=10 --seeds=6` (say so).
Run through `node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/sig_plant/<arm> ...` (it takes the lane
lock; queueing behind another builder is normal). Bars, signature on, for robot_gunner: tell >= 15 % of alive
ticks (base 0), hold+tell+fire >= 40 % (base 16), close+back <= 50 % (base 83), releases/s >= 0.12, dmg/min within
+-25 % of the `none` arm. Write `evidence/n33/foes/item1/sig_plant/sig_plant.md` (15 lines: the table none -> on and
how you set the burst damage). Commit.

## Film (the take)

`node tools/gauntlet/play_takes.mjs` (read its header): one take, 32 px/m, 20 s, `--follow=robot_gunner`,
`--left=flags:--foe-sig=none --right=flags:--foe-sig=robot_gunner`, at a seed and wave where a gunner fights
(find one in the run files), `--out=C:/Users/kazda/kiro/gtai-masters/n33/foes --name=sig_plant_gunner`. Check the
mp4 with `ffprobe` (duration 15-40 s) and look at 3 frames of it yourself: say in your report what the gunner does
on each side. If the take tool cannot follow a gunner, say why.

## Acceptance

`node tools/godot/check.mjs` clean on your .gd; lint clean (fix lint and format findings in your own edit and go
on); `node tools/tests/run_unit.mjs --changed` green; `--foe-sig=none` parity: one gauntlet seed (kinds.mjs
`--parity` or as a4 did it) result JSON identical to before your change; mutate
`node tools/mutate/mutate.mjs --file=project/features/combat/squad/foe_sig_plant.gd --max=15 --tests=test_foe_sig_plant`
and quote the score; pin survivors you can in the test. One appended `docs/decisions.md` line with the numbers.

## Owned files (allowlist)

`project/features/combat/squad/foe_sig_plant*.gd` (+ `.uid`), `foe_sig.gd` (the `make` line), `foe_sig_row.gd`
(fields), `enemy_motor.gd` / `foe_gait_drive.gd` (the turn cap, <= 6 lines), `arena_squad.gd` (<= 4 lines, keep
<= 210 lines), `enemies.json` (robot_gunner's `signature`), `enemies.schema.json` (fields),
`project/tests/unit/test_foe_sig_plant*.gd`, `evidence/n33/foes/item1/sig_plant/**`, `docs/decisions.md` (one
line), the masters dir above. Forbidden: react/kills/decay, `*_card_view.gd`, `project/dev/gauntlet/**`,
prologue, weapons.json, combat.json, art, JOURNAL.md, REPORT.md, other worktrees. Any other path (incl. a test
that pins a default): stop and report a NEED. No stash, amend, rebase, `add -A/./-u`, reset; never push. One
Godot of yours at a time, through the repo tools (they take the lane lock).

## End

Report: files, commits, the table none -> on, parity, unit line, mutate score, the take path and what each side
shows, what you could not do. END.

## Launch notes (director, 14:14)

- The frame is in: `20043a408` (FoeSig, `--foe-sig`), `d62be8ac7` (thug charge, `FoeSigCharge`, incl. a
  `separation` virtual). Read both diffs and the a4 decisions line first.
- `--foe-sig` is in `project/boot/launch_args.gd` but NOT in `project/dev/gauntlet/gauntlet.gd`'s declared list
  (not ours): `tools/dev/run.mjs gauntlet --foe-sig=...` is refused. Measure through `kinds.mjs --game-flag=...`
  (it runs `kind_probe`; check `kind_probe.gd`'s declared flag list accepts it, add it there if not: that file is
  yours for this one line) and film through `play_takes.mjs` (runGodot, no declared-list check).
- A sub-agent (b10a) is committing a one-value change to `enemies.json` (`claw.hit_half_width_m`) until about
  14:45. Before you commit `enemies.json`, `git diff project/data/tables/enemies.json` must show only your gunner
  row; if the claw line is in it uncommitted, wait for that commit.
- Seeds ran 22-107 s each in the last sweep (waves 10): the 6+6 seed fallback fits; prefer 10+10.
