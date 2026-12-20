# STANDARDS LAY-07 recipes. The Node commands are the source of truth; `just` is a shortcut.
# Needs GODOT_BIN pointing at the Godot 4.7.2 console binary (versions.toml).

godot := env_var_or_default("GODOT_BIN", "godot")

lint:
    node tools/lint/lint.mjs

test:
    node tools/tests/run_unit.mjs

scenarios:
    {{godot}} --headless --path project -s res://tests/run_scenarios.gd

ach *args="validate":
    node tools/achievements/gen.mjs {{args}}

evidence:
    node tools/evidence/run.mjs

# Retention for git-ignored output (tools/storage/prune.mjs): a dry run; `just prune --apply` removes what is stale.
prune *args="":
    node tools/storage/prune.mjs {{args}}

import:
    {{godot}} --headless --path project --import

# n39: through tools/native/build.mjs so the DLL carries its build stamp (wt_init, sync and run_unit judge
# freshness by it). `just native template_debug,template_release` builds both.
native target="template_debug":
    node tools/native/build.mjs --force --targets={{target}}

parity:
    node tools/tests/run_parity.mjs

bake:
    {{godot}} --headless --path project -s res://dev/bake_city.gd

bench *args="":
    node tools/bench/run.mjs {{args}}

export:
    @echo "export: lands with the first export ticket (EXP-04)" && exit 1

audit:
    @echo "audit: tools/pck_audit lands with the first export ticket (EXP-05)" && exit 1

mutate *args="":
    node tools/mutate/mutate.mjs {{args}}

dev *args:
    node tools/dev/run.mjs {{args}}

cites *args="--all":
    node tools/evidence/cites.mjs {{args}}
