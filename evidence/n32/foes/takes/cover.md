# n32 foes b8: cover flip play takes (NOT SHOT)

The brief's three takes (`cover_w1`, `cover_w3`, `cover_hold64`: seed 3, left rev:71ef7a745 main,
right HEAD with sticky cover on, d3ffd7ea9) were not shot before the 03:37 hard stop.

Why: the lane Godot lock (`build/n31/godot.lock`) was held by b6 from 03:08 to 03:25, and the
take's temp worktree checkout (`git worktree add` of 71ef7a745 into
`%TEMP%/gtai-foes-takes-71ef7a745-<pid>`) did not finish in 15 min on the loaded machine; the run
was stopped at 03:27 and its worktree removed. A first queue (03:02, right side
`flags:--foe-cover=sticky`) was cancelled to shoot against the committed flip instead.

No player read yet. To shoot them (one Godot at a time, ~6-8 min each once the lock is free):

    node tools/gauntlet/play_takes.mjs --seed=3 --wave=1 --seconds=30 --left=rev:71ef7a745 --right=HEAD --out=C:\Users\kazda\kiro\gtai-masters\n32\foes --name=cover_w1
    node tools/gauntlet/play_takes.mjs --seed=3 --wave=3 --seconds=30 --left=rev:71ef7a745 --right=HEAD --out=C:\Users\kazda\kiro\gtai-masters\n32\foes --name=cover_w3
    node tools/gauntlet/play_takes.mjs --seed=3 --wave=1 --seconds=20 --ppm=64 --follow=contractor --left=rev:71ef7a745 --right=HEAD --out=C:\Users\kazda\kiro\gtai-masters\n32\foes --name=cover_hold64

What to look for (from the 20-seed numbers, sticky-b5-avg): cops that reach cover stay there and
fire on their token instead of re-walking to a new spot every 12 ticks (cover-walk share of TRAVEL
37.7 -> 18.5 %, firing 1.04 -> 1.21 /s).
