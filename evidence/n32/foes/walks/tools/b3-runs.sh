#!/bin/bash
# b3: part A runs, seeds 3 and 7, average, waves 1-4, sticky and legacy, into build/n32/b3-<mode>-<suffix>
cd /c/Users/kazda/kiro/gtai-wt/n23-prologue
export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/foes GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe
SUF=${1:-a}
for mode in sticky legacy; do
  for seed in 3 7; do
    node tools/gauntlet/waiting.mjs --profiles=average --seeds=1 --seed0=$seed --waves=4 --tag=b3 \
      --game-flag=--foe-cover=$mode --out=build/n32/b3-$mode-$SUF-s$seed
  done
done
echo DONE
