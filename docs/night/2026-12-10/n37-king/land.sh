#!/usr/bin/env bash
# n37 king: gate, then commit. Stops at the first red step (a commit never lands on a red test again).
#   land.sh "<message line>" [--scenarios]   (stages docs, project/data, the King's features and tests, evidence)
set -e
cd "C:/Users/kazda/kiro/gtai-wt/n37-king"
export GODOT_BIN="C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe"
source C:/Users/kazda/kiro/gtai-cap/gov/env.sh
node tools/gate/quick.mjs --no-godot --fix | tail -1
out=$(node tools/tests/run_unit.mjs --changed 2>&1 | grep "^unit-tests:" | tail -1); echo "$out"
echo "$out" | grep -q "passed, 0 failed" || { echo "land: RED unit tests, nothing committed"; exit 1; }
if [ "${2:-}" = "--scenarios" ]; then
  sc=$(node tools/tests/run_scenarios.mjs --changed 2>&1 | tail -1); echo "$sc"
  echo "$sc" | grep -q "passed" || { echo "land: RED scenarios, nothing committed"; exit 1; }
fi
git add docs project/data project/features/bosses project/features/combat/fighter.gd project/features/player/player_melee.gd project/tests/unit project/dev/n37_king evidence/bosses
git commit -q -m "$1

Co-Authored-By: Claude Fable 5.2 <noreply@anthropic.com>" 2>&1 | grep -v "^ok" | tail -2
git log --oneline | head -1; date
