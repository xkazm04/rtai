# Brief b23c (foes n33, item 1): why rockets hit twice as hard under the flip

Builder in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read
`AGENTS.md` first. Hard stop 70 minutes after launch: report and END; commit each finished part as soon as it lands
(first commit by 30 minutes in). Pathspec commits (`git commit -m "..." -- <paths>`, message ends
`Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`); never `--no-verify` or `core.hooksPath`; no amend, rebase,
stash, `add -A/./-u`, `add -N`, reset. Every code commit runs `node tools/godot/check.mjs` on the changed .gd first. Before
every Godot run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; one Godot of yours at a
time (a sub-agent may hold the lane's other slot, evidence files only). Never `taskkill /IM` or `Stop-Process -Name`: free
only a PID you started. Fix lint and format findings in your own edit and go on.

## Where we are

Your b23b round 2 (`fd6c390be`, `evidence/n33/foes/item1/flip/flip.md` "Round 2"): the stall is fixed; the fixed default
takes 75.50 HP in waves 1-4 against 61.89 at base (20 seeds, paired +13.61, sd 36.8; rail 71.2: MISS); minus riot_cop is
the same 75.49. Your attribution table says the rise is almost all **rocket troopers: 254 -> 535 HP over 19 seeds
(+14.8 per seed)**, while the rocket signature is OFF in the default. The five enabled kinds themselves moved little.
So a signature changes how much rockets land. That is a side effect, and the cause decides the fix.

## Do, in order

1. **Cause (first 30 min).** Waves 1-4, 20 seeds (or 10 if time is short; say so), base (`--foe-sig=none`) vs default,
   rocket troopers only, per seed: releases, hits, hit rate, Rivet's speed at release (still share, as `sig_still.md`
   measured it), the trooper's life (s), its distance to Rivet at release, how many troopers are alive at once, and who
   holds the shooter slots (tokens) at each release. Then which signature does it: one arm per enabled kind
   (`--foe-sig=<kind>` alone, 10 seeds, rocket HP only) to find the one (or two) that raise rocket damage. Write the
   table and the cause in one sentence (e.g. "the contractor's shift no longer holds a token while moving, so a rocket
   gets the slot" or "the riot wall keeps Rivet still"): read the code path that makes it so, do not guess.
2. **Fix, only if the cause is a side effect inside a signature's own code** (`project/features/combat/squad/foe_sig_*.gd`,
   the roster's signature plumbing, token accounting the signatures touch): fix it there, with a GUT test that fails on
   the old code. No balance edits: do not change the rocket row, damage, cadence or share values. If the cause is play
   itself (the bot fights differently now and stands in front of rockets for honest reasons), do not "fix" it: say so.
3. **Rail.** If you fixed something: the 20-seed rail at the fixed default (same tool and table as round 2), plus seed 1
   `--foe-sig=none` byte-identical to the archived base result. If not: an arm with the culprit kind left off the
   default, 20 seeds, so I can pick.
4. Append "Round 3 (rockets)" to `flip.md` (the cause table, the code line, the rail, PASS/MISS against 71.2, one honest
   sentence on what a player feels), one `docs/decisions.md` line (append only, one line), commit, then
   `node tools/mutate/mutate.mjs --file=<the file you changed> --max=20 --lines=<changed lines> --tests=<your test basename>`
   and quote the score in flip.md. Do not re-pin any digest unless a test you can name requires it (then one decisions
   line saying which item moved which digest).

## Owned files

`project/features/combat/squad/**`, `project/features/combat/ai/**` (side-effect fix only), `project/tests/unit/test_foe_*`,
`project/tests/unit/test_squad_*`, `project/dev/foes_n33/**`, `tools/gauntlet/**`, `evidence/n33/foes/item1/flip/**`,
`docs/decisions.md` (one appended line), `tools/debt/baseline.json` (through the tool; shrink before you accept a rise),
`build/**`. Forbidden: `enemies.json` balance values, `project/dev/gauntlet/**`, `project/boot/**`, weapons.json,
combat.json, `project/features/combat/react|kills|decay/**`, JOURNAL.md, REPORT.md, `evidence/n33/foes/item4/**` and
`item5/**` (a sub-agent writes there), other worktrees. Any other path: stop and report a NEED.

## End

Report: commits, the cause table and sentence, the fix (or why none), the rail, mutate score, what you could not do. END.
