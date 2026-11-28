# Brief b18b (foes n33, item 1): keep the riot shield wall, bring its difficulty back inside the rail

Builder in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`.
Read `AGENTS.md` first. Hard stop 55 minutes after launch: report and END. Code + tests committed by 20 minutes in,
evidence by 45 (pathspec commits `git commit -m ... -- <paths>`, message ends
`Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`; never `--no-verify`; budget 15 min a hook). Before every
Godot run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. One Godot of
yours at a time. Fix lint and format findings in your own edit and go on.

## First thing

`git status --short`: if `foe_sig.gd`, `foe_sig_row.gd`, `enemies.json`, `enemies.schema.json` or `test_foe_sig.gd`
show uncommitted edits (another builder mid-change), do not edit or stage them: report a NEED and END.

## Where it stands (read `evidence/n33/foes/item1/sig_wall/sig_wall.md` first)

The wall works as a formation (78 % of riot ticks within 1 m of the slot, close 83 -> 58 %), but the riot cop got much
harder: dmg/min +54 %, median life 5.3 -> 9.9 s, waves 1-4 bot damage 61.7 -> 92.0 HP (paired +30.3, sd 35.4; rail
<= 71.2). The plate-only control (no formation) already reads life +28 %, waves 1-4 87.1 HP: the 0.20 frontal plate on
every gauntlet riot cop is most of the rise (pistol and rifle at the front do a fifth). The plate multiplier comes from
the row's `shield_front_mult` (`foe_armor.gd:64`), which quest 1 / prologue explicit riot spawns also read: do not
change that field.

## Build

1. A signature field `plate_front_mult` (number 0..1; absent = the row's `shield_front_mult`, so nothing else moves) in
   `foe_sig_row.gd` + `enemies.schema.json`; `foe_armor.gd` uses it only when the plate comes from the signature
   (`FoeSig.front_plate`), never for `explicit_spawn`. `1.0` = no ranged plate (the claw's frontal shield-block in
   `melee_contact.gd` already makes the front "blocked" for melee and stays).
2. Unit test in `test_foe_sig_plate.gd`: a sig riot cop with `plate_front_mult` 0.5 takes half a frontal pistol hit; an
   explicit-spawn riot cop still takes `shield_front_mult`.
3. Check, lint, `node tools/tests/run_unit.mjs --changed`. Commit.

## Measure (two arms, 10 seeds each, same command as round 1 with the row value set)

`node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/sig_wall/k<value> --seeds=10 --waves=10 --tracks-seeds=1-10 --game-flag=--foe-sig=riot_cop`
for `plate_front_mult` 1.0 (arm `k100`) and 0.5 (arm `k050`), and `node evidence/n33/foes/item1/sig_wall/count_wall.mjs`
for the slot share (point it at the arm). Bars, riot_cop: slot share >= 50 %, close <= 70 %, dmg/min within +-25 % of
7.261, median life <= 8.43 s, waves 1-4 bot damage mean <= 71.2 HP (paired diff + sd vs the none runs
`evidence/n33/foes/item1/sig_charge/none/runs/`), side+rear share of claw kills (report). Keep in the row the arm with
more bars passed (tie: the lower plate = 0.5). Append "## Round 2" to `sig_wall.md` with the table and a decision line
at the top of the section: `- [2026-11-27] DECISION foes n33 riot wall round 2: ...`. Commit.

## Take (only if the kept arm passes the rail)

`node tools/gauntlet/play_takes.mjs` (read its header): a seed + wave in the none runs with >= 3 riot cops and <= 3
others (else the highest riot share at waves 2-8, say so), `--follow=riot_cop --seconds=20
--left=flags:--foe-sig=none --right=flags:--foe-sig=riot_cop --out=C:/Users/kazda/kiro/gtai-masters/n33/foes
--name=sig_wall_riot`; ffprobe; Read 3 frames of the right side yourself; one sentence on what the riot cops do vs the
left. Append a row to `C:/Users/kazda/kiro/gtai-masters/n33/foes/frames.json` (keep existing rows). Commit the md.

## Owned files

`project/features/combat/squad/foe_armor.gd` (the sig plate line only), `foe_sig_row.gd`, `foe_sig.gd` (only if the
field needs a getter), the `riot_cop` row's `signature` in `enemies.json`, `enemies.schema.json` (the one field),
`project/tests/unit/test_foe_sig_plate.gd`, `evidence/n33/foes/item1/sig_wall/**`, `build/**`,
`C:/Users/kazda/kiro/gtai-masters/n33/foes/**` (your files + one row). Forbidden: everything else (`melee_contact.gd`,
react/**, `docs/decisions.md`, JOURNAL, REPORT, `project/dev/gauntlet/**`, other rows, other sig files). A sub-agent may
be committing takes in this tree: stage only your own paths; on `index.lock exists` wait and retry, never delete it.
No stash, amend, rebase, `add -A/./-u`, reset, push.

## End

Report: commits, the round 2 table per arm PASS/MISS, the kept value, take path + what you saw, what you could not do. END.
