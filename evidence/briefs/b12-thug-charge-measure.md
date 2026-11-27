# Brief b12 (foes n33, item 1): the robot thug charge, measured and filmed (`--foe-sig=robot_thug`)

You are a builder in lane `foes` of run n33 of RTAI (Godot 4, internal id `gtai`). Worktree
`C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read `AGENTS.md` first (repo law).
**Wall clock: hard stop 15:50 local (check `date`): report and END by then. Commit each finished part as soon as
it exists.** Commit with a pathspec (`git commit -m "..." -- <paths>`); evidence-only commits (paths under
`evidence/`) skip most hook checks. Before every Godot run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes`
and `export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`.
If `.git/index.lock` exists, check `Get-Process git` for a live holder: wait; never delete a live one.

## Context

An Astra builder (b9) is working in the same tree right now on the robot gunner (`foe_sig_plant.gd`,
`enemies.json` gunner row, `enemy_motor.gd`/`foe_gait_drive.gd`, `kind_probe.gd` one flag line, decisions.md).
**Do not touch any of those files.** It runs `tools/gauntlet/kinds.mjs` under the lane lock
`build/n33/godot.lock`; your kinds/take runs queue behind it automatically (that is normal; never delete the lock).

The thug charge landed in `d62be8ac7` (`project/features/combat/squad/foe_sig_charge.gd`, `FoeSigCharge`: routes
when blind, straight at Rivet when it sees him, token-less thugs wait at `attack_m`, separation only lateral),
behind `--foe-sig` (default `none`; `--foe-sig=robot_thug` turns on only the thug). It was never measured or filmed.
The base table (20 seeds, average bot, waves 10, identical to `--foe-sig=none`, parity proven in `20043a408`):
`evidence/n33/foes/item1/base/kinds.md` (header line 11; robot_thug row: close 76, back 9, hold 3, side 5,
tell 12, dist p10/p50/p90 1.8/6.3/21.8 m, dmg/min 11.98, life p50 9.7 s), runs in `.../base/runs/average-<seed>.json`.

## Part 1 (start at once, it does not need the lane lock): finish the mutate of foe_sig_charge.gd

a4 stopped at candidate 8 of 12 with 6/7 killed. Run
`node tools/mutate/mutate.mjs --file=project/features/combat/squad/foe_sig_charge.gd --max=12 --tests=test_foe_sig`
(check the test file name with `ls project/tests/unit/test_foe_sig*`), quote killed/(killed+survived). If a
survivor is real, pin it with one test in a NEW file `project/tests/unit/test_foe_sig_charge_pins.gd` (+ `.uid`
after a `--import` or `node tools/godot/check.mjs`), run `node tools/tests/run_unit.mjs --select=test_foe_sig_charge_pins`,
commit test + uid.

## Part 2: the on arm (10 seeds)

`node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/sig_charge/on --seeds=10 --waves=10
--game-flag=--foe-sig=robot_thug` (read its `parse` first; if `--game-flag` takes a different form, use it). The
`none` arm is the base runs for seeds 1-10 (`evidence/n33/foes/item1/base/runs/average-{1..10}.*`): aggregate them
with `--from` (or copy those 10 files into `.../sig_charge/none/runs` and aggregate) so both arms are 10 paired seeds.
Bars, robot_thug, on vs none: close >= 85 % (76), back <= 3 % (9), hold <= 3 %, dist p50 lower than none,
dmg/min within +-25 % of the none arm, and it must not freeze: life p50 within +-30 %. Also say the waves reached
and the bot's total damage taken per seed (on vs none, paired mean diff and its sd) so the owner can see if the
gauntlet got harder. Write `evidence/n33/foes/item1/sig_charge/sig_charge.md` (<= 25 lines: the table none -> on
per bar, PASS/MISS each, the damage pair). Commit the evidence dir (runs + md) as soon as it is written.

## Part 3: the take

`node tools/gauntlet/play_takes.mjs` (read its header): 32 px/m, 20 s, `--follow=robot_thug`,
`--left=flags:--foe-sig=none --right=flags:--foe-sig=robot_thug`, at a seed and wave where thugs fight (wave 6 or
later; find one from the run files: a seed where a thug lives >= 10 s), `--out=C:/Users/kazda/kiro/gtai-masters/n33/foes
--name=sig_charge_thug`. Check the mp4 with `ffprobe` (duration 15-40 s). Extract 3 frames of the side-by-side
(`ffmpeg -ss <t> -i ... -frames:v 1 build/n33/b12_<t>.png`) and LOOK at them yourself (Read tool): say in the report
what the followed thug does on each side. If time is short, do the take before the mutate pins.

## Acceptance

Lint clean on anything you add (fix lint and format findings in your own edit and go on); no product code change
in this brief (if a bar misses because of the charge code, report the cause with file:line, do not fix it).

## Owned files (allowlist)

`project/tests/unit/test_foe_sig_charge_pins.gd` (+ `.uid`), `evidence/n33/foes/item1/sig_charge/**`,
`build/n33/**` scratch, the masters dir above (only `sig_charge_thug*` files and their frames.json row).
Forbidden: everything else, in particular the b9 files above, `docs/decisions.md`, JOURNAL.md, REPORT.md,
react/kills/decay, `*_card_view.gd`, `project/dev/gauntlet/**`, prologue, other worktrees. Any other path: stop and
report a NEED. No stash, amend, rebase, `add -A/./-u`, reset; never push. One Godot of yours at a time.

## End

Report: commits, the mutate score, the table none -> on with PASS/MISS, the damage pair, the take path and what each
side shows, what you could not do. END by 15:50.
