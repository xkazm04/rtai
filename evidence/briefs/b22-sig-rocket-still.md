# Brief b22 (foes n33, item 1): rocket troopers keep their distance and punish a standing Rivet

Builder in lane `foes`, run n33 of RTAI (Godot 4, internal id `gtai`). Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`,
branch `n33-foes`. Read `AGENTS.md` first. Hard stop 55 minutes after launch: report and END. Code + tests committed by
25 minutes in, evidence by 45 (pathspec commits `git commit -m "..." -- <paths>`, message ends
`Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`; never `--no-verify`; budget 12 min a hook). Before every Godot
run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; one Godot of yours at
a time. Fix lint and format findings in your own edit and go on. Mutate at most `--max=12`, `--tests=<your test>`.

## Shared files (Astra edits them in the same tree)

`project/features/combat/squad/foe_sig_row.gd`, `project/data/tables/enemies.json` and
`project/data/schemas/enemies.schema.json` are shared with an Astra builder working on other rows. Before staging any of
them run `git diff -- <file>`: if it shows hunks that are not yours, stage ONLY your hunks (write them as a patch file
under `build/n33/b22/` and `git apply --cached <patch>`), then commit with `git commit -m ... ` WITHOUT a pathspec for that
file (a pathspec commit takes the whole working file). Never revert or reformat another builder's hunk.

## Where it stands

Plan row 7 in `evidence/n33/foes/item1/b5_cause_and_plan.md` (lines ~134, 210, 247). `project/features/combat/squad/foe_rocket.gd`
(169 lines): the trooper kneels, tells `arch.telegraph_ticks` (0.8 s), locks, leads the shot, relocates after
`relocate_after_shots` (2) and whenever Rivet is inside `MIN_RANGE_M` 8 m (so "keeps distance" already exists: measure
it, do not rebuild it). Signatures plug in through `FoeSigRow.from_row` (`foe_sig_row.gd`) and are switched by
`FoeSig.on(roster, id)` (`foe_sig.gd`, flag `--foe-sig=rocket_trooper`); the rocket is NOT on the SquadMind velocity path,
so hook its sig inside `FoeRocket` directly (read `arch.sig` and `FoeSig.on` there, like `FoeSig.front_plate` does).

Design (the director's, deliberate): a moving Rivet is fired at exactly as today (the row-7 plan's "hold the tell while he
moves" is REJECTED: it would make rockets harmless to a moving player). A Rivet that has stood still (`pit.rivet_vel`
length < `still_mps` 0.5) for `still_s` 0.4 s gets a short tell: at the tell start, or on any tracking tick while the
still counter holds, `h.tell_left = mini(h.tell_left, still_tell_ticks)` with `still_tell_s` 0.35. The pose and aim line
stay the same (the tell is shorter, not hidden). Row: `"signature": {"kind": "still", "still_mps": 0.5, "still_s": 0.4,
"still_tell_s": 0.35}`. Absent signature or `--foe-sig=none` = today, byte-identical (prove with a parity run of seed 1:
none arm before vs after).

## Build

1. `foe_sig_row.gd` parses kind `still` (3 fields), schema too, the rocket_trooper row gets the signature.
2. A small `foe_sig_still.gd` (the still counter + the clamp, about 40 lines) used by `FoeRocket` (+ a few lines; keep
   `foe_rocket.gd` <= 200 lines). Where does the counter live and step: say file:line.
3. Tests `project/tests/unit/test_foe_sig_still.gd`: still counter rises only below `still_mps` and resets on movement;
   a still Rivet clamps the tell to `still_tell_ticks`; a moving Rivet keeps `telegraph_ticks`; sig off = no clamp.

## Measure (one Godot process at a time)

Base = `evidence/n33/foes/item1/sig_charge/none` (none arm, 10 seeds, waves 10, average bot) if its tracks carry rocket
releases and Rivet's speed; otherwise run the none arm yourself with `--rev=<HEAD before your change>`. On:
`node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/sig_still/on --seeds=10 --waves=10
--game-flag=--foe-sig=rocket_trooper`. Per arm: rocket releases/s; share of releases at a still Rivet; rocket hits on a
still Rivet / releases at a still Rivet; same for a moving Rivet; rocket trooper distance-to-Rivet p50 and p10; waves 1-4
bot damage (paired diff + sd; rail <= 70.94). Bars: still-Rivet hit rate x1.5 or more; moving-Rivet hit rate within
+-20 %; releases/s >= base; dist p50 >= 10 m; rail. Write `evidence/n33/foes/item1/sig_still/sig_still.md` (table,
PASS/MISS, the honest sentence: what a player feels when he stands still in front of a trooper). Commit.

## Take (only if the still bar passes)

The highest-rocket-share wave both arms reach: `node tools/gauntlet/play_takes.mjs --seed=<s> --wave=<n> --seconds=20
--follow=rocket_trooper --left=flags:--foe-sig=none --right=flags:--foe-sig=rocket_trooper
--out=C:/Users/kazda/kiro/gtai-masters/n33/foes --name=sig_still_rocket`; ffprobe; Read 4 frames yourself in a window
where a rocket tell is live; add one `frames.json` row.

## Owned files

`foe_rocket.gd`, `foe_sig_still.gd` (+ `.uid`), `foe_sig.gd` (only if needed for `on`), your hunks of the three shared
files above, `project/tests/unit/test_foe_sig_still.gd` (+ `.uid`), `evidence/n33/foes/item1/sig_still/**`,
`C:/Users/kazda/kiro/gtai-masters/n33/foes/sig_still_*` + its frames.json row, `build/**`. Forbidden: everything else
(other sig files, `foe_gait.gd`, `enemy_weapon.gd`, `docs/decisions.md`, JOURNAL, REPORT, `project/dev/gauntlet/**`,
react/kills/decay, other worktrees). Any other path: stop and report a NEED. No stash, amend, rebase, `add -A/./-u`,
reset, push.

## End

Report: files, commits, the counter's file:line, parity none, the table with PASS/MISS, mutate score, take + what it
shows, what you could not do. END.

## Addendum (21:13, director): you run on Astra after b15d

b15d (SWAT pair, `foe_sig_row.gd` `run_k`, `enemy_motor.gd`, `enemy_agent.gd`) has finished and committed before you
start: `git status --short` must show none of the shared files dirty; if they are, report a NEED and END. No other
builder edits the three shared files during your call (the patch-hunk rule stays as a safety net).

You are also the one builder that appends to `docs/decisions.md` this hour. Append these four lines (one commit, pathspec
`docs/decisions.md`, at the end of the file, after your rocket result line):
- `- [2026-11-27] DECISION foes n33 riot wall: under --foe-sig=riot_cop the wall formation ships with plate_front_mult 1.0 (in slot 75.6 %, close+back 65.7 %, dmg/min -5 %, life 6.75 s, waves 1-4 bot damage paired -1.8 sd 7.9); 0.5 (front blocks ranged) cost +26 HP and +25 % life: a call for the owner; the 0.2 plate stays for explicit spawns. Evidence evidence/n33/foes/item1/sig_wall/.`
- `- [2026-11-27] DECISION foes n33 kind takes: no gauntlet wave is majority of one kind (thugs top out at 4 of 12), so a kind's take is the highest-share wave both arms reach with --follow=<kind>; the thug circling is filmed with the stalk pilot.`
- `- [2026-11-27] DECISION foes n33 patrol signature: parked after four rounds (corner peek, hold at a visible edge): best cover 7 % (bar 15) and releases fell 0.38 -> 0.11-0.18 /s, against the owner's "AI is waiting to shoot too much"; patrol cops keep the base close-and-fire plan, --foe-sig=patrol_cop stays an off arm. Evidence evidence/n33/foes/item1/sig_peek/sig_peek.md.`
- your rocket line: `- [2026-11-27] DECISION foes n33 rocket trooper: ...` with the numbers and PASS/MISS.
