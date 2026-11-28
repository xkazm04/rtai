# Brief b54 (foes n33, item 5 / "AI is waiting to shoot too much"): the shorter ranged retreat in play, and the flip if it earns it

Builder: Astra, lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`.
Read `AGENTS.md` first. **Wall-clock hard stop 08:38: report and END. The LAST commit by 08:35 (the lane's code freeze;
the final gate starts on it at ~09:05). Every finished part committed as soon as its checks pass.** Pathspec commits
only (`git commit -m "..." -- <paths>`; message ends `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`; never
`--no-verify`; a new file `git add -- <path>` only, with its `.uid`). No stash, amend, rebase, `add -A/./-u`, `add -N`,
reset, push. Before every Godot run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; Godot only through the
repo runners; at most TWO Godot processes of yours at once (you are the lane's only builder now). Windowed runs at
`--position 0,1440`. Free only a PID you started. Fix lint and format findings in your own edit and go on. The
pre-commit hook can take ~12 min: start commits early. If `git commit` waits on `index.lock`, wait and retry; never
delete the lock.

## Where it stands (read, verify)

The previous Astra call b51 (`evidence/briefs/b51-shooter-idle.md`) measured why ranged foes idle 34.5 % of their clear
in-range time (`evidence/n33/foes/item5/idle/cause.md`: morale retreat 21 %, mostly patrol cops) and built one lever,
default off: `enemies.json` squad `ranged_panic_scale` (1 = old), trial flag `--foe-ranged-panic=<fraction>`
(`4aa029155`, tests `70c6a4137`). Its trial table is in `evidence/n33/foes/item5/idle/lever.md` if it finished; read
`git log --oneline -15` and that file first. If `lever.md` is missing or has no trial row, run the trial yourself
first (b51 brief part B: same 20 seeds, average, paired against the HEAD numbers of `cause.md`; bars below) and
commit it.

Bars (b51): idle share average **<= 26 %**; waves 1-4 HP average **<= 71.18**; 20 of 20 runs end; shots fired a second
per ranged foe up. Novice (<= 89.1 HP, idle <= 30 %) if time is left.

## A. The play take (always; first clip for the owner)

`tools/gauntlet/play_takes.mjs --seed=<s> --wave=<w> --seconds=20 --ppm=32 --follow=patrol_cop
--left=flags:--foe-ranged-panic=1 --right=flags:--foe-ranged-panic=<trial value> --name=ranged_panic
--out=C:/Users/kazda/kiro/gtai-masters/n33/foes` (read its header; flags sides run at the HEAD sha at launch). Pick
seed and wave from the b51 per-seed data where a patrol cop panics in view (the most morale-retreat ticks in wave 1
or 2). From the take summary and the frames, find one panic on each side and write
`evidence/n33/foes/item5/idle/take.md`: the tick a cop breaks, how long it walks away, the tick it fires again, on
both sides (same tick of the same run until the first difference). Extract 4 frames per side around it into
`evidence/n33/foes/item5/idle/take_frames.jpg` (one strip, labelled). Look at them before writing. `ffprobe` the side
mp4 (1080p60, 15-40 s). Remove the `frames.json` row `play_takes` upserts (the director orders rows). Delete raw
`.avi`s you made. Commit md + jpg + the take summary json.

## B. The flip (only if EVERY bar above passed at the trial value)

Set the shipped value to the trial value **for the gauntlet only**. The squad block in `enemies.json` may also drive
the prologue's pit squads and other arenas: those are not this lane's and must not move. Check every reader of
`EnemyRoster.ranged_panic_scale` / the squad block; scope the new value the way `ad60bf394` scoped the rocket (gauntlet
only) or the way `FoeSig`'s default is applied to the gauntlet (read `git show ad60bf394 --stat` and the FoeSig
default path). Then: `node tools/tests/run_unit.mjs --changed` green; the scenario suite
(`"$GODOT_BIN" --headless --path project -s res://tests/run_scenarios.gd` through the runner, or `node
tools/tests/run_scenarios.mjs` if it exists); quest 1 replay and the city 60 s replay identical; parity
(`node tools/tests/run_parity.mjs`) bit-exact. A gauntlet tape or digest may move: re-pin only gauntlet ones, list each
in the commit message. If any prologue / quest 1 / city digest moves, the scoping is wrong: revert the flip, report.
Commit the flip separately. Then append ONE line to `docs/decisions.md` (append-only; you are the only writer now):
`- [2026-11-28] DECISION foes n33 ranged retreat: ...` with the cause share, the trial value, idle before -> after,
waves 1-4 HP, runs ending, shots/s, the scope (gauntlet only), digests re-pinned, rejected alternatives (fire while
retreating: a new behaviour with no tell tonight). Commit.

If a bar missed: no flip. Write the miss in `lever.md` and stop after A.

## C. Cause of the "extended cooldown" (read-only, after A; no product change)

`cause.md` puts 15.2 % of ranged idle in "extended cooldown": a positive recovery counter after the weapon's full
burst, cooldown and a six-tick allowance have elapsed (patrol cop 17.5 %, SWAT 17.9 %, contractor 20.2 %). Find in the
code what sets that counter and why it outlasts the weapon (a second timer added on top, a reset on a move or a sight
change, a per-kind recover value, the gait's settle). Name file:line for each writer, give the typical extra ticks per
kind from `cause-average.json` or one probe run, and say in one sentence whether it is a fault or a rule. Write
`evidence/n33/foes/item5/idle/recovery_cause.md` and commit it. No fix tonight.

## Owned files

`project/data/tables/enemies.json` + schema, `project/features/combat/ai/**`, `project/features/combat/squad/**` (not
`*_card_view.gd` hit/death drawing, not `foe_walker_view.gd`), `project/dev/foes_n33/**`, `project/dev/foes_n31/waiting_*`,
`tools/gauntlet/**`, gauntlet tests/tapes/digests that the flip moves (`project/tests/**` gauntlet-specific only),
`docs/decisions.md` (one appended line), `tools/debt/baseline.json` (through the debt tool only),
`evidence/n33/foes/item5/idle/**`, `evidence/n31/foes/takes/ranged_panic*`, `C:/Users/kazda/kiro/gtai-masters/n33/foes/ranged_panic*`
and its `frames.json` row (remove only), `build/**`. Forbidden: `project/boot/prologue/**`, quest 1 files,
`project/dev/gauntlet/**`, `weapons.json`, `combat.json`, `project/features/combat/react/**`, `kills/**`, `decay/**`,
native, `REPORT.md`, `JOURNAL.md`. Any other path: stop and report a NEED.

## End

Report: commits; the trial table against the bars; the take's seed/wave/ticks and what the frames show; flipped or
not, and why; digests re-pinned; the recovery cause (part C); what a player would feel. END.
