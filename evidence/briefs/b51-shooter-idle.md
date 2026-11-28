# Brief b51 (foes n33, item 5 / owner's "AI is waiting to shoot too much"): why ranged foes still idle a third of their clear time, and one lever

Builder: Astra, lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`.
Read `AGENTS.md` first. **Wall-clock hard stop 07:48 (your call is stopped at 07:54): report and END. Every finished part committed as soon
as its checks pass; nothing uncommitted after 07:48.** Pathspec commits only (`git commit -m "..." -- <paths>`; message ends
`Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`; never `--no-verify`; a new file `git add -- <path>` only, with
its `.uid`). No stash, amend, rebase, `add -A/./-u`, `add -N`, reset, push. Before every Godot run
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; Godot only through the
repo runners (runGodot); **no Godot before 07:15** (two sub-agents hold the lane's two Godot slots until then: do the
first cut of part A from committed files and write your observer first); after 07:15 ONE Godot of yours at a time; run each batch as one process where the tool
allows. Free only a PID you started. Fix lint and format findings in your own edit and go on. The pre-commit hook can
take ~12 min: start commits early. If `git commit` waits on `index.lock`, wait and retry; never delete the lock.
Every measurement of the code runs with `--rev=<commit>` (a sub-agent may commit tests in this tree meanwhile).

## The complaint and its number (verify)

Owner (n31-n32, standing): "AI is waiting to shoot too much". The final default (six signatures + rocket k=0.65, code
at `fcc29e720`, same AI code as HEAD) against the base `e4927ff3c`, 20 paired seeds, waves 1-4
(`evidence/n33/foes/item5/final/waiting.md`): ranged foes are **idle 34.5 % (average bot) / 38.7 % (novice)** of the
time they have a clear shot in weapon range (idle = not in burst, cooldown, wind-up or settling;
`project/dev/foes_n31/waiting_tally.gd`, `waiting_engaged.gd`, `waiting_cause.gd`); first shot ~2.2 s after spawn.
Waves 1-4 HP for the average bot 65.85 (rail **<= 71.18**, the brief's +15 % over base 61.89).
Tools that exist: `tools/gauntlet/waiting.mjs` (runner, `--profiles --seeds --waves`, `--compare`),
`waiting_agg.mjs`, `waiting_cause_pool.mjs` (pools `travel_cause`: urgent_panic, urgent_near, far_unseen, escort,
cover, cover_short, flank, route, hold). Read them and `waiting_b46.gd.txt` before writing anything new.

## A. Cause (first cut committed by 07:10, full cut by ~07:35)

First cut, no Godot: the committed b46 run files at the final default (`evidence/n33/foes/item5/final/head/runs/
average-*.json`, `novice-*.json`, `*.kinds.json`; base in `../base/runs/`) already hold per-wave `travel_cause`, the
idle windows and per-kind sidecars: pool what they say about idle clear-in-range time per kind and cause.
Then the full cut: at HEAD (`--rev=<HEAD at launch>`), average bot, 20 seeds, waves 1-4: split the idle clear-in-range time by WHY the
foe is not firing, per kind: no shooter token (share cap), moving on a signature leg (pair mover, shift run, wall
slot, screen), cover/hold, reaction/aim delay not counted as settling, cooldown longer than the weapon's, out of
sight between ticks, other. Use or extend the existing cause observer (dev-only, `project/dev/foes_n31/waiting_*` or a
new file under `project/dev/foes_n33/`); no product change in part A. Write
`evidence/n33/foes/item5/idle/cause.md` (table: kind x cause, share of idle ticks, n foes) and name the biggest
single cause with the code line that makes the foe wait.

## B. One lever (only if A names a cause the AI owns)

Pick the ONE lever that cuts the biggest cause without removing a signature's tell or read (the gunner's 0.9 s aim,
the claw draw-back and the rocket's aim are tells: keep them), e.g. a token handed on faster, a token not held while
moving, a shorter re-aim after a signature leg. Build it so the old behaviour is one data value (an `enemies.json`
squad/kind field or a `squad` table value, schema updated) and the trial value is reachable from a dev runner flag or
a gauntlet flag (`project/boot/launch_args.gd` `KNOWN_FLAGS` is shared, append-only, one line; accept the debt with
`node tools/debt/debt.mjs --update --accept-regression="--<flag> for n33 foes"`). **The shipped default stays the old
value** in this call. A unit test that fails on the old code path for the new value. Then measure at the trial value,
same 20 seeds, average first, then novice if time is left, against the HEAD numbers from A (paired):
- idle share (average) **<= 26 %** (a quarter less), novice <= 30 %;
- waves 1-4 HP average **<= 71.18** (rail), novice <= 89.1 (base);
- no wave that never ends (20 of 20 runs end, no tick limit);
- shots fired a second per ranged foe up, not down.
Write `evidence/n33/foes/item5/idle/lever.md` (table + one sentence: what a player feels). Mutate the main changed
file: `node tools/mutate/mutate.mjs --file=<file> --lines=<changed lines> --max=12 --tests=<your test basenames>`,
quote the score in `lever.md`. Commit code + test + evidence separately. Do NOT re-pin any replay digest or golden: if
your default-off change moves one, the change is not default-off; find why. Do NOT append to `docs/decisions.md`
(the director writes the line).

## Owned files

`project/features/combat/ai/**`, `project/features/combat/squad/**` (not `*_card_view.gd` hit/death drawing),
`project/data/tables/enemies.json` + `project/data/schemas/enemies.schema.json`, `project/dev/foes_n31/waiting_*`,
`project/dev/foes_n33/**` (new files), `tools/gauntlet/waiting*`, `project/tests/unit/test_foe_*` /
`test_squad_*` (new or existing), `project/boot/launch_args.gd` (one appended `KNOWN_FLAGS` line),
`tools/debt/baseline.json` (through the debt tool only), `evidence/n33/foes/item5/idle/**`, `build/**`.
Forbidden: `project/tests/unit/test_street_patrol_*`, `evidence/n33/foes/item2/**`, `evidence/n33/foes/item3/**`
(sub-agents), `weapons.json`, `combat.json`, `project/features/combat/react/**`, `kills/**`, `decay/**` (fight lane),
`project/boot/prologue/**`, `project/dev/gauntlet/**`, `docs/**`, quest 1 files. Any other path: stop and report a NEED.

## End

Report: commits; the cause table's top three causes with shares; the lever and its field; the trial table (idle,
HP average/novice, runs ending, shots/s) against the bars; mutate score; what a player would feel. END.
